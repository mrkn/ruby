"""Construct the Marshal/String LLVM cut and its SAW memory contracts."""
import hashlib
from pathlib import Path
import re
import subprocess

from ir_common import blocks, clean_attrs, function, header, render

HERE = Path(__file__).resolve().parent
REVS = {}
LAYOUT = '''#include "internal.h"
#include "vm_core.h"
#include "shape.h"
#if USE_MODULAR_GC || SIZEOF_VALUE != 8 || RBASIC_SHAPE_ID_FIELD
#error unexpected GC layout
#endif
VALUE marshal_fresh_flags(void) {
    shape_id_t shape = rb_shape_transition_slot_size(ROOT_SHAPE_ID | SHAPE_ID_LAYOUT_OTHER, 40);
    return T_STRING | ((VALUE)shape << SHAPE_FLAG_SHIFT);
}
'''

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def runtime_domain(version,cc):
    rev=REVS[version]
    paths=("gc.c","gc/default/default.c","shape.h","numeric.c","vm_method.c","marshal.c")
    def git(*args):
        return subprocess.check_output(["git",*args],cwd=HERE,text=True)
    sources={p:git("show",rev+":"+p) for p in paths}
    pools=sources["gc/default/default.c"]
    section=pools.split("#if SIZEOF_VALUE >= 8\n# define EACH_POOL_SLOT_SIZE(SLOT)",1)[1].split("#else")[0]
    sizes=list(map(int,re.findall(r"SLOT\((\d+)\)",section)))
    assert sizes==sorted(sizes) and next(s for s in sizes if s>=40)==40
    for line in ["size_t effective = i * 8 + RVALUE_OVERHEAD;","if (effective <= pool_slot_sizes[idx]) break;",
                 "size_to_heap_idx[i] = idx;","size_t compressed = (size + 7) >> 3;",
                 "*actual_alloc_size = heap_slot_size((unsigned char)heap_idx);","RBASIC(obj)->flags = flags;",
                 "*((VALUE *)&RBASIC(obj)->klass) = klass;"]:
        assert line in pools
    for line in ["shape_id = rb_shape_transition_slot_size(shape_id, actual_alloc_size);",
                 "RBASIC_SET_FULL_SHAPE_ID_NO_CHECKS(obj, shape_id);",
                 "ROOT_SHAPE_ID | SHAPE_ID_LAYOUT_OTHER, true, size"]:
        assert line in sources["gc.c"],line
    assert "rb_undef_alloc_func(rb_cFloat)" in sources["numeric.c"]
    assert "if (allocator == UNDEF_ALLOC_FUNC) return 0;" in sources["vm_method.c"]
    assert cc["string_slot"]==40 and cc["fresh_flags"] & HEADER_FIELDS == ((24<<48)|5)
    assert cc["layout_probe_sha256"]==hashlib.sha256(LAYOUT.encode()).hexdigest()
    return {p:git("rev-parse",rev+":"+p).strip() for p in paths}

def cfg(ir,name,entry):
    return blocks(function(ir,name)[1],entry)

def region(signature,c,labels):
    """Keep all selected instructions. SAW must establish that every cut edge is unreachable."""
    keep=labels.split()
    sub={}
    for lab in keep:
        ops=[]
        for s in c[lab]:
            if " = phi " in s:
                pre,rest=s.split(" [ ",1)
                incoming=re.findall(r"\[ (.+?), %(\w+) \]","[ "+rest)
                assert ", ".join("[ "+v+", %"+p+" ]" for v,p in incoming)=="[ "+rest
                kept=[(v,p) for v,p in incoming if p in keep and lab in re.findall(r"label %(\w+)",c[p][-1])]
                assert kept,(lab,s)
                s=pre+" "+", ".join("[ "+v+", %"+p+" ]" for v,p in kept)
            s=clean_attrs(s)
            # These empty compiler barriers have no instructions or clobbers.
            if s=='call void asm sideeffect "", "*m"(ptr nonnull elementtype(ptr) %7)' or \
               s=='call void asm sideeffect "", "*m"(ptr nonnull elementtype(ptr) %23)':
                continue
            ops.append(re.sub(r"%(\d+)\b", r"%v\1", s))
        sub["v"+lab]=ops
    for ops in list(sub.values()):
        for dst in re.findall(r"label %(\w+)",ops[-1]):
            sub.setdefault(dst,["unreachable"])
    return "define "+signature+" {\n"+render(sub)+"\n}\n"

