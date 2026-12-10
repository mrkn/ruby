"""Check the factor schedule and normal range of every initial approximation."""
import argparse
import hashlib
from fractions import Fraction
import json
from pathlib import Path
import re
import struct

from gay_primitives_ir import cfg
from writer_span_ir import norms,require


def rounded(x):
    e=x.numerator.bit_length()-x.denominator.bit_length()
    e-=x<Fraction(2)**e
    step=Fraction(2)**(e-52)
    q=x/step;lo,rem=divmod(q.numerator,q.denominator)
    return (lo+int(2*rem>q.denominator or 2*rem==q.denominator and lo%2))*step


def factors(b,p):
    # All mantissas have at most 17 significant digits, hence nd - min(nd,17)=0.
    require(b[453],norms("""
      %454 = phi double [ %417, %431 ], [ %417, %445 ], [ %417, %416 ], [ %414, %408 ]
      %455 = sub i32 %321, %405
      %456 = add i32 %402, %455
      %457 = icmp sgt i32 %456, 0
      br i1 %457, label %458, label %521"""))
    r={'%454':(),'%456':p};prev,pc=453,458 if p>0 else 521
    def val(token,regs=r):
        if token.startswith('%'):return regs[token]
        return int(token)
    for _ in range(40):
        if pc==593:
            require(b[593][1].split(' [ ')[1].split(' ]')[0],'%520, %515')
            term=dict((int(k),s) for s,k in re.findall(r'\[ (\S+), %(\d+) \]',b[593][1]))
            return val(term[prev]),0
        snapshot=r.copy()
        for line in b[pc]:
            dst,sep,op=line.partition(' = ')
            if not sep:op,dst=dst,None
            if pc==496 and dst=='%499':
                # old_grid_ir.py verifies the remainder of this block,
                # including the final table index and both overflow tests.
                return r['%498']+(('bigtens',r['%497'],False),),0
            if pc==558 and dst is None:return r['%559'],r['%541']
            if op.startswith('phi '):
                arms={int(k):s for s,k in re.findall(r'\[ (\S+), %(\d+) \]',op)}
                ans=val(arms[prev],snapshot)
            elif m:=re.fullmatch(r'br i1 (%\d+), label %(\d+), label %(\d+)',op):
                prev,pc=pc,int(m[2] if val(m[1]) else m[3]);break
            elif m:=re.fullmatch(r'br label %(\d+)',op):prev,pc=pc,int(m[1]);break
            elif m:=re.fullmatch(r'(and|add|sub|shl|lshr|ashr)((?: nuw| nsw| exact)*) i(\d+) (\S+), (\S+)',op):
                x,y=val(m[4]),val(m[5]);width=int(m[3]);kind=m[1]
                if kind=='and':ans=x&y
                elif kind=='add':ans=x+y
                elif kind=='sub':ans=x-y
                elif kind=='shl':assert 0<=y<width;ans=x<<y
                else:
                    assert 0<=y<width and x>=0
                    ans=x>>y
                    if 'exact' in m[2]:assert ans<<y==x
                assert -2**(width-1)<=ans<2**(width-1)
                if 'nuw' in m[2]:assert min(x,y,ans)>=0
            elif m:=re.fullmatch(r'icmp (samesign )?(eq|ult|ugt|sgt|slt) i(\d+) (\S+), (\S+)',op):
                x,y=val(m[4]),val(m[5])
                if m[1]:assert (x<0)==(y<0)
                if m[2] in ('ugt','ult'):x%=2**int(m[3]);y%=2**int(m[3])
                ans={'eq':x==y,'ult':x<y,'slt':x<y,'ugt':x>y,'sgt':x>y}[m[2]]
            elif m:=re.fullmatch(r'zext nneg i32 (%\d+) to i64',op):
                ans=val(m[1]);assert 0<=ans<2**31
            elif m:=re.fullmatch(r'select i1 (%\d+), i32 (\S+), i32 (\S+)',op):ans=val(m[2] if val(m[1]) else m[3])
            elif m:=re.fullmatch(r'getelementptr \[(\d+) x double\], ptr @(\w+), i64 0, i64 (%\d+)',op):
                ans=m[2],val(m[3]);assert 0<=ans[1]<int(m[1])
            elif m:=re.fullmatch(r'load double, ptr (%\d+), align 8',op):ans=val(m[1])
            elif m:=re.fullmatch(r'(fmul|fdiv) double (%\d+), (%\d+)',op):
                name,i=val(m[3]);ans=val(m[2])+((name,i,m[1]=='fdiv'),)
            else:raise ValueError((pc,op))
            r[dst]=ans
    raise ValueError('unclosed schedule')


