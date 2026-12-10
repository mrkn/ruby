"""Measure the production Marshal/sprintf APIs in alternating executable pairs."""
import datetime
import hashlib
import json
import math
import os
import struct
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


def prepare():
    data_dir.mkdir(exist_ok=True)
    previous = root / 'build-benchmark/dtoa-data'
    wide = (previous / 'precision.bin').read_bytes()
    mixed = (previous / 'mixed.bin').read_bytes()
    typical = [0.0, -0.0, 0.1, 1.0 / 3, 2.675, 5.015, 5.025, 1234.56789]
    state = 0
    while len(typical) < 1000:
        state = (214013 * state + 2531011) & 0xffffffff
        typical.append((state - 2**31) / 2**18)
    edges = [0.0, -0.0, float('inf'), -float('inf'), float('nan'),
             sys.float_info.min, sys.float_info.max, math.ulp(0.0),
             math.nextafter(sys.float_info.min, 0.0), 0.1, 1e23, 5.015, 5.025]
    marshal = struct.pack('d' * len(edges), *edges) + mixed[:(10000 - len(edges)) * 8]
    pools = {'typical': struct.pack('d' * len(typical), *typical), 'wide': wide, 'marshal': marshal}
    metadata = {'generator_python': sys.version, 'source': 'frozen dtoa precision/mixed pools plus a seed-0 LCG typical pool',
                'typical_lcg': '(214013 * state + 2531011) & 0xffffffff; (state - 2**31) / 2**18', 'pools': {}}
    for name, content in pools.items():
        (data_dir / (name + '.bin')).write_bytes(content)
        metadata['pools'][name] = {'count': len(content) // 8, 'sha256': hashlib.sha256(content).hexdigest()}
    formats = [('f6', '%f'), ('e6', '%e'), ('g6', '%g'), ('f0', '%.0f'), ('f2', '%.2f'),
               ('g17', '%.17g'), ('e17', '%.17e'), ('g50', '%.50g'), ('f50', '%.50f'),
               ('g200', '%.200g'), ('f1000', '%.1000f'), ('a', '%a')]
    jobs = []
    for name, setup, script in [
        ('marshal_dump_scalar', "values = DtoaApiBenchmark.values('marshal'); operations_per_pass = values.length", 'values.each {|value| Marshal.dump(value)}'),
        ('marshal_dump_array', "values = DtoaApiBenchmark.values('marshal'); operations_per_pass = 1", 'Marshal.dump(values)'),
        ('marshal_load_array', "values = DtoaApiBenchmark.values('marshal'); payload = DtoaApiBenchmark.payload; operations_per_pass = 1", 'Marshal.load(payload)'),
        ('marshal_dump_load_array', "values = DtoaApiBenchmark.values('marshal'); operations_per_pass = 1", 'Marshal.load(Marshal.dump(values))'),
        ('marshal_dump_integer_control', 'values = (0...10000).to_a; operations_per_pass = 1', 'Marshal.dump(values)'),
    ]:
        jobs.append({'name': name, 'prelude': setup + '; values_per_pass = values.length', 'script': script})
    expected = {}
    for pool in ['typical', 'wide']:
        values = struct.unpack('d' * (len(pools[pool]) // 8), pools[pool])
        for label, fmt in formats:
            name = f'sprintf_{label}_{pool}'
            setup = f"values = DtoaApiBenchmark.values('{pool}'); format = '{fmt}'.freeze; values_per_pass = operations_per_pass = values.length"
            jobs.append({'name': name, 'prelude': setup, 'script': 'values.each {|value| sprintf(format, value)}'})
            if label != 'a':
                spec = fmt[1:]
                expected[name] = [format(v, spec) for v in values]
    document = {'prelude': "require 'dtoa_api_benchmark'", 'benchmark': jobs}
    lines = ['# Production APIs; input preparation is outside the timed script.',
             'prelude: "require \'dtoa_api_benchmark\'"', '', 'benchmark:']
    for job in jobs:
        lines += ['  - name: ' + json.dumps(job['name']),
                  '    prelude: ' + json.dumps(job['prelude']),
                  '    script: ' + json.dumps(job['script'])]
    yaml = root / 'benchmark/dtoa_marshal_sprintf.yml'
    text = '\n'.join(lines) + '\n'
    if yaml.exists():
        assert yaml.read_text() == text
    else:
        yaml.write_text(text)
    parsed = json.loads(subprocess.check_output([settings['driver_ruby'], '-ryaml', '-rjson', '-e',
                        'puts JSON.generate(YAML.load_file(ARGV.fetch(0)))', str(yaml)], text=True))
    assert parsed == document
    write_json(out / 'jobs.json', document)
    write_json(data_dir / 'expected.json', expected)
    metadata['oracle'] = 'CPython float.__format__, exact binary64 formatting with ties to even; hexadecimal is checked between builds'
    metadata['expected_sha256'] = hashlib.sha256((data_dir / 'expected.json').read_bytes()).hexdigest()
    subprocess.run(child('master') + ['-rdtoa_api_benchmark', '-e',
                   "File.binwrite(ARGV.fetch(0), Marshal.dump(DtoaApiBenchmark.values('marshal')))",
                   str(data_dir / 'marshal.dump')], env=env, check=True)
    metadata['marshal_payload_sha256'] = hashlib.sha256((data_dir / 'marshal.dump').read_bytes()).hexdigest()
    write_json(out / 'input_metadata.json', metadata)


def verify():
    checks = {}
    for name in settings['builds']:
        text = subprocess.check_output(child(name) + [str(out / 'worker.rb'), 'verify', str(out / 'jobs.json')],
                                       cwd=root, env=env, text=True)
        checks[name] = json.loads(text)
    assert checks['master']['marshal_sha256'] == checks['zmij']['marshal_sha256']
    assert checks['master']['marshal_values'] == checks['zmij']['marshal_values'] == 10000
    by_name = {r['name']: r for r in checks['master']['sprintf']}
    for row in checks['zmij']['sprintf']:
        if '_a_' in row['name']:
            assert row['sha256'] == by_name[row['name']]['sha256']
        else:
            assert row['oracle_differences'] == 0, row
    write_json(out / 'verification.json', checks)


def measure():
    path = out / 'samples.json'
    assert not path.exists(), 'Refusing to overwrite previous samples'
    jobs = json.loads((out / 'jobs.json').read_text())['benchmark']
    rows = []
    for repetition in range(7):
        indices = list(range(len(jobs)))
        offset = repetition % len(jobs)
        indices = indices[offset:] + indices[:offset]
        if repetition % 2:
            indices.reverse()
        for index in indices:
            names = ['master', 'zmij']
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
    actions = {'prepare': prepare, 'verify': verify, 'measure': measure}
    for action in sys.argv[1:] or actions:
        actions[action]()
