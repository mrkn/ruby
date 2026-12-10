"""Connect the optimized writer observers to the actual tables used by Lean."""
import argparse
import ctypes
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import z3 as z
from proof_runtime import require_unsat

from bind_current import function
from provenance import SOURCE
from writer_span_ir import norms, require, statements


def rows_from_lean():
    pattern=r'⟨(-?\d+),(\d+),0x([0-9a-f]+),⟨(\d+),(-?\d+),(\d+),(true|false)⟩⟩'
    rows=re.findall(pattern,(SOURCE.parent/'proof/CParamRows.lean').read_text())
    assert len(rows)==2046
    return [(int(k),int(s),int(pow_,16),(int(f),int(e),int(d),keep=='true'))
            for k,s,pow_,f,e,d,keep in rows]


def param_view(ir, b):
    # Under fixed raw and nonzero fraction, only the input mantissa and
    # low parity can vary before the first product. No table address or
    # scaling exponent depends on any of those 52 varying bits.
    selected={3:b[3],5:b[5],67:b[67][:17],120:b[120][:10]}
    tainted={'%0'}
    affected=[]
    for block in (3,5,67,120):
        for line in selected[block]:
            reg,sep,expr=line.partition(' = ')
            if not sep: expr=line
            if re.findall(r'%\d+',expr) and set(re.findall(r'%\d+',expr)) & tainted:
                affected.append(line)
                if sep: tainted.add(reg)
    require(affected,norms("""
      %6 = or i64 %0, 4503599627370496
      %8 = icmp eq i64 %0, 0
      br i1 %8, label %10, label %67
      %75 = and i64 %0, 1
      %76 = xor i64 %75, 1
      %84 = shl i64 %6, %83
      %122 = and i64 %0, 1
      %123 = xor i64 %122, 1
      %130 = shl i64 %0, 5"""))
    def named(s):return re.sub(r'%(\d+)',r'%s\1',s)
    out=['define void @read_params(i64 %s0, i32 %s1, ptr %s2) {']
    for block in (3,5,67,120):
        out+=['s'+str(block)+':']+[named(l) for l in selected[block]]
        if block not in (67,120):continue
        k,s,h,l=(('%s72','%s83','%s80','%s82') if block==67 else ('%s121','5','%s127','%s129'))
        out.append(f'%k{block} = sext i32 {k} to i64')
        for i,value in enumerate((f'%k{block}',s,h,l)):
            out.extend([f'%a{block}_{i} = getelementptr i64, ptr %s2, i64 {i}',
                        f'store i64 {value}, ptr %a{block}_{i}, align 8'])
        out.append('ret void')
    out+=['s10:','ret void','}']
    return '\n'.join(out)


