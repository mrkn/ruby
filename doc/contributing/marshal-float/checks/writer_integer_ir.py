"""Execute the optimized integer formatter for arbitrary digits at every length."""
import argparse
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import re
import z3 as z

from bind_current import function


@dataclass(frozen=True)
class Word:
    digits: tuple


@dataclass(frozen=True)
class Times100:
    prefix: Word


@dataclass(frozen=True)
class Ptr:
    obj: object
    off: int=0


def blocks(ir):
    ret={}
    label=5
    for line in ir.splitlines()[1:-1]:
        line=re.sub(r", ![a-z.]+ !\d+","",line.split(";")[0]).strip()
        if line.endswith(":"):
            label=int(line[:-1])
        elif line:
            ret.setdefault(label,[]).append(line)
    return ret


def check_gate(bb):
    assert bb[5]==["%6 = fcmp oge double %0, 1.000000e+00",
        "%7 = fcmp olt double %0, 0x4340000000000000","%8 = and i1 %6, %7",
        "br i1 %8, label %9, label %145"]
    assert bb[9]==["%10 = fptoui double %0 to i64","%11 = uitofp i64 %10 to double",
        "%12 = fcmp une double %0, %11","br i1 %12, label %145, label %13"]
    frac=z.BitVec("frac",52)
    word=z.BitVec("magnitude",64)
    x=z.fpBVToFP(word,z.Float64())
    guard=z.And(z.fpGEQ(x,z.FPVal(1,z.Float64())),z.fpLT(x,z.FPVal(2**53,z.Float64())))
    def reject(counter):
        solver=z.Solver(); solver.set(timeout=30000); solver.add(counter)
        if solver.check()!=z.unsat:
            raise ValueError(("floating dispatch",solver.reason_unknown()))
    reject(z.And(z.Extract(63,63,word)==0,guard!=z.And(z.UGE(word,1023<<52),z.ULT(word,1076<<52))))
    for e in range(1023,1076):
        q=z.Concat(z.BitVecVal(e,12),frac)
        x=z.fpBVToFP(q,z.Float64())
        integer=z.fpToUBV(z.RTZ(),x,z.BitVecSort(64))
        recovered=z.fpUnsignedToFP(z.RNE(),integer,z.Float64())
        sh=1075-e; mant=z.ZeroExt(12,frac)|(1<<52)
        reject(z.Or(integer!=z.LShR(mant,sh),z.fpEQ(recovered,x)!=((mant&((1<<sh)-1))==0)))


