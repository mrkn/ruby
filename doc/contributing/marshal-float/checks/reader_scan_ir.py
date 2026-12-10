"""Symbolically run the new LLVM scanner on short authentic decimal layouts.

Integer register values are exact affine forms in independent ASCII digits.
Branches are taken only when the whole interval gives the same decision. The
numeric result of uscale_parse is a separate verified contract. The NUL after
the text can be the start of arbitrary bytes belonging to the historical tail.
"""
import argparse
from dataclasses import dataclass
from functools import lru_cache
import hashlib
import json
from pathlib import Path
import re

from bind_current import function
from writer_span_ir import require, statements, norms


@dataclass(frozen=True)
class Affine:
    const: int
    terms: tuple
    lo: int
    hi: int

    def plus(self,b):
        return Affine(self.const+b.const,tuple(x+y for x,y in zip(self.terms,b.terms)),
                      self.lo+b.lo,self.hi+b.hi)
    def times(self,k):
        lo,hi=sorted((self.lo*k,self.hi*k))
        return Affine(self.const*k,tuple(x*k for x in self.terms),lo,hi)


@lru_cache(None)
def lit(k):
    return Affine(k,(0,)*20,k,k)


def digit(j,positive):
    vec=[0]*20
    vec[j]=1
    return Affine(0,tuple(vec),int(positive),9)


def eq(a,b):
    if not isinstance(a,Affine) or not isinstance(b,Affine):return a==b
    if a.const==b.const and a.terms==b.terms:return True
    if a.lo>b.hi or b.lo>a.hi:return False
    raise ValueError(('undecided equality',a,b))


def lt(a,b):
    if a.hi<b.lo:return True
    if a.lo>=b.hi:return False
    raise ValueError(('undecided inequality',a,b))


def inside(a,width):
    assert -(1<<(width-1))<=a.lo<=a.hi<(1<<(width-1))
    return a


def parse(ir):
    bb=statements(ir,'ruby_strtod',2)
    result={}
    for block,ls in bb.items():
        ops=[]
        it=iter(ls)
        for line in it:
            if line.startswith('switch '):
                labels=[]
                for arm in it:
                    if arm==']':break
                    v,t=re.fullmatch(r'i\d+ (-?\d+), label %(\d+)',arm).groups()
                    labels.append((int(v),int(t)))
                reg,default=re.fullmatch(r'switch i\d+ (%\d+), label %(\d+) \[',line).groups()
                ops.append(('switch',reg,int(default),labels))
                continue
            dest,sep,op=line.partition(' = ')
            if not sep: op,dest=dest,None
            if op.startswith('phi '):
                ops.append(('phi',dest,{int(p):v for v,p in re.findall(r'\[ (\S+), %(\d+) \]',op)}))
            elif m:=re.fullmatch(r'br i1 (%\d+), label %(\d+), label %(\d+)',op):
                ops.append(('br',m[1],int(m[2]),int(m[3])))
            elif m:=re.fullmatch(r'br label %(\d+)',op): ops.append(('goto',int(m[1])))
            elif m:=re.fullmatch(r'getelementptr i8, ptr (%\d+), i64 (-?\d+)',op):
                ops.append(('gep',dest,m[1],int(m[2])))
            elif m:=re.fullmatch(r'store (?:ptr|i32) (\S+), ptr (%\d+), align \d+',op):
                ops.append(('store',m[2],m[1]))
            elif m:=re.fullmatch(r'load (?:ptr|i8), ptr (%\d+), align \d+',op):
                ops.append(('load',dest,m[1]))
            elif op=='alloca ptr, align 8':ops.append(('slot',dest))
            elif op.startswith('tail call ptr @rb_errno_ptr()'):ops.append(('errno',dest))
            elif re.fullmatch(r'call void @llvm.lifetime.(?:start|end).p0\(i64 8, ptr nonnull %3\)',op):pass
            elif m:=re.fullmatch(r'sext i8 (%\d+) to i(?:32|64)',op):ops.append(('sext',dest,m[1]))
            elif m:=re.fullmatch(r'tail call fastcc i32 @is_digit\(i32 noundef (%\d+)\)',op):ops.append(('digit',dest,m[1]))
            elif m:=re.fullmatch(r'icmp (eq|ne|slt) (?:ptr|i\d+) (\S+), (\S+)',op):
                ops.append((m[1],dest,m[2],m[3]))
            elif m:=re.fullmatch(r'zext i1 (%\d+) to i32',op):ops.append(('boolcast',dest,m[1]))
            elif m:=re.fullmatch(r'(add|sub|mul|or) (nsw )?i(\d+) (\S+), (\S+)',op):
                ops.append((m[1],dest,m[4],m[5],int(m[3]),bool(m[2])))
            elif m:=re.fullmatch(r'select i1 (%\d+), (?:ptr|i\d+) (\S+), (?:ptr|i\d+) (\S+)',op):
                ops.append(('select',dest,m[1],m[2],m[3]))
            else:ops.append(('unsupported',line))
        result[block]=ops
    return bb,result


