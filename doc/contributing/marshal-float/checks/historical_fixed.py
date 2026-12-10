"""Prove the range and machine cuts for the May 2010 padded fixed integers."""
import argparse
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import z3 as z

from gay_primitives_ir import cfg
import old_scan_ir as old
from reader_scan_ir import digit, lit, parse, run
from reader_ssa import Checker, Interpreter, Pointer, Value, bits, resize, result, simple
from writer_span_ir import require
from provenance import body,blob


def writer():
    sources={}
    for revision in ('cf32125cff','4eb19660e9'):
        num=body(blob(revision,'numeric.c').decode(),'ruby_dbl2cstr(double value, char *buf, int size)\n{')
        marsh=body(blob(revision,'marshal.c').decode(),'w_float(double d, struct dump_arg *arg)\n{')
        assert 'ruby_dtoa(value, 0, 0, &decpt, &sign, &e)' in num
        assert 'decpt > -4 && (decpt < digs || decpt - digs < DBL_DIG+1)' in num
        assert "memset(buf + j, '0', n)" in num and "buf[j++] = '.'" in num and "buf[j++] = '0'" in num
        assert 'ruby_dbl2cstr(d, buf, (int)sizeof(buf))' in marsh
        assert ('len -= 2;' in marsh)==(revision=='4eb19660e9')
        sources[revision]=dict(formatter=hashlib.sha256(num.encode()).hexdigest(),
                               writer=hashlib.sha256(marsh.encode()).hexdigest())
    return sources


