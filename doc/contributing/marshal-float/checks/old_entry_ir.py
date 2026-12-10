"""Validate the optimized short-decimal Bigint scanner, quick exits, and return."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from gay_primitives_ir import cfg
from old_digits_ssa import check_multadd
from reader_ssa import Checker, Interpreter, Pointer
from writer_span_ir import norms,require


def check(text):
    b=cfg(text,'ruby_strtod');c=Checker();check_multadd(Interpreter(text),c,Pointer('decimal'))
    require(b[593][2:],norms("""
      %596 = add i32 %321, 8
      %597 = sdiv i32 %596, 9
      %598 = icmp sgt i32 %596, 17
      br i1 %598, label %599, label %605"""))
    require(b[599],norms("""
      %600 = phi i32 [ %602, %599 ], [ 1, %593 ]
      %601 = phi i32 [ %603, %599 ], [ 0, %593 ]
      %602 = shl i32 %600, 1
      %603 = add i32 %601, 1
      %604 = icmp sgt i32 %597, %602
      br i1 %604, label %599, label %605"""))
    require(b[605],norms("""
      %606 = phi i32 [ 0, %593 ], [ %603, %599 ]
      %607 = shl nuw i32 1, %606
      %608 = add i32 %607, -1
      %609 = zext nneg i32 %608 to i64
      %610 = shl nuw nsw i64 %609, 2
      %611 = add nuw nsw i64 %610, 32
      %612 = tail call ptr @malloc(i64 noundef %611)
      %613 = icmp eq ptr %612, null
      br i1 %613, label %1221, label %614"""))
    require(b[614],norms("""
      %615 = getelementptr i8, ptr %612, i64 8
      store i32 %606, ptr %615, align 8
      %616 = getelementptr i8, ptr %612, i64 12
      store i32 %607, ptr %616, align 4
      %617 = getelementptr i8, ptr %612, i64 16
      %618 = getelementptr i8, ptr %612, i64 24
      store i32 %326, ptr %618, align 8
      store <2 x i32> <i32 0, i32 1>, ptr %617, align 8
      %619 = icmp sgt i32 %404, 9
      br i1 %619, label %620, label %637"""))
    # Project multadd to a list of digit indices. This fold is injective
    # as syntax and represents every sequence of independent digits.
    count=0
    for n in range(1,33):
        cap=1<<(((n+8)//9)-1).bit_length()
        assert (n+8)//9<=cap and 10**n<=1<<(32*cap)
        for whole in (range(1,n+1) if n<=17 else [n]):
            digits=tuple(range(min(n,9)))
            regs={404:whole,321:n,325:0,612:digits};pc=620 if whole>9 else 637;prev=614
            def val(t,rs):
                return rs[int(t[1:])] if t.startswith('%') else int(t)
            for _ in range(50):
                if pc==657:
                    require(b[pc][0],'%658 = phi ptr [ %641, %639 ], [ %651, %653 ]')
                    require(regs[641 if prev==639 else 651],tuple(range(n)));break
                snapshot=regs.copy()
                for line in b[pc]:
                    dst,sep,op=line.partition(' = ')
                    if not sep:op,dst=dst,None
                    if m:=re.fullmatch(r'phi (?:ptr|i32) (.*)',op):
                        arms={int(k):t for t,k in re.findall(r'\[ (\S+), %(\d+) \]',m[1])};v=val(arms[prev],snapshot)
                    elif m:=re.fullmatch(r'getelementptr i8, ptr (%\d+), i64 (\d+)',op):v=val(m[1],regs)+int(m[2])
                    elif m:=re.fullmatch(r'load i8, ptr (%\d+), align 1',op):
                        off=val(m[1],regs)
                        assert not (off==whole and n!=whole)
                        i=off-int(off>whole)
                        assert 0<=i<n;v=('ascii',i)
                    elif m:=re.fullmatch(r'sext i8 (%\d+) to i32',op):v=val(m[1],regs);assert v[0]=='ascii'
                    elif m:=re.fullmatch(r'add nsw i32 (%\d+), -48',op):v=val(m[1],regs)[1]
                    elif m:=re.fullmatch(r'tail call fastcc ptr @multadd\(ptr noundef nonnull (%\d+), i32 noundef 10, i32 noundef (%\d+)\)',op):
                        v=val(m[1],regs)+(val(m[2],regs),);assert 10**len(v)<=1<<(32*cap)
                    elif re.fullmatch(r'icmp eq ptr %\d+, null',op):v=False
                    elif m:=re.fullmatch(r'add nuw nsw i32 (%\d+), 1',op):v=val(m[1],regs)+1;assert 0<=v<=32
                    elif m:=re.fullmatch(r'icmp (eq|slt) i32 (%\d+), (%\d+)',op):
                        x,y=val(m[2],regs),val(m[3],regs);v=x==y if m[1]=='eq' else x<y
                    elif m:=re.fullmatch(r'br i1 (%\d+), label %(\d+), label %(\d+)',op):
                        prev,pc=pc,int(m[2] if val(m[1],regs) else m[3]);break
                    elif m:=re.fullmatch(r'br label %(\d+)',op):prev,pc=pc,int(m[1]);break
                    else:raise ValueError((pc,op))
                    regs[int(dst[1:])]=v
            else:raise ValueError('missing Bigint exit')
            count+=1
    # Execute the quick-entry CFG symbolically in the input coefficient but
    # concretely in each digit count and admitted exponent.
    require(b[401],norms("""
      %402 = sub i32 %392, %322
      %403 = icmp eq i32 %219, 0
      %404 = select i1 %403, i32 %321, i32 %219
      %405 = tail call i32 @llvm.smin.i32(i32 %321, i32 17)
      %406 = uitofp i32 %326 to double
      %407 = icmp sgt i32 %321, 9
      br i1 %407, label %408, label %416"""))
    require(b[416],norms("""
      %417 = phi double [ %414, %408 ], [ %406, %401 ]
      %418 = tail call i32 @llvm.get.rounding()
      %419 = icmp eq i32 %418, 1
      br i1 %419, label %420, label %453"""))
    require(b[420],['%421 = icmp eq i32 %392, %322','br i1 %421, label %1221, label %422'])
    quick=0
    def phi(line,prev):
        return {int(k):v for v,k in re.findall(r'\[ (\S+), %(\d+) \]',line)}[prev]
    for n in range(1,18):
        for p in range(-343,309):
            regs={321:n,402:p,417:'d'};prev=420;pc=453 if n>15 else 1221 if p==0 else 422
            fast=(n<=15 and -22<=p<=22+15-n)
            for _ in range(12):
                if pc in (453,1221):break
                for line in b[pc]:
                    dst,sep,op=line.partition(' = ')
                    if not sep:op,dst=dst,None
                    def val(t):return regs[int(t[1:])] if t.startswith('%') else int(t)
                    if m:=re.fullmatch(r'icmp (?:samesign )?(sgt|ugt|ult) i32 (\S+), (\S+)',op):
                        x,y=val(m[2]),val(m[3])
                        if m[1]!='sgt':
                            assert (x<0)==(y<0)
                            x%=2**32;y%=2**32
                        v=x<y if m[1]=='ult' else x>y
                    elif m:=re.fullmatch(r'sub(?: nsw)? i32 (\S+), (\S+)',op):v=val(m[1])-val(m[2])
                    elif m:=re.fullmatch(r'(?:zext nneg|sext) i32 (%\d+) to i64',op):v=val(m[1]);assert 0<=v<=22
                    elif m:=re.fullmatch(r'getelementptr \[23 x double\], ptr @tens, i64 0, i64 (%\d+)',op):v=val(m[1]);assert 0<=v<=22
                    elif m:=re.fullmatch(r'load double, ptr (%\d+), align 8',op):v=val(m[1])
                    elif m:=re.fullmatch(r'(fmul|fdiv) double (%\d+), (%\d+)',op):v=(m[1],val(m[2]),val(m[3]))
                    elif m:=re.fullmatch(r'br i1 (%\d+), label %(\d+), label %(\d+)',op):
                        prev,pc=pc,int(m[2] if val(m[1]) else m[3]);break
                    elif m:=re.fullmatch(r'br label %(\d+)',op):prev,pc=pc,int(m[1]);break
                    else:raise ValueError((pc,op))
                    regs[int(dst[1:])]=v
            require(pc==1221,fast)
            if fast:
                a=regs[int(phi(b[1221][2],prev)[1:])]
                expected='d' if p==0 else ('fdiv','d',-p) if p<0 else ('fmul','d',p) if p<=22 else ('fmul',('fmul','d',15-n),p-(15-n))
                require(a,expected);quick+=1
    # The common free chain preserves the computed double. For every
    # successful exit retain the scanner's sign and exact original pointer.
    for k,prev,idx,val in ((1185,790,1,'%684'),(1185,797,1,'%684'),(1185,881,1,'%684'),(1185,884,1,'%684'),
            (1185,887,1,'%891'),(1185,892,1,'%896'),(1188,1185,0,'%1187'),(1198,1188,4,'%1191'),
            (1198,1185,4,'%1187'),(1198,1169,4,'%1151'),(1198,1173,4,'%1151'),(1204,1198,3,'%1203'),
            (1210,1204,0,'%1208'),(1216,1204,1,'%1208'),(1216,1210,1,'%1211'),(1175,1149,0,'%1151'),
            (1175,1169,0,'%1151'),(1175,1173,0,'%1151')):
        require(phi(b[k][idx],prev),val)
    for prev in (420,426,434,447,1216,1220):
        require((phi(b[1221][0],prev),phi(b[1221][1],prev)),('%19','%393'))
        if prev>=1216:require(phi(b[1221][2],prev),'%1218')
    require(b[1221][-2:],['%1225 = icmp eq ptr %1, null','br i1 %1225, label %1227, label %1226'])
    require(b[1226],['store ptr %1223, ptr %1, align 8','br label %1227'])
    require(b[1227][-1],'ret double %1230')
    return dict(input_sha256=hashlib.sha256(text.encode()).hexdigest(),digit_layouts=count,
                digit_exponent_cases=17*652,quick_exits=quick,symbolic_multadd=list(c.proved))


if __name__=='__main__':
    cli=argparse.ArgumentParser();cli.add_argument('--ir',type=Path,required=True);cli.add_argument('--out',type=Path,required=True)
    a=cli.parse_args();v=check(a.ir.read_text());a.out.write_text(json.dumps(v,indent=2)+'\n');print(json.dumps(v))
