"""Validate complete groups of executables and summarize paired API time ratios."""
import csv
import json
import math
import statistics
from pathlib import Path

out = Path(__file__).resolve().parent
settings = json.loads((out / 'environment.json').read_text())
jobs = json.loads((out / 'jobs.json').read_text())['benchmark']
rows = json.loads((out / 'samples.json').read_text())['results']
contexts = settings['measurement_contexts']
repetitions = settings['repetitions']
names = [job['name'] for job in jobs]
expected = {(job, context, repetition) for job in names for context in contexts
            for repetition in range(repetitions)}
by_sample = {(row['job'], row['context'], row['repetition']): row for row in rows}
assert len(rows) == len(by_sample) == len(expected)
assert set(by_sample) == expected
for row in rows:
    assert row['passes'] > 0 and row['values'] > 0 and row['operations'] > 0
    assert row['cpu_seconds'] >= settings['target_cpu_seconds']
    assert row['wall_seconds'] > 0 and row['gc_seconds'] >= 0
    assert row['allocated_objects'] > 0
    assert row['ruby'] == settings['builds'][row['context']]['version']


def stats(values):
    assert values and all(math.isfinite(x) and x >= 0 for x in values)
    return {'median': statistics.median(values), 'min': min(values), 'max': max(values), 'all': values}


summary = {'cases': {}, 'samples': len(rows), 'repetitions': repetitions,
           'cpu_seconds_range': stats([row['cpu_seconds'] for row in rows]),
           'wall_over_cpu': stats([row['wall_seconds'] / row['cpu_seconds'] for row in rows])}
comparisons = [('before', 'master'), ('zmij', 'before'), ('zmij', 'master'), ('off', 'before'), ('zmij', 'off')]
for job in names:
    case = {}
    for name in contexts:
        samples = [by_sample[job, name, i] for i in range(repetitions)]
        case[name] = {field + '_ns_per_value': stats([row[field + '_seconds'] * 1e9 / row['values'] for row in samples])
                      for field in ['wall', 'cpu', 'gc']}
        case[name]['allocated_objects_per_value'] = stats([row['allocated_objects'] / row['values'] for row in samples])
        case[name]['wall_ns_per_operation'] = stats([row['wall_seconds'] * 1e9 / row['operations'] for row in samples])
    for numerator, denominator in comparisons:
        label = numerator + '_over_' + denominator
        for field in ['wall', 'cpu']:
            ratios = [(by_sample[job, numerator, i][field + '_seconds'] / by_sample[job, numerator, i]['values']) /
                      (by_sample[job, denominator, i][field + '_seconds'] / by_sample[job, denominator, i]['values'])
                      for i in range(repetitions)]
            case[field + '_ratio_' + label] = stats(ratios)
            case[field + '_faster_pairs_' + label] = sum(ratio < 1 for ratio in ratios)
    summary['cases'][job] = case

(out / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
with (out / 'timings.csv').open('w') as stream:
    writer = csv.writer(stream, lineterminator='\n')
    writer.writerow(['case'] + [name + '_cpu_ns_per_value' for name in contexts] +
                    ['paired_cpu_ratio_' + a + '_over_' + b for a, b in comparisons] +
                    ['paired_wall_ratio_' + a + '_over_' + b for a, b in comparisons] +
                    ['cpu_faster_pairs_' + a + '_over_' + b for a, b in comparisons])
    for name, case in summary['cases'].items():
        writer.writerow([name] + [case[c]['cpu_ns_per_value']['median'] for c in contexts] +
                        [case['cpu_ratio_' + a + '_over_' + b]['median'] for a, b in comparisons] +
                        [case['wall_ratio_' + a + '_over_' + b]['median'] for a, b in comparisons] +
                        [case['cpu_faster_pairs_' + a + '_over_' + b] for a, b in comparisons])
        print(f"{name}: CPU after/before={case['cpu_ratio_zmij_over_before']['median']:.3f}; "
              f"after/master={case['cpu_ratio_zmij_over_master']['median']:.3f}; "
              f"after faster {case['cpu_faster_pairs_zmij_over_before']}/{repetitions}")
print(f'Validated {len(rows)} production API samples.')
