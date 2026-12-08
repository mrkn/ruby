"""Instrument a separate executable; keep the binaries used for timing untouched."""
from pathlib import Path
import os, json, subprocess as sp, shlex, shutil

work=Path.cwd()
tmp=work/'instrumented'
tmp.mkdir(exist_ok=True)
build=work/'build-switch'
src=work/'src-switch/float_zmij.c'
line=next(i for i,s in enumerate(src.read_text().splitlines(),1) if s.strip()=='return first;')
make=['make','-n','V=1','-W']
def compile_cmd(dep, target, tag):
    outs=sp.check_output([*make,str(dep),target],cwd=build,text=True)
    return next(shlex.split(s.split(' &&',1)[0]) for s in outs.splitlines() if s.lstrip().startswith('clang ') and tag in s)
cmd=compile_cmd(src,'float_zmij.o',' -o float_zmij.o ')
cmd[cmd.index('float_zmij.o')]=str(tmp/'float_zmij.o')
sp.run([*cmd,'-fprofile-instr-generate','-fcoverage-mapping'],cwd=build,check=True)
lib='libruby.4.1-static.a'
shutil.copy2(build/lib,tmp/lib)
sp.run(['ar','r',lib,'float_zmij.o'],cwd=tmp,check=True)
sp.run(['ranlib',lib],cwd=tmp,check=True)
cmd=compile_cmd('float_zmij.o','ruby',' -o ruby ')
cmd[cmd.index('-o')+1]=str(tmp/'ruby')
assert lib in cmd or '-lruby.4.1-static' in cmd
arg=lib if lib in cmd else '-lruby.4.1-static'
cmd[cmd.index(arg)]=str(tmp/lib)
sp.run([*cmd,'-fprofile-instr-generate'],cwd=build,check=True)
args=[str(tmp/'ruby'),'--disable-gems','-I'+str(next((build/'.ext').glob('*-darwin*'))),'-I'+str(work/'src-switch/benchmark/lib'),'-r'+str(work/'src-switch/benchmark/dtoa_results/2026-12-08-pr19309-float-conversion/select.rb')]
counts=[]
for api in ['v.to_s','Marshal.dump(v)','sprintf("%.3g",v)']:
    for n in ['zmij','dtoa','schubfach','fpfmt','fpconv']:
        if api.startswith('sprintf') and n!='zmij': continue
        for val in ['12500.0','12.375','9007199254740992.0']:
            (tmp/'probe.profraw').unlink(missing_ok=True)
            env=os.environ|{'LLVM_PROFILE_FILE':str(tmp/'probe.profraw'),'DTOA_SUITE_BACKEND':n}
            sp.run([*args,'-e',f'v={val}; 7.times {{ {api} }}'],cwd=tmp,env=env,check=True)
            sp.run(['xcrun','llvm-profdata','merge','-sparse','probe.profraw','-o','probe.profdata'],cwd=tmp,check=True)
            data=json.loads(sp.check_output(['xcrun','llvm-cov','export',str(tmp/'ruby'),'-instr-profile','probe.profdata',str(src)],cwd=tmp))
            seg=next(f['segments'] for f in data['data'][0]['files'] if f['filename']==str(src))
            hits=[s for s in seg if s[0]<line or s[0]==line and s[1]<=5][-1][2]
            assert hits==(7 if val=='12500.0' and n=='zmij' else 0), (api,n,val,hits)
            counts.append(dict(call=api,backend=n,value=val,calls=7,integer_path=hits))
(work/'results-final/route-counts.json').write_text(json.dumps(counts,indent=2)+'\n')
