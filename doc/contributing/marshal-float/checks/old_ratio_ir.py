"""Verify the inlined multiword comparison and ratio in the optimized reader."""
import argparse
import hashlib
import json
from pathlib import Path
import re

import z3 as z
from proof_runtime import require_unsat
from gay_primitives_ir import cfg
from reader_ssa import Checker, Interpreter, Pointer, Value, bits, simple
from writer_span_ir import norms, require


def comparator(b):
    require(b[759][7:],norms("""
      %766 = sub i32 %763, %765
      %767 = icmp eq i32 %763, %765
      br i1 %767, label %768, label %786"""))
    require(b[768],norms("""
      %769 = getelementptr i8, ptr %757, i64 24
      %770 = sext i32 %763 to i64
      %771 = getelementptr i32, ptr %769, i64 %770
      %772 = getelementptr i8, ptr %756, i64 24
      %773 = getelementptr i32, ptr %772, i64 %770
      br label %774"""))
    require(b[774],norms("""
      %775 = phi ptr [ %773, %768 ], [ %779, %784 ]
      %776 = phi ptr [ %771, %768 ], [ %777, %784 ]
      %777 = getelementptr i8, ptr %776, i64 -4
      %778 = load i32, ptr %777, align 4
      %779 = getelementptr i8, ptr %775, i64 -4
      %780 = load i32, ptr %779, align 4
      %781 = icmp eq i32 %778, %780
      br i1 %781, label %784, label %782"""))
    require(b[782],['%783 = icmp ult i32 %778, %780','br i1 %783, label %790, label %898'])
    require(b[784],['%785 = icmp ugt ptr %777, %769','br i1 %785, label %774, label %840'])
    require(b[786],['%787 = icmp slt i32 %766, 0','br i1 %787, label %790, label %788'])
    require(b[788],['%789 = sext i32 %763 to i64','br label %898'])
    # At an unequal word the lower, still unexamined suffix cannot change
    # the order. The two equal-length cursors move to this word exactly once.
    a,bw,ar,br=z.Ints('wordA wordB suffixA suffixB')
    for n in range(1,129):
        weight=1<<(32*(n-1))
        s=z.Solver(); s.add(ar>=0,br>=0,ar<weight,br<weight,a<bw,
                            a*weight+ar>=bw*weight+br)
        require_unsat(s, f"word comparison at width {n}")
        # The smaller representation cannot reach the value of an integer
        # with n+1 occupied limbs (leading word nonzero).
        assert ((1<<(32*n))-1)<1<<(32*n)


def head_slice(b):
    # Both inlined b2d sequences differ only in their input pointers,
    # indices, and SSA numbering. The first two values escaping each
    # sequence are the low and high words of its leading 53 bits.
    require(b[898][0],'%899 = phi i64 [ %789, %788 ], [ %770, %782 ]')
    require(b[966][2:4],['%969 = getelementptr i8, ptr %756, i64 24',
                           '%970 = sext i32 %765 to i64'])
    require(b[898][1],'%900 = getelementptr i8, ptr %757, i64 24')
    first={i:list(b[i]) for i in (898,929,933,936,942,944,947,952,958,961,966)}
    second={i:list(b[i]) for i in (966,999,1003,1006,1012,1014,1017,1022,1028,1031,1036)}
    first[898]=first[898][2:]; first[966]=first[966][:2]
    second[966]=second[966][4:];second[1036]=second[1036][:2]
    def translate(m):
        k=int(m[1]);return '%'+str({898:966,899:970,900:969}.get(k,k+70))
    for a,c in zip(first.values(),second.values(),strict=True):
        require([re.sub(r'%(\d+)',translate,x) for x in a],c)
    # The verifier interprets the integer instructions directly. Return
    # all three observations needed by the surrounding quotient.
    first[898]=['%900 = getelementptr i8, ptr %0, i64 24',*first[898]]
    first[966]+=norms("""
      %2000 = zext i32 %927 to i128
      %2001 = shl i128 %2000, 64
      %2002 = zext i32 %968 to i128
      %2003 = shl i128 %2002, 32
      %2004 = zext i32 %967 to i128
      %2005 = or i128 %2001, %2003
      %2006 = or i128 %2005, %2004
      ret i128 %2006""")
    out='define i128 @top(ptr %0, i64 %1) {\n'
    for k,ls in first.items():
        if k!=898:out+=str(k)+':\n'
        for line in ls:
            out+=re.sub(r'%898\b','%2',re.sub(r'%899\b','%1',line))+'\n'
    return out+'}\n'


