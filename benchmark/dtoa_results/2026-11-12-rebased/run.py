"""Run against the frozen builds in environment.json; preserve existing results."""
import datetime
import hashlib
import json
import os
import shlex
import subprocess
import sys
from pathlib import Path

result_dir = Path(__file__).resolve().parent
root = result_dir.parents[2]
settings = json.loads((result_dir / 'environment.json').read_text())
env = {key: value for key, value in os.environ.items()
       if key not in ('RUBYOPT', 'RUBYLIB', 'RUBY_DTOA_INCLUDE_FUSED')}
env.update(LC_ALL='C', RUBY_DTOA_DATA=settings['data_dir'])
driver = [settings['driver_ruby'], '-I' + str(root / 'benchmark/benchmark-driver/lib'),
          '-I' + str(root / 'benchmark/lib'),
          str(root / 'benchmark/benchmark-driver/exe/benchmark-driver')]


def child(name):
    build = settings['builds'][name]
    src, path = Path(build['source_root']), Path(build['build_dir'])
    return [str(path / 'ruby'), '--disable-gems', '-I' + str(src / 'lib'),
            '-I' + str(path / '.ext/common'), '-I' + str(path / '.ext/arm64-darwin25'),
            '-I' + str(root / 'benchmark/lib')]


def run_logged(cmd, stem, extra_env=None):
    log_path = result_dir / (stem + '.log')
    assert not log_path.exists(), f'Refusing to overwrite {log_path}'
    log_path.parent.mkdir(exist_ok=True)
    print(f'{datetime.datetime.now().astimezone().isoformat()} starting {stem}', flush=True)
    with log_path.open('x') as log:
        subprocess.run(cmd, cwd=root, env=dict(env, **(extra_env or {})),
                       stdout=log, stderr=subprocess.STDOUT, check=True)


def driver_run(yaml, stem, name='bench', duration=6, repeats=7, pattern=None):
    path = result_dir / (stem + '.json')
    assert not path.exists(), f'Refusing to overwrite {path}'
    cmd = driver + [str(yaml), '--output=dtoa_json', f'--run-duration={duration}',
                    f'--repeat-count={repeats}', '--repeat-result=median',
                    '--executables=' + name + '::' + shlex.join(child(name))]
    if pattern:
        cmd.append('--filter=' + pattern)
    run_logged(cmd, stem, {'RUBY_DTOA_RESULT': str(path)})
    data = json.loads(path.read_text())
    for row in data['results']:
        assert row['loop_count'] > 0 and row['datasets_per_second'] > 0
        assert len(row['all_datasets_per_second']) == repeats
        assert all(rate > 0 for rate in row['all_datasets_per_second'])
    return data


def verify():
    run_logged(child('bench') + [str(root / 'benchmark/dtoa_strings_verify.rb')], 'verification')
    data = json.loads((result_dir / 'verification.log').read_text())
    (result_dir / 'verification.json').write_text(json.dumps(data, indent=2) + '\n')


def public():
    rows = []
    started = datetime.datetime.now(datetime.timezone.utc).isoformat()
    for repetition in range(7):
        names = ['master', 'zmij', 'pr19309']
        names = names[repetition % 3:] + names[:repetition % 3]
        if repetition % 2:
            names.reverse()
        for name in names:
            data = driver_run(root / 'benchmark/dtoa_public_steady.yml',
                              f'public_samples/r{repetition}_{name}', name, repeats=1)
            assert len(data['results']) == 1
            row = data['results'][0]
            assert row['context'] == name and row['job'] == 'to_s_mixed'
            assert row['loop_count'] > (0 if name == 'master' else 1)
            row.update(repetition=repetition, started_at=data['started_at'],
                       finished_at=data['finished_at'])
            rows.append(row)
            report = {'started_at': started, 'finished_at': data['finished_at'], 'results': rows}
            (result_dir / 'public_steady.json').write_text(json.dumps(report, indent=2) + '\n')
            print(f"{repetition}/{name}: {1e9 / row['datasets_per_second'] / 1_700_000:.2f} "
                  f"ns/value; loops={row['loop_count']}", flush=True)


def same_binary():
    driver_run(root / 'benchmark/dtoa_paths.yml', 'same_binary')


def strings():
    yaml = result_dir / 'strings.yml'
    driver_run(yaml, 'strings_digits', duration=0.5, repeats=5, pattern='_d[0-9][0-9]$')
    mixed()


def mixed():
    driver_run(result_dir / 'strings_mixed.yml', 'strings_mixed')


def paired():
    run_logged(child('bench') + [str(root / 'benchmark/dtoa_paths_paired.rb'), '12', '4'],
               'paired', {'RUBY_DTOA_PAIRED_RESULT': str(result_dir / 'paired.json')})


if __name__ == '__main__':
    for build in settings['builds'].values():
        assert hashlib.sha256(Path(build['build_dir'], 'ruby').read_bytes()).hexdigest() == build['sha256']
    metadata = json.loads((result_dir / 'input_metadata.json').read_text())
    for name, pool in metadata['pools'].items():
        data = Path(settings['data_dir'], name + '.bin').read_bytes()
        assert len(data) == pool['count'] * 8
        assert hashlib.sha256(data).hexdigest() == pool['sha256']
    stages = {'verify': verify, 'public': public, 'same_binary': same_binary,
              'strings': strings, 'paired': paired}
    for stage in sys.argv[1:] or stages:
        (mixed if stage == 'mixed' else stages[stage])()
