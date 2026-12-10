"""Validate all samples and regenerate summary.json and timings.csv."""
import csv
import json
import math
import statistics
from collections import defaultdict
from pathlib import Path

result_dir = Path(__file__).resolve().parent


def read(name):
    return json.loads((result_dir / name).read_text())


def stats(values):
    assert values and all(math.isfinite(x) and x >= 0 for x in values)
    return {'median': statistics.median(values), 'min': min(values), 'max': max(values),
            'samples': len(values), 'all': values}


summary = {'duration_ranges_seconds': {}}
public = read('public_steady.json')['results']
assert len(public) == 21
assert {(r['context'], r['repetition']) for r in public} == {
    (name, i) for name in ['master', 'zmij', 'pr19309'] for i in range(7)}
groups = defaultdict(list)
for row in public:
    assert row['all_datasets_per_second'] == [row['datasets_per_second']]
    assert row['loop_count'] > (0 if row['context'] == 'master' else 1)
    assert math.isclose(row['loop_count'] / row['duration_seconds'],
                        row['datasets_per_second'], rel_tol=1e-12)
    groups[row['context']].append(row)
summary['public_steady'] = {
    name: {'ns_per_value': stats([1e9 / r['datasets_per_second'] / 1_700_000 for r in rows]),
           'durations_seconds': [r['duration_seconds'] for r in rows],
           'loop_counts': [r['loop_count'] for r in rows]}
    for name, rows in groups.items()}
public_rounds = {(r['context'], r['repetition']): r for r in public}
summary['public_pr_over_zmij'] = stats([
    public_rounds['zmij', i]['datasets_per_second'] / public_rounds['pr19309', i]['datasets_per_second']
    for i in range(7)])
durations = [r['duration_seconds'] for r in public]
summary['duration_ranges_seconds']['public_steady'] = {'min': min(durations), 'max': max(durations)}

same = read('same_binary.json')['results']
assert len(same) == 2 and {r['job'] for r in same} == {'zmij_receiver', 'schubfach_receiver'}
summary['same_binary'] = {}
durations = [r['loop_count'] / rate for r in same for rate in r['all_datasets_per_second']]
assert min(durations) >= 2.0
summary['duration_ranges_seconds']['same_binary'] = {'min': min(durations), 'max': max(durations)}
for row in same:
    assert row['context'] == 'bench' and row['loop_count'] == 16
    rates = row['all_datasets_per_second']
    assert len(rates) == 7 and all(x > 0 for x in rates)
    assert math.isclose(statistics.median(rates), row['datasets_per_second'], rel_tol=1e-12)
    assert math.isclose(row['loop_count'] / row['duration_seconds'],
                        row['datasets_per_second'], rel_tol=1e-12)
    summary['same_binary'][row['job']] = stats([1e9 / rate / 1_700_000 for rate in rates])

backends = ['dtoa', 'zmij', 'fpconv', 'schubfach']
for filename, pools, repeats, count in [
    ('strings_digits.json', [f'd{i:02}' for i in range(1, 18)], 5, 100_000),
    ('strings_mixed.json', ['mixed'], 7, 1_700_000),
]:
    rows = read(filename)['results']
    assert len(rows) == len(pools) * 4
    assert {r['job'] for r in rows} == {f'{b}_string_{p}' for b in backends for p in pools}
    section = summary[Path(filename).stem] = {}
    durations = [r['loop_count'] / rate for r in rows for rate in r['all_datasets_per_second']]
    summary['duration_ranges_seconds'][Path(filename).stem] = {'min': min(durations), 'max': max(durations)}
    for row in rows:
        assert row['context'] == 'bench' and row['loop_count'] > 0
        rates = row['all_datasets_per_second']
        assert len(rates) == repeats and all(x > 0 for x in rates)
        assert math.isclose(statistics.median(rates), row['datasets_per_second'], rel_tol=1e-12)
        assert math.isclose(row['loop_count'] / row['duration_seconds'],
                            row['datasets_per_second'], rel_tol=1e-12)
        if filename == 'strings_mixed.json':
            assert row['loop_count'] == (2 if row['job'].startswith('dtoa_') else 16)
            assert min(row['loop_count'] / rate for rate in rates) >= 2.0
        section[row['job']] = stats([1e9 / rate / count for rate in rates])

rows = read('paired.json')['results']
routes = {'core', 'pr_receiver', 'zmij_helper', 'schubfach_helper'}
assert len(rows) == 12 * len(routes)
by_round = {(r['round'], r['phase']): r for r in rows}
assert set(by_round) == {(i, route) for i in range(12) for route in routes}
paired = summary['paired'] = {}
for route in sorted(routes):
    samples = [by_round[i, route] for i in range(12)]
    for row in samples:
        assert row['values'] == 6_800_000 and row['passes'] == 4
        assert 0 <= row['allocated_objects'] - row['values'] < 100
    paired[route] = {field: stats([r[field] for r in samples]) for field in [
        'wall_ns_per_value', 'cpu_ns_per_value', 'gc_ns_per_value', 'minor_gc_count', 'major_gc_count']}
ratios = [by_round[i, 'pr_receiver']['wall_ns_per_value'] / by_round[i, 'core']['wall_ns_per_value']
          for i in range(12)]
paired['pr_over_zmij_ratio'] = stats(ratios)
paired['pr_over_zmij_cpu_ratio'] = stats([
    by_round[i, 'pr_receiver']['cpu_ns_per_value'] / by_round[i, 'core']['cpu_ns_per_value']
    for i in range(12)])
paired['zmij_faster_rounds'] = sum(r > 1 for r in ratios)

verification = read('verification.json')
assert set(verification['checked_per_backend']) == set(backends)
assert set(verification['checked_per_backend'].values()) == {1_801_866}
assert all(verification['text_differences_from_dtoa'].get(b, 0) == 0 for b in ['dtoa', 'zmij', 'schubfach'])
summary['verification'] = verification
summary['validated_samples'] = {'public': 21, 'same_binary': 14, 'strings_digits': 340,
                                'strings_mixed': 28, 'paired': 48}
(result_dir / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
with (result_dir / 'timings.csv').open('w') as f:
    writer = csv.writer(f, lineterminator='\n')
    writer.writerow(['comparison', 'case', 'median_ns_per_value', 'min_ns_per_value',
                     'max_ns_per_value', 'samples'])
    sections = dict(summary)
    sections['public_steady'] = {k: v['ns_per_value'] for k, v in summary['public_steady'].items()}
    sections['paired'] = {k: paired[k]['wall_ns_per_value'] for k in sorted(routes)}
    for section in ['public_steady', 'same_binary', 'strings_mixed', 'strings_digits', 'paired']:
        for name, values in sections[section].items():
            writer.writerow([section, name, values['median'], values['min'], values['max'], values['samples']])

print('Validated 403 benchmark-driver samples and 48 paired samples.')
for section in ['public_steady', 'same_binary', 'strings_mixed']:
    print(section)
    for name, values in sections[section].items():
        print(f"  {name}: {values['median']:.2f} ns/value ({values['min']:.2f}-{values['max']:.2f})")
print(f"Paired: Zmij faster in {paired['zmij_faster_rounds']}/12 rounds; "
      f"median PR/Zmij={statistics.median(ratios):.3f}")
