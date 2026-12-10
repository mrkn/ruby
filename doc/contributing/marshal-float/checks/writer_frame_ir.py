"""Reuse the scalar Marshal and RString contracts on the actual pinned builds."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from bind_current import emit, function
from provenance import BASE, CURRENT, SOURCE, blob

import record


def digest(text):
    return hashlib.sha256(text.encode()).hexdigest()


def ops(ir, name):
    return [re.sub(r', ![\w.]+ !\d+| #\d+','',line.split(';')[0]).strip()
            for line in function(ir,name).splitlines() if line.split(';')[0].strip()]


def common_float(ir, scratch):
    lines=ops(ir,'w_float')
    if scratch:
        local='%12 = alloca [17 x i8], align 1'
        begin='call void @llvm.lifetime.start.p0(i64 17, ptr nonnull %12)'
        end='call void @llvm.lifetime.end.p0(i64 17, ptr nonnull %12)'
        call='%157 = call ptr @ruby_zmij_shortest_digits(double noundef %0, ptr noundef nonnull %12, ptr noundef nonnull %9, ptr noundef nonnull %10, ptr noundef nonnull %11)'
        assert lines.index(local)<lines.index(begin)<lines.index(call)<lines.index(end)
        assert lines[lines.index(begin)+1]==call and all(lines.count(op)==1 for op in (local,begin,end,call))
        out=[]
        for line in lines:
            if line in (local, begin, end): continue
            if line==call:
                line='%157 = span(double %0, point %9, sign %10, end %11)'
            assert not re.search(r'%12\b',line)
            line=re.sub(r'%(\d+)',lambda m:'%'+str(int(m[1])-1) if int(m[1])>12 else m[0],line)
            line=re.sub(r'^(\d+):',lambda m:str(int(m[1])-1)+':' if int(m[1])>12 else m[0],line)
            out.append(line)
        return out
    call='%156 = call ptr @ruby_dtoa(double noundef %0, i32 noundef 0, i32 noundef 0, ptr noundef nonnull %9, ptr noundef nonnull %10, ptr noundef nonnull %11)'
    free='call void @free(ptr noundef %156)'
    assert lines.count(call)==lines.count(free)==1 and lines.index(call)<lines.index(free)
    return ['%156 = span(double %0, point %9, sign %10, end %11)' if line==call else line
            for line in lines if line!=free]


def find_record(obj):
    if isinstance(obj,dict):
        if 'common_module_sha256' in obj and 'saw_contracts' in obj:
            yield obj
        for item in obj.values(): yield from find_record(item)
    elif isinstance(obj,list):
        for item in obj: yield from find_record(item)


def check(roots, directory):
    directory.mkdir(parents=True,exist_ok=True)
    old=json.loads((SOURCE/'evidence/writer-contracts.json').read_text())
    contracts,=find_record(old)
    streams={}
    layout_probe=directory/'layout.c'
    layout_probe.write_text(record.LAYOUT)
    layouts={}
    for side,rev in (('base',BASE),('current',CURRENT)):
        src,build=roots[side]
        for item in ('marshal','string'):
            path=src/(item+'.c')
            assert path.read_bytes()==blob(rev,path.name)
            streams[side,item]=emit(build,path,directory/(side+'-'+item+'.ll'),src)
        abi=emit(build,layout_probe,directory/(side+'-layout.ll'),src)
        result=int(re.search(r'ret i64 (-?\d+)',function(abi,'marshal_fresh_flags'))[1])
        record.REVS[side]=rev
        record.runtime_domain(side,{'string_slot':40,'fresh_flags':result,'layout_probe_sha256':digest(record.LAYOUT)})
        layouts[side]=result
    assert layouts['base']==layouts['current']
    fr=streams['base','marshal']
    to=streams['current','marshal']
    names=('marshal_dump','rb_marshal_dump_limited','w_object','w_byte','w_long','w_bytes')
    for name in names: assert ops(fr,name)==ops(to,name),name
    assert common_float(fr,False)==common_float(to,True)
    # The untouched caller and string regions must be exactly the bitcode
    # image on which the prior SAW result was computed.
    modules=[record.module(fr,streams[side,'string']) for side in roots]
    assert {digest(m) for m in modules}=={contracts['common_module_sha256']}
    (directory/'common.ll').write_text(modules[0])
    abi=record.header(fr)
    assert all(record.header(v)==abi for v in streams.values())
    record.address_law(); record.class_law(); record.check_tags()
    return dict(base=BASE,current=CURRENT,frame_functions=list(names),
                w_float_shared_instructions=len(common_float(fr,False)),
                common_module_sha256=contracts['common_module_sha256'],
                previous_saw_contracts=contracts['saw_contracts'],fresh_string_flags=layouts)


if __name__=='__main__':
    p=argparse.ArgumentParser()
    for arg in ('base_src','base_build','current_src','current_build','out'):
        p.add_argument('--'+arg.replace('_','-'),type=Path,required=True)
    a=p.parse_args()
    roots={name:(getattr(a,name+'_src').resolve(),getattr(a,name+'_build').resolve()) for name in ('base','current')}
    report=check(roots,a.out.resolve())
    (a.out/'writer-frame.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report))
