"""Read LLVM assembly emitted from the bundled target bitcode; preserve SSA instructions."""
import proof_runtime
from pathlib import Path
import re
import subprocess

CLANG = ['clang','-Xclang','-disable-llvm-passes','-x','ir']

def disassemble(bc):
    return subprocess.check_output(CLANG+['-S','-emit-llvm',str(bc),'-o','-'],text=True)

def assemble(src,dest):
    subprocess.run(CLANG+['-c','-emit-llvm',str(src),'-o',str(dest)],check=True)

def header(ir):
    return '\n'.join(line for line in ir.splitlines() if line.startswith(('target triple','target datalayout')))

def function(ir,name):
    pat=r'^define [^\n]*@'+re.escape(name)+r'\([^\n]*\{\n(.*?)^\}'
    m=re.search(pat,ir,re.M|re.S)
    if m is None:raise ValueError(name)
    return m

def ops(body):
    res=[]
    for line in body.splitlines():
        line=line.split(';',1)[0].strip()
        if not line or line.startswith('#dbg'):continue
        line=re.split(r', ![A-Za-z]',line,maxsplit=1)[0]
        res.append(line)
    return res

def blocks(body,entry):
    result={entry:[]}
    key=entry
    for op in ops(body):
        if op.endswith(':'):
            key=op[:-1]
            if key in result and result[key]:raise ValueError(key)
            result[key]=[]
        elif (op.startswith('i') and result[key] and result[key][-1].startswith('switch ')) or op==']':
            result[key][-1]+=' '+op
        else:result[key].append(op)
    return result

def render(blocks):
    return '\n'.join(label+':\n'+'\n'.join('  '+s for s in items) for label,items in blocks.items())

def clean_attrs(line):
    return re.sub(r' #[0-9]+\b','',line)

def native(src,helpers,dest,symbols,*,install_name=None):
    identity = [] if install_name is None else ['-Xlinker','-install_name','-Xlinker',install_name]
    subprocess.run(['clang','-O2','-dynamiclib',str(src),str(helpers),'-Wl,-dead_strip',
                    *['-Wl,-exported_symbol,_'+s for s in symbols],*identity,'-o',str(dest)],check=True)

