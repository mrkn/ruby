"""Decode the frozen pow5mult instructions used by the reader heap check."""
from dataclasses import dataclass
import re

from ir_common import blocks, function


@dataclass(frozen=True)
class Address:
    obj: int | str
    off: int = 0


NULL=Address(0)
UNOBSERVED=Address("opaque tail")
ROOT=Address("p5s")
TABLE=Address("table")


RULES=[
 ("and",r"and i32 (%\w+), (\d+)"),("add",r"add nsw i32 (%\w+), (-?\d+)"),
 ("samesign",r"icmp samesign ult i32 (%\w+), (\d+)"),("lshr",r"lshr i32 (%\w+), (\d+)"),
 ("zext",r"zext nneg i32 (%\w+) to i64"),("eq",r"icmp eq (?:i32|i64|ptr) (%\w+), (null|0)"),
 ("gep",r"getelementptr i8, ptr (%\w+), i64 (\d+)"),
 ("table_addr",r"getelementptr \[3 x i32\], ptr @pow5mult.p05, i64 0, i64 (%\w+)"),
 ("table_word",r"load i32, ptr (%\w+), align 4"),
 ("small",r"tail call fastcc ptr @multadd\(ptr noundef (%\w+), i32 noundef (%\w+), i32 noundef 0\)"),
 ("mult",r"tail call fastcc ptr @mult\(ptr noundef(?: nonnull)? (%\w+), ptr noundef nonnull (%\w+)\)"),
 ("alloc",r"tail call dereferenceable_or_null\(36\) ptr @malloc\(i64 noundef 36\) #25"),
 ("i32store",r"store i32 (\d+), ptr (%\w+), align 8"),
 ("header",r"store <4 x i32> <i32 1, i32 2, i32 0, i32 1>, ptr (%\w+), align 8"),
 ("nullstore",r"store ptr null, ptr (%\w+), align 8"),
 ("atomic",r"load atomic i64, ptr (@p5s|%\w+) seq_cst, align 8"),
 ("ptrint",r"(?:inttoptr i64|ptrtoint ptr) (%\w+) to (?:ptr|i64)"),
 ("cas",r"cmpxchg volatile ptr (@p5s|%\w+), i64 0, i64 (%\w+) seq_cst seq_cst, align 8"),
 ("extract",r"extractvalue \{ i64, i1 \} (%\w+), ([01])"),("free",r"tail call void @free\(ptr noundef nonnull (%\w+)\)")]


def decode(ir):
    assert re.search(r"^@pow5mult.p05 = internal unnamed_addr constant \[3 x i32\] \[i32 5, i32 25, i32 125\], align 4,",ir,re.M)
    assert re.search(r"^@p5s = internal global ptr null, align 8,",ir,re.M)
    cfg=blocks(function(ir,"pow5mult")[1],"2")
    prog={}
    for lab,body in cfg.items():
        phis,ops=[],[]
        for text in body[:-1]:
            dst,expr=text.split(" = ",1) if " = " in text else (None,text)
            if expr.startswith("phi "):
                assert not ops
                incoming=re.findall(r"\[ (null|%\w+), %(\w+) \]",expr)
                ty,tail=expr.split(" [",1)
                assert ty in ("phi ptr","phi i32","phi { i64, i1 }")
                assert "["+tail==", ".join(f"[ {x}, %{p} ]" for x,p in incoming)
                phis.append((dst,{p:x for x,p in incoming}))
                continue
            for kind,pat in RULES:
                m=re.fullmatch(pat,expr)
                if m:
                    ops.append((dst,kind,m.groups()));break
            else: raise ValueError(expr)
        end=body[-1]
        if m:=re.fullmatch(r"br label %(\w+)",end): last=("goto",m[1])
        elif m:=re.fullmatch(r"br i1 (%\w+), label %(\w+), label %(\w+)",end):last=("if",*m.groups())
        elif m:=re.fullmatch(r"ret ptr (%\w+)",end): last=("ret",m[1])
        else:raise ValueError(end)
        prog[lab]=(phis,ops,last)
    return prog
