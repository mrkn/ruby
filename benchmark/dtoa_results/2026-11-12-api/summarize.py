"""Validate paired samples and summarize time per formatted/serialized value."""
import csv
import json
import math
import statistics
from pathlib import Path

out = Path(__file__).resolve().parent
settings = json.loads((out / 'environment.json').read_text())
jobs = json.loads((out / 'jobs.json').read_text())['benchmark']
rows = json.loads((out / 'samples.json').read_text())['results']
names = [j['name'] for j in jobs]
expected = {(job, name, repetition) for job in names for name in ['master', 'zmij'] for repetition in range(7)}
by_sample = {(r['job'], r['context'], r['repetition']): r for r in rows}
assert len(rows) == len(by_sample) == len(expected)
assert set(by_sample) == expected
for row in rows:
    assert row['passes'] > 0 and row['values'] > 0 and row['operations'] > 0
    assert row['cpu_seconds'] >= settings['target_cpu_seconds']
    assert row['wall_seconds'] > 0 and row['gc_seconds'] >= 0
    assert row['allocated_objects'] > 0


def stats(values):
    assert values and all(math.isfinite(x) and x >= 0 for x in values)
    return {'median': statistics.median(values), 'min': min(values), 'max': max(values), 'all': values}


summary = {'cases': {}, 'samples': len(rows), 'repetitions': 7,
           'cpu_seconds_range': stats([r['cpu_seconds'] for r in rows]),
           'wall_over_cpu': stats([r['wall_seconds'] / r['cpu_seconds'] for r in rows])}
for job in names:
    case = {}
    for name in ['master', 'zmij']:
        samples = [by_sample[job, name, i] for i in range(7)]
        case[name] = {field + '_ns_per_value': stats([r[field + '_seconds'] * 1e9 / r['values'] for r in samples])
                      for field in ['wall', 'cpu', 'gc']}
        case[name]['allocated_objects_per_value'] = stats([r['allocated_objects'] / r['values'] for r in samples])
        case[name]['wall_ns_per_operation'] = stats([r['wall_seconds'] * 1e9 / r['operations'] for r in samples])
    for field in ['wall', 'cpu']:
        ratios = [(by_sample[job, 'zmij', i][field + '_seconds'] / by_sample[job, 'zmij', i]['values']) /
                  (by_sample[job, 'master', i][field + '_seconds'] / by_sample[job, 'master', i]['values'])
                  for i in range(7)]
        case[field + '_ratio_zmij_over_master'] = stats(ratios)
        case[field + '_zmij_faster_pairs'] = sum(r < 1 for r in ratios)
    summary['cases'][job] = case

(out / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
with (out / 'timings.csv').open('w') as f:
    writer = csv.writer(f, lineterminator='\n')
    writer.writerow(['case', 'master_cpu_ns_per_value', 'zmij_cpu_ns_per_value', 'paired_cpu_ratio_zmij_over_master',
                     'master_wall_ns_per_value', 'zmij_wall_ns_per_value', 'paired_wall_ratio_zmij_over_master', 'zmij_cpu_faster_pairs'])
    for name, case in summary['cases'].items():
        writer.writerow([name, case['master']['cpu_ns_per_value']['median'], case['zmij']['cpu_ns_per_value']['median'],
                         case['cpu_ratio_zmij_over_master']['median'], case['master']['wall_ns_per_value']['median'],
                         case['zmij']['wall_ns_per_value']['median'], case['wall_ratio_zmij_over_master']['median'],
                         case['cpu_zmij_faster_pairs']])
        print(f"{name}: CPU Z/master={case['cpu_ratio_zmij_over_master']['median']:.3f}; "
              f"wall={case['wall_ratio_zmij_over_master']['median']:.3f}; "
              f"Zmij faster {case['cpu_zmij_faster_pairs']}/7")
print(f'Validated {len(rows)} production API samples.')