def verify(raw):
    b=cfg(raw,'ruby_strtod');tables={}
    for name in ('tens','bigtens','tinytens'):
        ts=re.search(r'^@'+name+r' = .*?constant \[\d+ x double\] \[([^\]]+)\]',raw,re.M)[1]
        nums=[v.split()[1] for v in ts.split(', ')]
        tables[name]=[Fraction.from_float(struct.unpack('>d',int(v,16).to_bytes(8,'big'))[0] if v.startswith('0x') else float(v)) for v in nums]
    require(b[408],norms("""
      %409 = add nsw i32 %405, -9
      %410 = zext nneg i32 %409 to i64
      %411 = getelementptr [23 x double], ptr @tens, i64 0, i64 %410
      %412 = load double, ptr %411, align 8
      %413 = uitofp i32 %327 to double
      %414 = tail call double @llvm.fmuladd.f64(double %412, double %406, double %413)
      %415 = icmp samesign ult i32 %321, 16
      br i1 %415, label %416, label %453"""))
    min_normal=Fraction(2)**-1022
    max_finite=(2**53-1)*2**971
    # Also encloses the honest 12/16-digit prints at either extreme.
    lower=Fraction(2)**-1076;upper=2**1024*Fraction(10**10+1,10**10)
    # A compiler may contract the fmuladd or perform multiply then add.
    # In the latter case its first product is still exactly representable:
    # at most nine digits times 10^k has at most 49 nonzero bit positions.
    for n in range(1,18):
        extra=max(n-9,0)
        first=10**min(n,9)-1
        assert (first*5**extra).bit_length()<=53
        assert 10**extra-1<2**32 and first<2**32
    covered=0;ops=0;clamps=0
    for p in range(-343,309):
        mask=abs(p);small=mask%16
        expected=([('tens',small,p<0)] if small else [])+[
            ('tinytens' if p<0 else 'bigtens',j,False) for j in range(5) if (mask//16)>>j&1]
        seq,scale=factors(b,p);require((list(seq),scale),(expected,106 if p<=-256 else 0))
        decimal=Fraction(10)**p
        for nd in range(1,18):
            dlo=max(10**(nd-1),-((-lower)//decimal))
            dhi=min(10**nd-1,upper//decimal)
            if dlo>dhi:continue
            covered+=1
            # Every operation is monotone in d. Endpoints thus bound
            # all possible digit strings, including those never emitted.
            lo,hi=rounded(Fraction(dlo)),rounded(Fraction(dhi))
            for i,(table,k,divide) in enumerate(seq):
                last_large=table=='bigtens' and i==len(seq)-1
                factor=tables[table][k]
                if divide:factor=1/factor
                if last_large:
                    assert min_normal<=lo/2**53<=hi/2**53<=max_finite
                a,c=rounded(lo*factor),rounded(hi*factor)
                if last_large:
                    assert min_normal<=a/2**53<=c/2**53<=max_finite
                    assert c<2**1025
                    clamps+=c>max_finite
                else:assert min_normal<=a<=c<=max_finite
                lo,hi=a,c;ops+=1
    return dict(input_sha256=hashlib.sha256(raw.encode()).hexdigest(),
                exact_initial_products=17,decimal_exponents=652,nonempty_coefficient_ranges=covered,normal_operation_intervals=ops,
                ranges_allowing_top_clamp=clamps,min_rational='2^-1076',max_rational='2^1024 * (1+10^-10)',
                bounds='monotone IEEE RNE with exact rational endpoints')


if __name__=='__main__':
    cli=argparse.ArgumentParser();cli.add_argument('--ir',type=Path,required=True);cli.add_argument('--out',type=Path,required=True)
    a=cli.parse_args();r=verify(a.ir.read_text());a.out.write_text(json.dumps(r,indent=2)+'\n');print(json.dumps(r))
