"""Execute the pinned pow5mult CFG with relocatable pointers and the verified multiply contracts."""
from gay_cache import Address, NULL, ROOT, TABLE, UNOBSERVED, decode


class Cache:
    def __init__(self,prefix):
        self.root=NULL
        self.cells={}
        self.sizes={}
        self.serial=0
        self.trace=set()
        self.prefix=[]
        k=1
        for j in range(prefix):
            value=5**(4<<j)
            node=self.big(value,k)
            if self.prefix: self.cells[self.prefix[-1]][0]=node
            else: self.root=node
            self.prefix.append(node)
            self.cells[node][0]=UNOBSERVED if prefix==8 and j==7 else NULL
            k+=int(2*self.width(value)>1<<k)
        self.initial_one=self.big(1,1)
        self.touched=set()

    @staticmethod
    def width(value):
        return max(1,(value.bit_length()+31)//32)

    def alloc(self,size):
        self.serial+=1
        a=Address(self.serial)
        self.cells[a]={}
        self.sizes[a]=size
        return a

    def address(self,p,delta):
        return Address(p.obj,p.off+delta)

    def rw(self,p,n):
        obj=Address(p.obj)
        assert obj in self.sizes and p.off+n<=self.sizes[obj] and p.off>=0
        assert p.off % min(n,8)==0
        return self.cells[obj]

    def big(self,value,k):
        n=self.width(value)
        assert value>0 and n<=1<<k and 0<=k<=8
        p=self.alloc(28+4*(1<<k))
        self.cells[p]={8:k,12:1<<k,16:0,20:n,**{24+4*i:(value>>(32*i))&0xffffffff for i in range(n)}}
        return p

    def value(self,p):
        assert p.off==0 and p in self.cells
        b=self.cells[p]
        k,cap,sign,n=[b[t] for t in (8,12,16,20)]
        assert cap==1<<k and sign==0 and 1<=n<=cap and self.sizes[p]==28+4*cap
        w=[b[24+4*i] for i in range(n)]
        assert w[-1]>0 and all(0<=v<2**32 for v in w)
        return sum(v<<(32*i) for i,v in enumerate(w))

    def mult(self,a,b):
        va,vb=self.value(a),self.value(b)
        x,y=self.cells[a],self.cells[b]
        assert x[20]<=128 and y[20]<=128
        longer=y if x[20]<y[20] else x
        k=longer[8]+int(x[20]+y[20]>longer[12])
        return self.big(va*vb,k)

    def atomic(self,p):
        if p==ROOT:return self.root
        self.touched.add(p)
        links=self.rw(p,8)
        assert p.off==0 and 0 in links
        return links[0]

    def cas(self,p,new):
        old=self.atomic(p)
        if old==NULL:
            if p==ROOT:self.root=new
            else:self.rw(p,8)[p.off]=new
        return old,old==NULL

    def run(self,prog,power):
        r={"%0":self.initial_one,"%1":power}
        idx="2";pred=None
        for _ in range(150):
            self.trace.add(idx)
            phis,ops,last=prog[idx]
            r.update({dst:(NULL if edges[pred]=="null" else r[edges[pred]])
                      for dst,edges in phis})
            for dst,kind,args in ops:
                def a(j):
                    token=args[j]
                    if token=="@p5s":return ROOT
                    if token=="null":return NULL
                    if token.startswith("%"):return r[token]
                    return int(token)
                if kind=="and": val=a(0)&a(1)
                elif kind=="add": val=a(0)+a(1);assert -(2**31)<=val<2**31
                elif kind=="samesign": assert 0<=a(0)<2**31;val=a(0)<a(1)
                elif kind=="lshr": val=a(0)>>a(1)
                elif kind=="zext": val=a(0);assert 0<=val<2**31
                elif kind=="eq":
                    b=a(1)
                    if isinstance(a(0),Address) and b==0:b=NULL
                    val=a(0)==b
                elif kind=="gep": val=self.address(a(0),a(1))
                elif kind=="table_addr": val=self.address(TABLE,4*a(0))
                elif kind=="table_word":
                    p=a(0);assert p.obj==TABLE.obj and p.off in (0,4,8)
                    val=(5,25,125)[p.off//4]
                elif kind=="small":
                    p=a(0);m=a(1)
                    assert p==self.initial_one and self.value(p)==1 and m in (5,25,125)
                    self.rw(self.address(p,24),4)[24]=m
                    val=p
                elif kind=="mult": val=self.mult(a(0),a(1))
                elif kind=="alloc": val=self.alloc(36)
                elif kind=="i32store":
                    p=a(1);self.rw(p,4)[p.off]=a(0)
                elif kind=="header":
                    p=a(0);assert p.off==8 and self.sizes[Address(p.obj)]>=24
                    for j,v in enumerate((1,2,0,1)):self.rw(self.address(p,4*j),4)[p.off+4*j]=v
                elif kind=="nullstore":
                    p=a(0);self.rw(p,8)[p.off]=NULL
                elif kind=="atomic": val=self.atomic(a(0))
                elif kind=="ptrint":
                    val=a(0);assert isinstance(val,Address) and val!=UNOBSERVED
                elif kind=="cas": val=self.cas(a(0),a(1))
                elif kind=="extract": val=a(0)[a(1)]
                elif kind=="free":
                    p=a(0);assert p.off==0 and p in self.cells
                    del self.cells[p];del self.sizes[p]
                else:raise ValueError(kind)
                if dst:r[dst]=val
            if last[0]=="ret":return r[last[1]]
            pred,idx=idx,last[1] if last[0]=="goto" else last[2] if r[last[1]] else last[3]
        raise AssertionError("pow5mult did not terminate")


# Each pattern consumes the complete instruction. Unknown operations or changed
# order/arguments in the small multiplier/atomic semantics stop verification.


def check(ir):
    prog=decode(ir)
    seen=set()
    transitions=0
    for prefix in range(9):
        for power in range(326):
            s=Cache(prefix);old=s.prefix.copy()
            out=s.run(prog,power)
            assert s.value(out)==5**power and s.cells[out][16]==0
            # Keep the exact initial chain, extending it only as far as needed.
            length=max(prefix,(power>>2).bit_length())
            p=s.root;chain=[]
            for j in range(length):
                assert p!=NULL and p!=out and p not in chain and s.value(p)==5**(4<<j)
                chain.append(p);p=s.cells[p][0]
            assert p==(UNOBSERVED if prefix==8 else NULL)
            assert old==chain[:prefix] and set(s.cells)=={out,*chain}
            assert set(chain[7:]).isdisjoint(s.touched)
            seen.update(s.trace);transitions+=1
    # All omitted labels need allocation failure or a competing CAS in the
    # single-threaded model. Including prepopulated and initially empty caches
    # exercises both the atomic-load and successful insertion paths.
    assert set(prog)-seen=={"33","35","79","81"}
    return transitions,sorted(seen,key=int)
