"""Symbolically execute the small integer LLVM functions used by the two readers.

The value of an FP bitcast is its 64-bit payload. This subset has no floating
arithmetic. Pointer offsets refer to separately allocated objects. Assumptions
about a callee are explicit at each call site and tested separately.
"""
import argparse
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import re
import z3 as z

from bind_current import function


def bits(n, width):
    return z.BitVecVal(n, width)


def resize(x, width, signed=False):
    if x.size() == width:
        return x
    if x.size() > width:
        return z.Extract(width-1, 0, x)
    return (z.SignExt if signed else z.ZeroExt)(width-x.size(), x)


class Pointer(tuple):
    def __new__(cls, name, offset=0):
        return tuple.__new__(cls, (name, offset))

    def plus(self, off):
        return Pointer(self[0], self[1]+off)


class Value:
    def __init__(self, x, ok=True):
        self.x = z.simplify(x) if z.is_expr(x) else x
        self.ok = z.simplify(z.And(ok))


def simple(width, value):
    return Value(bits(value, width))


def result(x, *args, flags=True):
    return Value(x, z.And(flags, *(a.ok for a in args)))


def integer(x):
    v = z.simplify(x.x)
    if not z.is_bv_value(v):
        raise ValueError(f"nonconstant pointer offset {v}")
    return v.as_signed_long()


