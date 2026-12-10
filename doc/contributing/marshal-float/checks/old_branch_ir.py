"""Check the base reader's dispatch on a constant-spacing rounding interval."""
import argparse
import hashlib
import json
from pathlib import Path
import re

import z3 as z
from gay_primitives_ir import cfg
from writer_span_ir import norms,require


B=z.BitVecVal
R=z.RNE()
FP=z.Float64()
fp=lambda w:z.fpBVToFP(w,FP)
word=z.fpToIEEEBV


def run(b,pc,prev,regs,condition,stops):
    """Read only the instructions of the chosen IR slice. Check poison on
    flags, truncation and fptosi. Every feasible exit is an observation."""
    def v(x,ty,rs):
        if x.startswith('%'):return rs[int(x[1:])]
        if ty=='i1':return z.BoolVal(x=='true')
        if ty=='double':
            return fp(B(int(x,16),64)) if x.startswith('0x') else z.FPVal(float(x),FP)
        return B(int(x),int(ty[1:]))
    def cases(pc,prev,regs,guard,depth):
        if pc in stops:return [(pc,prev,regs,guard)]
        if depth>24:raise ValueError(('unexpected loop',pc))
        old=regs.copy();regs=regs.copy()
        for line in b[pc]:
            m=re.match(r'%(\d+) = (.*)',line); dst=int(m[1]) if m else None
            expr=m[2] if m else line
            if m:=re.fullmatch(r'phi (i\d+|double) (.*)',expr):
                arms={int(k):s for s,k in re.findall(r'\[ (\S+), %(\d+) \]',m[2])}
                x=v(arms[prev],m[1],old)
            elif m:=re.fullmatch(r'bitcast (i64|double) (%\d+) to (double|i64)',expr):
                a=v(m[2],m[1],regs);x=fp(a) if m[3]=='double' else word(a)
            elif m:=re.fullmatch(r'(zext|trunc)( nuw)? (i\d+) (%\d+) to i(\d+)',expr):
                a=v(m[4],m[3],regs);n=int(m[5])
                x=z.ZeroExt(n-a.size(),a) if m[1]=='zext' else z.Extract(n-1,0,a)
                if m[2]:guard=z.And(guard,z.ZeroExt(a.size()-n,x)==a)
            elif m:=re.fullmatch(r'(and|or|add|sub|lshr|shl)((?: exact| nuw| nsw| disjoint)*) (i\d+) (\S+), (\S+)',expr):
                t=m[3];a=v(m[4],t,regs);d=v(m[5],t,regs);op=m[1]
                if t=='i1':x=z.And(a,d) if op=='and' else z.Or(a,d)
                elif op=='and':x=a&d
                elif op=='or':x=a|d
                elif op=='add':x=a+d
                elif op=='sub':x=a-d
                elif op=='lshr':x=z.LShR(a,d)
                else:x=a<<d
                if 'exact' in m[2]:guard=z.And(guard,x<<d==a)
                if 'nsw' in m[2] and op=='add':guard=z.And(guard,z.SignExt(1,x)==z.SignExt(1,a)+z.SignExt(1,d))
                if 'nuw' in m[2] and op=='add':guard=z.And(guard,z.UGE(x,a))
            elif m:=re.fullmatch(r'icmp (samesign )?(eq|ne|ult|ugt) (i\d+) (\S+), (\S+)',expr):
                a=v(m[4],m[3],regs);d=v(m[5],m[3],regs)
                if m[1]:guard=z.And(guard,(a<0)==(d<0))
                x={'eq':a==d,'ne':a!=d,'ult':z.ULT(a,d),'ugt':z.UGT(a,d)}[m[2]]
            elif m:=re.fullmatch(r'select i1 (%\d+), (i\d+|double) (\S+), \2 (\S+)',expr):
                x=z.If(v(m[1],'i1',regs),v(m[3],m[2],regs),v(m[4],m[2],regs))
            elif m:=re.fullmatch(r'(fadd|fsub|fmul) double (\S+), (\S+)',expr):
                x={'fadd':z.fpAdd,'fsub':z.fpSub,'fmul':z.fpMul}[m[1]](R,v(m[2],'double',regs),v(m[3],'double',regs))
            elif m:=re.fullmatch(r'fcmp (olt|ogt|une|ugt) double (\S+), (\S+)',expr):
                a=v(m[2],'double',regs);d=v(m[3],'double',regs)
                x={'olt':z.fpLT(a,d),'ogt':z.fpGT(a,d),'une':z.Not(z.fpEQ(a,d)),
                   'ugt':z.Or(z.fpIsNaN(a),z.fpIsNaN(d),z.fpGT(a,d))}[m[1]]
            elif m:=re.fullmatch(r'fneg double (%\d+)',expr):x=z.fpNeg(v(m[1],'double',regs))
            elif m:=re.fullmatch(r'fptosi double (%\d+) to i32',expr):
                a=v(m[1],'double',regs)
                guard=z.And(guard,z.fpGEQ(a,z.FPVal(-2147483648,FP)),z.fpLT(a,z.FPVal(2147483648,FP)))
                x=z.fpToSBV(z.RTZ(),a,z.BitVecSort(32))
            elif m:=re.fullmatch(r'(sitofp|uitofp) i32 (%\d+) to double',expr):
                x=(z.fpSignedToFP if m[1]=='sitofp' else z.fpUnsignedToFP)(R,v(m[2],'i32',regs),FP)
            elif expr=='tail call i32 @llvm.get.rounding()':x=B(1,32)
            elif m:=re.fullmatch(r'tail call i32 @llvm.umax.i32\(i32 (%\d+), i32 1\)',expr):
                a=v(m[1],'i32',regs);x=z.If(z.UGT(a,B(1,32)),a,B(1,32))
            elif expr=='getelementptr i8, ptr %756, i64 20':continue
            elif m:=re.fullmatch(r'br label %(\d+)',expr):return cases(int(m[1]),pc,regs,guard,depth+1)
            elif m:=re.fullmatch(r'br i1 (%\d+), label %(\d+), label %(\d+)',expr):
                out=[];test=v(m[1],'i1',regs)
                for dest,g in ((int(m[2]),test),(int(m[3]),z.Not(test))):
                    cond=z.simplify(z.And(guard,g))
                    if not z.is_false(cond):out+=cases(dest,pc,regs,cond,depth+1)
                return out
            else:raise ValueError((pc,expr))
            regs[dst]=z.simplify(x)
        raise ValueError(pc)
    return cases(pc,prev,regs,condition,0)


