"""Validate the decimal scanner and its deferred fractional zeros in the base IR."""
import argparse
from functools import lru_cache
import json
from pathlib import Path
import re

import z3 as z
from gay_primitives_ir import cfg
from reader_scan_ir import Affine, digit, eq, inside, lit, lt
from reader_ssa import Checker,Interpreter,Pointer,Value,bits,simple
from writer_span_ir import norms,require


def step_contract(b):
    # Inputs correspond to the live integer and fraction counters after
    # the phis at block 262. Cut just before the next byte is fetched.
    require(b[262][:8],norms("""
      %263 = phi i32 [ %252, %251 ], [ %246, %245 ]
      %264 = phi i32 [ %253, %251 ], [ 0, %245 ]
      %265 = phi i32 [ %254, %251 ], [ %247, %245 ]
      %266 = phi i32 [ %255, %251 ], [ 0, %245 ]
      %267 = phi ptr [ %256, %251 ], [ %248, %245 ]
      %268 = phi ptr [ %257, %251 ], [ %248, %245 ]
      %269 = phi i32 [ %258, %251 ], [ %221, %245 ]
      %270 = phi i32 [ %259, %251 ], [ %222, %245 ]"""))
    require(b[310][5:],norms("""
      %316 = getelementptr i8, ptr %267, i64 1
      %317 = load i8, ptr %316, align 1
      %318 = sext i8 %317 to i32
      br label %251"""))
    require(b[251][:9],norms("""
      %252 = phi i32 [ %229, %232 ], [ %318, %310 ]
      %253 = phi i32 [ %219, %232 ], [ %311, %310 ]
      %254 = phi i32 [ 0, %232 ], [ %312, %310 ]
      %255 = phi i32 [ 0, %232 ], [ %313, %310 ]
      %256 = phi ptr [ %227, %232 ], [ %316, %310 ]
      %257 = phi ptr [ %188, %232 ], [ %268, %310 ]
      %258 = phi i32 [ %221, %232 ], [ %314, %310 ]
      %259 = phi i32 [ %222, %232 ], [ %315, %310 ]
      %260 = add nsw i32 %252, -48"""))
    require(b[251][9:],['%261 = icmp ult i32 %260, 10','br i1 %261, label %262, label %319'])
    out={7:['br label %262'],262:b[262][8:]}
    for k in (273,276,279,294,296,302,305,307):out[k]=b[k]
    end=b[310][:5].copy()
    for j in range(5):
        end.extend([f'%{500+j} = getelementptr i8, ptr %0, i64 {4*j}',
                    f'store i32 %{311+j}, ptr %{500+j}, align 4'])
    out[310]=end+['ret i64 1']
    source='\n'.join((str(k)+':\n' if k!=7 else '')+'\n'.join(ls) for k,ls in out.items())
    keys={263:1,264:2,265:3,266:4,269:5,270:6}
    source=re.sub(r'%(263|264|265|266|269|270)\b',lambda m:'%'+str(keys[int(m[1])]),source)
    machine=Interpreter('define i64 @one(ptr %0,i32 %1,i32 %2,i32 %3,i32 %4,i32 %5,i32 %6) {\n'+source+'\n}')
    ndigits=[]
    for n in range(17):
        for zeros in range(17-n):ndigits.append((n,zeros))
    ndigits.extend((n,0) for n in range(17,33))
    y,tail,places,d=z.BitVecs('y tail places digit',32);pointer=Pointer('out');ch=Checker()
    for nd,zeros in ndigits:
        for zero in ((False,True) if nd<17 else (True,)):
            char=bits(0,32) if zero else d
            dom=z.And(z.ULE(places,20),z.UGT(d,0),z.ULE(d,9))
            run=machine.run('one',[Value(pointer),Value(char+48),simple(32,nd),Value(places),
               simple(32,zeros),Value(y),Value(tail)],assumption=dom,prune=True)
            h,t=y,tail
            if zero:expected=(nd,places,zeros+1,y,tail)
            else:
                for j in range(zeros+1):
                    v=char if j==zeros else 0
                    if nd+j<9:h=h*10+v
                    else:t=t*10+v
                expected=(nd+zeros+1,places+zeros+1,0,h,t)
            def check(m):
                return z.And(*(z.And(m[pointer.plus(4*i)].ok,m[pointer.plus(4*i)].x==v)
                               for i,v in enumerate(expected)))
            ch.check(f'{nd}/{zeros}/{zero}',dom,run,bits(1,64),check)
    return len(ch.proved)


def unsigned(x,w):
    if x.hi<0:x=x.plus(lit(1<<w))
    assert x.lo>=0 and x.hi<1<<w
    return x


