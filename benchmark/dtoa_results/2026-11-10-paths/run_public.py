import datetime
import json
import os
import shlex
import subprocess
from pathlib import Path

result_dir = Path(__file__).resolve().parent
root = result_dir.parents[2]
pr_root = Path(os.environ.get('RUBY_DTOA_PR_ROOT', '/Users/mrkn/.codex/worktrees/ruby-pr19309/ruby'))
driver_ruby = os.environ.get('RUBY_DTOA_DRIVER_RUBY', '/Users/mrkn/.rbenv/versions/4.0.5/bin/ruby')
contexts = {
    'master': (root, 'build-master'),
    'zmij': (root, 'build-zmij'),
    'pr19309': (pr_root, 'build-pr19309'),
}
env = {key: value for key, value in os.environ.items() if key not in ('RUBYOPT', 'RUBYLIB')}
env['LC_ALL'] = 'C'
rows = []
started = datetime.datetime.now(datetime.timezone.utc).isoformat()
samples_dir = result_dir / 'public_samples'
samples_dir.mkdir(exist_ok=True)
for repetition in range(7):
    names = list(contexts)
    names = names[repetition % 3:] + names[:repetition % 3]
    if repetition % 2:
        names.reverse()
    for name in names:
        src, build = contexts[name]
        child = [str(src / build / 'ruby'), '--disable-gems', '-I' + str(src / 'lib'),
                 '-I' + str(src / build / '.ext/common'),
                 '-I' + str(src / build / '.ext/arm64-darwin25'), '-I' + str(root / 'benchmark/lib')]
        cmd = [driver_ruby, '-I' + str(root / 'benchmark/benchmark-driver/lib'),
               '-I' + str(root / 'benchmark/lib'),
               str(root / 'benchmark/benchmark-driver/exe/benchmark-driver'),
               str(root / 'benchmark/dtoa_public_steady.yml'),
               '--output=dtoa_json', '--run-duration=3', '--repeat-count=1',
               '--repeat-result=median', '--executables=' + name + '::' + shlex.join(child)]
        stem = samples_dir / f'r{repetition}_{name}'
        run_env = dict(env, RUBY_DTOA_RESULT=str(stem.with_suffix('.json')))
        with stem.with_suffix('.log').open('w') as log:
            subprocess.run(cmd, cwd=root, env=run_env, stdout=log, stderr=subprocess.STDOUT, check=True)
        data = json.loads(stem.with_suffix('.json').read_text())
        assert len(data['results']) == 1
        row = data['results'][0]
        assert row['context'] == name and row['job'] == 'to_s_mixed'
        assert row['loop_count'] > (0 if name == 'master' else 1)
        row.update(repetition=repetition, started_at=data['started_at'], finished_at=data['finished_at'])
        rows.append(row)
        report = {'started_at': started, 'finished_at': data['finished_at'], 'results': rows}
        (result_dir / 'public_steady.json').write_text(json.dumps(report, indent=2) + '\n')
        ns = 1e9 / row['datasets_per_second'] / 1_700_000
        print(f"{repetition}/{name}: {ns:.2f} ns/value, "
              f"{row['duration_seconds']:.3f}s, loops={row['loop_count']}", flush=True)