def replace(c,lab,old,new):
    pos=c[lab].index(old)
    c[lab][pos:pos+1]=new

def physical(ir):
    """Ruby string allocation, mutation, growth, copy, length and sentinel."""
    text=[]
    c=cfg(ir,"rb_str_buf_new","1")
    text.append(region("i64 @rb_str_buf_new(i64 %v0)",c,"1 8 25"))
    c=cfg(ir,"rb_str_cat","3")
    text.append(region("i64 @rb_str_cat(i64 %v0, ptr %v1, i64 %v2)",c,"3 5 9 11"))
    c=cfg(ir,"rb_str_modify","1")
    text.append(region("void @rb_str_modify(i64 %v0)",c,"1 39"))
    c=cfg(ir,"rb_string_value_ptr","1")
    text.append(region("ptr @rb_string_value_ptr(ptr %v0)",c,"1 7 16 22 24"))
    c=cfg(ir,"rb_str_bytesize","1")
    text.append(region("i64 @rb_str_bytesize(i64 %v0)",c,"1 7 12"))
    c=cfg(ir,"str_buf_cat4","4")
    # All sources in the Marshal region are stack allocations or readonly constants,
    # disjoint from the string data including its live sentinel. See address_law().
    for lab,base,length,first,last in [("33","%32","%35",36,43),("56","%57","%59",60,67)]:
        v=lambda n:"%"+str(n)
        expected=[f"{v(first)} = icmp ult ptr %1, {base}",
                  f"{v(first+1)} = getelementptr i8, ptr {base}, i64 {length}",
                  f"{v(first+2)} = icmp ugt ptr %1, {v(first+1)}",
                  f"{v(first+3)} = select i1 {v(first)}, i1 true, i1 {v(first+2)}",
                  f"{v(first+4)} = ptrtoint ptr %1 to i64",f"{v(first+5)} = ptrtoint ptr {base} to i64",
                  f"{v(first+6)} = sub i64 {v(first+4)}, {v(first+5)}",
                  f"{v(last)} = select i1 {v(first+3)}, i64 -1, i64 {v(first+6)}"]
        pos=c[lab].index(expected[0])
        assert c[lab][pos:pos+8]==expected
        c[lab][pos:pos+8]=[v(last)+" = add i64 -1, 0"]
    assert c["73"][0]=="%74 = phi i64 [ %43, %51 ], [ %67, %70 ], [ %67, %56 ]"
    assert c["180"][1:4]==["%182 = icmp eq i64 %74, -1",
        "%183 = getelementptr i8, ptr %181, i64 %74","%184 = select i1 %182, ptr %1, ptr %183"]
    # Both incoming offsets are -1. LLVM selects the original source; the
    # other operand is an unused, non-inbounds GEP, including after growth.
    c["180"][1:4]=["%184 = getelementptr i8, ptr %1, i64 0"]
    text.append(region("fastcc i64 @str_buf_cat4(i64 %v0, ptr %v1, i64 %v2, i1 %v3)",c,
        "4 6 7 9 27 33 49 51 56 70 73 83 86 90 92 97 102 108 110 116 124 131 133 137 138 143 147 174 178 180 190"))
    return "\n".join(text)

