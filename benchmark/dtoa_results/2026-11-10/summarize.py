import csv
import json
import math
import re
import statistics
from pathlib import Path

result_dir = Path(__file__).resolve().parent
metadata = json.loads((result_dir/'input_metadata.json').read_text())
expected = {'algorithms': (72, 5), 'precision': (24, 5), 'public': (21, 7), 'json': (1, 7)}
summary = {}
for section, (expected_jobs, repeats) in expected.items():
    raw = json.loads((result_dir/f'{section}.json').read_text())
    assert len(raw['results']) == expected_jobs, (section, len(raw['results']))
    rows = []
    keys = set()
    for record in raw['results']:
        job, context = record['job'], record['context']
        assert (job, context) not in keys
        keys.add((job, context))
        rates = record['all_datasets_per_second']
        assert len(rates) == repeats
        assert all(isinstance(rate, (int, float)) and math.isfinite(rate) and rate > 0 for rate in rates)
        assert math.isclose(record['datasets_per_second'], statistics.median(rates), rel_tol=1e-12)
        assert record['loop_count'] > 0
        if section == 'algorithms':
            backend, pool = re.fullmatch(r'(dtoa|zmij|fpconv|schubfach)_(d\d\d|mixed)', job).groups()
        elif section == 'precision':
            backend, mode, precision = re.fullmatch(r'(dtoa|zmij)_(significant|fixed)_p(\d+)', job).groups()
            pool = 'precision'
        else:
            backend = context
            pool = 'mixed' if job.endswith('mixed') else 'precision'
        count = metadata['pools'][pool]['count']
        ns = [1e9 / rate / count for rate in rates]
        row = {
            'job': job, 'context': context, 'backend': backend, 'pool': pool,
            'values_per_dataset': count,
            'median_ns_per_value': statistics.median(ns),
            'min_ns_per_value': min(ns), 'max_ns_per_value': max(ns),
            'stdev_ns_per_value': statistics.stdev(ns),
            'repetitions': len(ns), 'loop_count': record['loop_count'],
            'all_ns_per_value': ns,
        }
        rows.append(row)
    if section == 'algorithms':
        wanted = {(f'{backend}_{pool}', 'bench') for backend in ['dtoa', 'zmij', 'fpconv', 'schubfach']
                  for pool in [f'd{i:02d}' for i in range(1, 18)] + ['mixed']}
    elif section == 'precision':
        wanted = {(f'{backend}_{mode}_p{digits}', 'bench') for backend in ['dtoa', 'zmij']
                  for mode in ['significant', 'fixed'] for digits in [0, 6, 17, 50, 200, 1000]}
    elif section == 'public':
        wanted = {(job, context) for job in ['to_s_mixed', 'sprintf_g6', 'sprintf_g17', 'sprintf_g50',
                   'sprintf_f6', 'sprintf_f50', 'sprintf_f1000'] for context in ['master', 'zmij', 'pr19309']}
    else:
        wanted = {('json_generate_mixed', 'master')}
    assert keys == wanted, (section, keys ^ wanted)
    fields = [key for key in rows[0] if key != 'all_ns_per_value']
    with (result_dir/f'{section}.csv').open('w', newline='') as out:
        writer = csv.DictWriter(out, fieldnames=fields, lineterminator='\n')
        writer.writeheader()
        writer.writerows({key: value for key, value in row.items() if key in fields} for row in rows)
    summary[section] = rows
(result_dir/'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
for section in summary:
    print(section)
    for row in summary[section]:
        if section == 'algorithms' and row['pool'] != 'mixed':
            continue
        print(row['job'], row['context'], round(row['median_ns_per_value'], 3),
              f"[{row['min_ns_per_value']:.3f}, {row['max_ns_per_value']:.3f}] ns")