class Interpreter:
    def __init__(self, text, hooks=None):
        self.text = text
        self.hooks = hooks or {}
        self.units = {}
        self.serial = 0

    def run(self, name, inputs, memory=None, assumption=True, prune=False):
        mem = {} if memory is None else memory.copy()
        if name not in self.units:
            raw = function(self.text, name)
            self.units[name] = hashlib.sha256(raw.encode()).hexdigest()
        raw = function(self.text, name).splitlines()[1:-1]
        blocks = {len(inputs): []}
        block = len(inputs)
        for line in raw:
            line = re.sub(r", !\w+ !\d+", "", line.split(";")[0]).strip()
            if line.endswith(":"):
                block = int(line[:-1])
                blocks[block] = []
            elif line:
                blocks[block].append(line)
        self.serial += 1
        scope = (name, self.serial)

        def walk(block, pred, env, mem, guard, remaining):
            if remaining == 0:
                raise ValueError(("loop limit", name, block))
            env, mem = env.copy(), mem.copy()
            old = env.copy()

            def val(v, width, local=env):
                if v.startswith("%"):
                    return local[v]
                if v == "@pow10_tab":
                    return Value(Pointer("table"))
                if v == "null":
                    return Value(Pointer("null"))
                return simple(width, int(v,0))

            for line in blocks[block]:
                var, sep, expr = line.partition(" = ")
                if not sep:
                    expr = var
                op = expr.split()[0]
                if op == "phi":
                    entries = re.findall(r"\[ ([^,]+), %(\d+) \]", expr)
                    v = next(v for v, p in entries if int(p) == pred)
                    width = re.match(r"phi i(\d+)", expr)
                    out = val(v, int(width[1]) if width else 64, old)
                elif op == "alloca":
                    out = Value(Pointer((scope, var)))
                elif op == "getelementptr":
                    parts = re.search(r"ptr (%\d+|@pow10_tab), (.*)", expr)
                    base = val(parts[1], 64)
                    inds = [val(x,64) for x in re.findall(r"i64 (%\d+|-?\d+)",parts[2])]
                    if "[696 x %struct.pow10]" in expr:
                        if integer(inds[0]) != 0:
                            raise ValueError(expr)
                        offset = integer(inds[1])*16
                    elif "[1 x i32]" in expr:
                        assert integer(inds[0])==0
                        offset=4*integer(inds[1])
                    else:
                        typ = expr.split(",")[0].split()[-1]
                        stride = {"i8":1,"i32":4}[typ]
                        offset = stride*integer(inds[-1])
                    out = result(base.x.plus(offset),base,*inds)
                elif op == "store":
                    m = re.match(r"store (i\d+|double|ptr) (%\d+|-?\d+), ptr (%\d+)", expr)
                    sz = int(m[1][1:]) if m[1].startswith("i") else 64
                    ptr = val(m[3],64)
                    guard=z.And(guard,ptr.ok)
                    mem[ptr.x] = val(m[2],sz)
                    continue
                elif op == "load":
                    m = re.match(r"load (i\d+|double|ptr), ptr (%\d+)",expr)
                    ptr=val(m[2],64)
                    out=result(mem[ptr.x].x,ptr,mem[ptr.x])
                elif op == "bitcast":
                    out=val(re.search(r"(%\d+) to",expr)[1],64)
                elif op == "fdiv":
                    m=re.fullmatch(r"fdiv double (%\d+), (%\d+)",expr)
                    out=self.hooks["binary64_fdiv"]([val(m[1],64),val(m[2],64)],mem)
                elif op in ("zext","sext","trunc"):
                    m = re.match(r"\w+ (.*?)i(\d+) (%\d+) to i(\d+)$",expr)
                    flags, src, key, dest=m.groups()
                    src, dest = int(src),int(dest)
                    a=val(key,src)
                    x=a.x
                    if z.is_bool(x):
                        x=z.If(x,bits(1,1),bits(0,1))
                    y=resize(x,dest,op=="sext")
                    checks=[]
                    if "nneg" in flags:
                        checks.append(x>=0)
                    if "nuw" in flags:
                        checks.append(resize(y,src)==x)
                    if "nsw" in flags:
                        checks.append(resize(y,src,True)==x)
                    out=result(y,a,flags=z.And(*checks))
                elif op == "select":
                    m=re.match(r"select i1 (%\d+), i(\d+) (\S+), i\d+ (\S+)$",expr)
                    cond=val(m[1],1)
                    a,b=(val(m[i],int(m[2])) for i in (3,4))
                    out=Value(z.If(cond.x,a.x,b.x),z.And(cond.ok,z.If(cond.x,a.ok,b.ok)))
                elif op == "icmp":
                    m=re.match(r"icmp (samesign )?(\w+) (ptr|i\d+) (\S+), (\S+)$",expr)
                    same,kind,typ,a,b=m.groups()
                    width=64 if typ=="ptr" else int(typ[1:])
                    a,b=val(a,width),val(b,width)
                    if typ=="ptr":
                        if a.x[0]!=b.x[0]:
                            if kind!="eq" or "null" not in (a.x[0],b.x[0]):
                                raise ValueError(expr)
                            x,y=bits(0,64),bits(1,64)
                        else:
                            x,y=bits(a.x[1],64),bits(b.x[1],64)
                    else:
                        x,y=a.x,b.x
                    rel={"ugt":z.UGT,"ult":z.ULT,"eq":lambda x,y:x==y,
                         "sgt":lambda x,y:x>y,"slt":lambda x,y:x<y}[kind]
                    out=result(rel(x,y),a,b,flags=((x<0)==(y<0)) if same else True)
                elif op in ("add","sub","mul","and","or","xor","shl","lshr","ashr","sdiv"):
                    m=re.match(r"\w+ (.*?)i(\d+) (\S+), (\S+)$",expr)
                    flags,width,aa,bb=m.groups()
                    width=int(width)
                    a,b=val(aa,width),val(bb,width)
                    x,y=a.x,b.x
                    calc={"add":lambda x,y:x+y,"sub":lambda x,y:x-y,"mul":lambda x,y:x*y,
                          "and":lambda x,y:x&y,"or":lambda x,y:x|y,"xor":lambda x,y:x^y,
                          "shl":lambda x,y:x<<y,"lshr":z.LShR,"ashr":lambda x,y:x>>y,
                          "sdiv":lambda x,y:x/y}[op]
                    v=calc(x,y)
                    checks=[]
                    if op=="sdiv":
                        checks.extend([y!=0,z.Not(z.And(x==1<<(width-1),y==-1))])
                    if op in ("shl","lshr","ashr"):
                        checks.append(z.ULT(y,width))
                    if "disjoint" in flags:
                        checks.append(x&y==0)
                    if "exact" in flags:
                        checks.append(v<<y==x)
                    for f,sgn in (("nuw",False),("nsw",True)):
                        if f in flags:
                            xx=resize(x,width*2,sgn)
                            yy=resize(y,width*2,sgn and op!="shl")
                            checks.append(resize(v,width*2,sgn)==calc(xx,yy))
                    out=result(v,a,b,flags=z.And(*checks))
                elif op in ("tail","call"):
                    m=re.search(r"@([\w.]+)\((.*)\)(?: #\d+)?$",expr)
                    callee=m[1]
                    if callee.startswith("llvm.lifetime."):
                        continue
                    args=[]
                    for param in m[2].split(", "):
                        key=param.split()[-1]
                        typ=param.split()[0]
                        if key=="false":
                            args.append(Value(z.BoolVal(False)))
                        else:
                            args.append(val(key,int(typ[1:]) if typ.startswith("i") else 64))
                    out=self.hooks[callee](args,mem)
                    if out is None:
                        continue
                elif op == "br":
                    labels=list(map(int,re.findall(r"label %(\d+)",expr)))
                    if len(labels)==1:
                        return walk(labels[0],block,env,mem,guard,remaining-1)
                    cond=val(re.match(r"br i1 (%\d+)",expr)[1],1)
                    paths=[]
                    for label,edge in zip(labels,(cond.x,z.Not(cond.x))):
                        take=z.simplify(z.And(guard,cond.ok,edge))
                        if not z.is_false(take):
                            if prune and not z.is_true(take):
                                solver=z.Solver()
                                solver.set(timeout=3000)
                                solver.add(take)
                                if solver.check()==z.unsat:
                                    continue
                            paths.extend(walk(label,block,env,mem,take,remaining-1))
                    # A poisoned branch must be exposed as a failed execution.
                    if not z.is_true(cond.ok):
                        paths.append((z.And(guard,z.Not(cond.ok)),None,mem))
                    return paths
                elif op == "ret":
                    if expr=="ret void":
                        return [(guard,None,mem)]
                    key=expr.split()[-1]
                    return [(guard,simple(64,int(key,16)) if key.startswith("0x") else val(key,64),mem)]
                else:
                    raise ValueError((name,line))
                env[var]=out
            raise ValueError(("unterminated block",name,block))
        return walk(len(inputs),None,{f"%{i}":x for i,x in enumerate(inputs)},mem,z.And(assumption),80)


