"""Physical contract for multadd with all multipliers used by mode zero and its cache."""
import z3 as z
from .word_ir import IR, VCs, bv, ptr, wide


def prove(cfg):
    vc=VCs()
    n,k,i=z.BitVecs("active_words capacity_class limb",32)
    cap=bv(1)<<k
    size=28+4*wide(cap)
    data=ptr("src",24)
    words=z.Array("input_limbs",z.BitVecSort(32),z.BitVecSort(32))
    used=z.If(n==0,bv(1),n)
    domain=[z.ULE(n,128),z.ULE(k,8),z.ULE(n,cap),
            z.Implies(n==0,z.Select(words,bv(0))==0)]
    def machine(regs,extra=()):
        s=IR(cfg,vc,domain+list(extra),regs,{"src":size},None)
        def get(p,w):
            assert p.obj=="src" and w==32
            index=z.Extract(31,0,z.LShR(p.off-24,2))
            s.check("initialized-word",z.Or(p.off==8,p.off==12,p.off==20,
                                          z.And(z.UGE(p.off,24),z.ULT(index,used))))
            return z.simplify(z.If(p.off==8,k,z.If(p.off==12,cap,z.If(p.off==20,n,z.Select(words,index)))))
        s.reader=get
        return s

    for multiplier in (5,10,25,125):
        m=bv(multiplier)
        s=machine({"%0":ptr("src"),"%1":m,"%2":bv(0)})
        s.enter("3",None,"10")
        assert s.v["%4"].obj==s.v["%6"].obj=="src"
        s.check("entry",z.And(s.v["%4"].off==20,s.v["%5"]==n,s.v["%6"].off==24,s.v["%7"]==0,
                             s.v["%8"]==multiplier,s.v["%9"]==used))
        s.writes()
        cin=z.BitVec("carry_in",64)
        for first in (False,True):
            c=bv(0,64) if first else cin
            s=machine({"%6":data,"%7":bv(0,64),"%8":wide(m),"%9":used,"%20":data.plus(4*wide(i)),
                       "%18":cin,"%21":i},[i==0 if first else z.UGT(i,0),z.ULT(i,used),z.ULT(c,multiplier)])
            ed=s.block("10","3" if first else "10")
            total=wide(z.Select(words,i))*multiplier+c
            s.writes(("store",data.plus(4*wide(i)),32,z.Extract(31,0,total)))
            s.check("word-and-carry",z.And(s.v["%17"]==total,s.v["%18"]==z.LShR(total,32),
                                         z.ULT(s.v["%18"],multiplier)))
            assert s.v["%20"].obj=="src"
            s.check("index",z.And(s.v["%20"].off==data.plus(4*wide(i+1)).off,
                                 s.v["%21"]==i+1,ed["23"]==(i+1==used),z.UGT(i+1,i)))
            s.check("empty-sentinel",z.Implies(n==0,z.And(total==0,c==0)))

    last=z.BitVec("last_accumulator",64)
    carry=z.LShR(last,32)
    regs={"%0":ptr("src"),"%4":ptr("src",20),"%5":n,"%17":last,"%18":carry}
    s=machine(regs)
    ed=s.block("23","10")
    s.check("append-iff-carry",ed["25"]==(carry!=0));s.writes()
    ret=s.block("61","23")
    assert ret.obj=="src"
    s.check("same-owner-no-carry",ret.off==0);s.writes()
    for grow in (False,True):
        hyp=[n==cap if grow else z.ULT(n,cap),carry!=0,z.UGE(n,1)]
        s=machine(regs,hyp)
        s.enter("25","23","29" if grow else "53")
        s.writes()
        obj="dst" if grow else "src"
        if grow:
            s.enter("29","25","41")
            nextcap=cap+cap
            s.check("resized-class",z.And(s.v["%32"]==k+1,s.v["%33"]==nextcap,z.ULE(k+1,8)))
            s.writes(("alloc",28+4*wide(nextcap)))
            s.enter("41","29","50")
            s.writes(("store",ptr("dst",8),32,k+1),("store",ptr("dst",12),32,nextcap),
                     ("store",ptr("dst",16),32,bv(0)),("store",ptr("dst",20),32,bv(0)))
            s.enter("50","41","52")
            s.writes(("copy",ptr("dst",16),ptr("src",16),8+4*wide(n)))
            s.enter("52","50","53")
            s.writes(("free","src"))
        s.enter("53","52" if grow else "25","61")
        s.writes(("store",ptr(obj,24+4*wide(n)),32,z.Extract(63,32,last)),
                 ("store",ptr(obj,20),32,n+1))
        ret=s.block("61","53")
        assert ret.obj==obj and s.dead==({"src"} if grow else set())
        s.check("returned-live-owner",ret.off==0);s.writes()
    assert set(cfg)-vc.visited=={"40"} # malloc failure only
    return vc
