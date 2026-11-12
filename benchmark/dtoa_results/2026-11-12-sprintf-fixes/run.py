"""Measure the production Marshal/sprintf APIs in rotating executable triads."""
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
data_dir = Path(settings['data_dir'])
env = {k: v for k, v in os.environ.items() if k not in ('RUBYOPT', 'RUBYLIB')}
env.update(LC_ALL='C', RUBY_DTOA_API_DATA=str(data_dir))


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2, allow_nan=False) + '\n')


def child(name):
    build = settings['builds'][name]
    path = Path(build['build_dir'])
    return [str(path / 'ruby'), '--disable-gems', '-I' + str(root / 'lib'),
            '-I' + str(path / '.ext/common'), '-I' + str(path / '.ext/arm64-darwin25'),
            '-I' + str(root / 'benchmark/lib')]


def verify():
    checks = {}
    for name in settings['builds']:
        text = subprocess.check_output(child(name) + [str(out / 'worker.rb'), 'verify', str(out / 'jobs.json')],
                                       cwd=root, env=env, text=True)
        checks[name] = json.loads(text)
    assert len({r['marshal_sha256'] for r in checks.values()}) == 1
    assert checks['master']['marshal_values'] == checks['zmij']['marshal_values'] == 10000
    by_name = {r['name']: r for r in checks['master']['sprintf']}
    for row in checks['zmij']['sprintf']:
        if '_a_' in row['name']:
            assert row['sha256'] == by_name[row['name']]['sha256']
        else:
            assert row['oracle_differences'] == 0, row
    for name in ['before', 'zero']:
        assert checks[name]['sprintf'] == checks['zmij']['sprintf']
    write_json(out / 'verification.json', checks)
    digits = {}
    for name in ['before', 'zero', 'zmij']:
        digits[name] = json.loads(subprocess.check_output(
            child(name) + [str(out / 'verify_digits.rb')], cwd=root, env=env, text=True))
    assert len({row['sha256'] for row in digits.values()}) == 1
    write_json(out / 'digits_verification.json', digits)
    work = json.loads(subprocess.check_output(child('zmij') + [str(out / 'verify_work.rb')],
                                            cwd=root, env=env, text=True))
    write_json(out / 'work_verification.json', work)


def measure():
    path = out / 'samples.json'
    assert not path.exists(), 'Refusing to overwrite previous samples'
    jobs = json.loads((out / 'jobs.json').read_text())['benchmark']
    rows = []
    for repetition in range(settings['repetitions']):
        indices = list(range(len(jobs)))
        offset = repetition % len(jobs)
        indices = indices[offset:] + indices[:offset]
        if repetition % 2:
            indices.reverse()
        for index in indices:
            names = settings['measurement_contexts'][:]
            offset = (repetition + index) % len(names)
            names = names[offset:] + names[:offset]
            if (repetition + index) % 2:
                names.reverse()
            for name in names:
                started = datetime.datetime.now(datetime.timezone.utc).isoformat()
                text = subprocess.check_output(child(name) + [str(out / 'worker.rb'), 'sample',
                           str(out / 'jobs.json'), str(index), str(settings['target_cpu_seconds'])],
                           cwd=root, env=env, text=True)
                row = json.loads(text)
                assert row['job'] == jobs[index]['name'] and row['cpu_seconds'] >= settings['target_cpu_seconds']
                row.update(context=name, repetition=repetition, started_at_utc=started,
                           finished_at_utc=datetime.datetime.now(datetime.timezone.utc).isoformat())
                rows.append(row)
                write_json(path, {'results': rows})
                print(f"{repetition}/{row['job']}/{name}: wall {1e9 * row['wall_seconds'] / row['values']:.2f}, "
                      f"CPU {1e9 * row['cpu_seconds'] / row['values']:.2f} ns/value; "
                      f"wall/CPU {row['wall_seconds'] / row['cpu_seconds']:.2f}", flush=True)


if __name__ == '__main__':
    for b in settings['builds'].values():
        assert hashlib.sha256(Path(b['build_dir'], 'ruby').read_bytes()).hexdigest() == b['sha256']
    inputs = json.loads((out / 'input_metadata.json').read_text())
    for name, pool in inputs['pools'].items():
        assert hashlib.sha256((data_dir / (name + '.bin')).read_bytes()).hexdigest() == pool['sha256']
    for name, key in [('expected.json', 'expected_sha256'), ('marshal.dump', 'marshal_payload_sha256')]:
        assert hashlib.sha256((data_dir / name).read_bytes()).hexdigest() == inputs[key]
    parsed = json.loads(subprocess.check_output([settings['driver_ruby'], '-ryaml', '-rjson', '-e',
        'puts JSON.generate(YAML.load_file(ARGV.fetch(0)))', str(root / 'benchmark/dtoa_marshal_sprintf.yml')], text=True))
    assert parsed == json.loads((out / 'jobs.json').read_text())
    actions = {'verify': verify, 'measure': measure}
    for action in sys.argv[1:] or ['verify', 'measure']:
        actions[action]()
