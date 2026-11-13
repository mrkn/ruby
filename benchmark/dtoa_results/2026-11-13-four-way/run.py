"""Measure matched four-way String creation and native Float receivers."""
import datetime
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

out = Path(__file__).resolve().parent
root = out.parents[2]
settings = json.loads((out / 'environment.json').read_text())
env = {key: value for key, value in os.environ.items() if key not in ('RUBYOPT', 'RUBYLIB')}
env.update(LC_ALL='C', RUBY_DTOA_DATA=settings['data_dir'])


def save(path, value):
    path.write_text(json.dumps(value, indent=2, allow_nan=False) + '\n')


def child(name):
    build = settings['builds'][name]
    src, path = Path(build['source_root']), Path(build['build_dir'])
    return [str(path / 'ruby'), '--disable-gems', '-I' + str(src / 'lib'),
            '-I' + str(path / '.ext/common'), '-I' + str(path / '.ext/arm64-darwin25'),
            '-I' + str(root / 'benchmark/lib')]


def sample(build, path, index, target):
    started = datetime.datetime.now(datetime.timezone.utc).isoformat()
    row = json.loads(subprocess.check_output(child(build) + [str(out / 'worker.rb'),
                     str(out / path), str(index), str(target)], cwd=root, env=env, text=True))
    assert row['cpu_seconds'] >= target and row['passes'] > 0
    assert row['ruby'] == settings['builds'][build]['version']
    row.update(build=build, started_at_utc=started,
               finished_at_utc=datetime.datetime.now(datetime.timezone.utc).isoformat())
    return row


def verify():
    output = subprocess.check_output(child('bench') + [str(root / 'benchmark/dtoa_strings_verify.rb')],
                                     cwd=root, env=env, text=True)
    save(out / 'verification.json', json.loads(output))


def matched():
    path = out / 'samples.json'
    assert not path.exists(), 'Refusing to overwrite previous samples'
    jobs = json.loads((out / 'jobs.json').read_text())['benchmark']
    by_name = {job['name']: i for i, job in enumerate(jobs)}
    pools = settings['pools']
    rows = []
    for repetition in range(settings['repetitions']):
        order = list(range(len(pools)))
        offset = repetition % len(order)
        order = order[offset:] + order[:offset]
        if repetition % 2:
            order.reverse()
        for pool_index in order:
            names = settings['backends'][:]
            offset = (repetition + pool_index) % len(names)
            names = names[offset:] + names[:offset]
            if (repetition // len(names) + pool_index) % 2:
                names.reverse()
            for name in names:
                pool = pools[pool_index]
                index = by_name[f'{name}_string_{pool}']
                row = sample('bench', 'jobs.json', index, settings['target_cpu_seconds'])
                row.update(backend=name, pool=pool, repetition=repetition)
                rows.append(row)
                save(path, {'results': rows})
                print(f"matched/{repetition}/{pool}/{name}: "
                      f"CPU {1e9 * row['cpu_seconds'] / row['values']:.2f} ns/value", flush=True)


def native():
    path = out / 'native_samples.json'
    assert not path.exists(), 'Refusing to overwrite previous samples'
    rows = []
    contexts = [('master', 'master', 0), ('zmij', 'zmij', 0), ('pr19309', 'pr19309', 0),
                ('bench_zmij', 'bench', 0), ('bench_pr19309', 'bench', 1)]
    for repetition in range(settings['repetitions']):
        order = contexts[repetition % len(contexts):] + contexts[:repetition % len(contexts)]
        if repetition % 2:
            order.reverse()
        for name, build, index in order:
            row = sample(build, 'native_jobs.json', index, settings['target_cpu_seconds'])
            row.update(context=name, pool='mixed', repetition=repetition)
            rows.append(row)
            save(path, {'results': rows})
            print(f"native/{repetition}/{name}: "
                  f"CPU {1e9 * row['cpu_seconds'] / row['values']:.2f} ns/value", flush=True)


if __name__ == '__main__':
    for build in settings['builds'].values():
        assert hashlib.sha256(Path(build['build_dir'], 'ruby').read_bytes()).hexdigest() == build['sha256']
    metadata = json.loads((out / 'input_metadata.json').read_text())
    for name, pool in metadata['pools'].items():
        data = Path(settings['data_dir'], name + '.bin').read_bytes()
        assert len(data) == pool['count'] * 8 and hashlib.sha256(data).hexdigest() == pool['sha256']
    parsed = json.loads(subprocess.check_output([settings['driver_ruby'], '-ryaml', '-rjson', '-e',
        'puts JSON.generate(YAML.load_file(ARGV.fetch(0)))',
        str(root / 'benchmark/dtoa_four_way_20261113.yml')], text=True))
    assert parsed == json.loads((out / 'jobs.json').read_text())
    stages = {'verify': verify, 'matched': matched, 'native': native}
    for stage in sys.argv[1:] or stages:
        stages[stage]()
