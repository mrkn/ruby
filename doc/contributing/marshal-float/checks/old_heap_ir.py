"""Follow one complete construction of the Gay reader's three Bigints."""
import argparse
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import re
import sys

import z3 as z
from proof_runtime import require_unsat
from gay_primitives_ir import cfg, reference_ir
from provenance import SOURCE
from writer_span_ir import norms,require

import gay_cache as cache


@dataclass(frozen=True)
class Product:
    # Indicates whether the unknown positive input d occurs as a factor.
    degree: int
    factor: int

    def multiply(self,other):
        ans=Product(self.degree+other.degree,self.factor*other.factor)
        assert ans.degree in (0,1)
        assert 0<ans.factor and (ans.factor*(10**17-1)**ans.degree).bit_length()<=4096
        return ans


def pow5_case(prog,k,prefix,relocate):
    A=cache.Address
    root,table,null,hidden=cache.ROOT,cache.TABLE,cache.NULL,cache.UNOBSERVED
    mem={root:null}
    data={}; serial=0;seen=set();touch=set()
    def alloc():
        nonlocal serial
        serial+=1
        return A(serial)
    def new(v):
        p=alloc();data[p]=v;return p
    chain=[]
    for j in range(prefix):
        node=new(Product(0,5**(4<<j)))
        mem[chain[-1] if chain else root]=node;chain.append(node)
        mem[node]=hidden if j==7 else null
    r={'%0':new(Product(1,1)),'%1':k};pc='2';prev=None
    for _ in range(150):
        phis,ops,end=prog[pc];seen.add(pc)
        r.update({dest:null if src[prev]=='null' else r[src[prev]] for dest,src in phis})
        for dest,op,args in ops:
            def value(tok):
                if tok=='@p5s':return root
                if tok=='null':return null
                if tok.startswith('%'):return r[tok]
                return int(tok)
            v=[value(t) for t in args]
            if op=='and': ans=v[0]&v[1]
            elif op=='add':ans=v[0]+v[1];assert -2**31<=ans<2**31
            elif op=='samesign':assert 0<=v[0]<2**31;ans=v[0]<v[1]
            elif op=='lshr':ans=v[0]>>v[1]
            elif op=='zext':ans=v[0];assert 0<=ans<2**31
            elif op=='eq':ans=v[0]==(null if isinstance(v[0],A) and v[1]==0 else v[1])
            elif op=='gep':ans=A(v[0].obj,v[0].off+v[1])
            elif op=='table_addr':ans=A(table.obj,4*v[0])
            elif op=='table_word':
                assert v[0].obj==table.obj and v[0].off in (0,4,8)
                ans=(5,25,125)[v[0].off//4]
            elif op=='small':
                p,m=v
                assert data[p]==Product(1,1) and m in (5,25,125)
                d=data[p].multiply(Product(0,m))
                if relocate:del data[p];ans=new(d)
                else:data[p]=d;ans=p
            elif op=='mult':ans=new(data[v[0]].multiply(data[v[1]]))
            elif op=='alloc':ans=alloc()
            elif op=='i32store':
                assert v[1].off==24 and v[0]==625
                data[A(v[1].obj)]=Product(0,625)
            elif op=='header':assert v[0].off==8 and data[A(v[0].obj)]==Product(0,625)
            elif op=='nullstore':assert data[v[0]].degree==0 and v[0].off==0;mem[v[0]]=null
            elif op in ('atomic','cas'):
                p=v[0];assert p==root or data[p].degree==0;touch.add(p)
                before=mem[p]
                if op=='atomic':ans=before
                else:
                    assert v[1].off==0 and data[v[1]].degree==0
                    if before==null:mem[p]=v[1]
                    ans=before,before==null
            elif op=='ptrint':ans=v[0];assert isinstance(ans,A) and ans!=hidden
            elif op=='extract':ans=v[0][v[1]]
            elif op=='free':assert v[0].off==0;del data[v[0]]
            else:raise ValueError(op)
            if dest:r[dest]=ans
        if end[0]=='ret':
            out=r[end[1]];require(data[out],Product(1,5**k))
            p=mem[root];after=[]
            for j in range(max(prefix,(k>>2).bit_length())):
                require(data[p],Product(0,5**(4<<j)));after.append(p);p=mem[p]
            require(chain,after[:prefix]);require(p,hidden if prefix==8 else null)
            require(set(data),{out,*after});assert set(after[7:]).isdisjoint(touch)
            return seen
        prev,pc=pc,end[1] if end[0]=='goto' else end[2] if r[end[1]] else end[3]
    raise ValueError('pow5mult did not reach its return')


def maximum(a,b):return z.If(a>b,a,b)
def minimum(a,b):return z.If(a<b,a,b)


def check(ir):
    b=cfg(ir,'ruby_strtod')
    ref=reference_ir()
    require(cfg(ir,'pow5mult'),cfg(ref,'pow5mult'))
    prog=cache.decode(ref)
    seen=set();cache_cases=0
    for prefix in range(9):
        for power in range(344):
            for moved in ((False,True) if power%4 else (False,)):
                seen.update(pow5_case(prog,power,prefix,moved));cache_cases+=1
    require(set(prog)-seen,{'33','35','79','81'})
    p,be,scale,width=z.Ints('decimalExponent oddExponent scale mantissaBits')
    base=[p>=-343,p<=308,width>=1,width<=53,z.Or(scale==0,scale==106),be-scale>=-1074,be<=1023]
    obligations=[]
    def prove(name,test,extra=()):
        s = z.Solver()
        s.add(*base, *extra, z.Not(test))
        require_unsat(s, name)
        obligations.append(name)
    # The two entries allocate from the same original decimal Bigint class.
    for bb,i in ((657,660),(1175,1177)):
        start=b[bb].index(next(l for l in b[bb] if l.startswith('%'+str(i)+' =')))
        size=b[bb][start:start+8]
        templ=['load i32, ptr %659, align 8',f'shl nuw i32 1, %{i}',f'add i32 %{i+1}, -1',
               f'zext nneg i32 %{i+2} to i64',f'shl nuw nsw i64 %{i+3}, 2',
               f'add nuw nsw i64 %{i+4}, 32',f'tail call ptr @malloc(i64 noundef %{i+5})',f'icmp eq ptr %{i+6}, null']
        require(size,[f'%{i+j} = '+v for j,v in enumerate(templ)])
    require(b[657][1],'%659 = getelementptr i8, ptr %658, i64 8')
    require(b[1175][1:5],[f'tail call void @free(ptr noundef nonnull %{i})' for i in (739,750,756,757)])
    require(b[668][:2],['%669 = getelementptr i8, ptr %658, i64 20','%670 = getelementptr i8, ptr %658, i64 16'])
    require(b[680],norms("""
      %681 = phi ptr [ %666, %668 ], [ %1183, %1175 ]
      %682 = phi i32 [ %661, %668 ], [ %1178, %1175 ]
      %683 = phi i32 [ %660, %668 ], [ %1177, %1175 ]
      %684 = phi double [ %595, %668 ], [ %1176, %1175 ]
      %685 = getelementptr i8, ptr %681, i64 8
      store i32 %683, ptr %685, align 8
      %686 = getelementptr i8, ptr %681, i64 12
      store i32 %682, ptr %686, align 4
      %687 = getelementptr i8, ptr %681, i64 16
      store <2 x i32> zeroinitializer, ptr %687, align 8
      %688 = load i32, ptr %669, align 4
      %689 = sext i32 %688 to i64
      %690 = shl nsw i64 %689, 2
      %691 = add nsw i64 %690, 8
      %692 = icmp eq i64 %691, 0
      br i1 %692, label %694, label %693"""))
    require(b[693],norms("""
      tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %687, ptr noundef readonly align 1 %670, i64 noundef %691, i1 noundef false)
      br label %694"""))
    require(b[694],norms("""
      %695 = call fastcc ptr @d2b(double noundef %684, ptr noundef %3, ptr noundef %4)
      %696 = icmp eq ptr %695, null
      br i1 %696, label %1204, label %697"""))
    require(b[697],norms("""
      %698 = tail call dereferenceable_or_null(36) ptr @malloc(i64 noundef 36)
      %699 = icmp eq ptr %698, null
      br i1 %699, label %1198, label %700"""))
    require(b[700][:4],norms("""
      %701 = getelementptr i8, ptr %698, i64 8
      %702 = getelementptr i8, ptr %698, i64 24
      store i32 1, ptr %702, align 8
      store <4 x i32> <i32 1, i32 2, i32 0, i32 1>, ptr %701, align 8"""))
    env={'%402':p,'%594':scale}
    def value(a):
        return env[a] if a.startswith('%') else int(a)
    for line in b[668][2:-1]+b[700][4:-1]:
        dst,op=line.split(' = ')
        if m:=re.fullmatch(r'load i32, ptr %([34]), align 4',op):v=be if m[1]=='3' else width
        elif m:=re.fullmatch(r'icmp (sgt|slt|eq|ne) i32 (\S+), (-?\d+)',op):
            x,y=value(m[2]),value(m[3]);v={'sgt':x>y,'slt':x<y,'eq':x==y,'ne':x!=y}[m[1]]
        elif m:=re.fullmatch(r'select i1 (\S+), i32 (\S+), i32 (\S+)',op):v=z.If(value(m[1]),value(m[2]),value(m[3]))
        elif m:=re.fullmatch(r'(add|sub)( nuw)? i32 (\S+), (\S+)',op):
            x,y=value(m[3]),value(m[4]);v=x+y if m[1]=='add' else x-y
            prove('signed arithmetic '+dst,z.And(v>=-2**31,v<2**31))
            if m[2]:prove('no unsigned wrap '+dst,z.And(x>=0,y>=0,v<2**32))
        elif m:=re.fullmatch(r'tail call i32 @llvm.s(min|max).i32\(i32 (\S+), i32 (\S+)\)',op):
            v=(minimum if m[1]=='min' else maximum)(value(m[2]),value(m[3]))
        else:raise ValueError(op)
        env[dst]=v
    b5,d5=maximum(-p,0),maximum(p,0);eb=b5+maximum(be,0);ed=d5+maximum(-be,0)
    j=z.If(be-scale+width-1 < -1022,be-scale+1075,54-width)
    cut=maximum(0,minimum(minimum(eb+j,ed+j+scale),eb))
    shifts=(eb+j-cut,ed+j+scale-cut,eb-cut)
    for reg,want in zip((673,674,722,723,724),(b5,d5,*shifts)):
        prove('align field '+str(reg),env['%'+str(reg)]==want)
    prove('helper shift and limb range',z.And(*(z.And(x>=0,x<=2048) for x in shifts),
        53+3*b5+shifts[0]<=4096,57+3*d5+shifts[1]<=4096,1+3*b5+shifts[2]<=4096))
    prove('wider historical integer, scale zero',z.And(b5==0,d5==0,107+shifts[1]<=4096),[p==0,scale==0])
    # For each satisfiable path record which symbolic object is read and
    # replaced. An object is a base factor (a, d or 1) times 5^f * 2^t.
    env.update({'%695':('a',0,0),'%681':('d',0,0),'%698':('one',0,0)})
    ends=0
    def walk(pc,prev,regs,hyp):
        nonlocal ends
        def val(key):
            if key in regs:return regs[key]
            if key=='null':return None
            return int(key)
        for line in b[pc][:-1]:
            if line=='tail call void @free(ptr noundef nonnull %695)':
                require(pc,728);continue
            dst,op=line.split(' = ')
            if m:=re.fullmatch(r'phi ptr (.*)',op):
                paths={int(k):v for v,k in re.findall(r'\[ (%\d+), %(\d+) \]',m[1])}
                v=val(paths[prev])
            elif m:=re.fullmatch(r'icmp eq ptr (%\d+), null',op):v=z.BoolVal(val(m[1]) is None)
            elif m:=re.fullmatch(r'icmp sgt i32 (%\d+), 0',op):v=val(m[1])>0
            elif m:=re.fullmatch(r'tail call fastcc ptr @(pow5mult|mult|lshift|diff)\((.*)\)',op):
                x,y=[val(t) for t in re.findall(r'%\d+',m[2])]
                if m[1]=='pow5mult':v=x[0],x[1]+y,x[2]
                elif m[1]=='lshift':v=x[0],x[1],x[2]+y
                elif m[1]=='mult':
                    require((x[0],y[0]),('one','a'));v='a',x[1]+y[1],x[2]+y[2]
                else:
                    require((x[0],y[0]),('a','d'));v=('difference',x,y)
            else:raise ValueError(op)
            regs[dst]=v
        if pc==755:
            require(b[pc][-1],'br i1 %758, label %1198, label %759')
            require(regs['%757'][0],'difference')
            a,d=regs['%757'][1:];s=regs['%756']
            prove('physical operands path '+str(ends),z.And(a[1]==b5,a[2]==shifts[0],d[1]==d5,d[2]==shifts[1],
                  s[1]==b5,s[2]==shifts[2],z.Not(regs['%758'])),hyp);require(s[0],'one');ends+=1;return
        cond,left,right=re.fullmatch(r'br i1 (%\d+), label %(\d+), label %(\d+)',b[pc][-1]).groups()
        for target,edge in ((left,regs[cond]),(right,z.Not(regs[cond]))):
            solver=z.Solver();solver.add(*base,*hyp,edge)
            verdict=solver.check()
            assert verdict in (z.sat,z.unsat),solver.reason_unknown()
            if verdict==z.sat:walk(int(target),pc,regs.copy(),[*hyp,edge])
    require(b[700][-1],'br i1 %676, label %725, label %731')
    walk(725,700,env.copy(),[env['%676']]);walk(731,700,env.copy(),[z.Not(env['%676'])])
    require(b[759][:7],norms("""
      %760 = getelementptr i8, ptr %757, i64 16
      %761 = load i32, ptr %760, align 8
      store i32 0, ptr %760, align 8
      %762 = getelementptr i8, ptr %757, i64 20
      %763 = load i32, ptr %762, align 4
      %764 = getelementptr i8, ptr %756, i64 20
      %765 = load i32, ptr %764, align 4"""))
    return dict(checks=obligations,paths=ends,pow5_cases=cache_cases,pow5_degree='arbitrary d in 1..10^17-1',
                pow5_exponents=[0,343],capacity_words=128,assumptions=['successful distinct allocations and single-threaded cache',
                'decimal input Bigint and positive on-grid rv at loop entry'])


if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--ir',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    a=p.parse_args();s=a.ir.read_text();r=check(s);r['input_sha256']=hashlib.sha256(s.encode()).hexdigest()
    a.out.write_text(json.dumps(r,indent=2)+'\n');print(json.dumps(r))