class Checker:
    def __init__(self):
        self.proved={}

    def check(self,label,assume,paths,expected,extra=lambda _:True):
        correct=[]
        for guard,ret,mem in paths:
            ok = False if ret is None else z.And(ret.ok,ret.x==expected,extra(mem))
            correct.append(z.Implies(guard,ok))
        covered=z.Or(*(guard for guard,_,_ in paths))
        counter=z.simplify(z.And(assume,z.Not(z.And(covered,*correct))))
        if not z.is_false(counter):
            solver=z.Solver()
            solver.set(timeout=30000)
            solver.add(counter)
            status=solver.check()
            if status!=z.unsat:
                raise ValueError((label,str(status),str(solver.model()) if status==z.sat else solver.reason_unknown()))
        self.proved[label]=len(paths)


def leading(x):
    n=bits(x.size(),32)
    for k in range(x.size()):
        n=z.If(z.Extract(k,k,x)==1,bits(x.size()-1-k,32),n)
    return n


def check_pow10_table(ir):
    declaration, = re.findall(r"^@pow10_tab = .*", ir, re.M)
    rows = re.findall(r"%struct\.pow10 \{ i64 (-?\d+), i64 (-?\d+) \}", declaration)
    assert "[696 x %struct.pow10]" in declaration and len(rows) == 696
    word = 1 << 64
    for p, (hi, lo) in enumerate(rows, start=-348):
        power = Fraction(10) ** p
        binary_exponent = (p * 108853) // 32768
        assert Fraction(2) ** binary_exponent <= power < Fraction(2) ** (binary_exponent + 1)
        scaled = power * Fraction(2) ** (127 - binary_exponent)
        ceiling = -(-scaled.numerator // scaled.denominator)
        high = (ceiling + word - 1) // word
        assert (int(hi) % word, int(lo) % word) == (high, high * word - ceiling), p
    return len(rows)


def run_checks(current,base):
    c=Checker()
    pr=Interpreter(current)
    old=Interpreter(base)
    x,y=z.BitVecs("x y",64)
    p,l,s=z.BitVecs("p l s",32)
    hptr=Pointer("hi")
    prod=z.ZeroExt(64,x)*z.ZeroExt(64,y)
    hi,lo=z.Extract(127,64,prod),z.Extract(63,0,prod)
    c.check("mul64",True,pr.run("mul64",[Value(x),Value(y),Value(hptr)]),hi,
            lambda m:z.And(m[hptr].ok,m[hptr].x==lo))
    u=z.BitVec("u",64)
    c.check("un_round",z.ULT(u,2**56),pr.run("un_round",[Value(u)]),
            z.LShR(u+1+(z.LShR(u,2)&1),2))
    a=z.BitVec("a",64)
    c.check("floor_shift",z.And(a>=-37336579,a<=33526724),pr.run("floor_shift",[Value(a)]),
            resize(a>>15,32))
    pr.hooks["floor_shift"]=lambda v,_:result(resize(v[0].x>>15,32),*v)
    c.check("log2_pow10",z.And(p>=-343,p<=308),pr.run("log2_pow10",[Value(p)]),
            resize((z.SignExt(32,p)*108853)>>15,32))
    pr.hooks["llvm.ctlz.i64"]=lambda v,_:result(resize(leading(v[0].x),64),*v)
    c.check("nlz_int64",True,pr.run("nlz_int64",[Value(x)]),leading(x))
    def memcpy(v,mem):
        assert integer(v[2])==8
        mem[v[0].x]=mem[v[1].x]
    pr.hooks["ruby_nonempty_memcpy"]=memcpy
    c.check("pack",z.And(z.ULE(x,2**53),p>=-1074,p<=1193),pr.run("pack",[Value(x),Value(p)]),
            z.If(x&2**52==0,x,z.If(p>971,bits(2047*2**52,64),x-2**52+(resize(p+1075,64)<<52))))

    pr.hooks["log2_pow10"]=lambda v,_:result(l,*v)
    h,j=z.BitVecs("highTable lowTable",64)
    # For every legal concrete table index the pointer is 16*(p+348)
    # bytes. mul64 was checked above for every pair of operands. Prove the
    # caller for *arbitrary* product halves, including every actual product.
    table=Pointer("table")
    top,mid,back,low=z.BitVecs("highProductHi highProductLo lowProductHi lowProductLo",64)

    def table_product(args,mem):
        left,right,output=args
        assert z.eq(left.x,x)
        if z.eq(right.x,h):
            upper,lower=top,mid
        else:
            assert z.eq(right.x,j)
            upper,lower=back,low
        mem[output.x]=result(lower,*args)
        return result(upper,*args)

    pr.hooks["mul64"]=table_product
    mask=(bits(1,64)<<resize(s&63,64))-1
    correct=top&mask==0
    corrected=z.If(z.And(correct,z.ULT(mid,back)),top-1,top)
    sticky=z.If(z.Or(z.Not(correct),z.UGT(mid-back,1)),bits(1,64),bits(0,64))
    expect=z.If(z.ULT(s,64),z.LShR(corrected,resize(s,64)),bits(0,64))|sticky
    # Address arithmetic is concretely checked for all 652 exponents. The
    # resulting word expression has a single symbolic obligation shared by all.
    first=None
    for exponent in range(-343,309):
        off=16*(exponent+348)
        paths=pr.run("uscale",[Value(x),Value(-s-3-l),simple(32,exponent)],
                     {table.plus(off):Value(h),table.plus(off+8):Value(j)})
        if first is None:
            first=paths
            c.check("uscale",z.And(s>=8,s<=126,l>=-1140,l<=1023),paths,expect)
        else:
            assert len(first)==len(paths)
            for (g,r,_),(g0,r0,_) in zip(paths,first):
                assert z.eq(z.simplify(g),z.simplify(g0))
                assert (r is None)==(r0 is None)
                if r is not None:
                    assert z.eq(r.x,r0.x) and z.eq(r.ok,r0.ok)

    def minimum(v,_):
        return result(z.If(v[0].x<v[1].x,v[0].x,v[1].x),*v)
    pr.hooks["llvm.smin.i32"]=minimum
    sort32,sort64=z.BitVecSort(32),z.BitVecSort(64)
    scale=z.Function("uscale_contract",sort64,sort32,sort32,sort64)
    pack=z.Function("pack_contract",sort64,sort32,sort64)
    ur=z.Function("unround_contract",sort64,sort64)
    for name,fn in (("uscale",scale),("un_round",ur),("pack",pack)):
        pr.hooks[name]=lambda v,_,f=fn:result(f(*(i.x for i in v)),*v)
    count=z.BitVec("clz",32)
    pr.hooks["nlz_int64"]=lambda v,_:result(count,*v)
    e0=53-(64-count)-l
    e=z.If(e0<1074,e0,bits(1074,32))
    uw=scale(x<<resize(count,64),e-count,p)
    carry=z.If(z.UGE(uw,2**55-2),bits(1,32),bits(0,32))
    packed=pack(ur(z.LShR(uw,resize(carry,64))|(uw&1)),carry-e)
    c.check("uscale_parse",z.And(count>=0,count<=63,l>=-1140,l<=1023,p>=-343,p<=308),
            pr.run("uscale_parse",[Value(x),Value(p)]),packed)

    yy,zz,ww=z.BitVecs("limb0 limb1 limb2",32)
    c.check("hi0bits",True,old.run("hi0bits",[Value(yy)]),leading(yy))
    baseptr=Pointer("bigint"); eptr=Pointer("exponent")
    for n in (1,2,3):
        data={baseptr.plus(20):simple(32,n)}
        for i,v in enumerate((yy,zz,ww)[:n]):
            data[baseptr.plus(24+4*(n-1-i))]=Value(v)
        limbs=z.Concat(yy,zz if n>=2 else bits(0,32),ww if n>=3 else bits(0,32))
        for k in range(32):
            old.hooks["hi0bits"]=lambda v,_,k=k:result(bits(k,32),*v)
            paths=old.run("b2d",[Value(baseptr),Value(eptr)],data)
            ref=z.Concat(bits(1023,12),z.Extract(94,43,limbs<<k))
            c.check(f"b2d_{n}_{k}",z.LShR(yy,31-k)==1,paths,ref,
                    lambda mm,k=k:z.And(mm[eptr].ok,mm[eptr].x==32-k))
    return dict(z3=z.get_version_string(),functions=pr.units|old.units,checks=c.proved,
                exact_compiled_table_rows=check_pow10_table(current),
                uscale_table_indices=652,b2d_limb_classes=["1","2","3 or more (last three limbs)"])


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    for arg in ("current","base","output"):
        parser.add_argument("--"+arg,type=Path,required=True)
    args=parser.parse_args()
    report=run_checks(args.current.read_text(),args.base.read_text())
    args.output.write_text(json.dumps(report,indent=2)+"\n")
    print(len(report["checks"]),"verification conditions checked;",len(report["functions"]),"LLVM functions")
