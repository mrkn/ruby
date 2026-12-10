"""Compose the mode-zero initialization directly on the pinned ruby_dtoa LLVM CFG."""
import copy
from dataclasses import dataclass
from itertools import product
import re

import z3 as z
from ir_common import blocks, function
from .comparisons import sections
from .digit import possible, phis
from .word_ir import IR, VCs, bv, ptr, wide


raw,w,t,k=z.BitVecs("biased_exponent width trailing decade_after_table",32)
frac=z.BitVec("fraction",52)
bits=z.Concat(bv(0,1),z.Extract(10,0,raw),frac)
fields=[z.ULE(raw,2046),z.UGE(w,1),z.ULE(w,53),z.ULT(t,w),
        z.If(raw==0,z.ULE(w,52),w==53),k>=-324,k<=309]
e=z.If(raw==0,bv(-1074),raw-1075)
be=e+t
bf=z.If(k<0,-k,bv(0))
sf=z.If(k<0,bv(0),k)
bp=z.If(be<0,bv(0),be)+bf
sp=z.If(be<0,-be,bv(0))+sf
grow=t+1
common=z.If(z.ULT(bp,sp+grow),bp,sp+grow)
msbase=bp-common
nsbase=bp+grow-common
dsbase=sp+grow-common
asym=z.If(z.And(z.UGT(raw,1),frac==0),bv(1),bv(0))
h=z.BitVec("significant_bits_of_top_word",32)
high=z.If(sf==0,bv(1),h)
align=(28-high-(dsbase+asym))&31
ms=msbase+align
ns=nsbase+align+asym
ds=dsbase+align+asym
delayed,less=z.Bools("delayed_correction numerator_below_denominator")
adjust=z.And(delayed,less)
inc=z.If(adjust,bv(1),bv(0))


@dataclass(frozen=True)
class Factors:
    """An owned positive magnitude represents u^odd * 2^twos * 5^fives."""
    odd: int
    twos: object
    fives: object

    def shift(self,count):return Factors(self.odd,self.twos+count,self.fives)
    def times_ten(self):return Factors(self.odd,self.twos+1,self.fives+1)


ONE=Factors(0,bv(0),bv(0))
ODD=Factors(1,bv(0),bv(0))