def check(text):
    b=cfg(text,'ruby_strtod');count=0
    def prove(domain,prop):
        nonlocal count
        s=z.Solver();s.set(timeout=30000);s.add(domain,z.Not(prop));res=s.check()
        if res!=z.unsat:raise ValueError((count,res,s.reason_unknown() if res==z.unknown else s.model()))
        count+=1
    def observe(domain,paths,fn):
        prove(domain,z.And(z.Or(*(cond for _,_,_,cond in paths)),
                           *(z.Implies(cond,fn(pc,pr,rs)) for pc,pr,rs,cond in paths)))
    e=z.BitVec('raw',11);f=z.BitVec('fraction',52);up=z.Bool('increasing')
    w=z.Concat(B(0,1),e,f);sg=z.If(up,B(1,32),B(0,32));rve=fp(w)
    normal=z.And(z.UGE(e,55),z.ULE(e,2046),z.UGE(f,64),z.ULE(f,(1<<52)-65))
    sub=z.And(z.UGE(e,55),z.ULE(e,106))
    require(b[668][-3:],norms("""
      %678 = icmp ne i32 %594, 0
      %679 = icmp eq i32 %594, 0
      br label %680"""))
    # Return destination of the less-than-half branch.
    for domain in (normal,sub):
        paths=run(b,790,0,{761:sg,684:rve},domain,{805,1185})
        observe(domain,paths,lambda pc,pr,rs:pc==1185 and pr in (790,797))
    # Exact halfway on a normal interior binade. The subnormal case is
    # excluded by no_subnormal_midpoint for every short decimal.
    unscaled=z.Bool('unscaled')
    regs={761:sg,684:rve,679:unscaled}
    paths=run(b,840,0,regs,normal,{1185,1194,867,860,853})
    def midpoint(pc,p,rs):
        if pc!=1185:return False
        if p in (881,884):value=w
        elif p==892:value=word(rs[896])
        elif p==887:value=word(rs[891])
        else:return False
        return value==z.If((f&1)==0,w,z.If(up,w+1,w-1))
    # A physical exponent below 107 can occur in the ordinary branch
    # only when unscaled.
    observe(z.And(normal,z.Or(unscaled,z.UGT(e,106))),paths,midpoint)
    qword=z.BitVec('ratio',64);q=fp(qword)
    qrange=z.And(z.UGE(qword,0x3fefffffc0000000),z.ULT(qword,0x4051800000000000))
    half=z.fpMul(R,q,z.FPVal(0.5,FP));qbig=z.fpGT(q,z.FPVal(2,FP))
    nominal=z.If(qbig,half,z.FPVal(1,FP))
    regs.update({1060:q})
    # Begin at the actual branch following the quotient.
    first=b[1036][-2:];require(first[0],'%1061 = fcmp ugt double %1060, 2.000000e+00')
    b=dict(b);b[2000]=first
    def sign_and_size(pc,p,rs):
        if pc!=2001:return False
        return z.And(word(rs[1085])==word(nominal),word(rs[1086])==word(z.If(up,nominal,z.fpNeg(nominal))))
    b[1084]=[*b[1084][:2],'br label %2001']
    paths=run(b,2000,0,regs,z.And(qrange,normal),{2001,1194})
    observe(z.And(qrange,normal),paths,sign_and_size)
    # At an internal power of two on the scaled subnormal lattice the
    # special downward magnitude in [1/2,1] is clamped to one before use.
    b[1084]=[*b[1084][:2],'br label %1119'];b[1121]=[*b[1121][:-1],'br label %2001']
    paths=run(b,2000,0,regs,z.And(qrange,sub),{2001,1194,1128})
    def rounded_mag(pc,p,rs):
        if pc!=2001:return False
        k=z.fpToSBV(z.RTZ(),nominal,z.BitVecSort(32))
        m=z.fpSignedToFP(R,z.If(k<1,B(1,32),k),FP)
        return z.And(word(m)==word(rs[1124]),word(rs[1127])==word(z.If(up,m,z.fpNeg(m))))
    observe(z.And(qrange,sub),paths,rounded_mag)
    # The multiplication by one half on the chosen interval is exact.
    prove(qrange,word(half)==qword-(1<<52))
    # The actual guard on repeating or returning the updated word.
    b=cfg(text,'ruby_strtod');magword=z.BitVec('positiveMagnitude',64);mag=fp(magword)
    newword=z.BitVec('nextWord',64);new=fp(newword)
    sameexp=z.Extract(62,52,newword)==e
    base={1085:mag,1115:new,1142:mag,1148:new,1090:z.ZeroExt(21,e)<<20,761:sg,679:unscaled}
    mrange=z.And(z.UGE(magword,0x3ff0000000000000),z.ULT(magword,0x4041800000000000))
    for previous in (1110,1141):
        paths=run(b,1149,previous,base,mrange,{1175,1198})
        u=z.fpToSBV(z.RTZ(),mag,z.BitVecSort(32))
        rem=z.fpSub(R,mag,z.fpSignedToFP(R,u,FP))
        low=fp(B(0x3FDFFFFF94A03595,64));high=fp(B(0x3FE0000035AFE535,64))
        half_low=fp(B(0x3FCFFFFF94A03595,64))
        ispow=z.Extract(51,0,newword)==0
        tol=z.If(z.And(z.Not(up),ispow),z.fpLT(rem,half_low),z.Or(z.fpLT(rem,low),z.fpGT(rem,high)))
        def action(pc,p,rs):
            return (z.BoolVal(pc==1198)==z.And(unscaled,sameexp,tol)) if pc in (1175,1198) else False
        observe(mrange,paths,action)
    # For a positive magnitude with exponent j, u-floor(u) equals the
    # exactly representable integer remainder times 2^(j-52).
    t=z.BitVec('magnitudeFraction',52)
    for j in range(6):
        u=fp(z.Concat(B(1023+j,12),t));sig=z.Concat(B(1,1),t)
        integer=z.LShR(sig,52-j);rem=sig&((1<<(52-j))-1)
        actual=z.fpSub(R,u,z.fpSignedToFP(R,z.fpToSBV(z.RTZ(),u,z.BitVecSort(32)),FP))
        exact=z.fpMul(R,z.fpUnsignedToFP(R,rem,FP),fp(B((1023+j-52)<<52,64)))
        prove(True,z.And(z.ZeroExt(21,z.fpToSBV(z.RTZ(),u,z.BitVecSort(32)))==integer,word(actual)==word(exact)))
    return dict(obligations=count,input_sha256=hashlib.sha256(text.encode()).hexdigest(),
                normal_margin=64,subnormal_raw_exponents=[55,106],nearest_even=True)


if __name__=='__main__':
    cli=argparse.ArgumentParser();cli.add_argument('--ir',type=Path,required=True);cli.add_argument('--out',type=Path,required=True)
    a=cli.parse_args();v=check(a.ir.read_text());a.out.write_text(json.dumps(v,indent=2)+'\n');print(json.dumps(v))
