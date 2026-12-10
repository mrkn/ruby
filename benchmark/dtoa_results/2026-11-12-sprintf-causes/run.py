"""Controlled single-binary experiments. Diagnostic variants are not production changes."""
import datetime
import hashlib
import json
import math
import os
import statistics
import struct
import subprocess
import sys
from pathlib import Path

out = Path(__file__).resolve().parent
root = out.parents[2]
work = root / 'build-sprintf-diagnosis-20261112'
data_dir = work / 'data'
binary = work / 'build/miniruby'
original_build = root / 'build-remeasure-20261112-zmij'
original = [str(original_build / 'ruby'), '--disable-gems', '-I' + str(root / 'lib'),
            '-I' + str(original_build / '.ext/common'), '-I' + str(original_build / '.ext/arm64-darwin25'),
            '-r-test-/float']
variants = ['native', 'gay', 'digits', 'coeff_cache', 'early_zero', 'cap_big', 'cap_fixed', 'digits_early', 'coeff_digits']
base_cases = ['g50', 'f50', 'f1000']


def save(path, data):
    path.write_text(json.dumps(data, indent=2, allow_nan=False) + '\n')


def environment(variant):
    env = {k: v for k, v in os.environ.items() if k not in ('RUBYOPT', 'RUBYLIB')}
    env.update(LC_ALL='C', RUBY_DTOA_PROBE=variant, RUBY_DTOA_PROBE_DATA=str(data_dir))
    return env


def prepare():
    data_dir.mkdir(exist_ok=True)
    previous = root / 'build-api-benchmark-20261112/data'
    groups = {}
    for name in ['wide', 'typical']:
        groups[name] = list(struct.unpack('d' * 1000, (previous / (name + '.bin')).read_bytes()))
    tiny = lambda x: x != 0 and float(format(x, '.50f')) == 0
    def exact_digits(x):
        if x == 0:
            return 1
        n, d = abs(x).as_integer_ratio()
        return len(str(n * 5 ** (d.bit_length() - 1)).rstrip('0'))
    groups['f_zero'] = [v for v in groups['wide'] if tiny(v)]
    groups['f_other'] = [v for v in groups['wide'] if not tiny(v)]
    groups['g_long'] = [v for v in groups['wide'] if exact_digits(v) > 50]
    groups['g_short'] = [v for v in groups['wide'] if exact_digits(v) <= 50]
    threshold = 5e-51
    edges = [0.0, -0.0, 0.1, -0.1, 5.015, 5.025, sys.float_info.min, sys.float_info.max,
             math.ulp(0.0), math.nextafter(sys.float_info.min, 0), 1e23, 1e-50,
             math.nextafter(threshold, 0), threshold, math.nextafter(threshold, math.inf)]
    edges += [-v for v in edges if v != 0]
    groups['edges'] = edges
    metadata = {'pools': {}, 'classifier': 'f_zero: nonzero value rounded to signed zero by CPython .50f; g_long: exact decimal coefficient longer than 50 digits',
                'early_zero_safe_cutoff_hex': math.nextafter(threshold, 0).hex()}
    for name, values in groups.items():
        content = struct.pack('d' * len(values), *values)
        (data_dir / (name + '.bin')).write_bytes(content)
        metadata['pools'][name] = {'count': len(values), 'sha256': hashlib.sha256(content).hexdigest()}
    save(out / 'input_metadata.json', metadata)


def decode(content):
    rows = []
    offset = 0
    while offset < len(content):
        size, = struct.unpack_from('<I', content, offset)
        offset += 4
        text = content[offset:offset + size]
        offset += size
        size, = struct.unpack_from('<I', content, offset)
        offset += 4
        digits = content[offset:offset + size]
        offset += size
        decpt, sign = struct.unpack_from('<ii', content, offset)
        offset += 8
        rows.append((text, digits, decpt, sign))
    assert offset == len(content)
    return rows