def frame(ir):
    text=[]
    c=cfg(ir,"marshal_dump","3")
    text.append(region("i64 @marshal_dump(i32 %v0, ptr %v1, i64 %v2)",c,"3 5 11 20 25 51"))
    c=cfg(ir,"rb_marshal_dump_limited","3")
    text.append(region("fastcc i64 @rb_marshal_dump_limited(i64 %v0, i64 %v1, i32 %v2)",c,
        "3 15 17 42 56 69 77 80 84 86 90 92 96 98"))
    c=cfg(ir,"w_object","3")
    text.append(region("fastcc void @w_object(i64 %v0, ptr %v1, i32 %v2)",c,
        "3 27 73 146 149 152 158 178 186 191 198 200 211 221 281 292 295 319 323 372 375 377 384 387 597 603"))
    c=cfg(ir,"w_byte","2")
    text.append(region("fastcc void @w_byte(i8 %v0, ptr %v1)",c,"2 17"))
    c=cfg(ir,"w_long","2")
    text.append(region("fastcc void @w_long(i64 %v0, ptr %v1)",c,"2 6 9 11 63 78"))
    c=cfg(ir,"w_float","2")
    start=next(i for i,l in enumerate(c["155"]) if l.startswith("%156 = call ptr @ruby_"))
    assert re.fullmatch(r"%156 = call ptr @ruby_(?:zmij_)?dtoa\(double noundef %0, i32 noundef 0, i32 noundef 0, ptr noundef nonnull %9, ptr noundef nonnull %10, ptr noundef nonnull %11\) #\d+",c["155"][start])
    assert c["241"][0]=="%242 = phi i32 [ %198, %190 ], [ %216, %208 ], [ %205, %201 ], [ %240, %239 ]"
    assert c["241"][1]=="call void @free(ptr noundef %156)"
    # The caller and exponent contracts supply the initialized bytes of %8 and
    # the selected %242. The converter separately owns its returned allocation.
    c["155"]=c["155"][:start]+[
        "%156 = call ptr @malloc(i64 19)", "%len = load i32, ptr @body_len",
        "%wide = zext i32 %len to i64", "%src = load ptr, ptr @body_src",
        "call void @llvm.memcpy.p0.p0.i64(ptr %8, ptr %src, i64 %wide, i1 false)", "br label %241"]
    c["241"][0]="%242 = phi i32 [ %len, %155 ]"
    # Keep all special branches. The following bit tests are independently
    # discharged against the original floating predicates by class_law().
    assert c["2"][-3:-1]==["%12 = tail call double @llvm.fabs.f64(double %0)",
                             "%13 = fcmp une double %12, 0x7FF0000000000000"]
    c["2"][-3:-1]=["%bits = bitcast double %0 to i64","%mag = and i64 %bits, 9223372036854775807",
                      "%13 = icmp ne i64 %mag, 9218868437227405312"]
    replace(c,"14","%15 = fcmp olt double %0, 0.000000e+00",["%15 = icmp slt i64 %bits, 0"])
    replace(c,"69","%70 = fcmp ord double %0, 0.000000e+00",["%70 = icmp ule i64 %mag, 9218868437227405312"])
    replace(c,"98","%99 = fcmp oeq double %0, 0.000000e+00",["%99 = icmp eq i64 %mag, 0"])
    replace(c,"100","%101 = tail call i1 @llvm.is.fpclass.f64(double %0, i32 64)",["%101 = icmp eq i64 %bits, 0"])
    text.append(region("fastcc void @w_float(double %v0, ptr %v1)",c,
        "2 14 17 30 43 56 69 71 85 98 100 103 116 129 142 155 241 257 258"))
    strings=[line.split(", !dbg")[0] for line in ir.splitlines() if re.match(r"@\.str\.4[1-5] = ",line)]
    assert len(strings)==5
    return "\n".join(strings+text)

def address_law():
    import z3 as z
    src,dest,n,extent,relocated=z.BitVecs("src dest used extent relocated",64)
    s=z.Solver()
    sentinel=dest+n
    src_last=src+(extent-1)
    s.add(extent!=0,z.UGE(src_last,src),z.UGE(sentinel,dest),
          z.Or(z.ULT(src_last,dest),z.ULT(sentinel,src)))
    outside=z.If(z.ULT(src,dest),z.BoolVal(True),z.UGT(src,sentinel))
    offset=z.If(outside,-1,src-dest)
    actual_source=z.If(offset==-1,src,relocated+offset)
    s.add(z.Or(offset!=-1,actual_source!=src))
    assert s.check()==z.unsat

def append_sources(ir):
    """Prove every rb_str_cat source is disjoint from fresh RString storage."""
    selected=frame(ir)
    found={}
    for name,entry in [("marshal_dump","v3"),("rb_marshal_dump_limited","v3"),("w_object","v3"),
                       ("w_byte","v2"),("w_long","v2"),("w_float","v2")]:
        ops=[s for seq in cfg(selected,name,entry).values() for s in seq]
        roots={s.partition(" = ")[0] for s in ops if " = alloca " in s}
        origins=[]
        for s in ops:
            if "@rb_str_cat(" not in s:continue
            match=re.fullmatch(r"%v\d+ = call i64 @rb_str_cat\(i64 noundef %v\d+, ptr noundef nonnull ([%@][.\w]+), i64 noundef (?:1|[234]|%v\d+)\)",s)
            assert match,s
            p=match[1]
            if p in roots: origins.append("stack")
            else:
                assert re.search(r"^"+re.escape(p)+r" = private unnamed_addr constant ",selected,re.M),p
                origins.append("readonly")
        found[name]=origins
    assert found["rb_marshal_dump_limited"]==["stack","stack"]
    assert found["w_byte"]==found["w_long"]==["stack"]
    assert found["w_float"].count("readonly")==5 and found["w_float"].count("stack")==6
    return found