class Init(IR):
    def fresh(self,name,number,size=None):
        assert name not in self.sizes and name not in self.dead
        self.sizes[name]=size if size is not None else bv(32,64)
        if number is not None:self.heap[name]=number
        return ptr(name)

    def factor(self,p):
        assert p.obj not in self.dead and p.obj in self.heap
        self.check("numerical-operand-start",p.off==0)
        f=self.heap[p.obj]
        assert f.odd in (0,1)
        self.check("factor-width-contract",z.And(z.ULE(f.twos,2048),z.ULE(f.fives,325)))
        return f

    def expect(self,p,ref):
        q=self.factor(p)
        self.check("factorized-value",z.And(q.odd==ref.odd,q.twos==ref.twos,q.fives==ref.fives))

    def consume(self,p):
        assert p.obj in self.sizes and p.obj not in self.dead
        self.dead.add(p.obj)

    def check_live(self,*ps):
        names=[p.obj for p in ps]
        assert len(names)==len(set(names))
        assert set(self.sizes)-self.dead==set(names)
        self.check("live-allocation-bases",z.And(*[p.off==0 for p in ps]))

    def op(self,expr):
        if expr=="xor i32 %90, -1":return ~self.v["%90"]
        if expr=="tail call i32 @llvm.umin.i32(i32 %129, i32 %501)":
            a,b=self.v["%129"],self.v["%501"];return z.If(z.ULE(a,b),a,b)
        if expr=="xor i1 %547, true":return z.Not(self.v["%547"])
        if expr=="tail call dereferenceable_or_null(36) ptr @malloc(i64 noundef 36) #25":
            p=self.fresh("one-"+self.label,None,bv(36,64))
            self.events.append(("alloc",bv(36,64)));return p
        m=re.fullmatch(r"tail call fastcc ptr @pow5mult\(ptr noundef(?: nonnull)? (%\d+), i32 noundef (%\d+)\)",expr)
        if m:
            p,ex=self.v[m[1]],self.v[m[2]]
            self.expect(p,ONE);self.check("cache-exponent",z.And(z.UGE(ex,1),z.ULE(ex,325)))
            value=Factors(0,bv(0),ex)
            self.events.append(("pow5",p.obj,ex))
            if self.replaced:
                self.consume(p)
                return self.fresh("pow-"+self.label,value)
            self.heap[p.obj]=value;return p
        if expr=="tail call fastcc ptr @mult(ptr noundef nonnull %517, ptr noundef nonnull %53)":
            p,q=self.v["%517"],self.v["%53"]
            a,b=self.factor(p),self.factor(q)
            assert p.obj!=q.obj and a.odd+b.odd<=1
            self.events.append(("multiply",p.obj,q.obj))
            return self.fresh("product",Factors(a.odd+b.odd,a.twos+b.twos,a.fives+b.fives))
        m=re.fullmatch(r"tail call fastcc ptr @lshift\(ptr noundef(?: nonnull)? (%\d+), i32 noundef (%\d+|1)\)",expr)
        if m:
            p=self.v[m[1]];n=self.arg(m[2],32)
            a=self.factor(p);self.check("shift-domain",z.And(z.UGE(n,1),z.ULE(n,2048)))
            self.events.append(("shift",p.obj,n))
            self.consume(p)
            return self.fresh("shift-"+self.label,a.shift(n))
        m=re.fullmatch(r"tail call fastcc ptr @multadd\(ptr noundef (%\d+), i32 noundef 10, i32 noundef 0\)",expr)
        if m:
            p=self.v[m[1]];a=self.factor(p).times_ten()
            self.events.append(("ten",p.obj))
            if self.growing[self.label]:
                self.consume(p);return self.fresh("ten-"+self.label,a)
            self.heap[p.obj]=a;return p
        if expr=="tail call fastcc i32 @hi0bits(i32 noundef %560)":
            self.check("highest-word-input",self.v["%560"]==self.top)
            return 32-h
        if expr=="tail call fastcc ptr @Balloc(i32 noundef %695)":
            self.check("same-allocation-class",self.v["%695"]==self.cls)
            self.events.append(("allocate-clone",self.cls))
            return self.fresh("clone",None,28+4*wide(bv(1)<<self.cls))
        return super().op(expr)


def new(cfg,vc,regs,values,extra=(),sizes=None):
    s=Init(cfg,vc,fields+[z.UGE(h,1),z.ULE(h,32)]+list(extra),regs,
           sizes or {name:bv(32,64) for name in values},None)
    s.heap=dict(values)
    return s


def dup(s):
    t=copy.copy(s)
    t.v,t.sizes,t.heap,t.dead,t.domain,t.events=s.v.copy(),s.sizes.copy(),s.heap.copy(),s.dead.copy(),s.domain.copy(),s.events.copy()
    return t


def slice_block(cfg,label,ops,dest="cut"):
    return cfg|{label:[*ops,"br label %"+dest]}


def successors(s,label,pred):
    edges=s.block(label,pred)
    for dst,guard in edges.items():
        if possible(s,guard):
            sub=dup(s);sub.assume(guard);yield dst,sub


def one_fields(s,p):
    s.writes(("store",p.plus(24),32,bv(1)),("store",p.plus(8),32,bv(1)),
             ("store",p.plus(12),32,bv(2)),("store",p.plus(16),32,bv(0)),("store",p.plus(20),32,bv(1)))
    s.heap[p.obj]=ONE