def verify():
    cases = base_cases + ['edge_g50', 'edge_f50', 'edge_f1000']
    reference = {}
    for case in cases:
        reference[case] = decode(subprocess.check_output(original + [str(out / 'worker.rb'), case, 'api', 'verify'], env=environment('native')))
    results = []
    for variant in variants:
        for case in cases:
            raw = subprocess.check_output([str(binary), str(out / 'worker.rb'), case, 'api', 'verify'], env=environment(variant))
            rows = decode(raw)
            assert len(rows) == len(reference[case])
            text_equal = all(a[0] == b[0] for a, b in zip(rows, reference[case]))
            # Gay's valid zero digit/decpt convention can differ from the adapter.
            tuples_equal = rows == reference[case]
            if not text_equal or (variant != 'gay' and not tuples_equal):
                mismatches = [(i, a, b) for i, (a, b) in enumerate(zip(rows, reference[case])) if a != b]
                raise AssertionError((variant, case, mismatches[:3]))
            results.append({'variant': variant, 'case': case, 'values': len(rows), 'formatted_text_equal': text_equal,
                            'raw_tuple_equal': tuples_equal, 'sha256': hashlib.sha256(raw).hexdigest()})
        print('verified', variant, flush=True)
    save(out / 'verification.json', {'reference': str(original_build / 'ruby'), 'results': results})


def sample(case, route, variant, repetition, comparison, target=0.6):
    started = datetime.datetime.now(datetime.timezone.utc).isoformat()
    text = subprocess.check_output([str(binary), str(out / 'worker.rb'), case, route, 'sample', str(target)], env=environment(variant), text=True)
    fields = text.strip().split('\t')
    assert len(fields) == 12, fields
    values, passes = map(int, fields[:2])
    cpu, wall = map(float, fields[2:4])
    counters = list(map(int, fields[4:]))
    assert cpu >= target and values > 0 and counters[0] == values
    if variant in ['coeff_cache', 'coeff_digits']:
        assert counters[3] == 0, counters
    return {'case': case, 'route': route, 'variant': variant, 'comparison': comparison, 'repetition': repetition,
            'values': values, 'passes': passes, 'cpu_seconds': cpu, 'wall_seconds': wall,
            'cpu_ns_per_value': cpu * 1e9 / values, 'wall_ns_per_value': wall * 1e9 / values,
            'calls': counters[0], 'early_zero_hits': counters[1], 'coefficient_cache_hits': counters[2],
            'coefficient_cache_misses': counters[3], 'exact_digits_generated': counters[4],
            'maximum_exact_digits': counters[5], 'precision_cap_hits': counters[6],
            'full_coefficient_calls': counters[7], 'started_at_utc': started,
            'finished_at_utc': datetime.datetime.now(datetime.timezone.utc).isoformat()}


def measure():
    path = out / 'samples.json'
    assert not path.exists(), 'Refusing to overwrite measurements'
    selected = {
        'g50': ['gay', 'digits', 'coeff_cache', 'coeff_digits'],
        'f50': ['gay', 'digits', 'coeff_cache', 'early_zero', 'digits_early'],
        'f1000': ['gay', 'digits', 'cap_big', 'cap_fixed'],
    }
    pairs = [(case, route, variant) for case, variants in selected.items()
             for route in ['api', 'raw'] for variant in variants]
    rows = []
    for repetition in range(7):
        order = pairs[repetition % len(pairs):] + pairs[:repetition % len(pairs)]
        if repetition % 2:
            order.reverse()
        for index, (case, route, variant) in enumerate(order):
            names = ['native', variant]
            if (index + repetition) % 2:
                names.reverse()
            pair = []
            for name in names:
                row = sample(case, route, name, repetition, variant)
                rows.append(row)
                pair.append(row)
                save(path, {'results': rows})
            by_name = {r['variant']: r for r in pair}
            ratio = by_name[variant]['cpu_ns_per_value'] / by_name['native']['cpu_ns_per_value']
            print(f'{repetition}/{case}/{route}/{variant}: CPU variant/native={ratio:.3f}', flush=True)


def subgroups():
    path = out / 'subgroups.json'
    assert not path.exists()
    rows = []
    cases = ['g50_long', 'g50_short', 'f50_zero', 'f50_other']
    for repetition in range(5):
        order = cases[repetition % 4:] + cases[:repetition % 4]
        for i, case in enumerate(order):
            names = ['native', 'gay'] if (i + repetition) % 2 == 0 else ['gay', 'native']
            for name in names:
                rows.append(sample(case, 'raw', name, repetition, 'gay'))
                save(path, {'results': rows})
        print('subgroups', repetition, flush=True)


if __name__ == '__main__':
    actions = {'prepare': prepare, 'verify': verify, 'measure': measure, 'subgroups': subgroups}
    for action in sys.argv[1:] or actions:
        actions[action]()