HEADER_FIELDS=31|1074288640|532676608|8192|1073745920|285978576338026496

def flag_projection(ir):
    """Propagate every unobserved GC bit through the actual header consumers.

    Only a store back into the same flags field may retain any such bit.
    A flag influencing a guard, byte, address, size or return fails this check.
    """
    unknown=(2**64-1)^HEADER_FIELDS
    consumers={"str_buf_cat4":("%v10","v4"),"rb_str_modify":("%v2","v1"),
               "rb_string_value_ptr":("%v8","v1")}
    audited={}
    for name,(base,entry) in consumers.items():
        ops=[s for seq in cfg(ir,name,entry).values() for s in seq]
        diff={}
        changed=True
        while changed:
            changed=False
            for s in ops:
                dst,sep,op=s.partition(" = ")
                if not sep: op=s
                uses=re.findall(r"%v\d+\b",op)
                bits=0
                for u in uses: bits|=diff.get(u,0)
                if op=="load i64, ptr "+base+", align 8":
                    bits=unknown
                elif not bits:continue
                elif m:=re.fullmatch(r"(and|or(?: disjoint)?|lshr) i64 %v\d+, (-?\d+)",op):
                    imm=int(m[2])
                    if m[1]=="and":bits &= imm
                    elif m[1]=="lshr":bits >>= imm
                    else:bits &= ~imm
                elif op.startswith("phi i64 "):pass
                elif re.fullmatch(r"store i64 %v\d+, ptr "+base+r", align 8",op):
                    assert bits & HEADER_FIELDS==0,op
                    continue
                else:raise ValueError((name,op,hex(bits)))
                if bits and bits!=diff.get(dst,0):
                    diff[dst]=bits
                    changed=True
        assert diff
        audited[name]=len(diff)
    return audited

def class_law():
    import z3 as z
    b=z.BitVec("binary64",64); x=z.fpBVToFP(b,z.Float64()); mag=b & (2**63-1); inf=0x7ff0000000000000
    s=z.Solver()
    s.add(z.Or(z.fpIsInf(x)!=(mag==inf), z.fpIsNaN(x)!=z.UGT(mag,inf),z.fpIsZero(x)!=(mag==0),
               z.And(mag==inf,(z.fpLT(x,z.FPVal(0,z.Float64())))!=(b<0)),
               z.And(mag==0,z.Not(z.fpIsNegative(x))!=(b==0))))
    assert s.check()==z.unsat

FINITE_GUARDS = [(13,"ne",9218868437227405312,1,"not_inf"),
                 (70,"ule",9218868437227405312,1,"ordered"),(99,"eq",0,0,"zero")]

def factor_guards(ir):
    """Outline three side-effect-free LLVM compares without changing their operands."""
    helpers=[]
    for reg,pred,value,answer,name in FINITE_GUARDS:
        expression=f"icmp {pred} i64 %mag, {value}"
        original=f"%v{reg} = "+expression
        assert ir.count(original)==1
        ir=ir.replace(original,f"%v{reg} = call i1 @guard_{name}(i64 %mag)")
        helpers.append(f"define i1 @guard_{name}(i64 %mag) {{\n %r = {expression}\n ret i1 %r\n}}")
    return ir+"\n"+"\n".join(helpers)+"\n"

