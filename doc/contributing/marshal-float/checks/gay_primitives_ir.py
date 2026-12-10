"""Relate the verified bitcode to the rebased reader/writer translation unit."""
import argparse
from collections import deque
import hashlib
import json
from pathlib import Path
import re

import z3 as z
from proof_runtime import require_unsat
from bind_current import function
from provenance import SOURCE
from writer_span_ir import norms, require, statements

from ir_common import header


def cfg(ir,name):
    signature=function(ir,name).splitlines()[0]
    count=len(re.findall(r'%\d+\b',signature))
    return {k:[s for s in v if not s.startswith('#dbg_')] for k,v in statements(ir,name,count).items()}


def identical_cfg(old,new):
    """Check every opcode, constant, attribute on an operand, and SSA edge."""
    fwd={}; rev={}
    def pair(a,b):
        require(fwd.setdefault(a,b),b)
        require(rev.setdefault(b,a),a)
    for n in (0,1,2):pair(n,n)
    queue=deque([(2,2)])
    seen=set()
    while queue:
        p,q=queue.popleft()
        if p in seen:continue
        seen.add(p)
        require(len(old[p]),len(new[q]))
        for a,b in zip(old[p],new[q]):
            require(re.sub(r'%\d+','%v',a),re.sub(r'%\d+','%v',b))
            for i,j in zip(re.findall(r'%(\d+)',a),re.findall(r'%(\d+)',b)):pair(int(i),int(j))
        for target in re.findall(r'label %(\d+)',old[p][-1]):
            t=int(target);queue.append((t,fwd[t]))
    require((seen,{fwd[n] for n in seen}),(set(old),set(new)))
    return len(seen)


def interval_contracts():
    """1 <= n <= 256, no address wrap. j is an arbitrary observed limb."""
    solver=z.Solver(); obligations=[]
    def prove(name,pre,goal):
        solver.push()
        solver.add(*pre, z.Not(goal))
        require_unsat(solver, name)
        solver.pop()
        obligations.append(name)
    addr,i,n=[z.BitVec(s,64) for s in ('address','i','n')]
    dom=[z.UGE(n,1),z.ULE(n,256),z.ULT(i,n),z.ULE(addr,~(28+4*n)),addr&7==0]
    end=addr+24+4*n; here=addr+24+4*i
    maximum=z.If(z.UGT(end,addr+28),end,addr+28)
    prove('intrinsic length',dom,((maximum-25-addr)&~3)+4==4*n)
    prove('last limb and successor',dom,z.And(z.UGE(here,addr+24),z.ULT(here,end),
          z.ULT(here+4,end)==z.ULT(i+1,n),z.UGT(i+1,i),z.UGE(end,here+4)))
    j,k,c=z.Ints('j k count')
    s,d0,a=[z.Array(v,z.IntSort(),z.BitVecSort(32)) for v in ('src','before','current')]
    for copy in (False,True):
        val=lambda idx: z.Select(s,idx) if copy else z.BitVecVal(0,32)
        expected=lambda bound: z.If(z.And(j>=0,j<bound),val(j),z.Select(d0,j))
        prove('prefix starts empty '+str(copy),[],expected(0)==z.Select(d0,j))
        prove('one word advances prefix '+str(copy),[0<=k,k<c,z.Select(a,j)==expected(k)],
              z.Select(z.Store(a,k,val(k)),j)==expected(k+1))
    return obligations