def entry(cfg,vc):
    # Mode-zero dispatch. Distinct switch cases may have duplicate predecessors.
    assert cfg["127"][-1].startswith("switch i32 %136, label %152 [ i32 0, label %153 ")
    c=slice_block(cfg,"127",cfg["127"][:-1])
    assert cfg["112"][0]=="%113 = phi i32 [ %103, %105 ], [ %103, %89 ], [ %111, %110 ]"
    c["112"]=cfg["112"][1:]
    s=new(c,vc,{"%7":ptr("bits"),"%90":e+w-1,"%113":k,"%1":bv(0)},{"bits":None},sizes={"bits":bv(4,64)})
    def load_width(p,width):
        assert width==32 and p.obj=="bits"
        s.check("d2b-width-address",p.off==0)
        return w-t
    s.reader=load_width
    for lab,branch in successors(s,"112",None):
        assert lab in ("122","124")
        branch.enter(lab,"112","127");branch.enter("127",lab,"cut")
        regs=branch.v
        branch.check("exponents-from-normalized-input",z.And(regs["%128"]==bf,regs["%129"]==bp,
                     regs["%130"]==sp,regs["%131"]==sf,regs["%114"]==w-t))
        branch.check("mode-zero",z.And(regs["%134"],regs["%136"]==0))
        branch.writes()
    assert cfg["153"][:5]==[
        "%154 = phi i32 [ %140, %138 ], [ %151, %148 ], [ 18, %127 ], [ 18, %127 ]",
        "%155 = phi i32 [ %140, %138 ], [ %149, %148 ], [ -1, %127 ], [ -1, %127 ]",
        "%156 = phi i32 [ %140, %138 ], [ %150, %148 ], [ -1, %127 ], [ -1, %127 ]",
        "%157 = phi i32 [ %139, %138 ], [ %143, %148 ], [ 1, %127 ], [ 1, %127 ]",
        "%158 = phi i32 [ %140, %138 ], [ %2, %148 ], [ 0, %127 ], [ 0, %127 ]"]
    s=IR(cfg,vc,[],{}, {},None,{"dst":z.BitVec("buffer_base",64)})
    s.enter("153","127","165");s.writes(("alloc",bv(19,64)))
    s.v["%134"]=z.BoolVal(True)
    s.enter("165","153","354")
    assert cfg["354"][0]=="%355 = load i32, ptr %8, align 4"
    s.cfg=slice_block(cfg,"354",cfg["354"][1:-1])
    s.v.update({"%355":be,"%113":k})
    s.enter("354","165","cut")
    s.check("mode-zero-small",s.v["%358"]==z.And(be>=0,k<15))
    assert cfg["354"][-1]=="br i1 %358, label %364, label %483"
    assert s.v["%161"].obj=="dst"
    s.check("buffer-and-mode",z.And(s.v["%161"].off==0,s.v["%155"]==-1,s.v["%156"]==-1,s.v["%157"]==1))

    c=slice_block(cfg,"510",phis(cfg["510"]))
    regs={"%157":bv(1),"%355":be,"%114":w-t,"%58":raw==0,"%129":bp,"%130":sp}
    s=new(c,vc,regs,{"odd":ODD,"buf":None},sizes={"odd":bv(36,64),"buf":bv(19,64)})
    s.enter("483","354","485");s.enter("485","483","488")
    s.writes(("alloc",bv(36,64)));p=s.v["%486"]
    s.enter("488","485","496");one_fields(s,p)
    s.check("grow",z.And(s.v["%491"]==grow,s.v["%492"]==sp+grow,s.v["%493"]==bp+grow))
    for dst,t0 in successors(s,"496","488"):
        if dst=="505":
            t0.enter("505","496","510");pred="505"
        else:assert dst=="510";pred="496"
        t0.enter("510",pred,"cut")
        assert t0.v["%499"].obj==p.obj
        t0.check("cancellation",z.And(z.Not(t0.v["%497"]),z.Not(t0.v["%498"]),t0.v["%499"].off==0,
                 t0.v["%511"]==msbase,t0.v["%512"]==nsbase,t0.v["%513"]==dsbase))
        t0.check_live(ptr("odd"),p,ptr("buf"));t0.expect(p,ONE);t0.writes()