def module(marshal,strings):
    runtime=(HERE/"record-runtime.ll").read_text()
    parts=frame(marshal)+"\n"+physical(strings)
    # The remaining double values are only loaded, selected, bitcast, and
    # passed along. Keep their exact bits (including signaling NaNs).
    fp=[s.strip() for s in parts.splitlines() if "double" in s]
    assert len(fp)==9 and all(re.fullmatch(p,s) for p,s in zip([
        r"%v197 = bitcast i64 %v196 to double",r"%v199 = phi double .+",
        r"call fastcc void @w_float\(double noundef %v199, .+",r"%v383 = bitcast i64 %v382 to double",
        r"%v386 = load double, ptr %v385, align 8",r"%v388 = phi double .+",
        r"call fastcc void @w_float\(double noundef %v388, .+",r"define fastcc void @w_float\(double %v0, ptr %v1\) \{",
        r"%bits = bitcast double %v0 to i64"],fp,strict=True))
    parts=parts.replace("double","i64").replace("0.000000e+00","0")
    parts=re.sub(r"bitcast i64 (%\w+) to i64",r"or i64 \1, 0",parts)
    # VALUEs are logical handles in this proof; the correspondence is injective.
    # Replace only the int-to-pointer conversions of actual Ruby object handles.
    parts,n=re.subn(r"inttoptr i64 (%v\d+) to ptr",r"call ptr @resolve(i64 \1)",parts)
    assert n>=8
    types=next(s for s in marshal.splitlines() if s.startswith("%struct.dump_call_arg ="))
    assert types in runtime
    return header(marshal)+"\n"+runtime+"\n"+factor_guards(parts)

def check_tags():
    import z3 as z
    tag=z.BitVec("immediate",64)
    word=(tag & -4) | ((tag>>63)+2)
    bits=z.If(tag==0x8000000000000002,0,z.RotateRight(word,3))
    mag=bits & (2**63-1)
    s=z.Solver()
    s.add(tag&3==2,z.Or(z.UGE(mag,0x7ff0000000000000),z.And(mag==0,bits!=0),
                           tag==4,tag==20,tag==0,(tag&254)==12))
    assert s.check()==z.unsat

def handle_law(marshal,strings):
    """The concrete handle names stand for any distinct aligned Ruby objects."""
    import z3 as z
    fresh=cfg(strings,"rb_str_buf_new","1")
    assert "%7 = load i64, ptr @rb_cString, align 8" in fresh["1"]
    assert any(op.startswith("%11 = tail call i64 @rb_ec_newobj_of(ptr noundef %10, i64 noundef %7, i64 noundef 5, i64 noundef %5)") for op in fresh["8"])
    assert fresh["25"]==["%26 = phi i64 [ %11, %8 ], [ %18, %15 ]","ret i64 %26"]
    obj=cfg(marshal,"w_object","3")
    assert obj["27"][-1]=="switch i64 %0, label %73 [ i64 4, label %28 i64 20, label %43 i64 0, label %58 ]"
    assert obj["73"][:2]==["%74 = and i64 %0, 1","%75 = icmp eq i64 %74, 0"]
    assert obj["146"][:2]==["%147 = and i64 %0, 254","%148 = icmp eq i64 %147, 12"]
    assert obj["149"][:2]==["%150 = and i64 %0, 6","%151 = icmp eq i64 %150, 0"]
    assert obj["178"][-3:-1]==["%184 = and i64 %0, 2","%185 = icmp eq i64 %184, 0"]
    assert obj["372"][-3:-1]==["%373 = and i64 %324, 3","%374 = icmp eq i64 %373, 2"]
    assert cfg(strings,"str_buf_cat4","4")["138"][-5:-1]==[
        "%139 = icmp ne i64 %0, 0","%140 = and i64 %0, 7","%141 = icmp eq i64 %140, 0",
        "%142 = and i1 %139, %141"]
    assert cfg(strings,"rb_string_value_ptr","1")["1"][1:5]==[
        "%3 = icmp eq i64 %2, 0","%4 = and i64 %2, 7","%5 = icmp ne i64 %4, 0","%6 = or i1 %3, %5"]
    # The heap Float may be frozen and carry other GC bits. The two reads
    # of its flags in w_object observe only BUILTIN_TYPE. Other relevant
    # metadata on its ordinary class is masked before the singleton test.
    body=cfg(frame(marshal),"w_object","v3")
    for ssa,expected in [
        (154,["%v155 = and i64 %v154, 31"]),
        (327,["%v328 = trunc i64 %v327 to i32"]),
        (328,["%v329 = and i32 %v328, 31"]),
        (289,["%v290 = and i64 %v289, 8223"])]:
        uses=[line for ops in body.values() for line in ops
              if re.search(r"%v"+str(ssa)+r"\b",line.split(" = ",1)[-1])]
        assert uses==expected,(ssa,uses)
    assert obj["281"][-2:]==["%291 = icmp eq i64 %290, 8194","br i1 %291, label %319, label %292"]
    assert obj["292"][-2:]==["%294 = icmp eq ptr %293, null","br i1 %294, label %319, label %295"]
    assert obj["319"][0]=="%320 = phi i64 [ %0, %281 ], [ %305, %311 ], [ %0, %295 ], [ %0, %292 ]"
    h=z.BitVec("aligned_heap_VALUE",64)
    q=z.Solver()
    q.add(h!=0,h&7==0,z.Or(h==4,h==20,(h&1)!=0,(h&254)==12,(h&6)!=0,(h&2)!=0,(h&3)==2))
    assert q.check()==z.unsat