def product_and_rounding(b):
    # Pair each actual inlined 192-bit product with the word operations
    # in CProductIR.product. Widened operands are exact. The shifted
    # mantissa is <2^59, hence all additions marked nuw are in range.
    normal=norms("""
      %85 = zext i64 %80 to i128
      %86 = zext i64 %84 to i128
      %87 = mul nuw i128 %86, %85
      %88 = trunc i128 %87 to i64
      %89 = zext i64 %82 to i128
      %90 = mul nuw i128 %86, %89
      %91 = lshr i128 %90, 64
      %92 = trunc nuw i128 %91 to i64
      %93 = add i64 %92, %88
      %94 = lshr i128 %87, 64
      %95 = trunc nuw i128 %94 to i64
      %96 = icmp ult i64 %93, %88
      %97 = zext i1 %96 to i64
      %98 = add nuw i64 %97, %95""")
    require(b[67][17:31],normal)
    submap={80:127,82:129,84:130,**{i:i+46 for i in range(85,99)}}
    sub=[re.sub(r'%(\d+)',lambda m:'%'+str(submap[int(m[1])]),l) for l in normal]
    for i in (2,5):
        sub[i]=re.sub(r'(mul nuw i128 )(%\d+), (%\d+)$',r'\1\3, \2',sub[i])
    require(b[120][10:24],sub)
    tail=norms("""
      %99 = lshr i64 %98, 6
      %100 = tail call i64 @llvm.fshl.i64(i64 %98, i64 %93, i64 58)
      %101 = sub nsw i64 7, %83
      %102 = and i64 %101, 4294967295
      %103 = lshr i64 %80, %102
      %104 = add i64 %103, %76
      %105 = xor i64 %100, -1
      %106 = icmp ugt i64 %104, %105
      %107 = icmp ugt i64 %104, %100
      %108 = zext i1 %106 to i64
      %109 = add nuw nsw i64 %99, %108
      %110 = zext i64 %100 to i128
      %111 = mul nuw nsw i128 %110, 10
      %112 = add nuw nsw i128 %111, 9223372036854775814
      %113 = lshr i128 %112, 64
      %114 = trunc nuw nsw i128 %113 to i64
      %115 = icmp eq i64 %100, 4611686018427387904
      br i1 %115, label %116, label %117""")
    require(b[67][31:],tail)
    submap.update({99:145,100:146,103:147,76:123,**{i:i+44 for i in range(104,120)}})
    sub_tail=[re.sub(r'%(\d+)',lambda m:'%'+str(submap[int(m[1])]),l) for l in tail[:2]+tail[5:]]
    sub_tail.insert(2,'%147 = lshr i64 %127, 2')
    sub_tail[3]=sub_tail[3].replace('add i64','add nuw nsw i64')
    require(b[120][24:],sub_tail)
    require(b[116],['br label %117'])
    require(b[160],['br label %161'])
    for key,regs in ((117,(118,116,114,67,119,106,107)),(161,(162,160,158,120,163,150,151))):
        dst,pred,last,frm,flag,up,down=regs
        require(b[key],[f'%{dst} = phi i64 [ 2, %{pred} ], [ %{last}, %{frm} ]',
                        f'%{flag} = or i1 %{up}, %{down}','br label %164'])
    # The high and low parts of the resulting fixed-point window and
    # the carry predicate are exactly the operations in CTable.tuple.
    hi,mid,half=z.BitVecs('hi mid half',64)
    w=z.Concat(hi,mid)
    shifted=z.LShR(w,6)
    f=(hi<<58)|z.LShR(mid,6)
    counter=z.Or(z.Extract(127,64,shifted)!=z.LShR(hi,6),
                 z.Extract(63,0,shifted)!=f,z.UGT(half,~f)!=z.ULT(f+half,f))
    sol=z.Solver(); sol.add(counter)
    require_unsat(sol, "fixed-point window and carry")


def digits(ir,d):
    body=statements(ir,'observe_digits',3)[3]
    require(body[-3:],['store <8 x i16> %31, ptr %1, align 1','store i32 %43, ptr %2, align 4','ret void'])
    ops=re.sub(r'%0\b','%value',re.sub(r'%1\b','%out','\n'.join(body[:-2])))
    path=d/'digits.ll'
    path.write_text('define i32 @proof_digits(i64 %value, ptr %out) {\nentry:\n'+ops+'\nret i32 %43\n}\n')
    proof=d/'CDigitIR.lean'
    subprocess.run([sys.executable,SOURCE/'extract_digits.py',path,proof],check=True)
    require(proof.read_bytes(),(SOURCE.parent/'proof/CDigitIR.lean').read_bytes())


def check(ir,d):
    d.mkdir(parents=True,exist_ok=True)
    ref='observe_decimal'
    b=statements(ir,ref,3)
    product_and_rounding(b)
    digits(ir,d)
    view=d/'tuple.ll'
    view.write_text(ir+'\n'+param_view(ir,b)+'\n')
    lib=d/'tuple.dylib'
    subprocess.run(['clang','-O2','-dynamiclib',str(view),'-o',str(lib)],check=True)
    handle=ctypes.CDLL(str(lib.resolve()))
    u64=ctypes.c_uint64
    for fn in (handle.read_params,handle.observe_decimal):
        fn.argtypes=[u64,ctypes.c_int32,ctypes.POINTER(u64)]; fn.restype=None
    rows=rows_from_lean()
    for raw in range(2047):
        k,s,pow_,power=rows[max(raw-1,0)]
        out=(u64*4)()
        handle.read_params(1,raw,out)
        require((ctypes.c_int64(out[0]).value,out[1],out[2]*(1<<64)+out[3]),(k,s,pow_))
        assert 0<=s<=6 and -324<=k<=308
        if raw:
            handle.observe_decimal(0,raw,out)
            require((out[0],ctypes.c_int64(out[1]).value,out[2],out[3]),power)
    return dict(rows_with_arbitrary_nonzero_fraction=2047,exhaustive_exact_powers=2046,
                product_arms=2,digit_ir_sha256=hashlib.sha256((d/'CDigitIR.lean').read_bytes()).hexdigest(),
                source_rows_sha256=hashlib.sha256((SOURCE.parent/'proof/CParamRows.lean').read_bytes()).hexdigest())


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--observer',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    a=p.parse_args()
    r=check(a.observer.read_text(),a.out)
    (a.out/'writer-tuple.json').write_text(json.dumps(r,indent=2)+'\n')
    print(json.dumps(r))