@lru_cache(None)
def decode(line):
    dst,sep,op=line.partition(' = ')
    if not sep:op,dst=dst,None
    if op.startswith('phi '):
        return ('phi',dst,{int(p):v for v,p in re.findall(r'\[ (\S+), %(\d+) \]',op)})
    patterns=[
        ('br',r'br i1 (%\d+), label %(\d+), label %(\d+)'),('goto',r'br label %(\d+)'),
        ('gep',r'getelementptr i8, ptr (%\d+), i64 (-?\d+)'),
        ('byte',r'load i8, ptr (%\d+), align 1'),('ptrint',r'ptrtoint ptr (%\d+) to i64'),
        ('cast',r'(sext|zext(?: nneg)?) i(\d+) (%\d+) to i(\d+)'),
        ('cmp',r'icmp (?:samesign )?(eq|ne|ult|slt|sgt) i(\d+) (\S+), (\S+)'),
        ('sel',r'select i1 (%\d+), (?:i\d+|ptr) (\S+), (?:i\d+|ptr) (\S+)'),
        ('op',r'(add|sub|mul|and|or)((?: nsw| nuw)*) i(\d+) (\S+), (\S+)'),
        ('min',r'tail call i32 @llvm.smin.i32\(i32 (%\d+), i32 (\d+)\)')]
    for tag,pat in patterns:
        m=re.fullmatch(pat,op)
        if m:return (tag,dst,*m.groups())
    return ('unhandled',line)


def prepare(b):
    # No metadata, whitespace or debug-only value can affect a step.
    control={}
    for k,ls in b.items():
        out=[];it=iter(ls)
        for l in it:
            if l.startswith('switch '):
                reg,df=re.fullmatch(r'switch i8 (%\d+), label %(\d+) \[',l).groups()
                arms=[]
                for arm in it:
                    if arm==']':break
                    n,t=re.fullmatch(r'i8 (\d+), label %(\d+)',arm).groups();arms.append((int(n),int(t)))
                out.append(('switch',None,reg,int(df),arms))
            else:out.append(decode(l))
        control[k]=out
    require(b[2][-3:],['%5 = tail call ptr @rb_errno_ptr()','store i32 0, ptr %5, align 4','br label %6'])
    require(b[401][:5],norms("""
      %402 = sub i32 %392, %322
      %403 = icmp eq i32 %219, 0
      %404 = select i1 %403, i32 %321, i32 %219
      %405 = tail call i32 @llvm.smin.i32(i32 %321, i32 17)
      %406 = uitofp i32 %326 to double"""))
    # The nonzero decimal exits retain the scanner's sign and end pointer.
    def phi(line):
        return {int(p):v for v,p in re.findall(r'\[ (\S+), %(\d+) \]',line)}
    signs,ends,vals=map(phi,b[1221][:3])
    for ret in (420,426,434,447,472,591,605,622,644,1214,1216,1220):
        require((signs[ret],ends[ret]),('%19','%393'))
    require((signs[182],ends[182],vals[182]),('%19','%184','0.000000e+00'))
    require(b[1226],['store ptr %1223, ptr %1, align 8','br label %1227'])
    require(b[1227][:3],['%1228 = icmp eq i32 %1222, 0','%1229 = fneg double %1224',
                          '%1230 = select i1 %1228, double %1224, double %1229'])
    return control


def folded(ds):
    n=lit(0)
    for d in ds:n=n.times(10).plus(d)
    return n


