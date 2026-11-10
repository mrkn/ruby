import json, os, pathlib, random, subprocess
result_dir=pathlib.Path(__file__).resolve().parent
root=result_dir.parents[2]
pr=pathlib.Path(os.environ.get('RUBY_DTOA_PR_ROOT', '/Users/mrkn/.codex/worktrees/ruby-pr19309/ruby'))
contexts={'benchmark_core':(root,'build-benchmark','core'), 'benchmark_zmij':(root,'build-benchmark','zmij'),
          'benchmark_schubfach':(root,'build-benchmark','schubfach'), 'pr_core':(pr,'build-pr19309','core')}
order=[(r,name) for r in range(5) for name in contexts]
random.Random(0).shuffle(order)
env={k:v for k,v in os.environ.items() if k not in ('RUBYOPT','RUBYLIB')}
env['LC_ALL']='C'
rows=[]
for r,name in order:
    src,build,method=contexts[name]
    cmd=[str(src/build/'ruby'),'--disable-gems','-I'+str(src/'lib'),'-I'+str(src/build/'.ext/common'),
         '-I'+str(src/build/'.ext/arm64-darwin25'),'-I'+str(root/'benchmark/lib'),str(root/'benchmark/dtoa_paths_probe.rb'),method,'16']
    d=json.loads(subprocess.check_output(cmd,text=True,env=env,cwd=root))
    d.update(context=name,repetition=r,command=cmd)
    rows.append(d)
    (result_dir/'cold_and_warm.json').write_text(json.dumps(rows,indent=2)+'\n')
    print(name,r,[(p['phase'],round(p['wall_ns_per_value'],2),round(p['gc_ns_per_value'],2)) for p in d['results']],flush=True)
