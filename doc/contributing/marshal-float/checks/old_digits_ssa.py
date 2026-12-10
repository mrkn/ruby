"""Check the decimal Bigint constructed by the base reader on short inputs."""
import argparse
import json
from pathlib import Path

import z3 as z
from reader_ssa import Checker, Interpreter, Pointer, Value, bits, integer, resize, result, simple


def check_multadd(vm,checks,bigint):
    vm.hooks["llvm.smax.i32"]=lambda v,_:result(z.If(v[0].x>v[1].x,v[0].x,v[1].x),*v)
    lo,hi=z.BitVecs("lowWord highWord",32)
    digit=z.BitVec("digit",4)
    for size in (1,2):
        number=z.Concat(hi if size==2 else bits(0,32),lo)
        domain=z.And(z.ULE(digit,9),z.ULT(number,10**16))
        memory={bigint.plus(20):simple(32,size),bigint.plus(12):simple(32,2),
                bigint.plus(24):Value(lo),bigint.plus(28):Value(hi)}
        prod=number*10+resize(digit,64)
        paths=vm.run("multadd",[Value(bigint),simple(32,10),Value(resize(digit,32))],
                     memory,domain,prune=True)
        def contents(m):
            n=m[bigint.plus(20)]
            one,two=m[bigint.plus(24)],m[bigint.plus(28)]
            value=z.Concat(z.If(n.x==2,two.x,bits(0,32)),one.x)
            return z.And(n.ok,one.ok,z.Implies(n.x==2,two.ok),z.Or(n.x==1,n.x==2),value==prod)
        checks.check("multadd_"+str(size),domain,paths,bigint,contents)

def verify(ir):
    vm=Interpreter(ir)
    checks=Checker()
    bigint,text=Pointer("bigint"),Pointer("digits")
    check_multadd(vm,checks,bigint)

    y9=Value(z.BitVec("y9",32))
    ds=[Value(z.BitVec("digit"+str(i),4)) for i in range(17)]
    for nd in range(1,18):
        for nd0 in range(1,nd+1):
            def allocate(v,mem):
                # One old word suffices through nine digits; two through 17.
                assert integer(v[0])==int(nd>9)
                return Value(bigint)
            def append(v,mem):
                assert v[0].x==bigint and integer(v[1])==10
                old=mem[bigint.plus(24)]
                mem[bigint.plus(24)]=result(resize(old.x,64)*10+resize(v[2].x,64),old,*v)
                return Value(bigint)
            vm.hooks.update(Balloc=allocate,multadd=append)
            memory={}
            for i,d in enumerate(ds[:nd]):
                off=i+int(i>=nd0)
                memory[text.plus(off)]=Value(bits(48,8)+resize(d.x,8))
            memory[text.plus(nd0)]=simple(8,46)
            expect=resize(y9.x,64)
            for d in ds[9:nd]:
                expect=expect*10+resize(d.x,64)
            paths=vm.run("s2b",[Value(text),simple(32,nd0),simple(32,nd),y9],memory)
            checks.check(f"s2b_{nd}_{nd0}",True,paths,bigint,
                         lambda m:z.And(m[bigint.plus(24)].ok,resize(m[bigint.plus(24)].x,64)==expect))
    # Validate the exact two operands passed to the actual hardware divide.
    # Giving both programs the same uninterpreted division is sufficient
    # here; the relative error of nearest division is a separate lemma.
    aa,bb=Pointer("delta"),Pointer("half")
    ka,kb,aw,bw=z.BitVecs("ka kb aw bw",32)
    ma,mb=z.BitVecs("ma mb",52)
    da=z.Concat(bits(1023,12),ma); db=z.Concat(bits(1023,12),mb)
    k=ka-kb+32*(aw-bw)
    def b2d(v,mem):
        if v[0].x==aa: exp,word=ka,da
        else:
            assert v[0].x==bb
            exp,word=kb,db
        mem[v[1].x]=result(exp,*v)
        return result(word,*v)
    div=z.Function("hardware_fdiv",z.BitVecSort(64),z.BitVecSort(64),z.BitVecSort(64))
    vm.hooks["b2d"]=b2d
    vm.hooks["binary64_fdiv"]=lambda v,_:result(div(v[0].x,v[1].x),*v)
    paths=vm.run("ratio",[Value(aa),Value(bb)],{aa.plus(20):Value(aw),bb.plus(20):Value(bw)})
    shift=z.SignExt(32,k)<<52
    domain=z.And(ka>=1,ka<=32,kb>=1,kb<=32,aw>=1,aw<=2**24,bw>=1,bw<=2**24,k>=-20,k<=20)
    expect=z.If(k>0,div(da+shift,db),div(da,db-shift))
    checks.check("ratio_operands",domain,paths,expect)
    return dict(z3=z.get_version_string(),reachable_functions=vm.units,checks=checks.proved,
                assumptions=["Balloc succeeds with distinct storage",
                             "y9 is the scanner's first min(9,nd) decimal digits",
                             "input starts at its first significant digit; 1 <= nd0 <= nd <= 17"])


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--base",type=Path,required=True)
    parser.add_argument("--out",type=Path,required=True)
    a=parser.parse_args()
    report=verify(a.base.read_text())
    a.out.write_text(json.dumps(report,indent=2)+"\n")
    print(len(report["checks"]),"verification conditions checked")
