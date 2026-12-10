"""Bind the actual mode-zero decisions, last-byte writes and backedge to the word contracts."""
import copy
from itertools import product
import re

import z3 as z
from ir_common import blocks, function
from .comparisons import sections
from .word_ir import IR, VCs, bv, ptr, wide


def clone(s):
    t=copy.copy(s)
    t.v,t.sizes,t.domain=s.v.copy(),s.sizes.copy(),s.domain.copy()
    t.events,t.dead=s.events.copy(),s.dead.copy()
    return t


def possible(s,guard):
    checker=z.Solver()
    checker.set(timeout=10000)
    checker.add(*s.domain,guard)
    result=checker.check()
    assert result!=z.unknown,checker.reason_unknown()
    return result==z.sat


def phis(ops):
    i=0
    while " = phi " in ops[i]:
        i+=1
    return ops[:i]


class Caller(IR):
    def op(self,expr):
        if expr=="tail call fastcc ptr @lshift(ptr noundef nonnull %716, i32 noundef 1)":
            arg=self.v["%716"]
            assert arg.obj=="b"
            self.check("shift-positive",z.And(arg.off==0,z.Not(self.zero)))
            assert "b" not in self.dead
            self.dead.add("b")
            self.sizes["doubled"]=bv(32,64)
            self.events.append(("double","b","doubled"))
            return ptr("doubled")
        if expr.startswith("tail call fastcc ptr @multadd("):
            # The caller supplies precisely these operands, in the exact order.
            import re
            m=re.fullmatch(r"tail call fastcc ptr @multadd\(ptr noundef (%\w+), i32 noundef 10, i32 noundef 0\)",expr)
            assert m,expr
            p=self.v[m[1]]
            assert p.obj in self.grow and p.obj in self.sizes and p.obj not in self.dead
            self.check("multiply-base",p.off==0)
            name=p.obj
            new=name+"-new" if self.grow[name] else name
            if new!=name:
                assert new not in self.sizes
                self.dead.add(name)
                self.sizes[new]=bv(32,64)
            self.events.append(("ten",name,new))
            return ptr(new)
        return super().op(expr)