def run(blocks, text):
    # Valid pointers have a typed object and offset. No byte can be read
    # past the first NUL, even when followed by a binary suffix.
    start=('s',0); result=('end',0)
    env={'%0':start,'%1':result}
    mem={}
    def val(key,table):
        if key.startswith('%'):return table[key]
        if key=='null':return None
        if key in ('true','false'):return key=='true'
        return lit(int(key))
    pc,prev=2,None
    for _ in range(250):
        if pc==184:
            return env['%17'],env['%137'],env['%136'].plus(env['%180']),mem[env['%3']],env['%133']
        if pc==214 and prev==213:
            return env['%17'],lit(0),lit(0),mem[env['%3']],lit(0)
        old=env.copy()
        for op,*args in blocks[pc]:
            d,*a=args
            def v(x):return val(x,env)
            if op=='phi':env[d]=val(a[0][prev],old)
            elif op=='br':
                assert type(v(d))==bool
                nxt=a[0] if v(d) else a[1];break
            elif op=='goto':nxt=d;break
            elif op=='switch':
                nxt=a[0]
                for n,t in a[1]:
                    if eq(v(d),lit(n)): nxt=t;break
                break
            elif op=='gep':obj,i=v(a[0]);env[d]=(obj,i+a[1])
            elif op=='slot':env[d]=('stack',0)
            elif op=='errno':env[d]=('errno',0)
            elif op=='store':mem[v(d)]=v(a[0])
            elif op=='load':
                p=v(a[0])
                if p[0]=='s':
                    assert 0<=p[1]<len(text)
                    env[d]=text[p[1]]
                else:env[d]=mem[p]
            elif op=='sext':env[d]=inside(v(a[0]),8)
            elif op=='digit':
                u=v(a[0])
                assert 48<=u.lo<=u.hi<=57 or u.hi<48 or u.lo>57
                env[d]=lit(int(48<=u.lo<=u.hi<=57))
            elif op in ('eq','ne','slt'):
                x,y=v(a[0]),v(a[1])
                env[d]=lt(x,y) if op=='slt' else eq(x,y)==(op=='eq')
            elif op=='select':
                assert type(v(a[0]))==bool
                env[d]=v(a[1] if v(a[0]) else a[2])
            elif op=='boolcast':env[d]=lit(int(v(a[0])))
            elif op=='or':
                x,y=v(a[0]),v(a[1])
                if a[2]==1:
                    assert type(x)==type(y)==bool;env[d]=x or y
                else:
                    assert x.lo==x.hi and y.lo==y.hi;env[d]=lit(x.lo|y.lo)
            elif op in ('add','sub','mul'):
                x,y=v(a[0]),v(a[1])
                if op=='mul':assert y.lo==y.hi
                result=x.plus(y) if op=='add' else x.plus(y.times(-1)) if op=='sub' else x.times(y.lo)
                if not a[3] and result.lo>=0:
                    assert result.hi<1<<a[2];env[d]=result
                else:env[d]=inside(result,a[2])
            else:raise ValueError((pc,args))
        else:raise ValueError(('unterminated',pc))
        prev,pc=pc,nxt
    raise ValueError('loop did not reach numeric entry')


