"""Verify all of the difference helper following its separately checked comparison."""
import z3 as z
from .word_ir import IR, VCs, bv, ptr, wide


def prove(cfg):
    vc=VCs()
    n,m,k,l,i,h=z.BitVecs("dominant_len other_len dominant_class other_class index last_nonzero",32)
    x,y,raw=[z.Array(a,z.BitVecSort(32),z.BitVecSort(32)) for a in ("larger","smaller","raw_subtraction")]
    cap=bv(1)<<k
    smallcap=bv(1)<<l
    size=28+4*wide(cap)
    domain=[z.UGT(n,0),z.UGT(m,0),z.ULE(m,n),z.ULE(n,128),z.ULE(k,8),z.ULE(l,8),
            z.ULE(n,cap),z.ULE(m,smallcap)]
    fields={"larger":(k,n,x),"smaller":(l,m,y)}
    src=ptr("larger",24)
    rhs=ptr("smaller",24)
    out=ptr("dst",24)

    def word(p,j):
        return p.plus(4*wide(j))

    def machine(regs, assumptions=(), allocated=True):
        sizes={"larger":size,"smaller":28+4*wide(smallcap)}
        if allocated: sizes["dst"]=size
        s=IR(cfg,vc,domain+list(assumptions),regs,sizes,None)
        def load(p,w):
            assert w==32
            idx=z.Extract(31,0,z.LShR(p.off-24,2))
            if p.obj=="dst":
                s.check("trim-read-in-written-array",z.And(z.UGE(p.off,24),z.ULT(idx,n)))
                return z.Select(raw,idx)
            cls,length,arr=fields[p.obj]
            s.check("initialized-operand",z.Or(p.off==8,p.off==20,z.And(z.UGE(p.off,24),z.ULT(idx,length))))
            return z.simplify(z.If(p.off==8,cls,z.If(p.off==20,length,z.Select(arr,idx))))
        s.reader=load
        return s

    t=machine({},allocated=False)
    t.enter("28","26","31")
    t.writes(("alloc",bv(32,64)))
    t.enter("31","28","108")
    t.writes(("store",ptr("dst",8),32,bv(0)),("store",ptr("dst",12),32,bv(1)),
             ("store",ptr("dst",16),32,bv(0)),("store",ptr("dst",20),32,bv(1)),
             ("store",out,32,bv(0)))
    ret=t.block("108","31")
    assert ret.obj=="dst"
    t.check("zero-base",ret.off==0)
    t.writes()

    order=z.BitVec("nonzero_order",32)
    for negative in (False,True):
        left,right=(("smaller","larger") if negative else ("larger","smaller"))
        for pred in ("2","23"):
            t=machine({"%0":ptr(left),"%1":ptr(right),"%7":order,"%25":order},
                      [order<0 if negative else order>0],False)
            t.enter("34",pred,"47")
            t.writes(("alloc",size))
            assert t.v["%37"].obj=="larger" and t.v["%45"].obj=="dst"
            t.enter("47","34","63")
            assert t.v["%48"].obj=="smaller"
            t.writes(("store",ptr("dst",8),32,k),("store",ptr("dst",12),32,cap),
                     ("store",ptr("dst",20),32,bv(0)),("store",ptr("dst",16),32,bv(int(negative))))
            for reg,p in (("%52",ptr("dst",20)),("%56",src),("%59",rhs),("%61",word(rhs,m)),("%62",out)):
                assert t.v[reg].obj==p.obj
                t.check("initialized-cursor",t.v[reg].off==p.off)
            t.check("operand-lengths",z.And(t.v["%55"]==n,t.v["%58"]==m))

    b=z.BitVec("borrow",64)
    for suffix in (False,True):
        for first in (False,True):
            if suffix:
                lab="85"
                pred="81" if first else "85"
                incoming={"%77":b,"%94":b,"%68":word(src,i),"%89":word(src,i),
                          "%79":word(out,i),"%96":word(out,i),"%83":word(src,n)}
                hyp=[i==m if first else z.UGT(i,m),z.ULT(i,n),z.ULE(b,1)]
                borrow=b
                other=bv(0)
                more="85"
                last="98"
            else:
                lab="63"
                pred="47" if first else "63"
                incoming={"%56":src,"%59":rhs,"%62":out,"%68":word(src,i),"%71":word(rhs,i),
                          "%79":word(out,i),"%77":b,"%61":word(rhs,m)}
                hyp=[i==0 if first else z.UGT(i,0),z.ULT(i,m),z.ULE(b,1)]
                borrow=bv(0,64) if first else b
                other=z.Select(y,i)
                more="63"
                last="81"
            t=machine(incoming,hyp)
            ed=t.block(lab,pred)
            a=wide(z.Select(x,i))
            sub=wide(other)+borrow
            t.writes(("store",word(out,i),32,z.Extract(31,0,a-sub)))
            nr,ns,nd=("%94","%89","%96") if suffix else ("%77","%68","%79")
            t.check("one-radix-subtraction",z.And(t.v[nr]==z.If(z.ULT(a,sub),bv(1,64),bv(0,64)),
                                                 z.ULE(t.v[nr],1)))
            assert t.v[ns].obj=="larger" and t.v[nd].obj=="dst"
            t.check("next-read-write",z.And(t.v[ns].off==word(src,i+1).off,t.v[nd].off==word(out,i+1).off))
            limit=n if suffix else m
            t.check("termination",z.And(ed[more]==z.ULT(i+1,limit),ed[last]==(i+1==limit),z.UGT(i+1,i)))
            if not suffix:
                assert t.v["%71"].obj=="smaller"
                t.check("subtrahend-cursor",t.v["%71"].off==word(rhs,i+1).off)

    t=machine({"%55":n,"%56":src,"%68":word(src,m)})
    ed=t.block("81","63")
    assert t.v["%83"].obj=="larger"
    t.check("suffix-iff-needed",z.And(t.v["%83"].off==word(src,n).off,ed["85"]==z.ULT(m,n)))
    t.writes()
    for pred in ("81","85"):
        t=machine({"%79":word(out,n),"%96":word(out,n)})
        t.enter("98",pred,"100")
        assert t.v["%99"].obj=="dst"
        t.check("trim-start",t.v["%99"].off==word(out,n).off)
        t.writes()

    for first in (False,True):
        hyp=[z.ULT(h,n),z.UGE(i,h),z.ULT(i,n),i==n-1 if first else z.ULT(i,n-1),
             z.Select(raw,h)!=0,z.Implies(z.UGT(i,h),z.Select(raw,i)==0)]
        t=machine({"%55":n,"%99":word(out,n),"%106":i+1,"%103":word(out,i+1)},hyp)
        ed=t.block("100","98" if first else "100")
        t.check("highest-nonzero",z.And(ed["107"]==(i==h),ed["100"]==z.UGT(i,h),
            t.v["%101"]==i+1,t.v["%106"]==i,t.v["%103"].off==word(out,i).off))
        assert t.v["%103"].obj=="dst"
        t.writes()
    t=machine({"%45":ptr("dst"),"%52":ptr("dst",20),"%101":h+1},[z.ULT(h,n)])
    t.enter("107","100","108")
    t.writes(("store",ptr("dst",20),32,h+1))
    ret=t.block("108","107")
    assert ret.obj=="dst"
    t.check("normalized-owner",z.And(ret.off==0,z.UGT(h+1,0),z.ULE(h+1,cap)))
    t.writes()
    # The rest is precisely the region in the SAW difference_order contracts.
    assert set(cfg)-vc.visited=={"2","9","15","23","26"}
    return vc