GLOBALS="body_src body_len wrapper context string float embedded meta".split()
SPECIAL={"positive_zero":"0","negative_zero":"-0","positive_inf":"inf","negative_inf":"-inf","nan":"nan"}

def cases():
    result=[(n,"finite",b) for b in (False,True) for n in range(1,33)]
    result.extend((len(value),kind,True) for kind,value in SPECIAL.items())
    return result+[(1,"positive_zero",False)]

def saw_source(n,kind,boxed):
    setup='m <- llvm_load_module "../common.bc";\nlet byte=llvm_int 8;\nlet w=llvm_int 64;\n'
    if kind=="finite":
        setup+='''let g val = do {
  x <- llvm_fresh_var "finite nonzero magnitude" w;
  llvm_precond {{ (x != 0) && (x < 0x7ff0000000000000) }};
  llvm_execute_func [llvm_term x]; llvm_return (llvm_term val);
};
'''
        for _,_,_,answer,name in FINITE_GUARDS:
            setup+=f's_{name} <- llvm_verify m "guard_{name}" [] false (g {{{{{answer}:[1]}}}}) bitwuzla;\n'
    return setup+"".join(contract(n,kind,boxed,embed) for embed in (0,1))

def contract(n,kind,boxed,embed):
    pre={"finite":"(mag != 0) && (mag < 0x7ff0000000000000)","positive_zero":"bits == 0",
         "negative_zero":"bits == 0x8000000000000000","positive_inf":"bits == 0x7ff0000000000000",
         "negative_inf":"bits == 0xfff0000000000000","nan":"mag > 0x7ff0000000000000"}[kind]
    output=f"[4,8,102,{n+5}] # data # [0]" if kind=="finite" else str([4,8,102,n+5,*SPECIAL[kind].encode(),0])
    alloc="\n".join(f'  llvm_alloc_global "{g}";' for g in GLOBALS)
    lemmas=", ".join("s_"+name for *_,name in FINITE_GUARDS) if kind=="finite" else ""
    return f'''let s{embed} = do {{
{alloc}
  data <- llvm_fresh_var "payload" (llvm_array {n} byte);
  heapbits <- llvm_fresh_var "RFloat bits" w;
  tagged <- llvm_fresh_var "flonum value" w;
  let id = {{{{ (tagged && 0xfffffffffffffffc) || 2 : [64] }}}};
  let encoded = {{{{ (id && 0xfffffffffffffffc) || (if id >= 0x8000000000000000 then 1 else 2) }}}};
  let bits = {{{{ {"heapbits" if boxed else "if id == 0x8000000000000002 then 0 else (encoded >>> 3)"} : [64] }}}};
  let mag = {{{{ bits && 0x7fffffffffffffff }}}};
  llvm_precond {{{{ {pre} }}}};
  src <- llvm_alloc_readonly (llvm_array {n} byte); llvm_points_to src (llvm_term data);
  out <- llvm_alloc (llvm_array {n+5} byte); olen <- llvm_alloc w;
  llvm_execute_func [src,llvm_term {{{{{n}:[32]}}}},llvm_term heapbits,llvm_term id,
    llvm_term {{{{{int(boxed)}:[1]}}}}, llvm_term {{{{{embed}:[1]}}}}, llvm_term {{{{0x0018000000000005:[64]}}}},out,olen];
  llvm_points_to olen (llvm_term {{{{{n+4}:[64]}}}});
  llvm_points_to out (llvm_term {{{{ {output} : [{n+5}][8] }}}});
  llvm_return (llvm_term {{{{4096:[64]}}}});
}};
p{embed} <- llvm_verify m "observe" [{lemmas}] true s{embed} bitwuzla;
'''
