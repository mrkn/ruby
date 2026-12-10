"""Cutpoint proof of the complete compiled lshift, including allocation and release."""
import copy

import z3 as z
from .word_ir import IR, VCs, bv, ptr, wide


def fork(s):
    t=copy.copy(s)
    t.v,t.sizes,t.events,t.domain,t.dead=s.v.copy(),s.sizes.copy(),s.events.copy(),s.domain.copy(),s.dead.copy()
    t.reader=reader(t)
    return t


def reader(s):
    def get(p,w):
        assert p.obj=="src" and w==32
        off=p.off
        live=z.Or(off==8,off==12,off==16,off==20,
                  z.And(z.UGE(off,24),z.Or(off==24,z.ULT(off,24+4*wide(n)))))
        s.check("initialized-input",live)
        i=z.Extract(31,0,z.LShR(off-24,2))
        return z.simplify(z.If(off==8,old,z.If(off==12,cap,z.If(off==16,bv(0),
                           z.If(off==20,n,z.Select(words,i))))))
    return get


n,old,shift,new,i,c = z.BitVecs("n old shift new i carry",32)
addr=z.BitVec("src_address",64)
words=z.Array("src_words",z.BitVecSort(32),z.BitVecSort(32))
cap=bv(1)<<old
newcap=bv(1)<<new
skip=z.LShR(shift,5)
r=shift&31
low=z.Select(words,bv(0))
zero=z.And(z.ULE(n,1),low==0)
need=n+skip+1
srcsize=28+4*wide(cap)
dstsize=28+4*wide(newcap)
domain=[z.ULE(old,8),z.ULE(n,cap),z.ULE(n,128),z.UGE(shift,1),z.ULE(shift,2048),
        z.Implies(n==0,low==0),z.Implies(z.UGT(n,1),z.Select(words,n-1)!=0),
        addr!=0,(addr&7)==0,z.ULE(addr,~srcsize)]
ready=[z.Not(zero),z.UGE(n,1),z.ULE(new,8),z.ULE(old,new),z.ULE(need,newcap)]
v0={"%0":ptr("src"),"%1":shift}
v11=v0|{"%3":addr,"%4":ptr("src",24),"%8":n,"%12":skip,"%14":old,
        "%15":n+skip,"%16":need,"%18":cap}
v35=v11|{"%27":new,"%28":newcap,"%33":ptr("dst"),"%38":ptr("dst",20),"%40":ptr("dst",24)}
data=ptr("dst",24+4*wide(skip))
end=ptr("src",24+4*wide(n))
v49=v35|{"%50":data,"%52":end,"%53":r}
cnt=lambda k: bv(1)<<k