def ceil(x):
    return -((-x.numerator)//x.denominator)


def logten(p):
    return p*108853//32768


def grid(n,p):
    return 53-n-logten(p)


def require_affine_equal(a, b):
    require((a.const, a.terms), (b.const, b.terms))


def scans(base,current):
    bc=cfg(base,'ruby_strtod')
    oldvm=old.prepare(bc)
    _,currentvm=parse(current)
    # A single deferred zero following the decimal point consumes one
    # character and leaves every significant digit and both counts unchanged.
    require(bc[262][-3:],['%271 = add i32 %266, 1','%272 = icmp sgt i32 %264, 60',
                          'br i1 %272, label %310, label %273'])
    require(bc[273],['%274 = add nsw i32 %263, -48','%275 = icmp eq i32 %274, 0',
                     'br i1 %275, label %310, label %276'])
    # For n>17 the scanner has a positive, full integer. It reconstructs
    # the first 17 digits by the same operation as the canonical spelling.
    # Its table uses (nd - 17), and its exact Bigint later uses exponent 0.
    require(bc[401][3],'%405 = tail call i32 @llvm.smin.i32(i32 %321, i32 17)')
    require(bc[408][-2:],['%415 = icmp samesign ult i32 %321, 16',
                           'br i1 %415, label %416, label %453'])
    require(bc[453][1:3],['%455 = sub i32 %321, %405','%456 = add i32 %402, %455'])
    for n in range(18,33):
        assert 1<=n-17<=15 and 9+8==17
        for wds in range(1,5):
            cap=1<<(((n+8)//9)-1).bit_length()
            if wds<=cap:assert 16+(8+4*wds)<=24+4*cap
        # Even a conservative bound on any shifted 32-digit Bigint fits
        # the multiword contracts. Since p=0, pow5mult is not called.
        assert (10**n).bit_length()+1075+54<4096
    counter=0
    for n in range(1,18):
        ds=[digit(i,i==0) for i in range(n)]
        for pad in range(16):
            full=ds+[lit(0)]*pad
            for dot in (False,True):
                digits=full+([lit(0)] if dot else [])
                for minus in (False,True):
                    start=[lit(45)] if minus else []
                    text=start+[v.plus(lit(48)) for v in full]+([lit(46),lit(48)] if dot else [])
                    sign,d,p,end,src,nd,nd0,y,t=old.run(oldvm,text+[lit(0)])
                    require((sign,end,src,nd,nd0),(lit(int(minus)),('text',len(text)),('text',len(start)),len(full),len(full)))
                    for a,b in ((d,old.folded(full[:17])),(y,old.folded(full[:9])),
                                (t,old.folded(full[9:17])),(p,lit(0))):
                        require_affine_equal(a,b)
                    sign,d,p,end,trunc=run(currentvm,text+[lit(0)])
                    require((sign,end,trunc),(not minus,('s',len(text)),lit(0)))
                    require_affine_equal(d,old.folded(digits[:19]))
                    require_affine_equal(p,lit(len(digits)-min(len(digits),19)-int(dot)))
                    counter+=1
    return counter


def multiply_add(ir):
    vm=Interpreter(ir)
    vm.hooks["llvm.smax.i32"]=lambda v,_:result(z.If(v[0].x>v[1].x,v[0].x,v[1].x),*v)
    check=Checker();ptr=Pointer("bd0")
    ds=z.BitVec("decimalDigit",4)
    for cap in (1,2,4):
        for size in range(1,cap+1):
            words=[z.BitVec("limb"+str(j),32) for j in range(cap)]
            mem={ptr.plus(12):simple(32,cap),ptr.plus(20):simple(32,size)}
            mem.update({ptr.plus(24+4*j):Value(x) for j,x in enumerate(words)})
            value=z.Concat(*reversed(words[:size])) if size>1 else words[0]
            width=32*(cap+1)
            exact=resize(value,width)*10+resize(ds,width)
            # Every prefix fits: n decimal digits need ceil(n/9) limbs.
            dom=z.And(z.ULE(ds,9),z.ULT(exact,bits(1<<(32*cap),width)))
            if size>1:dom=z.And(dom,words[size-1]!=0)
            paths=vm.run("multadd",[Value(ptr),simple(32,10),Value(resize(ds,32))],mem,dom,prune=True)
            def state(m):
                n=m[ptr.plus(20)]
                ww=[m[ptr.plus(24+j*4)] for j in range(cap)]
                out=[z.If(n.x>j,v.x,bits(0,32)) for j,v in enumerate(ww)]
                resultword=z.Concat(*reversed(out)) if cap>1 else out[0]
                return z.And(n.ok,n.x>=1,n.x<=cap,resize(resultword,width)==exact,
                             *(z.Implies(n.x>j,v.ok) for j,v in enumerate(ww)))
            check.check(f'{size}/{cap}',dom,paths,ptr,state)
    return len(check.proved)


def finite_ranges():
    cases=pieces=0
    # v is the independent integer made of the original shortest digits.
    for n in range(1,18):
        vmin,vmax=10**(n-1),10**n-1
        for pad in range(16):
            total=n+pad
            orig=10**(min(total,17)-n)
            k=max(total-17,0)
            for dot in (0,1):
                kept=min(total+dot,19)
                wide=10**(kept-n)
                p=total-kept
                assert 0<=k<=15 and -1<=p<=15
                unit=10**pad
                assert orig*10**k==unit and wide*Fraction(10)**p==unit
                # Partition v at all bit-width changes, then all carry changes.
                cuts={vmin,vmax+1}
                for coef in (orig,wide):
                    for b in range(1,65):
                        v=ceil(Fraction(1<<b,coef))
                        if vmin<v<=vmax:cuts.add(v)
                stops=sorted(cuts)
                for vl,vh1 in zip(stops,stops[1:]):
                    vh=vh1-1
                    b=(vl*orig).bit_length();a=(vl*wide).bit_length()
                    assert (vh*orig).bit_length()==b and (vh*wide).bit_length()==a
                    assert vh*wide<10**19 and b<=57 and a<=64
                    xc=wide*(1<<(64-a));assert vl*xc>=2**63
                    assert vh*xc<=2**64-2 or xc%2==0 and vh*xc<2**64
                    # Normalized target in accumulated_bounds equals X times
                    # this even integral factor; the shift is always exactly 8.
                    for width,pow10,coef in ((b,k,orig),(a,p,wide)):
                        l=logten(pow10);e=grid(width,pow10)
                        assert Fraction(2)**l<=Fraction(10)**pow10<Fraction(2)**(l+1)
                        assert e<=1074 and 61-width-e-l==8
                        lattice=Fraction(2)**(127-width-l)
                        assert lattice.denominator==1 and lattice.numerator%2==0
                        normalized=coef*2**(64-width)
                        product=normalized*Fraction(10)**pow10/Fraction(2)**(l+2)*2**65
                        assert product==unit*lattice
                        assert product/(2**8*2**64)==unit*Fraction(2)**(e+2)
                    # jam_cut converts each carry predicate to its rational
                    # threshold. Constant slopes make the interval exhaustive.
                    exps=[grid(b,k),grid(a,p)];sub={vl,vh+1}
                    for e in exps:
                        t=ceil(Fraction(2**55-2,unit)/Fraction(2)**(e+2))
                        if vl<t<=vh:sub.add(t)
                    ss=sorted(sub)
                    for v,h1 in zip(ss,ss[1:]):
                        for vec in (v,h1-1):
                            ends=[e-int(vec*unit*Fraction(2)**(e+2)>=2**55-2) for e in exps]
                            assert ends[0]==ends[1]
                        pieces+=1
                    cases+=1
    return cases,pieces


RUBY=r"""
STDIN.binmode
count = 0
while (chunk = STDIN.read(32))
  w, k, lo, hi = chunk.unpack("Q<q<Q<Q<")
  raise unless k.between?(1,15) && lo >= 10**16 && hi < 10**17
  (lo..hi).each do |m|
    s = m.to_s + ("0" * k)
    [false,true].each do |neg|
      prefix = neg ? "-" + s : s
      [prefix, prefix + ".0"].each do |payload|
        bytes = [4,8,102,payload.bytesize+5].pack("C4") + payload
        got = [Marshal.load(bytes)].pack("G").unpack1("Q>")
        raise [payload,got,w].inspect unless got == w + (neg ? 2**63 : 0)
        count += 1
      end
    end
  end
end
puts count
"""


def boundaries(cells,base,current):
    # Filter the complete binary64 boundary list to all possible long
    # fixed spellings. Every one starts with exactly seventeen digits
    # followed exclusively by zeros, and may have the final ".0".
    buf=bytearray();count=rows=0
    with cells.open('rb') as stream:
        while raw:=stream.read(32*65536):
            for w,k,lo,hi in struct.iter_unpack('<QqQQ',raw):
                if 1<=k<=15 and hi>=10**16:
                    lo=max(lo,10**16)
                    buf.extend(struct.pack('<QqQQ',w,k,lo,hi))
                    count+=4*(hi-lo+1);rows+=1
    runs={}
    for name,exe in [('base',base),('current',current)]:
        obs=int(subprocess.check_output([exe,'--disable-gems','-e',RUBY],input=buf));assert obs==count
        runs[name]=dict(records=obs,sha256=hashlib.sha256(exe.read_bytes()).hexdigest())
    return dict(rows=rows,records_per_reader=count,readers=runs,stream_sha256=hashlib.sha256(buf).hexdigest())


def main():
    ap=argparse.ArgumentParser()
    for opt in ('old','new','base','current','cells','out'):ap.add_argument('--'+opt,type=Path,required=True)
    a=ap.parse_args();oldir,newir=a.old.read_text(),a.new.read_text()
    v=dict(writers=writer(),width_ranges=finite_ranges(),symbolic_layouts=scans(oldir,newir),bigint_limb_capacities=multiply_add(oldir),
           boundary=boundaries(a.cells,a.base,a.current),old_ir_sha256=hashlib.sha256(oldir.encode()).hexdigest(),
           new_ir_sha256=hashlib.sha256(newir.encode()).hexdigest())
    a.out.write_text(json.dumps(v,indent=2)+'\n');print(json.dumps(v))


if __name__=='__main__':
    main()
