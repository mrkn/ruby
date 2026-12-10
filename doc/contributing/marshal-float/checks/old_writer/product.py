"""Cutpoint verification of the compiled schoolbook multiply, including cache squaring."""
import z3 as z
from .word_ir import IR, VCs, bv, ptr, wide


class Product(IR):
    """Prove the three no-wrap flags by unsigned monotonicity of Nat arithmetic.

    The two fresh words and incoming carry are range-checked at the IR
    operands. The exact natural bounds of these three instructions also occur
    in the kernel-checked mac_fits theorem.
    """
    def op(self,expr):
        if expr in getattr(self,"named_reads",{}):
            actual=super().op(expr)
            expected=self.named_reads[expr]
            self.check("resolved-read",actual==expected)
            return expected
        macs={
            "mul nuw i64 %93, %86": ("%93","%86","%94","mul",False),
            "add nuw nsw i64 %90, %96": ("%90","%96","%97","add",True),
            "add nuw i64 %97, %94": ("%97","%94","%98","add",False)}
        if expr not in macs:
            return super().op(expr)
        a,b,dst,op,signed=macs[expr]
        for key in (a,b):
            if key not in self.bounds:
                self.check("mac-unsigned-word",z.ULE(self.v[key],2**32-1))
                self.bounds[key]=2**32-1
        la,lb=self.bounds[a],self.bounds[b]
        self.bounds[dst]=la*lb if op=="mul" else la+lb
        assert self.bounds[dst] < 2**(63 if signed else 64)
        return self.v[a]*self.v[b] if op=="mul" else self.v[a]+self.v[b]