def run(control,text):
    env={'%0':('text',0)};pc,prev=6,2
    def val(s,regs):
        if s.startswith('%'):return regs[s]
        if s in ('true','false'):return s=='true'
        return lit(int(s))
    for _ in range(200):
        if pc==1221:
            require(prev,182)
            return (env['%19'],lit(0),lit(0),env['%184'],None,0,0,lit(0),lit(0))
        if pc==401:
            nd,whole=env['%321'].const,env['%219'].const
            d=env['%326'].times(10**max(0,min(nd,17)-9)).plus(env['%327'])
            return (env['%19'],d,env['%392'].plus(env['%322'].times(-1)),
                    env['%393'],env['%325'],nd,whole if whole else nd,env['%326'],env['%327'])
        old=env.copy()
        for kind,dst,*a in control[pc]:
            def v(s):return val(s,env)
            if kind=='phi':env[dst]=val(a[0][prev],old)
            elif pc==262:
                # The checked one-byte rule composes to pending_fold.
                # At the first fraction step there are no outstanding zeros.
                pos=env['%267'][1];start=pos
                while 48<=text[pos].lo<=text[pos].hi<=57:pos+=1
                ds=[c.plus(lit(-48)) for c in text[start:pos]]
                length=len(ds)
                while ds and ds[-1].hi==0:ds.pop()
                assert not ds or ds[-1].lo>=1
                nd=env['%264'].const;h=env['%269'];t=env['%270']
                require(env['%266'],lit(0));assert nd+length<=17 or (not ds and length==1 and 17<=nd<=32)
                for j,term in enumerate(ds):
                    if nd+j<9:h=h.times(10).plus(term)
                    else:t=t.times(10).plus(term)
                env.update({'%252':text[pos],'%253':lit(nd+len(ds)),'%254':env['%265'].plus(lit(len(ds))),
                            '%255':lit(length-len(ds)),'%256':('text',pos),'%257':env['%268'],'%258':h,'%259':t})
                prev,pc=251,319
                break
            elif kind=='br' or kind=='goto':
                t=a[0] if kind=='goto' else a[1] if v(a[0]) else a[2]
                prev,pc=pc,int(t);break
            elif kind=='switch':
                prev,pc=pc,next((t for n,t in a[2] if eq(v(a[0]),lit(n))),a[1]);break
            elif kind=='gep':p,i=v(a[0]);env[dst]=(p,i+int(a[1]))
            elif kind=='byte':
                obj,off=v(a[0]);require(obj,'text');assert 0<=off<len(text);env[dst]=text[off]
            elif kind=='ptrint':env[dst]=v(a[0])
            elif kind=='cast':
                cast,width,key,_=a;env[dst]=inside(v(key),int(width)) if cast=='sext' else unsigned(v(key),int(width))
            elif kind=='cmp':
                cmp,width,x,y=a;x,y=v(x),v(y)
                if cmp=='ult':x,y=unsigned(x,int(width)),unsigned(y,int(width))
                if cmp in ('ult','slt'):ans=lt(x,y)
                elif cmp=='sgt':ans=lt(y,x)
                else:ans=eq(x,y)==(cmp=='eq')
                env[dst]=ans
            elif kind=='sel':env[dst]=v(a[1] if v(a[0]) else a[2])
            elif kind=='min':
                x,y=v(a[0]),v(a[1]);env[dst]=x if x.hi<=y.lo else y
                assert x.hi<=y.lo or y.hi<=x.lo
            elif kind=='op':
                op,flags,w,x,y=a;u,t=v(x),v(y);w=int(w)
                if op=='or':assert type(u)==type(t)==bool;env[dst]=u or t;continue
                if isinstance(u,tuple):
                    assert op=='sub' and u[0]==t[0]=='text';ans=lit(u[1]-t[1])
                elif op=='add':ans=u.plus(t)
                elif op=='sub':ans=u.plus(t.times(-1))
                elif op=='mul':assert t.lo==t.hi;ans=u.times(t.lo)
                elif op=='and':assert u.lo==u.hi and t.lo==t.hi;ans=lit(u.lo&t.lo)
                else:raise ValueError(a)
                env[dst]=inside(ans,w)
                if 'nuw' in flags:assert 0<=ans.lo
            else:raise ValueError((pc,kind,dst,a))
        else:raise ValueError(('unterminated',pc))
    raise ValueError('bound exceeded')


def verify(ir):
    b=cfg(ir,'ruby_strtod');steps=step_contract(b);control=prepare(b)
    def same(a,b):return a.const==b.const and a.terms==b.terms
    layouts=0
    for minus in (False,True):
        sg=[lit(45)] if minus else []
        result=run(control,sg+[lit(48),lit(0)])
        require(result[:4],(lit(int(minus)),lit(0),lit(0),('text',len(sg)+1)));layouts+=1
        for n in range(1,18):
            for point in range(-3,n+1):
                # The two genuine writers remove trailing fractional zeros.
                ds=[digit(i,i==0 or (i==n-1 and point<n)) for i in range(n)]
                whole=ds[:point] if point>0 else [lit(0)]
                frac=([lit(0)]*(-point)+ds) if point<=0 else ds[point:]
                mant=sg+[v.plus(lit(48)) for v in whole]+([lit(46)]+[v.plus(lit(48)) for v in frac] if frac else [])
                exp=[([],lit(0))]
                for length in range(1,4):
                    for leading in range(length+1):
                        es=[lit(0) if k<leading else digit(17+k,k==leading) for k in range(length)]
                        for s in ('','+','-'):
                            tail=[lit(ord(c)) for c in 'e'+s]+[v.plus(lit(48)) for v in es]
                            exp.append((tail,folded(es).times(-1 if s=='-' else 1)))
                for chars,p in exp:
                    text=mant+chars
                    sign,d,e,end,start,nd,nd0,head,last=run(control,text+[lit(0)])
                    assert same(head,folded(ds[:9])) and same(last,folded(ds[9:]))
                    require((sign,end,nd,nd0),(lit(int(minus)),('text',len(text)),n,point if point>0 else n))
                    require(start,('text',len(sg)+(0 if point>0 else 2-point)))
                    assert same(d,folded(ds)) and same(e,p.plus(lit(-len(frac))))
                    layouts+=1
    return dict(fraction_step_cases=steps,symbolic_layouts=layouts,exponent_leading_zero_cases=True,
                observations=['coefficient','first nine digits and remaining digits','decimal power','sign','endptr','s2b start and both digit counts'])


if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--ir',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    a=p.parse_args();report=verify(a.ir.read_text());a.out.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