def powers(cfg,vc):
    # The three real size phis in block 510 have just been discharged.
    c=slice_block(cfg,"537",phis(cfg["537"]))
    c["510"]=cfg["510"][len(phis(cfg["510"])):]
    for kind in ("none","numerator","denominator"):
        side={"none":k==0,"numerator":k<0,"denominator":k>0}[kind]
        for replaced in ((False,) if kind=="none" else (False,True)):
            s=new(c,vc,{"%128":bf,"%131":sf,"%497":z.BoolVal(False),"%499":ptr("lo"),"%53":ptr("odd")},
                  {"odd":ODD,"lo":ONE,"buf":None},[side])
            s.replaced=replaced
            if kind=="numerator":
                s.enter("510",None,"515");s.enter("515","510","516")
                s.enter("516","515","519");s.writes(("pow5","lo",bf))
                power=s.v["%517"]
                s.enter("519","516","525")
                s.writes(("multiply",power.obj,"odd"),("free","odd"));pred="519"
            else:s.enter("510",None,"525");pred="510"
            s.enter("525",pred,"530");s.writes(("alloc",bv(36,64)))
            s.enter("530","525","534" if kind=="denominator" else "537")
            one_fields(s,s.v["%528"])
            if kind=="denominator":
                s.enter("534","530","537");s.writes(("pow5",s.v["%528"].obj,sf));pred="534"
            else:pred="530"
            s.enter("537",pred,"cut")
            b,l,ds_=[s.v[t] for t in ("%526","%527","%538")]
            s.check_live(b,l,ds_,ptr("buf"))
            s.expect(b,Factors(1,bv(0),bf));s.expect(l,Factors(0,bv(0),bf));s.expect(ds_,Factors(0,bv(0),sf))
            s.writes()


def scales(cfg,vc):
    c=slice_block(cfg,"583",phis(cfg["583"]))
    c["537"]=cfg["537"][len(phis(cfg["537"])):]
    n,cap,top=z.BitVecs("denom_words capacity top",32)
    s=new(c,vc,{"%538":ptr("s"),"%136":bv(0),"%497":z.BoolVal(False),"%13":bits,
        "%18":z.Extract(63,32,bits),"%511":msbase,"%512":nsbase,"%513":dsbase,"%131":sf},
        {"s":Factors(0,bv(0),sf)},[z.UGE(n,1),z.ULE(n,128),z.ULE(cap,256),z.UGE(cap,n),top!=0],
        {"s":28+4*wide(cap)})
    s.top=top
    def go(t0,label,pred):
        def read(p,w):
            assert p.obj=="s" and w==32
            if z.is_true(z.simplify(p.off==20)):return n
            t0.check("cache-top-address",p.off==24+4*wide(n-1));return top
        t0.reader=read
        for dst,next_s in successors(t0,label,pred):
            if dst=="cut":
                next_s.check("three-shifts",z.And(next_s.v["%584"]==ms,next_s.v["%585"]==ns,next_s.v["%586"]==ds,
                       next_s.v["%549"]==asym,next_s.v["%547"]==(asym==0),
                       next_s.v["%541"]==z.Extract(31,0,bits),next_s.v["%564"]==high))
                next_s.writes()
            else:go(next_s,dst,label)
    go(s,"537",None)
    vc.prove(s.domain,"all-initial-helper-ranges",z.And(z.ULE(align,31),z.ULE(ns+1,2048),z.ULE(ds,2048),
                z.ULE(ms+1+asym,2048),z.ULE(bf+1,325),z.ULE(sf,325),z.ULE(asym,1)))
    vc.prove(s.domain,"natural-alignment",
             align==(60-z.URem(high+(dsbase+asym),bv(32)))%32)
    # Recompute the unsigned factor counts at twice the LLVM width. Sign
    # extension is used only for signed exponents. With finite binary64 these
    # intermediate 64-bit integer counts are all far below 2^63.
    zero=bv(0,64)
    ee=z.If(raw==0,bv(-1074,64),wide(raw)-1075)
    kk=z.SignExt(32,k)
    be64=ee+wide(t)
    b5=z.If(kk<0,-kk,zero)
    s5=z.If(kk<0,zero,kk)
    p=z.If(be64<0,zero,be64)+b5
    den=z.If(be64<0,-be64,zero)+s5
    extra=wide(t)+1
    cancel=z.If(p<den+extra,p,den+extra)
    sy=z.If(z.And(z.UGT(raw,1),frac==0),bv(1,64),zero)
    adjust64=z.URem(60-z.URem(wide(high)+den+extra-cancel+sy,bv(32,64)),bv(32,64))
    vc.prove(s.domain,"exact-signed-exponents",z.And(z.SignExt(32,e)==ee,z.SignExt(32,be)==be64))
    for name,word,natural in (("b5",bf,b5),("s5",sf,s5),("b2",bp,p),("s2",sp,den),
             ("grow",grow,extra),("common",common,cancel),("alignment",align,adjust64),
             ("lo-shift",ms,p-cancel+adjust64),("b-shift",ns,p+extra-cancel+adjust64+sy),
             ("s-shift",ds,den+extra-cancel+adjust64+sy)):
        vc.prove(s.domain,"natural-"+name,z.And(wide(word)==natural,natural>=0,natural<=2048))