def check_shift(cfg):
    vc=VCs()
    def machine(regs=None, extra=(), allocated=False):
        sizes={"src":srcsize}
        if allocated: sizes["dst"]=dstsize
        s=IR(cfg,vc,domain+list(extra),v0 if regs is None else regs,sizes,None,{"src":addr})
        s.reader=reader(s)
        return s

    s=machine()
    first=s.block("2")
    assert s.v["%4"].obj=="src"
    s.check("entry-fields",z.And(first["85"]==zero,s.v["%3"]==addr,
                                s.v["%4"].off==24,s.v["%8"]==n))
    s.writes()
    t=fork(s)
    t.assume(zero)
    ans=t.block("85","2")
    assert ans.obj=="src"
    t.check("zero-keeps-owner",ans.off==0)
    t.writes()
    s.assume(z.Not(zero))
    s.check("positive-length",z.UGE(n,1))
    edges=s.block("11","2")
    s.check("size-registers",z.And(*[s.v[k]==v11[k] for k in ("%8","%12","%14","%15","%16","%18")]))
    s.check("expand",edges["20"]==z.UGT(need,cap))
    s.writes()

    def allocated(t,pred):
        t.enter("26",pred,"35")
        cls,sz=t.v["%27"],t.v["%28"]
        assert t.v["%33"].obj=="dst"
        t.check("new-allocation-base",t.v["%33"].off==0)
        t.check("chosen-class",z.And(z.UGE(cls,old),z.ULE(cls,8),sz==cnt(cls),z.UGE(sz,need),
                                    z.Or(cls==old,z.ULT(z.LShR(sz,1),need))))
        t.writes(("alloc",28+4*wide(sz)))
    t=fork(s)
    t.assume(edges["26"])
    allocated(t,"11")
    s.assume(edges["20"])
    for j in range(8):
        pred="11" if j==0 else "20"
        ed=s.block("20",pred)
        s.check("capacity-step",z.And(s.v["%23"]==old+j+1,s.v["%24"]==cnt(old+j+1)))
        t=fork(s)
        t.assume(ed["26"])
        allocated(t,"20")
        if j==7:
            s.check("growth-terminates",z.Not(ed["20"]))
        s.assume(ed["20"])

    for with_prefix in (False,True):
        prefix=(skip!=0) if with_prefix else (skip==0)
        t=machine(v35,[*ready,prefix],True)
        dest="42" if with_prefix else "49"
        t.enter("35","26",dest)
        assert t.v["%38"].obj=="dst" and t.v["%40"].obj=="dst"
        t.check("output-fields",z.And(t.v["%38"].off==20,t.v["%40"].off==24))
        t.writes(("store",ptr("dst",8),32,new),("store",ptr("dst",12),32,newcap),
                 ("store",ptr("dst",16),32,bv(0)))
        pred="35"
        if with_prefix:
            t.enter("42","35","49")
            t.writes(("clear",ptr("dst",24),4*wide(skip)))
            pred="42"
        ed=t.block("49",pred)
        t.check("cursors",z.And(t.v["%50"].off==data.off,t.v["%52"].off==end.off,
                                 t.v["%51"]==wide(n),t.v["%53"]==r,ed["55"]==(r==0)))
        assert t.v["%50"].obj=="dst" and t.v["%52"].obj=="src"
        t.writes()

    def finish(t,pred,length):
        t.enter("81",pred,"83")
        t.writes(("store",ptr("dst",20),32,length))
        t.enter("83","81","85")
        t.writes(("free","src"))
        ret=t.block("85","83")
        assert ret.obj=="dst" and t.dead=={"src"}
        t.check("returned-owner",ret.off==0)
        t.check("returned-length",z.And(z.UGE(length,1),z.ULE(length,newcap)))
        t.writes()
    t=machine(v49,[*ready,r==0],True)
    # %51 belongs to the same cut as %50 and %52.
    t.v["%51"]=wide(n)
    t.enter("55","49","81")
    t.writes(("copy",data,ptr("src",24),4*wide(n)))
    finish(t,"55",n+skip)
    t=machine(v49,[*ready,r!=0],True)
    t.enter("65","49","67")
    t.check("complement",t.v["%66"]==32-r)
    t.writes()
    for first in (True,False):
        # At a backedge %70 is the carry from the preceding word.
        at_i=ptr("src",24+4*wide(i))
        out_i=ptr("dst",24+4*(wide(skip)+wide(i)))
        cur=bv(0) if first else c
        h=(i==0) if first else z.UGT(i,0)
        t=machine(v49|{"%66":32-r,"%75":at_i,"%74":out_i,"%76":cur},
                  [*ready,r!=0,z.ULT(i,n),h,z.ULT(cur,bv(1)<<r)],True)
        ed=t.block("67","65" if first else "67")
        w=z.Select(words,i)
        full=(wide(w)<<wide(r))+wide(cur)
        carry=z.Extract(63,32,full)
        t.writes(("store",out_i,32,z.Extract(31,0,full)))
        t.check("carry-invariant",z.And(t.v["%76"]==carry,z.ULT(carry,bv(1)<<r)))
        t.check("loop-index",z.And(t.v["%75"].off==at_i.off+4,t.v["%74"].off==out_i.off+4,
                                   ed["67"]==z.ULT(i+1,n),z.UGT(i+1,i)))
        assert t.v["%75"].obj=="src" and t.v["%74"].obj=="dst"
        t.assume(ed["78"])
        t.check("last-index",i==n-1)
        t.enter("78","67","81")
        t.writes(("store",ptr("dst",24+4*(wide(skip)+wide(n))),32,carry))
        length=n+skip+z.If(carry==0,bv(0),bv(1))
        t.check("nonzero-high-word",z.Implies(carry==0,z.Extract(31,0,full)!=0))
        finish(t,"78",length)
    assert vc.visited==set(cfg),(vc.visited,set(cfg))
    return vc