def execute(bb,length,trailing):
    # Each offset represents an arbitrary digit, except for the zero suffix,
    # the nonzero most significant digit and the last nonzero digit. No
    # interior digit is sampled. All integers reaching the gate fit 64 bits.
    digits=tuple(range(length))
    cut=length-trailing
    memory={}
    regs={"%10":Word(digits),"%1":17,"%2":Ptr("buf"),"%3":Ptr("point"),"%4":Ptr("end")}
    def get(key,env=None):
        if key=="null": return None
        return (regs if env is None else env)[key] if key.startswith("%") else int(key)
    def put(p,v):
        if p.obj=="buf":
            assert 0<=p.off<17
        memory[p]=v
    prev,pc=9,13
    seen=set()
    for _ in range(50):
        seen.add(pc);before=regs.copy()
        for op in bb[pc]:
            dest,sep,ins=op.partition(" = ")
            if not sep: ins=dest
            if m:=re.fullmatch(r"br label %(\d+)",ins):
                nxt=int(m[1]);break
            if m:=re.fullmatch(r"br i1 (%\d+), label %(\d+), label %(\d+)",ins):
                nxt=int(m[2] if get(m[1]) else m[3]);break
            if m:=re.fullmatch(r"ret ptr (%\d+)",ins):
                first=get(m[1])
                assert first==Ptr("buf",17-length)
                assert memory[Ptr("point")]==length and memory[Ptr("end")]==Ptr("buf",17-trailing)
                assert tuple(memory[Ptr("buf",first.off+i)] for i in range(length))==digits
                return seen
            if ins.startswith("phi "):
                incoming=re.findall(r"\[ (\S+), %(\d+) \]",ins)
                val=get(next(q for q,k in incoming if int(k)==prev),before)
            elif m:=re.fullmatch(r"getelementptr i8, ptr (%\d+), i64 (\S+)",ins):
                p=get(m[1]);val=Ptr(p.obj,p.off+get(m[2]))
            elif m:=re.fullmatch(r"getelementptr \[100 x \[2 x i8\]\], ptr @ruby_decimal_digit_pairs, i64 0, i64 (%\d+)",ins):
                w=get(m[1]);assert isinstance(w,Word) and len(w.digits)==2
                val=Ptr(w)
            elif m:=re.fullmatch(r"freeze i64 (%\d+)",ins):
                val=get(m[1])
            elif m:=re.fullmatch(r"icmp (?:samesign )?ugt i64 (%\d+), (9|99|9999)",ins):
                w=get(m[1]);val=len(w.digits)>len(m[2])
            elif m:=re.fullmatch(r"udiv i64 (%\d+), 100",ins):
                w=get(m[1]);assert len(w.digits)>2;val=Word(w.digits[:-2])
            elif m:=re.fullmatch(r"mul i64 (%\d+), 100",ins):
                val=Times100(get(m[1]))
            elif m:=re.fullmatch(r"sub (?:nsw )?i64 (\S+), (\S+)",ins):
                a,b=get(m[1]),get(m[2])
                if isinstance(a,Word):
                    assert b==Times100(Word(a.digits[:-2]))
                    val=Word(a.digits[-2:])
                else:
                    val=a-b
            elif m:=re.fullmatch(r"load i8, ptr (%\d+), align 1",ins):
                p=get(m[1])
                if isinstance(p.obj,Word):
                    assert 0<=p.off<2;val=p.obj.digits[p.off]
                else:
                    assert p.obj=="buf" and 0<=p.off<17;val=memory[p]
            elif m:=re.fullmatch(r"store (?:i8|i32|ptr) (%\d+), ptr (%\d+), align \d+",ins):
                put(get(m[2]),get(m[1]));continue
            elif m:=re.fullmatch(r"trunc nuw nsw i64 (%\d+) to i8",ins):
                w=get(m[1]);assert len(w.digits)==1;val=w
            elif m:=re.fullmatch(r"or disjoint i8 (%\d+), 48",ins):
                val=get(m[1]).digits[0]
            elif m:=re.fullmatch(r"ptrtoint ptr (%\d+) to i64",ins):
                p=get(m[1]);assert p.obj=="buf";val=p.off
            elif m:=re.fullmatch(r"(?:trunc i64|sext i32) (%\d+) to i(?:32|64)",ins):
                val=get(m[1]);assert abs(val)<2**31
            elif m:=re.fullmatch(r"icmp eq i8 (%\d+), 48",ins):
                idx=get(m[1])
                assert idx>=cut-1
                val=idx>=cut
            elif m:=re.fullmatch(r"shl i64 (%\d+), 32",ins):
                val=get(m[1])<<32;assert val<2**63
            elif m:=re.fullmatch(r"ashr exact i64 (%\d+), 32",ins):
                v=get(m[1]);assert v%(2**32)==0;val=v>>32
            elif m:=re.fullmatch(r"icmp sgt i64 (%\d+), (%\d+)",ins):
                val=get(m[1])>get(m[2])
            else:
                raise ValueError((pc,ins))
            regs[dest]=val
        else:
            raise ValueError(("unterminated block",pc))
        prev,pc=pc,nxt
    raise ValueError("iteration bound")


def verify(ir):
    n="ruby_zmij_integer_digits"
    f=function(ir,n)
    bb=blocks(f)
    check_gate(bb)
    paths={}
    for length in range(1,17):
        for trailing in range(length):
            seen=execute(bb,length,trailing)
            paths[f"{length},{trailing}"]=sorted(seen)
    assert 66 not in set().union(*paths.values())
    return dict(function_sha256=hashlib.sha256(f.encode()).hexdigest(),gate_exponents=53,
                decimal_length_and_trailing_zero_classes=len(paths),
                precision_cut_block_reached=False,entry_blocks=sorted(set().union(*paths.values())|{5,9}))


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--ir",type=Path,required=True)
    parser.add_argument("--out",type=Path,required=True)
    a=parser.parse_args()
    report=verify(a.ir.read_text())
    a.out.write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report))