def shifts(cfg,vc):
    c=slice_block(cfg,"597",phis(cfg["597"]))
    c["583"]=cfg["583"][len(phis(cfg["583"])):]
    s=new(c,vc,{"%585":ns,"%586":ds,"%526":ptr("b"),"%538":ptr("s")},
          {"b":Factors(1,bv(0),bf),"s":Factors(0,bv(0),sf),"lo":Factors(0,bv(0),bf),"buf":None})
    def go(t0,lab,pred):
        for dst,ss in successors(t0,lab,pred):
            if lab=="588":ss.writes(("shift","b",ns))
            if lab=="594":ss.writes(("shift","s",ds))
            if dst=="cut":
                b,s0=ss.v["%592"],ss.v["%598"]
                ss.expect(b,Factors(1,ns,bf));ss.expect(s0,Factors(0,ds,sf))
                ss.check_live(b,s0,ptr("lo"),ptr("buf"));ss.writes()
            else:go(ss,dst,lab)
    go(s,"583",None)


def correction(cfg,vc,cmp):
    c=cfg.copy();c["597"]=cfg["597"][len(phis(cfg["597"])):]
    assert c["597"]==["br i1 %104, label %599, label %634"]
    false_preds=set();true_preds=set()
    for lab,ops in cmp["decade"][1].items():
        if ops[-1].startswith("br "):
            if "%634" in ops[-1]:false_preds.add(lab)
            if "%626" in ops[-1]:true_preds.add(lab)
    assert false_preds=={"619","621","623"} and true_preds=={"619","623"}
    c["634"]=phis(cfg["634"])+["br label %cut"]
    for pred in ["597",*sorted(false_preds|true_preds)]:
        for adjust_it in ([False] if pred in ("597","621") else [False,True]):
            for growB,growL in (product((False,True),repeat=2) if adjust_it else [(False,False)]):
                if not adjust_it and pred not in false_preds|{"597"}:continue
                if adjust_it and pred not in true_preds:continue
                s=new(c,vc,{"%104":delayed,"%113":k,"%592":ptr("b"),"%527":ptr("lo"),"%598":ptr("s"),
                            "%497":z.BoolVal(False),"%155":bv(-1),"%156":bv(-1)},
                     {"b":Factors(1,ns,bf),"lo":Factors(0,bv(0),bf),"s":Factors(0,ds,sf),"buf":None},
                     [z.Not(delayed) if pred=="597" else delayed,
                      z.BoolVal(True) if pred=="597" else (less if adjust_it else z.Not(less))])
                s.growing={"626":growB,"631":growL}
                s.enter("597",None,"634" if pred=="597" else "599")
                # The exact cut certified by the decade comparison returns 1
                # precisely when it branches to 626. Preserve its predecessor.
                if adjust_it:
                    s.enter("626",pred,"630");s.writes(("ten","b"))
                    s.enter("630","626","631");s.enter("631","630","634");s.writes(("ten","lo"))
                s.enter("634","631" if adjust_it else pred,"cut")
                b,l=s.v["%635"],s.v["%636"]
                s.expect(b,Factors(1,ns+inc,bf+inc));s.expect(l,Factors(0,inc,bf+inc))
                s.check("adjusted-decade",z.And(s.v["%638"]==k-inc,s.v["%637"]==-1))
                s.check_live(b,l,ptr("s"),ptr("buf"));s.writes()


