"""Follow the compiled old decimal carry loop through its outgoing buffer/end state."""
import argparse
import hashlib
import json
import os
import re
import subprocess
from pathlib import Path
from gay_primitives_ir import reference_ir
from ir_common import assemble, blocks, clean_attrs, function, header, render
from provenance import SOURCE

CRY = """module Text where
digit : [8] -> [8]
digit x = if (x && 8) != 0 then 0x38 || (x && 1) else 0x30 || (x && 7)
posDigit : [8] -> [8]
posDigit x = if (x && 8) != 0 then 0x39 else 0x31 + (x && 7)
"""

def main(a):
    d = a.out.resolve()
    d.mkdir(parents=True, exist_ok=True)
    ir = reference_ir()
    cfg = blocks(function(ir, 'ruby_dtoa')[1], '6')
    sub = {label: ops.copy() for label, ops in cfg.items() if 945 <= int(label) <= 1012}
    assert sub['945'][4].startswith('%950 = freeze ptr %949')
    sub['945']=['%162 = ptrtoint ptr %161 to i64']+sub['945'][4:]
    phis = {}
    for x in cfg['1019']:
        if ' = phi ' in x:
            ident = x.split(' =')[0]
            phis[ident] = {pred: v for v, pred in re.findall(r'\[ (%\d+|null), %(\d+) \]', x)}
    def phi(v,ty):
        return v+' = phi '+ty+' '+', '.join('[ '+phis[v][k]+', %'+k+' ]' for k in ('993','1005','1012'))
    # Observe the original live outputs before disposal of the bigint work buffers.
    sub['1019']=[phi('%1024','i32'),phi('%1025','ptr'),'store i32 %1024, ptr %kout, align 4','ret ptr %1025']
    def rename(op):
        return re.sub(r'%(\d+)', r'%v\1', clean_attrs(op))
    body = render({'v' + k: [rename(op) for op in ops] for k, ops in sub.items()})
    signature = 'define ptr @carry(ptr %v161,ptr %v949,i32 %v638,i1 %v498,ptr %kout)'
    (d / 'carry.ll').write_text(header(ir) + '\n' + signature + ' {\n' + body + '\n}\n')
    assemble(d / 'carry.ll', d / 'carry.bc')
    (d / 'Text.cry').write_text(CRY)
    specs=['import "Text.cry";','m <- llvm_load_module "carry.bc";','let byte=llvm_int 8;','let w=llvm_int 32;']
    for n in range(1,18):
        for tail in range(n+1):
            pivot = n - tail - 1
            inp = [f'digit (xs @ {i})' for i in range(max(0, pivot))]
            if pivot>=0:
                # Independent 0..8 at the first non-nine, including either parity.
                ch=f'(if ((xs @ {pivot}) && 8)!=0 then (56:[8]) else (48 || ((xs @ {pivot}) && 7)))'
                inp.append(ch)
                out = inp[:-1] + [f'(if (half==1) && (({ch} && 1)==0) then {ch} else {ch}+1)']
                delta = 0
            else:
                out = ['49']
                delta = 1
            inp+=['57']*tail
            assert len(inp)==n
            specs+= [f'''let handle = do {{
  xs <- llvm_fresh_var "digits" (llvm_array {n} byte); k <- llvm_fresh_var "exponent" w; half <- llvm_fresh_var "tie" (llvm_int 1);
  buf <- llvm_alloc (llvm_array {n+1} byte); ko <- llvm_alloc w;
  llvm_points_to (llvm_cast_pointer buf (llvm_array {n} byte)) (llvm_term {{{{ [{", ".join(inp)}]:[{n}][8] }}}});
  llvm_execute_func [buf,llvm_elem buf {n},llvm_term k,llvm_term half,ko];
  llvm_points_to ko (llvm_term {{{{ k+{delta} }}}}); llvm_return (llvm_elem buf {len(out)});
  llvm_points_to (llvm_cast_pointer buf (llvm_array {len(out)} byte)) (llvm_term {{{{ [{", ".join(out)}]:[{len(out)}][8] }}}});
}};
r <- llvm_verify m "carry" [] false handle bitwuzla;''']
    (d/'proof.saw').write_text('\n'.join(specs)+'\n')
    receipt = json.loads((SOURCE / 'evidence/writer-contracts.json').read_text())
    frozen = receipt['reviewed_joins']['numeric_replay']['carry']
    for name in ('carry.ll', 'Text.cry', 'proof.saw'):
        assert hashlib.sha256((d / name).read_bytes()).hexdigest() == frozen[name], name
    saw = a.saw.resolve()
    env = dict(os.environ, PATH=str(saw.parent) + os.pathsep + os.environ["PATH"])
    with (d/'proof.log').open('w') as log:
        subprocess.run([saw, 'proof.saw'], cwd=d, env=env, stdout=log, stderr=subprocess.STDOUT, check=True)
    count = (d / 'proof.log').read_text().count('Proof succeeded! carry')
    assert count == 170
    result = dict(proofs=count, digits=[1, 17], trailing_nines='all', tie='both')
    (d / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    for k in ('out', 'saw'):
        p.add_argument('--' + k, type=Path, required=True)
    main(p.parse_args())