def check(ir, selector_shared=False):
    full=blocks(function(ir,"ruby_dtoa")[1],"6")
    cmp=sections(ir)
    cfg={k:v.copy() for k,v in full.items()}
    assert cfg["781"][0]==cmp["upper"][1]["781"][0]
    cfg["781"]=cfg["781"][1:] # %782 is the tested exit phi of the upper comparison.
    assert cfg["715"][5].startswith("%721 = tail call fastcc i32 @quorem(")
    cfg["715"]=phis(cfg["715"])+["br label %again"]
    cfg["945"]=phis(cfg["945"])+["br label %carry_entry"]
    # The decimal carry proof keeps the last two PHIs of block 1019.
    # Carry the four live allocations across *every* edge into the same block.
    carry_exits={lab for lab,ops in full.items() if 945<=int(lab)<=1012 and
                 "1019" in re.findall(r"label %(\d+)",ops[-1])}
    assert carry_exits=={"993","1005","1012"}
    cfg["1042"]=["br label %frame_tail"] # The old_return SAW contract starts here.
    assert full["711"][-3:]==["%713 = icmp ne i32 %136, 1","%714 = and i32 %541, 1","br label %715"]
    assert full["537"][3]=="%541 = trunc i64 %13 to i32"
    assert all(full["153"][j].endswith("[ -1, %127 ], [ -1, %127 ]") for j in (1,2))
    assert full["634"][2]=="%637 = phi i32 [ %156, %630 ], [ %156, %631 ], [ %155, %623 ], [ %155, %597 ], [ %155, %619 ], [ %155, %621 ]"
    assert full["715"][6]=="%722 = add i32 %721, 48"
    q,j,j1,low,n,ix,par,k,tw=z.BitVecs("q low_comparison upper_comparison low_word words digit_count parity k double_order",32)
    domain=[z.ULE(q,9),z.ULE(n,128),z.Implies(n==0,low==0),z.UGE(ix,1),z.ULE(ix,17),z.ULE(par,1),z.ULE(tw,2)]
    zero=z.And(low==0,z.ULE(n,1))
    tieup=z.Or(tw==2,z.And(tw==1,(q&1)==1))
    lower,upper,again=0,1,2
    choice=z.If(z.And(j1==0,par==0),z.If(z.Or(q==9,j>0),upper,lower),
            z.If(z.Or(j<0,z.And(j==0,par==0)),z.If(z.And(z.Not(zero),j1>0,tieup),upper,lower),
            z.If(j1>0,upper,again)))
    byte=z.Extract(7,0,q+48)
    buf=ptr("buf",wide(ix-1))
    after=ptr("buf",wide(ix))
    vc=VCs()
    leaves={}
    def machine(shared):
        hi="lo" if shared else "hi"
        v={"%716":ptr("b"),"%717":ptr("lo"),"%718":ptr(hi),"%719":ix,"%720":buf,
           "%721":q,"%722":q+48,"%723":ptr("b",20),"%749":j,"%750":ptr("diff"),"%782":j1,
           "%713":z.BoolVal(True),"%714":par,"%598":ptr("s"),"%637":bv(-1),"%638":k}
        def read(p,w):
            assert p.obj=="b" and w==32
            off=z.simplify(p.off).as_long()
            return {20:n,24:low}[off]
        # Reading the header and first word fits even the smallest real Bigint.
        sizes={name:bv(32,64) for name in {"b","lo",hi,"s","diff"}}
        sizes["buf"]=bv(19,64)
        s=Caller(cfg,vc,domain,v,sizes,read)
        s.zero=zero
        return s

    def expected_byte(s,action,deleted,carry=False):
        isdouble="b" in s.dead
        ops=[("free","diff")]
        if isdouble: ops.append(("double","b","doubled"))
        ch=byte if action in (lower,again) or carry else byte+1
        s.writes(*ops,("store",buf,8,ch))
        s.check("decimal-choice",choice==action)
        if action==upper:
            s.check("carry-exactly-on-nine",(q==9)==carry)
        assert s.dead==({"diff","b"} if isdouble else {"diff"})
        if deleted is not None:
            assert deleted.obj==("doubled" if isdouble else "b")
            s.check("live-remainder",deleted.off==0)

    def dispose(s,origin):
        # The original incoming PHIs have already executed on this path.
        remainder="doubled" if "b" in s.dead else "b"
        hi=s.v["%718"].obj
        for reg,owner in zip(("%1020","%1021","%1022","%1023"),
                             (remainder,"lo",hi,"s"),strict=True):
            p=s.v[reg]
            assert p.obj==owner and owner not in s.dead,(origin,reg,p,owner)
            s.check("live-base-"+origin+"-"+reg,p.off==0)
        degree,end=s.v["%1024"],s.v["%1025"]
        assert end.obj=="buf"
        dead=s.dead.copy()
        shared=hi=="lo"
        s.enter("1027","1019","1028");s.enter("1028","1027","1030")
        s.enter("1030","1028","1035" if shared else "1034")
        if not shared:s.enter("1034","1030","1035")
        s.enter("1035","1030" if shared else "1034","1036")
        s.enter("1036","1035","1041");s.enter("1041","1036","1042")
        owners=["s","lo",remainder] if shared else ["s","lo",hi,remainder]
        s.writes(*[("free",p) for p in owners])
        assert s.dead==dead|set(owners) and s.v["%1039"].obj=="buf"
        s.check("return-cut-"+origin,z.And(s.v["%1038"]==degree,s.v["%1039"].off==end.off))

    def visit(s,label,pred):
        if label=="814":
            # The comparator was proved on both outgoing predicates. If false
            # it can have three original predecessors at the merge in 847.
            # All three have to satisfy the postcondition independently.
            for positive,dst,how in [(True,"844","834"),(False,"847","834"),
                                    (False,"847","838"),(False,"847","841")]:
                cond=tieup if positive else z.Not(tieup)
                if possible(s,cond):
                    t=clone(s);t.assume(cond);visit(t,dst,how)
            return
        if label=="1046" or label=="906":
            raise AssertionError((label,pred))
        if label=="867":
            s.label="next-entry"
            expected_byte(s,again,None)
            assert s.v["%865"].obj=="buf"
            s.check("advanced-buffer",s.v["%865"].off==after.off)
            leaves["continue"]=leaves.get("continue",0)+1
            return
        if label=="945":
            s.enter("945",pred,"carry_entry")
            expected_byte(s,upper,s.v["%946"],True)
            assert s.v["%947"].obj==s.v["%717"].obj and s.v["%948"].obj==s.v["%718"].obj
            assert s.v["%949"].obj=="buf"
            s.check("carry-start",s.v["%949"].off==after.off)
            # The carry SAW contract computes the degree and end. Prove cleanup
            # preserves even arbitrary values of its two live output registers.
            for source in sorted(carry_exits):
                t=clone(s)
                t.v["%994"]=k+1
                t.v["%955"]=ptr("buf",z.BitVec("all_nines_end",64))
                t.v["%1006"]=ptr("buf",z.BitVec("other_carry_end",64))
                t.enter("1019",source,"1027")
                dispose(t,"carry-"+source)
            leaves["carry"]=leaves.get("carry",0)+1
            return
        if label=="1019":
            ed=s.block("1019",pred)
            s.check("dispose-divisor",ed["1027"])
            assert s.v["%1021"].obj==s.v["%717"].obj and s.v["%1022"].obj==s.v["%718"].obj
            assert s.v["%1023"].obj=="s" and s.v["%1025"].obj=="buf"
            s.check("round-output",z.And(s.v["%1025"].off==after.off,s.v["%1024"]==k))
            selected={788:s.v["%791"] if "%791" in s.v else None,
                      847:s.v.get("%849"),859:q+49}[int(pred)]
            # The same LLVM block may append the lower or upper digit.
            for act in (lower,upper):
                cond=(selected==(q+48 if act==lower else q+49))
                if possible(s,cond):
                    t=clone(s);t.assume(cond)
                    expected_byte(t,act,t.v["%1020"])
                    dispose(t,"stop-"+pred)
                    name="lower" if act==lower else "upper"
                    leaves[name]=leaves.get(name,0)+1
            s.check("one-digit-only",z.Or(selected==q+48,selected==q+49))
            return
        ed=s.block(label,pred)
        for dst,cond in ed.items():
            if possible(s,cond):
                t=clone(s);t.assume(cond);visit(t,dst,label)

    visit(machine(selector_shared),"781",None)
    assert set(leaves)=={"lower","upper","carry","continue"}

    # Verify the exact phis and call order for every result the physical
    # multadd is allowed to return, including sharing and reallocation.
    backedges=0
    for shared in (True,False):
        names=["b","lo"] if shared else ["b","lo","hi"]
        for growth in product((False,True),repeat=len(names)):
            t=machine(shared);t.grow=dict(zip(names,growth,strict=True))
            t.v["%865"]=after
            t.enter("867","863","870")
            t.enter("870","867","872" if shared else "875")
            if shared:
                t.enter("872","870","881");pred="872"
            else:
                t.enter("875","870","878");t.enter("878","875","881");pred="878"
            t.enter("881",pred,"715");t.enter("715","881","again")
            out=[name+"-new" if t.grow[name] else name for name in names]
            t.writes(*[("ten",old,new) for old,new in zip(names,out,strict=True)])
            for reg,want in zip(("%716","%717","%718"),[out[0],out[1],out[-1]],strict=True):
                assert t.v[reg].obj==want and want not in t.dead
                t.check("next-owner",t.v[reg].off==0)
            assert t.v["%720"].obj=="buf"
            t.check("next-count-and-cursor",z.And(t.v["%719"]==ix+1,t.v["%720"].off==after.off))
            assert t.dead=={name for name in names if t.grow[name]}
            backedges+=1

    return vc,leaves,backedges