def first_header(cfg,vc):
    c=cfg.copy()
    c["634"]=cfg["634"][len(phis(cfg["634"])):]
    assert c["640"]==["switch i32 %136, label %683 [ i32 5, label %641 i32 3, label %641 ]"]
    c["715"]=phis(cfg["715"])+["br label %cut"]
    n,cls=z.BitVecs("margin_words margin_class",32)
    cap=bv(1)<<cls
    regs={"%635":ptr("b"),"%636":ptr("lo"),"%637":bv(-1),"%638":k-inc,"%497":z.BoolVal(False),
          "%547":asym==0,"%584":ms,"%136":bv(0),"%161":ptr("buf"),"%541":z.Extract(31,0,bits)}
    vals={"b":Factors(1,ns+inc,bf+inc),"lo":Factors(0,inc,bf+inc),"s":Factors(0,ds,sf),"buf":None}
    s=new(c,vc,regs,vals,[z.UGE(n,1),z.ULE(n,128),z.ULE(cls,8),z.ULE(n,cap)])
    s.cls=cls
    s.enter("634",None,"640");s.check("default-switch",s.v["%136"]==0)
    s.enter("683","640","686")
    for dst,t0 in successors(s,"686","683"):
        if dst=="688":
            t0.enter("688","686","691");t0.writes(("shift","lo",ms));pred="688"
        else:assert dst=="691";pred="686"
        for target,q in successors(t0,"691",pred):
            lo=q.v["%692"]
            q.expect(lo,Factors(0,inc+ms,bf+inc))
            if target=="693":
                q.sizes[lo.obj]=28+4*wide(cap)
                def read(p,w):
                    assert p.obj==lo.obj and w==32
                    return {8:cls,20:n}[z.simplify(p.off).as_long()]
                q.reader=read
                q.enter("693","691","698");q.writes(("allocate-clone",cls))
                q.enter("698","693","705");q.enter("705","698","708")
                q.writes(("copy",ptr("clone",16),lo.plus(16),8+4*wide(n)))
                # The copied range contains precisely sign, wds, and every
                # live limb. Balloc has already installed k and maxwds.
                q.heap["clone"]=q.factor(lo)
                q.enter("708","705","711");q.writes(("shift","clone",bv(1)));origin="708"
            else:assert target=="711";origin="691"
            q.enter("711",origin,"715");q.enter("715","711","cut")
            b,ll,hi_,buf=[q.v[x] for x in ("%716","%717","%718","%720")]
            q.expect(b,vals["b"]);q.expect(ll,Factors(0,ms+inc,bf+inc))
            q.expect(hi_,Factors(0,ms+inc+asym,bf+inc));q.expect(ptr("s"),vals["s"])
            assert buf.obj=="buf"
            q.check("first-index-cursor-parity",z.And(q.v["%719"]==1,buf.off==0,q.v["%713"],
                    q.v["%714"]==(z.Extract(31,0,bits)&1),(ll.obj==hi_.obj)==(asym==0)))
            q.check_live(b,ll,ptr("s"),buf,*([hi_] if target=="693" else []));q.writes()


def check(ir):
    cfg=blocks(function(ir,"ruby_dtoa")[1],"6");vc=VCs()
    entry(cfg,vc);powers(cfg,vc);scales(cfg,vc);shifts(cfg,vc)
    correction(cfg,vc,sections(ir));first_header(cfg,vc)
    return vc