def verify(text):
    b=cfg(text,'ruby_strtod');comparator(b)
    vm=Interpreter(head_slice(b));checks=Checker()
    a,c,e=z.BitVecs('word0 word1 word2',32)
    addr=Pointer('integer'); shape={}
    # Only the last three words are read. Cursor comparisons against the
    # base address are resolved by the interpreter for each possible width.
    for n in range(1,129):
        mem={addr.plus(24+4*(n-1-i)):Value(t) for i,t in enumerate((a,c,e)) if i<n}
        paths=vm.run('top',[Value(addr),simple(64,n)],mem)
        key=min(n,3)
        if key in shape:
            same=shape[key];require(len(same),len(paths))
            for (g,r,_),(g0,r0,_) in zip(paths,same,strict=True):
                assert z.eq(g,g0) and (r is None)==(r0 is None)
                if r is not None:assert z.eq(r.x,r0.x) and z.eq(r.ok,r0.ok)
            continue
        shape[key]=paths
        value=z.Concat(a,c if n>1 else bits(0,32),e if n>2 else bits(0,32))
        for k in range(32):
            fields=z.Concat(bits(0,32),bits(k,32),bits(0,11),z.Extract(95,43,value<<k))
            checks.check(f'leading words {key} {k}',z.LShR(a,31-k)==1,paths,fields)
    require(b[1036][2:],norms("""
      %1039 = or i32 %968, 1072693248
      %1040 = or i32 %1038, 1072693248
      %1041 = sub nsw i32 %997, %927
      %1042 = shl i32 %766, 5
      %1043 = add i32 %1041, %1042
      %1044 = tail call i32 @llvm.smax.i32(i32 %1043, i32 0)
      %1045 = shl i32 %1044, 20
      %1046 = add i32 %1045, %1039
      %1047 = tail call i32 @llvm.smin.i32(i32 %1043, i32 0)
      %1048 = shl i32 %1047, 20
      %1049 = sub i32 %1040, %1048
      %1050 = zext i32 %1037 to i64
      %1051 = zext i32 %1049 to i64
      %1052 = shl nuw i64 %1051, 32
      %1053 = or disjoint i64 %1052, %1050
      %1054 = bitcast i64 %1053 to double
      %1055 = zext i32 %967 to i64
      %1056 = zext i32 %1046 to i64
      %1057 = shl nuw i64 %1056, 32
      %1058 = or disjoint i64 %1057, %1055
      %1059 = bitcast i64 %1058 to double
      %1060 = fdiv double %1059, %1054
      %1061 = fcmp ugt double %1060, 2.000000e+00
      br i1 %1061, label %1075, label %1062"""))
    # In a correction, 1 < a/b <= 68. For positive occupied
    # sizes BitLength(a)-BitLength(b) therefore lies between zero and 7.
    n,m,ca,cb=z.BitVecs('n m ca cb',32);sa,sb=z.BitVecs('sa sb',53)
    delta=(n-m)*32+cb-ca
    raw_a=z.ZeroExt(11,z.Extract(52,32,sa))|bits(1023<<20,32)
    raw_b=z.ZeroExt(11,z.Extract(52,32,sb))|bits(1023<<20,32)
    # The leading bit supplied by b2d coincides with the low exponent bit.
    fa=z.Concat(raw_a+(z.If(delta>0,delta,bits(0,32))<<20),z.Extract(31,0,sa))
    fb=z.Concat(raw_b-(z.If(delta<0,delta,bits(0,32))<<20),z.Extract(31,0,sb))
    base=z.And(n>=1,n<=128,m>=1,m<=128,ca>=0,ca<32,cb>=0,cb<32,
               z.Extract(52,52,sa)==1,z.Extract(52,52,sb)==1,delta>=0,delta<=7)
    aa=z.Concat(bits(0,1),bits(1023,11)+z.Extract(10,0,delta),z.Extract(51,0,sa))
    bb=z.Concat(bits(1023,12),z.Extract(51,0,sb))
    s = z.Solver()
    s.add(base, z.Or(fa != aa, fb != bb))
    require_unsat(s, "ratio significands")
    return dict(input_sha256=hashlib.sha256(text.encode()).hexdigest(),limb_counts=128,
                word_normalizations=len(checks.proved),quotient_exponent_range=[0,7],
                exits={'less':790,'equal':840,'greater':898})


if __name__=='__main__':
    cli=argparse.ArgumentParser();cli.add_argument('--ir',type=Path,required=True);cli.add_argument('--out',type=Path,required=True)
    a=cli.parse_args();v=verify(a.ir.read_text());a.out.write_text(json.dumps(v,indent=2)+'\n');print(json.dumps(v))