def bridge(prior,actual,name):
    old,new=cfg(prior,name),cfg(actual,name)
    if name=='mult':
        old[24].remove('%48 = ptrtoint ptr %47 to i64')
        require(old[59],norms("""
            %60 = shl nsw i64 %56, 2
            %61 = add i64 %60, %48
            %62 = add i64 %61, 24
            %63 = add i64 %48, 28
            %64 = tail call i64 @llvm.umax.i64(i64 %62, i64 %63)
            %65 = add i64 %64, -25
            %66 = sub i64 %65, %48
            %67 = and i64 %66, -4
            %68 = add i64 %67, 4
            tail call void @llvm.memset.p0.i64(ptr align 4 %55, i8 0, i64 %68, i1 false)
            br label %69"""))
        require(new[58],norms("""
            %59 = phi ptr [ %60, %58 ], [ %54, %49 ]
            store i32 0, ptr %59, align 4
            %60 = getelementptr i8, ptr %59, i64 4
            %61 = icmp ult ptr %60, %56
            br i1 %61, label %58, label %62"""))
        require(old[50][-5:-1],norms("""
            %55 = getelementptr i8, ptr %47, i64 24
            %56 = sext i32 %36 to i64
            %57 = getelementptr i32, ptr %55, i64 %56
            %58 = icmp ult ptr %55, %57"""))
        require(new[49][-5:-1],norms("""
            %54 = getelementptr i8, ptr %47, i64 24
            %55 = sext i32 %36 to i64
            %56 = getelementptr i32, ptr %54, i64 %55
            %57 = icmp ult ptr %54, %56"""))
        old[59]=['clear words %55 up to %57','br label %69']
        new[58]=['clear words %54 up to %56','br label %62']
    else:
        old[2].remove('%3 = ptrtoint ptr %0 to i64')
        require(old[55],norms("""
            %56 = shl nsw i64 %51, 2
            %57 = add i64 %56, %3
            %58 = add i64 %57, 24
            %59 = add i64 %3, 28
            %60 = tail call i64 @llvm.umax.i64(i64 %58, i64 %59)
            %61 = add i64 %60, -25
            %62 = sub i64 %61, %3
            %63 = and i64 %62, -4
            %64 = add i64 %63, 4
            tail call void @llvm.memcpy.p0.p0.i64(ptr align 4 %50, ptr nonnull align 4 %4, i64 %64, i1 false)
            br label %81"""))
        require(new[70],norms("""
            %71 = phi ptr [ %73, %70 ], [ %3, %48 ]
            %72 = phi ptr [ %75, %70 ], [ %49, %48 ]
            %73 = getelementptr i8, ptr %71, i64 4
            %74 = load i32, ptr %71, align 4
            %75 = getelementptr i8, ptr %72, i64 4
            store i32 %74, ptr %72, align 4
            %76 = icmp ult ptr %73, %51
            br i1 %76, label %70, label %77"""))
        require(old[2][0],'%4 = getelementptr i8, ptr %0, i64 24')
        require(old[49][1:3],['%51 = sext i32 %8 to i64','%52 = getelementptr i32, ptr %4, i64 %51'])
        require(new[48][1:3],['%50 = sext i32 %7 to i64','%51 = getelementptr i32, ptr %3, i64 %50'])
        old[55]=['copy words %4 up to %52 into %50','br label %81']
        new[70]=['copy words %3 up to %51 into %49','br label %77']
    return identical_cfg(old,new)


def compare(prior,actual,entry):
    todo=[entry];seen=set();direct=[];special={};globals_=[]
    while todo:
        f=todo.pop()
        if f in seen:continue
        seen.add(f)
        if not re.search(r'^define [^\n@]*@'+re.escape(f)+r'\(',actual,re.M):
            g=r'^@'+re.escape(f)+r' = ([^\n]+)'
            match=re.search(g,actual,re.M)
            if match:
                # Retain the type, bytes, linkage and alignment. Debug references
                # after the initializer can differ between source tree paths.
                clean=lambda s:re.sub(r', ![\w.]+ !\d+','',s)
                require(clean(match[1]),clean(re.search(g,prior,re.M)[1]));globals_.append(f)
            continue
        raw=function(actual,f);previous=function(prior,f)
        decl=lambda s:re.sub(r'(?: #[0-9]+)?(?: !dbg !\d+)? \{$','',s.splitlines()[0])
        signature=decl(raw)
        if f=='lshift':
            # The address of the old allocation can escape to free and
            # as the return value on the zero arm. The checked body stores
            # no pointer externally.
            captures=' captures(address, ret: address, provenance)'
            require(signature.count(captures),1)
            signature=signature.replace(captures,'')
        require(signature,decl(previous))
        if f in ('mult','lshift'):special[f]=bridge(prior,actual,f)
        else:require(cfg(prior,f),cfg(actual,f));direct.append(f)
        todo.extend(re.findall(r'@([\w.]+)',raw))
    return dict(identical_functions=sorted(direct),identical_globals=sorted(globals_),equivalent_cfg_blocks=special)


def reference_ir():
    prefix = SOURCE / 'reference'
    info = json.loads((prefix / 'source.json').read_text())
    data = (prefix / 'gay.ll').read_bytes()
    require(hashlib.sha256(data).hexdigest(), info['assembly_sha256'])
    return data.decode()


def verify(path):
    sha=json.loads((SOURCE/'reference/source.json').read_text())['original_bitcode_sha256']
    ref=reference_ir();actual=path.read_text();require(header(ref),header(actual))
    return dict(prior_bitcode=sha,input_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                checks=interval_contracts(),entries={f:compare(ref,actual,f) for f in ('ruby_dtoa','ruby_strtod')})


if __name__=='__main__':
    cli=argparse.ArgumentParser();cli.add_argument('--ir',type=Path,required=True);cli.add_argument('--out',type=Path,required=True)
    args=cli.parse_args();report=verify(args.ir);args.out.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
