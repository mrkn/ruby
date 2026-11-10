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


summary = {}
public = read('public_steady.json')['results']
assert {(r['context'], r['repetition']) for r in public} == {
    (name, i) for name in ['master', 'zmij', 'pr19309'] for i in range(7)}
assert len(public) == 21
groups = defaultdict(list)
for row in public:
    assert row['all_datasets_per_second'] == [row['datasets_per_second']]
    assert row['loop_count'] > (0 if row['context'] == 'master' else 1)
    assert math.isclose(row['loop_count'] / row['duration_seconds'], row['datasets_per_second'], rel_tol=1e-12)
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

same = read('same_binary.json')['results']
assert len(same) == 2 and {r['job'] for r in same} == {'zmij_receiver', 'schubfach_receiver'}
summary['same_binary'] = {}
for row in same:
    assert row['context'] == 'bench' and row['loop_count'] == 16
    rates = row['all_datasets_per_second']
    assert len(rates) == 7 and all(x > 0 for x in rates)
    assert math.isclose(statistics.median(rates), row['datasets_per_second'], rel_tol=1e-12)
    summary['same_binary'][row['job']] = stats([1e9 / rate / 1_700_000 for rate in rates])

for filename, section, routes in [
    ('paired.json', 'paired', {'core', 'pr_receiver', 'zmij_helper', 'schubfach_helper'}),
    ('fused_trial.json', 'fused_trial', {'core', 'fused', 'pr_receiver', 'zmij_helper', 'schubfach_helper'}),
]:
    rows = read(filename)['results']
    assert len(rows) == 12 * len(routes)
    by_round = {(r['round'], r['phase']): r for r in rows}
    assert set(by_round) == {(i, route) for i in range(12) for route in routes}
    result = {}
    for route in sorted(routes):
        samples = [by_round[i, route] for i in range(12)]
        for r in samples:
            assert r['values'] == 6_800_000 and r['passes'] == 4
            assert 0 <= r['allocated_objects'] - r['values'] < 100
        result[route] = {field: stats([r[field] for r in samples]) for field in [
            'wall_ns_per_value', 'cpu_ns_per_value', 'gc_ns_per_value', 'minor_gc_count', 'major_gc_count']}
    result['pr_over_zmij_ratio'] = stats([
        by_round[i, 'pr_receiver']['wall_ns_per_value'] / by_round[i, 'core']['wall_ns_per_value']
        for i in range(12)])
    if section == 'fused_trial':
        result['original_over_candidate_ratio'] = stats([
            by_round[i, 'core']['wall_ns_per_value'] / by_round[i, 'fused']['wall_ns_per_value']
            for i in range(12)])
    summary[section] = result

cold = read('cold_and_warm.json')
assert len(cold) == 20
cold_groups = defaultdict(list)
for sample in cold:
    assert {r['phase'] for r in sample['results']} == {'cold_one_pass', 'warm_one_pass', 'warm_many_passes'}
    for row in sample['results']:
        assert row['values'] == 1_700_000 * row['passes']
        assert 0 <= row['allocated_objects'] - row['values'] < 100
        cold_groups[sample['context'], row['phase']].append(row)
assert len(cold_groups) == 12 and all(len(rows) == 5 for rows in cold_groups.values())
summary['cold_and_warm'] = {}
for (context, phase), rows in cold_groups.items():
    summary['cold_and_warm'][f'{context}/{phase}'] = {
        field: stats([r[field] for r in rows]) for field in [
            'wall_ns_per_value', 'cpu_ns_per_value', 'gc_ns_per_value', 'minor_gc_count',
            'major_gc_count', 'heap_allocated_pages_before', 'heap_allocated_pages_after']}

ages = read('cold_ages.json')
assert len(ages) == 3
summary['cold_ages'] = {}
for phase in ['cold_one_pass', 'warm_one_pass', 'warm_many_passes']:
    rows = [r for sample in ages for r in sample['results'] if r['phase'] == phase]
    assert len(rows) == 3
    assert all(r['old_objects_after'] >= r['old_objects_before'] for r in rows)
    summary['cold_ages'][phase] = {field: stats([r[field] for r in rows]) for field in [
        'gc_ns_per_value', 'old_objects_before', 'old_objects_after']}

(result_dir / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
with (result_dir / 'timings.csv').open('w', newline='') as out:
    writer = csv.writer(out, lineterminator='\n')
    writer.writerow(['measurement', 'route', 'median_ns_per_value', 'min_ns_per_value', 'max_ns_per_value', 'samples'])
    for section in ['public_steady', 'same_binary']:
        for name, record in summary[section].items():
            record = record['ns_per_value'] if section == 'public_steady' else record
            writer.writerow([section, name, record['median'], record['min'], record['max'], record['samples']])
            print(section, name, f"{record['median']:.2f}", f"[{record['min']:.2f}, {record['max']:.2f}] ns/value")
print('Paired PR/zmij ratio:', summary['paired']['pr_over_zmij_ratio']['median'])
print('Trial original/candidate ratio:', summary['fused_trial']['original_over_candidate_ratio']['median'])
print('Validated all repetitions, loop counts, object counts and medians')