def suffix_contract(bb):
    # Calls receive exactly the checked d and p when -343 <= p <= 308 and
    # no digit was truncated. Both outcomes of the fpclass test yield the
    # same binary64 value and end pointer. Marshal does not observe errno.
    expected={184:['%185 = add i64 %180, %136','%186 = icmp sgt i64 %185, 308','br i1 %186, label %206, label %187'],
      187:['%188 = icmp slt i64 %185, -343','br i1 %188, label %206, label %189'],
      189:['%190 = trunc nsw i64 %185 to i32','%191 = tail call fastcc double @uscale_parse(i64 noundef %137, i32 noundef %190)',
           '%192 = icmp eq i32 %133, 0','br i1 %192, label %203, label %193'],
      203:['%204 = phi double [ %202, %197 ], [ %191, %193 ], [ %191, %189 ]',
           '%205 = tail call i1 @llvm.is.fpclass.f64(double %204, i32 411)','br i1 %205, label %210, label %206'],
      206:['%207 = phi double [ 0x7FF0000000000000, %184 ], [ 0.000000e+00, %187 ], [ %204, %203 ]',
           '%208 = phi i32 [ 5, %184 ], [ 5, %187 ], [ 0, %203 ]','%209 = tail call ptr @rb_errno_ptr()',
           'store i32 34, ptr %209, align 4','br label %210'],
      210:['%211 = phi double [ %204, %203 ], [ %207, %206 ]','%212 = phi i32 [ 0, %203 ], [ %208, %206 ]',
           'switch i32 %212, label %225 [','i32 0, label %214','i32 5, label %214',']'],
      213:['store ptr %31, ptr %3, align 8','br label %214'],
      214:['%215 = phi double [ %26, %24 ], [ %211, %210 ], [ %211, %210 ], [ 0.000000e+00, %182 ], [ 0.000000e+00, %213 ]',
           '%216 = icmp eq ptr %1, null','br i1 %216, label %219, label %217'],
      217:['%218 = load ptr, ptr %3, align 8','store ptr %218, ptr %1, align 8','br label %219'],
      219:['%220 = fneg double %215','%221 = select i1 %17, double %215, double %220','br label %225'],
      225:['%226 = phi double [ %221, %219 ], [ undef, %210 ], [ 0.000000e+00, %224 ], [ 0.000000e+00, %222 ]',
           'call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3)','ret double %226']}
    for n,ops in expected.items():require(bb[n],ops)


def verify(ir):
    bb,blocks=parse(ir)
    require(statements(ir,'is_digit',1)[1],norms("""
      %2 = add nsw i32 %0, -48
      %3 = icmp ult i32 %2, 10
      %4 = zext i1 %3 to i32
      ret i32 %4"""))
    suffix_contract(bb)
    count=0
    def check(items,minus,d,p):
        nonlocal count
        text=([lit(45)] if minus else [])+items
        sign,actual,scale,end,trunc=run(blocks,text+[lit(0)])
        require((sign,actual.const,actual.terms,scale.const,scale.terms,end,trunc),
                (not minus,d.const,d.terms,p.const,p.terms,('s',len(text)),lit(0)))
        count+=1
    def fold(ds):
        q=lit(0)
        for v in ds:q=q.times(10).plus(v)
        return q
    for minus in (False,True):check([lit(48)],minus,lit(0),lit(0))
    for n in range(1,18):
        ds=[digit(i,i==0) for i in range(n)]
        d=fold(ds)
        # Fixed and scientific notation, including up to three fractional
        # leading zeros for the %g boundary 1e-4, or the Marshal decpt=-3.
        for point in range(-3,n+1):
            if point>0: whole,frac=ds[:point],ds[point:]
            else:whole,frac=[lit(0)],[lit(0)]*(-point)+ds
            text=[v.plus(lit(48)) for v in whole]+([lit(46)]+[v.plus(lit(48)) for v in frac] if frac else [])
            endings=[([],lit(0))]
            for length in range(1,4):
                es=[digit(17+i,False) for i in range(length)]
                for sg in ('','-','+'):
                    tail=[lit(ord(c)) for c in 'e'+sg]+[v.plus(lit(48)) for v in es]
                    endings.append((tail,fold(es).times(-1 if sg=='-' else 1)))
            for tail,e in endings:
                for minus in (False,True):check(text+tail,minus,d,e.plus(lit(-len(frac))))
    return dict(symbolic_text_layouts=count,significant_digits=[1,17],exponent_digits=[1,3],
                fixed_fractional_leading_zeros=[0,3],ruby_strtod_sha256=hashlib.sha256(function(ir,'ruby_strtod').encode()).hexdigest())


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--ir',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    a=p.parse_args();r=verify(a.ir.read_text());a.out.write_text(json.dumps(r,indent=2)+'\n');print(json.dumps(r))