def prove(cfg):
    vc=VCs()
    n,m,k,l,i,j,h=z.BitVecs("long_words short_words long_class short_class row column last_nonzero",32)
    cap,scap=bv(1)<<k,bv(1)<<l
    length=n+m
    klass=k+z.If(z.UGT(length,cap),bv(1),bv(0))
    newcap=bv(1)<<klass
    srcsize=28+4*wide(cap)
    dstsize=28+4*wide(newcap)
    addr=z.BitVec("malloc_address",64)
    x,y,raw=[z.Array(name,z.BitVecSort(32),z.BitVecSort(32)) for name in ("multiplicand","multiplier","accumulated")]
    domain=[z.UGE(n,1),z.UGE(m,1),z.ULE(m,n),z.ULE(n,128),z.ULE(k,8),z.ULE(l,8),
            z.ULE(n,cap),z.ULE(m,scap),z.Select(x,n-1)!=0,z.Select(y,m-1)!=0,
            addr!=0,(addr&7)==0,z.ULE(addr,~dstsize)]
    base=ptr("dst",24)
    slot=lambda p,j:p.plus(4*wide(j))

    def machine(regs,extra=(),alias=False,allocated=True):
        sizes={"a":srcsize}
        if not alias: sizes["b"]=28+4*wide(scap)
        if allocated: sizes["dst"]=dstsize
        hyp=[n==m,k==l,x==y] if alias else []
        s=Product(cfg,vc,domain+hyp+list(extra),regs,sizes,None,{"dst":addr})
        s.bounds={}
        def get(p,w):
            assert w==32
            off=p.off
            idx=z.Extract(31,0,z.LShR(off-24,2))
            if p.obj=="dst":
                s.check("read-cleared-product",z.And(z.UGE(off,24),z.ULT(idx,length)))
                return z.Select(raw,idx)
            assert p.obj in ("a","b")
            cl,sz,ln,arr=(k,cap,n,x) if p.obj=="a" else (l,scap,m,y)
            s.check("read-initialized-input",z.Or(off==8,off==12,off==20,z.And(z.UGE(off,24),z.ULT(idx,ln))))
            return z.simplify(z.If(off==8,cl,z.If(off==12,sz,z.If(off==20,ln,z.Select(arr,idx)))))
        s.reader=get
        return s

    for swap,alias in [(False,False),(True,False),(False,True)]:
        short="a" if alias else "b"
        first,second=(short,"a") if swap else ("a",short)
        # The ordering test uses strict less-than. Equal lengths keep operand 0 long.
        extras=[z.ULT(m,n)] if swap else []
        regs={"%0":ptr(first),"%1":ptr(second)}
        t=machine(regs,extras,alias,False)
        ed=t.block("2")
        first_word=z.Select(y if swap else x,bv(0))
        t.check("first-test",ed["6"]==(first_word==0))
        t.assume(ed["6"])
        t.enter("6","2","10")  # positive one-word input cannot enter from a zero low word
        t.writes()
        t=machine(regs,extras,alias,False)
        t.enter("10","2","24")
        t.writes()
        t.enter("24","10","50")
        assert t.v["%28"].obj==short and t.v["%29"].obj=="a" and t.v["%47"].obj=="dst"
        t.check("allocate-for-both",z.And(t.v["%28"].off==0,t.v["%29"].off==0,
             t.v["%33"]==n,t.v["%35"]==m,t.v["%36"]==length,t.v["%41"]==klass,
             t.v["%42"]==newcap,t.v["%48"]==addr,z.UGE(newcap,length),z.ULE(klass,8)))
        t.writes(("alloc",dstsize))
        t.enter("50","24","59")
        t.writes(("store",ptr("dst",8),32,klass),("store",ptr("dst",12),32,newcap),
                 ("store",ptr("dst",16),32,bv(0)),("store",ptr("dst",20),32,bv(0)))
        t.check("output-range",z.And(t.v["%53"].off==20,t.v["%55"].off==24,t.v["%56"]==wide(length),
                                     t.v["%57"].off==slot(base,length).off))
        assert all(t.v[reg].obj=="dst" for reg in ("%53","%55","%57"))
        t.enter("59","50","69")
        t.writes(("clear",base,4*wide(length)))
        t.enter("69","59","79")
        assert t.v["%70"].obj==t.v["%72"].obj=="a" and t.v["%73"].obj==t.v["%75"].obj==short
        t.check("row-ranges",z.And(t.v["%70"].off==24,t.v["%72"].off==24+4*wide(n),
                                   t.v["%73"].off==24,t.v["%75"].off==24+4*wide(m)))
        t.writes()

    c=z.BitVec("row_carry",64)
    for alias in (False,True):
        short="a" if alias else "b"
        ax,by=ptr("a",24),ptr(short,24)
        for first in (False,True):
            cond=i==0 if first else z.UGT(i,0)
            t=machine({"%55":base,"%73":by,"%106":slot(base,i),"%82":slot(by,i)},
                      [cond,z.ULT(i,m)],alias)
            ed=t.block("79","69" if first else "105")
            t.check("zero-multiplier",ed["105"]==(z.Select(y,i)==0))
            t.writes()
            assert t.v["%80"].obj=="dst" and t.v["%82"].obj==short
            t.check("row-and-next-index",z.And(t.v["%80"].off==slot(base,i).off,t.v["%82"].off==slot(by,i+1).off))
            t.assume(ed["85"])
            t.enter("85","79","87")
            t.check("row-multiplier",t.v["%86"]==wide(z.Select(y,i)))
            t.writes()
        for first in (False,True):
            cin=bv(0,64) if first else c
            t=machine({"%70":ax,"%80":slot(base,i),"%91":slot(ax,j),"%101":slot(base,i+j),"%99":c,
                       "%72":slot(ax,n),"%86":wide(z.Select(y,i))},
                      [z.ULT(i,m),z.ULT(j,n),j==0 if first else z.UGT(j,0),z.ULE(cin,2**32-1)],alias)
            t.named_reads={"load i32, ptr %88, align 4": z.Select(x,j),
                           "load i32, ptr %89, align 4": z.Select(raw,i+j)}
            ed=t.block("87","85" if first else "87")
            total=(cin+wide(z.Select(raw,i+j)))+(wide(z.Select(x,j))*wide(z.Select(y,i)))
            t.writes(("store",slot(base,i+j),32,z.Extract(31,0,total)))
            t.check("mac-result",z.And(t.v["%99"]==z.LShR(total,32),z.ULE(t.v["%99"],2**32-1)))
            assert t.v["%91"].obj=="a" and t.v["%101"].obj=="dst"
            t.check("next-column",z.And(t.v["%91"].off==slot(ax,j+1).off,
                                        t.v["%101"].off==slot(base,i+j+1).off,
                                        ed["87"]==z.ULT(j+1,n),z.UGT(j+1,j)))
            t.assume(ed["103"])
            t.check("finished-row",j+1==n)
            t.enter("103","87","105")
            t.writes(("store",slot(base,i+n),32,z.Extract(63,32,total)))
        t=machine({"%80":slot(base,i),"%82":slot(by,i+1),"%75":slot(by,m)},[z.ULT(i,m)],alias)
        ed=t.block("105")
        assert t.v["%106"].obj=="dst"
        t.check("advance-row-with-or-without-stores",z.And(t.v["%106"].off==slot(base,i+1).off,
                     ed["79"]==z.ULT(i+1,m),ed["77"]==(i+1==m),z.UGT(i+1,i)))
        t.writes()
    t=machine({"%36":length})
    t.enter("77","105","108");t.writes()
    for first in (False,True):
        hyp=[z.ULT(h,length),z.UGE(j,h),z.ULT(j,length),j==length-1 if first else z.ULT(j,length-1),
             z.Select(raw,h)!=0,z.Implies(z.UGT(j,h),z.Select(raw,j)==0)]
        t=machine({"%36":length,"%57":slot(base,length),"%111":slot(base,j+1),"%115":j+1},hyp)
        ed=t.block("108","77" if first else "114")
        assert t.v["%111"].obj=="dst"
        t.check("last-nonzero",z.And(ed["117"]==(j==h),ed["114"]==z.UGT(j,h),
                                    t.v["%111"].off==slot(base,j).off,t.v["%110"]==j+1))
        t.writes()
        t.assume(ed["114"])
        t.enter("114","108","108")
        t.check("decreasing-index",t.v["%115"]==j);t.writes()
    t=machine({"%110":h+1,"%53":ptr("dst",20),"%47":ptr("dst")},[z.ULT(h,length)])
    t.enter("117","108","119")
    t.writes(("store",ptr("dst",20),32,h+1))
    ret=t.block("119","117")
    assert ret.obj=="dst" and not t.dead
    t.check("return-fresh-positive",z.And(ret.off==0,z.UGE(h+1,1),z.ULE(h+1,newcap)));t.writes()
    # Zero-product and malloc-failure returns are unreachable for the stated domain.
    assert set(cfg)-vc.visited=={"18","21"}
    return vc
