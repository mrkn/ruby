"""Validate all samples and summarize paired CPU, wall and GC timings."""
import csv
import json
import math
import statistics
from pathlib import Path

out = Path(__file__).resolve().parent
settings = json.loads((out / 'environment.json').read_text())
rows = json.loads((out / 'samples.json').read_text())['results']
native_rows = json.loads((out / 'native_samples.json').read_text())['results']
repetitions = settings['repetitions']
backends = settings['backends']
pools = settings['pools']
by_key = {(r['pool'], r['backend'], r['repetition']): r for r in rows}
expected = {(p, b, i) for p in pools for b in backends for i in range(repetitions)}
assert len(rows) == len(by_key) == len(expected) and set(by_key) == expected
native_contexts = ['master', 'zmij', 'pr19309', 'bench_zmij', 'bench_pr19309']
by_native = {(r['context'], r['repetition']): r for r in native_rows}
assert len(native_rows) == len(by_native) == len(native_contexts) * repetitions
assert set(by_native) == {(c, i) for c in native_contexts for i in range(repetitions)}
metadata = json.loads((out / 'input_metadata.json').read_text())['pools']
for row in rows + native_rows:
    assert row['passes'] > 0 and row['cpu_seconds'] >= settings['target_cpu_seconds']
    assert row['values'] == metadata[row['pool']]['count'] * row['passes']
    assert row['allocated_objects'] >= row['values']
    assert row['wall_seconds'] > 0 and row['gc_seconds'] >= 0
    assert row['ruby'] == settings['builds'][row['build']]['version']


def stats(values):
    assert values and all(math.isfinite(x) and x >= 0 for x in values)
    return {'median': statistics.median(values), 'min': min(values), 'max': max(values), 'all': values}


def timings(samples):
    result = {field + '_ns_per_value': stats([r[field + '_seconds'] * 1e9 / r['values'] for r in samples])
              for field in ['wall', 'cpu', 'gc']}
    result['allocated_objects_per_value'] = stats([r['allocated_objects'] / r['values'] for r in samples])
    return result


def ratios(numerator, denominator):
    result = {}
    for field in ['cpu', 'wall']:
        pairs = [(a[field + '_seconds'] / a['values']) / (b[field + '_seconds'] / b['values'])
                 for a, b in zip(numerator, denominator)]
        result[field + '_ratio'] = stats(pairs)
        result[field + '_numerator_faster'] = sum(r < 1 for r in pairs)
    return result


summary = {'matched': {}, 'native': {}, 'matched_samples': len(rows), 'native_samples': len(native_rows),
           'cpu_seconds': stats([r['cpu_seconds'] for r in rows + native_rows]),
           'wall_over_cpu': stats([r['wall_seconds'] / r['cpu_seconds'] for r in rows + native_rows])}
for pool in pools:
    case = {}
    reference = [by_key[pool, 'zmij', i] for i in range(repetitions)]
    for backend in backends:
        samples = [by_key[pool, backend, i] for i in range(repetitions)]
        case[backend] = timings(samples)
        case[backend]['over_zmij'] = ratios(samples, reference)
    summary['matched'][pool] = case
summary['matched_mixed_pr_over_fpconv'] = ratios(
    [by_key['mixed', 'pr19309', i] for i in range(repetitions)],
    [by_key['mixed', 'fpconv', i] for i in range(repetitions)])
for name in native_contexts:
    summary['native'][name] = timings([by_native[name, i] for i in range(repetitions)])
summary['native_comparisons'] = {}
for a, b in [('pr19309', 'zmij'), ('master', 'zmij'), ('bench_pr19309', 'bench_zmij')]:
    summary['native_comparisons'][a + '_over_' + b] = ratios(
        [by_native[a, i] for i in range(repetitions)], [by_native[b, i] for i in range(repetitions)])
(out / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
with (out / 'timings.csv').open('w') as stream:
    writer = csv.writer(stream, lineterminator='\n')
    writer.writerow(['pool'] + [b + '_cpu_ns_per_value' for b in backends] +
                    [b + '_paired_cpu_over_zmij' for b in backends])
    for pool, case in summary['matched'].items():
        writer.writerow([pool] + [case[b]['cpu_ns_per_value']['median'] for b in backends] +
                        [case[b]['over_zmij']['cpu_ratio']['median'] for b in backends])
print('Mixed CPU ns/value:', {b: summary['matched']['mixed'][b]['cpu_ns_per_value']['median'] for b in backends})
print('Native CPU ns/value:', {n: summary['native'][n]['cpu_ns_per_value']['median'] for n in native_contexts})
print('Validated', len(rows), 'matched and', len(native_rows), 'native samples.')
