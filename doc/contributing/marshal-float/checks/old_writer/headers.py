"""Verify Balloc, the highest-word read/hi0bits and the asymmetric-margin copy."""
import re

import z3 as z
from ir_common import blocks, function
from .word_ir import IR, VCs, bv, ptr, wide


def high_bits(cfg,vc,x):
    assert set(cfg)=={"1"}
    ops=cfg["1"]
    class Pure(IR):
        def check(self,reason,proposition):
            self.side.append(proposition)
    s=Pure(cfg,vc,[],{"%0":x},{},None)
    defined={"%0":z.BoolVal(True)}
    for line in ops[:-1]:
        name,expr=line.split(" = ")
        s.side=[]
        value=s.op(expr)
        inputs=re.findall(r"%\d+",expr)
        if expr.startswith("select "):
            match=re.fullmatch(r"select i1 (%\d+), i32 (%\d+|\d+), i32 (%\d+|\d+)",expr)
            assert match
            guard,yes,no=match.groups()
            live=z.And(defined[guard],z.If(s.v[guard],defined.get(yes,True),defined.get(no,True)))
        else:
            live=z.And(*[defined[v] for v in inputs])
        defined[name]=z.And(live,*s.side)
        s.v[name]=value
    end=ops[-1].split()
    assert end[:2]==["ret","i32"]
    ans=s.v[end[2]]
    vc.prove([],"hi0bits/defined-result",defined[end[2]])
    for width in range(33):
        dom=[x==0] if width==0 else [z.UGE(x,1<<(width-1)),z.ULE(x,2**width-1)]
        vc.prove(dom,"hi0bits/width-"+str(width),ans==32-width)
    return ans


def check(ir):
    vc=VCs()
    balloc=blocks(function(ir,"Balloc")[1],"1")
    cl,n,top=z.BitVecs("heap_class live_words top_word",32)
    cap=bv(1)<<cl
    size=28+4*wide(cap)
    dom=[z.ULE(cl,8),z.UGE(n,1),z.ULE(n,128),z.ULE(n,cap),top!=0]
    s=IR(balloc,vc,dom,{"%0":cl},{},None)
    s.enter("1",None,"9");s.writes(("alloc",size))
    s.enter("9","1","13")
    s.writes(("store",ptr("dst",8),32,cl),("store",ptr("dst",12),32,cap),
             ("store",ptr("dst",16),32,bv(0)),("store",ptr("dst",20),32,bv(0)))
    a=s.block("13","9")
    assert a.obj=="dst";s.check("fresh-base",a.off==0);s.writes()
    count=high_bits(blocks(function(ir,"hi0bits")[1],"1"),vc,top)
    cfg=blocks(function(ir,"ruby_dtoa")[1],"6")
    class Header(IR):
        def op(self,expr):
            if expr=="tail call fastcc ptr @Balloc(i32 noundef %695)":
                self.check("clone-same-capacity",self.v["%695"]==cl)
                assert "copy" not in self.sizes
                self.sizes["copy"]=size
                self.events.append(("clone-alloc",cl))
                return ptr("copy")
            if expr=="tail call fastcc i32 @hi0bits(i32 noundef %560)":
                self.check("count-reads-top",self.v["%560"]==top)
                return count
            if expr=="tail call fastcc ptr @lshift(ptr noundef nonnull %696, i32 noundef 1)":
                p=self.v["%696"]
                assert p.obj=="copy" and p.obj not in self.dead
                self.check("double-only-the-clone",p.off==0)
                self.events.append(("double-copy",p))
                self.dead.add("copy")
                return ptr("upper")
            return super().op(expr)
    s=Header(cfg,vc,dom,{"%538":ptr("s")},{"s":size},None)
    def divisor(p,w):
        assert p.obj=="s" and w==32
        if z.is_true(z.simplify(p.off==20)):
            return n
        s.check("highest-active-word-address",p.off==24+4*wide(n-1))
        return top
    s.reader=divisor
    s.enter("553","537","563")
    s.check("exact-high-bit-count",z.And(s.v["%562"]==32-count,z.UGE(s.v["%562"],1),
                                        z.ULE(s.v["%562"],32)));s.writes()
    def margin(p,w):
        assert p.obj=="lower" and w==32
        return {8:cl,20:n}[z.simplify(p.off).as_long()]
    t=Header(cfg,vc,dom,{"%692":ptr("lower")},{"lower":size},margin)
    t.enter("693","691","698");t.writes(("clone-alloc",cl))
    t.enter("698","693","705");t.writes()
    t.enter("705","698","708")
    t.writes(("copy",ptr("copy",16),ptr("lower",16),8+4*wide(n)))
    t.enter("708","705","711");t.writes(("double-copy",ptr("copy")))
    assert t.v["%709"].obj=="upper" and t.dead=={"copy"}
    return vc
