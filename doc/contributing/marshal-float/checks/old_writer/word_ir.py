"""A small symbolic interpreter for the integer and heap instructions used here."""

from dataclasses import dataclass
import re

import z3 as z


def bv(n, w=32):
    return z.BitVecVal(n, w)


def wide(x):
    return z.ZeroExt(64 - x.size(), x)


@dataclass(frozen=True)
class Ptr:
    obj: str
    off: object

    def plus(self, n):
        return Ptr(self.obj, z.simplify(self.off + n))


def ptr(obj, off=0):
    return Ptr(obj, bv(off, 64) if isinstance(off, int) else z.simplify(off))


class VCs:
    def __init__(self):
        self.names = []
        self.visited = set()
        self.edges = set()

    def prove(self, domain, name, claim):
        s = z.Solver()
        s.set(timeout=15000)
        s.add(*domain, z.Not(claim))
        verdict = s.check()
        if verdict != z.unsat:
            info = s.reason_unknown() if verdict == z.unknown else s.model()
            raise ValueError(f"{name}: {verdict}\n{info}\n{claim}")
        self.names.append(name)


class IR:
    """A memory access records the allocation, byte offset, width and value.

    The per-function proof supplies typed initial loads and checks the write
    sequence and the loop frame. Distinct allocation IDs represent disjoint live
    allocations. A successful malloc never aliases another live allocation.
    """

    def __init__(self, cfg, vc, domain, regs, sizes, load, bases=None):
        self.cfg, self.vc, self.domain = cfg, vc, list(domain)
        self.v, self.sizes, self.reader = dict(regs), dict(sizes), load
        self.bases = bases or {}
        self.events = []
        self.dead = set()
        self.label = ""

    def check(self, name, prop):
        self.vc.prove(self.domain, f"{self.label}/{name}", prop)

    def assume(self, *hyp):
        self.domain.extend(hyp)

    def arg(self, token, width=None):
        if token.startswith("%"):
            return self.v[token]
        if token == "null":
            return ptr("null")
        if token in ("false", "true"):
            return z.BoolVal(token == "true")
        return bv(int(token), width)

    def access(self, p, n, a):
        if p.obj in self.dead or p.obj not in self.sizes:
            raise ValueError(f"Invalid memory access {p}")
        size = self.sizes[p.obj]
        self.check("access", z.And(z.ULE(p.off, size), z.ULE(n, size - p.off), (p.off & (a-1)) == 0))

    def op(self, expr):
        m = re.fullmatch(r"getelementptr (i8|i32), ptr (%\w+), i64 (-?\w+|%\w+)", expr)
        if m:
            ty, p, idx = m.groups()
            return self.v[p].plus(self.arg(idx, 64) * (4 if ty == "i32" else 1))
        m = re.fullmatch(r"getelementptr \[1 x i32\], ptr (%\w+), i64 0, i64 (%\w+)", expr)
        if m:
            return self.v[m[1]].plus(4*self.v[m[2]])
        m = re.fullmatch(r"ptrtoint ptr (%\w+) to i64", expr)
        if m:
            p = self.v[m[1]]
            return self.bases[p.obj] + p.off
        m = re.fullmatch(r"load i(8|32|64), ptr (%\w+), align (\d+)", expr)
        if m:
            w, p = int(m[1]), self.v[m[2]]
            self.access(p, bv(w//8,64), int(m[3]))
            return self.reader(p, w)
        m = re.fullmatch(r"(zext(?: nneg)?|sext|trunc(?: nuw)?) i(\d+) (%\w+) to i(\d+)", expr)
        if m:
            op, a, name, b = m[1], int(m[2]), m[3], int(m[4])
            x = self.v[name]
            if a == 1:
                x = z.If(x, bv(1,1), bv(0,1))
            if op == "zext nneg":
                self.check("nneg", x >= 0)
            if op == "trunc nuw":
                self.check("trunc-nuw",z.LShR(x,b)==0)
            if op.startswith("zext"):
                return z.ZeroExt(b-a, x)
            return z.SignExt(b-a, x) if op == "sext" else z.Extract(b-1,0,x)
        m = re.fullmatch(r"(add|sub|shl|lshr|and|or|mul)((?: nuw| nsw| disjoint)*) i(\d+) ([^,]+), (.+)",expr)
        if m:
            op, flags, w = m[1], m[2].split(), int(m[3])
            a, b = self.arg(m[4],w), self.arg(m[5],w)
            if op in ("shl", "lshr"):
                self.check("defined-shift", z.ULT(b,w))
            def calc(x,y):
                if op == "add": return x+y
                if op == "sub": return x-y
                if op == "shl": return x<<y
                if op == "lshr": return z.LShR(x,y)
                if op == "and": return x&y
                if op == "or": return x|y
                return x*y
            r = calc(a,b)
            for flag in flags:
                if flag == "disjoint":
                    self.check(flag,(a&b)==0)
                else:
                    ext = z.ZeroExt if flag == "nuw" else z.SignExt
                    self.check(flag, calc(ext(w,a),ext(w,b)) == ext(w,r))
            return z.simplify(r)
        m = re.fullmatch(r"icmp (samesign )?(eq|ne|ult|ugt|slt|sgt) (ptr|i\d+) ([^,]+), (.+)",expr)
        if m:
            op, typ = m[2], m[3]
            width = None if typ=="ptr" else int(typ[1:])
            a,b = self.arg(m[4],width),self.arg(m[5],width)
            if typ=="ptr":
                if a.obj != b.obj:
                    assert op in ("eq","ne")
                    return z.BoolVal(op=="ne")
                a,b=a.off,b.off
            if m[1]:
                self.check("samesign",(a<0)==(b<0))
            return {"eq":lambda:a==b,"ne":lambda:a!=b,"ult":lambda:z.ULT(a,b),
                    "ugt":lambda:z.UGT(a,b),"slt":lambda:a<b,"sgt":lambda:a>b}[op]()
        m = re.fullmatch(r"select i1 (%\w+), i(\d+) ([^,]+), i\2 (.+)",expr)
        if m:
            return z.simplify(z.If(self.v[m[1]],self.arg(m[3],int(m[2])),self.arg(m[4],int(m[2]))))
        m = re.fullmatch(r"select i1 (%\w+), ptr (%\w+), ptr (%\w+)",expr)
        if m:
            cond=self.v[m[1]]
            s=z.Solver()
            s.add(*self.domain,cond)
            flag=s.check()!=z.unsat
            self.check("selected-allocation",cond if flag else z.Not(cond))
            return self.v[m[2] if flag else m[3]]
        m = re.fullmatch(r"tail call i64 @llvm.umax.i64\(i64 (%\w+), i64 (%\w+)\)",expr)
        if m:
            a,b=self.v[m[1]],self.v[m[2]]
            return z.If(z.UGE(a,b),a,b)
        m = re.fullmatch(r"tail call i32 @llvm.smax.i32\(i32 (%\w+), i32 (\d+)\)",expr)
        if m:
            x,y=self.v[m[1]],bv(int(m[2]))
            return z.If(x>y,x,y)
        m = re.fullmatch(r"tail call (?:dereferenceable_or_null\(\d+\) )?ptr @malloc\(i64 noundef ([^)]+)\)(?: #\d+)?",expr)
        if m:
            assert "dst" not in self.sizes
            size=self.arg(m[1],64)
            self.sizes["dst"]=size
            self.events.append(("alloc",size))
            return ptr("dst")
        raise ValueError(f"Unsupported LLVM expression: {expr}")

    def effects(self, op):
        m=re.fullmatch(r"store <(\d+) x i32> (zeroinitializer|<[^>]+>), ptr (%\w+), align (\d+)",op)
        if m:
            count,p=int(m[1]),self.v[m[3]]
            words=[0]*count if m[2]=="zeroinitializer" else list(map(int,re.findall(r"i32 (-?\d+)",m[2])))
            assert len(words)==count
            self.access(p,bv(4*count,64),int(m[4]))
            self.events.extend(("store",p.plus(4*j),32,bv(x)) for j,x in enumerate(words))
            return
        m=re.fullmatch(r"store i(8|32|64) ([^,]+), ptr (%\w+), align (\d+)",op)
        if m:
            w,p=int(m[1]),self.v[m[3]]
            self.access(p,bv(w//8,64),int(m[4]))
            self.events.append(("store",p,w,self.arg(m[2],w)))
            return
        m=re.fullmatch(r"tail call void @free\(ptr noundef nonnull (%\w+)\)",op)
        if m:
            p=self.v[m[1]]
            assert p.obj in self.sizes and p.obj not in self.dead
            self.check("free-base",p.off==0)
            self.dead.add(p.obj)
            self.events.append(("free",p.obj))
            return
        m=re.fullmatch(r"tail call void @llvm.memset.p0.i64\(ptr noundef nonnull align 4 dereferenceable\(1\) (%\w+), i8 0, i64 (%\w+), i1 false\)",op)
        if m:
            p,n=self.v[m[1]],self.v[m[2]]
            self.access(p,n,4)
            self.access(p,bv(1,64),4)
            self.events.append(("clear",p,n))
            return
        m=re.fullmatch(r"tail call void @llvm.memset.p0.i64\(ptr align 4 (%\w+), i8 0, i64 (%\w+), i1 false\)",op)
        if m:
            p,n=self.v[m[1]],self.v[m[2]]
            self.access(p,n,4)
            self.events.append(("clear",p,n))
            return
        m=re.fullmatch(r"tail call void @llvm.memcpy.p0.p0.i64\(ptr align 4 (%\w+), ptr nonnull align 4 (%\w+), i64 (%\w+), i1 false\)",op)
        if m:
            p,q,n=self.v[m[1]],self.v[m[2]],self.v[m[3]]
            assert p.obj != q.obj
            self.access(p,n,4)
            self.access(q,n,4)
            self.events.append(("copy",p,q,n))
            return
        m=re.fullmatch(r"tail call void @llvm.memcpy.p0.p0.i64\(ptr noundef nonnull align 1 (%\w+), ptr noundef readonly align 1 (%\w+), i64 noundef (%\w+), i1 noundef false\)(?: #\d+)?",op)
        if m:
            p,q,n=self.v[m[1]],self.v[m[2]],self.v[m[3]]
            assert p.obj != q.obj
            self.access(p,n,1)
            self.access(q,n,1)
            self.events.append(("copy",p,q,n))
            return
        raise ValueError(f"Unsupported LLVM effect: {op}")

    def block(self, label, pred=None):
        self.label=label
        self.vc.visited.add(label)
        lines=self.cfg[label]
        # All incoming phi values are evaluated in the predecessor state.
        prev=self.v.copy()
        i=0
        while " = phi " in lines[i]:
            reg,expr=lines[i].split(" = ",1)
            choices=re.fullmatch(r"phi (ptr|i\d+) (.+)",expr)
            incoming=re.findall(r"\[ ([^,]+), %(\w+) \]",choices[2])
            assert ", ".join(f"[ {v}, %{p} ]" for v,p in incoming)==choices[2]
            choices=dict((p,v) for v,p in incoming)
            token=choices[pred]
            self.v[reg]=prev[token] if token.startswith("%") else self.arg(token, None if "phi ptr " in expr else int(expr.split()[1][1:]))
            i+=1
        for op in lines[i:-1]:
            if " = " in op:
                reg,expr=op.split(" = ",1)
                self.v[reg]=self.op(expr)
            else:
                self.effects(op)
        last=lines[-1]
        if last.startswith("ret "):
            return self.v[last.split()[-1]]
        m=re.fullmatch(r"br label %(\w+)",last)
        if m:
            return {m[1]:z.BoolVal(True)}
        m=re.fullmatch(r"br i1 (%\w+), label %(\w+), label %(\w+)",last)
        if m:
            flag=self.v[m[1]]
            return {m[2]:flag,m[3]:z.Not(flag)}
        raise ValueError(f"Unsupported terminator: {last}")

    def enter(self, label, pred, target):
        edges=self.block(label,pred)
        self.check("edge-"+target,edges[target])
        self.vc.edges.add((label,target))

    def writes(self, *ordered):
        if len(ordered)!=len(self.events):
            raise ValueError(f"{self.label}: got {self.events}, expected {ordered}")
        for got,want in zip(self.events,ordered,strict=True):
            assert got[0]==want[0] and len(got)==len(want),(got,want)
            checks=[]
            for a,b in zip(got[1:],want[1:],strict=True):
                if isinstance(a,Ptr):
                    assert isinstance(b,Ptr) and a.obj==b.obj
                    checks.append(a.off==b.off)
                elif isinstance(a,(str,int)):
                    assert a==b
                else:
                    checks.append(a==b)
            self.check("effect-"+got[0],z.And(*checks))
        self.events.clear()
