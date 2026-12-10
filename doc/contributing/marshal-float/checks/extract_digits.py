"""Recognize all SSA instructions of the arm64 digit kernel by operands, not register names."""
import proof_runtime
import re,sys
from pathlib import Path
ir=Path(sys.argv[1]).read_text()
body=re.search(r"^define [^\n]*@proof_digits\([^\n]*\{(.*?)^\}",ir,re.M|re.S)[1]
names={"%value":"input","%out":"dst"}
ins=[]
for ln in body.splitlines():
    ln=ln.strip()
    if not ln or ln=="entry:": continue
    ln=re.sub(r"\s+#\d+, !srcloc !\d+$","",ln)
    dest,sep,rhs=ln.partition(" = ")
    if not sep: rhs=ln
    rhs=re.sub(r"%[-.\w]+",lambda m:names[m[0]],rhs)
    if sep: names[dest]=f"v{len(ins)}"
    ins.append(rhs)
pattern=[
 'tail call i64 asm "", "=r,0"(i64 {D})','zext i64 input to i128','mul nuw i128 v1, {M}',
 'lshr i128 v2, {R}','trunc nuw nsw i128 v3 to i64','mul i64 v0, v4','sub i64 input, v5',
 'shl i64 v6, 32','or i64 v7, v4','bitcast i64 v8 to <2 x i32>',
 'tail call <2 x i32> @llvm.aarch64.neon.sqdmulh.v2i32(<2 x i32> v9, <2 x i32> splat (i32 {K1}))',
 'lshr <2 x i32> v10, splat (i32 {S1})','mul <2 x i32> v11, splat (i32 {A1})',
 'add <2 x i32> v12, v9','bitcast <2 x i32> v13 to <4 x i16>','zext <4 x i16> v14 to <4 x i32>',
 'tail call <4 x i32> asm "", "=w,0"(<4 x i32> v15)',
 'tail call <4 x i32> @llvm.aarch64.neon.sqdmulh.v4i32(<4 x i32> v16, <4 x i32> splat (i32 {K2}))',
 'mul <4 x i32> v17, splat (i32 {A2})','add <4 x i32> v18, v16',
 'bitcast <4 x i32> v19 to <8 x i16>',
 'tail call <8 x i16> @llvm.aarch64.neon.sqdmulh.v8i16(<8 x i16> v20, <8 x i16> splat (i16 {K3}))',
 'mul <8 x i16> v21, splat (i16 {A3})','add <8 x i16> v22, v20','bitcast <8 x i16> v23 to <16 x i8>',
 'shufflevector <16 x i8> v24, <16 x i8> poison, <16 x i32> <'+', '.join('i32 {J'+str(i)+'}' for i in range(16))+'>',
 'bitcast <16 x i8> v25 to <8 x i16>','add <8 x i16> v26, splat (i16 {ASCII})',
 'icmp sgt <16 x i8> v25, zeroinitializer','sext <16 x i1> v28 to <16 x i8>','bitcast <16 x i8> v29 to <8 x i16>',
 'lshr <8 x i16> v30, splat (i16 {SHR})','trunc <8 x i16> v31 to <8 x i8>','bitcast <8 x i8> v32 to i64',
 'icmp eq i64 v33, 0','tail call range(i64 0, 65) i64 @llvm.ctlz.i64(i64 v33, i1 true)',
 'trunc nuw nsw i64 v35 to i32','lshr i32 v36, {CLZSHIFT}','sub nuw nsw i32 16, v37',
 'select i1 v34, i32 0, i32 v38','store <8 x i16> v27, ptr dst, align 1','ret i32 v39']
assert len(ins)==len(pattern),(len(ins),len(pattern))
constants={}
for i,(line,template) in enumerate(zip(ins,pattern)):
    pieces=re.split(r"(\{[A-Z0-9]+\})",template)
    reg="".join("(?P<"+p[1:-1]+">[0-9]+)" if p.startswith("{") else re.escape(p) for p in pieces)
    m=re.fullmatch(reg,line)
    if not m: raise SystemExit(f"unsupported instruction {i}: {line}")
    constants.update({k:int(v) for k,v in m.groupdict().items()})
perm=[constants.pop(f"J{i}") for i in range(16)]
assert max(perm)<16 and min(perm)>=0
out=["-- Generated from the recognized Clang arm64 SSA for proof_digits.","namespace MarshalFloat.CDigits"]
for k,v in constants.items():out.append(f"abbrev op{k} : Nat := {v}")
out.append("def permutation : List Nat := "+str(perm))
out.append("end MarshalFloat.CDigits\n")
Path(sys.argv[2]).write_text("\n".join(out))
print("traced",len(ins),"instructions, including both returned length and stored bytes")
