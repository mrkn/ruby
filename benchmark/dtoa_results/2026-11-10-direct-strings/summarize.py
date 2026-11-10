import csv
import json
import math
import re
import statistics
from pathlib import Path

result_dir = Path(__file__).resolve().parent
metadata = json.loads((result_dir / 'input_metadata.json').read_text())
backends = ['dtoa', 'zmij', 'fpconv', 'schubfach']
digits = [f'd{i:02d}' for i in range(1, 18)]
expected = {
    'strings_digits': ({(f'{b}_string_{p}', 'bench') for b in backends for p in digits}, 5),
    'strings_mixed': ({(f'{b}_string_mixed', 'bench') for b in backends}, 7),
    'public_to_s': ({('to_s_mixed', b) for b in ['master', 'zmij', 'pr19309']}, 7),
}
summary = {}
for section, (wanted, repeats) in expected.items():
    raw = json.loads((result_dir / f'{section}.json').read_text())
    rows = []
    keys = set()
    for record in raw['results']:
        job, context = record['job'], record['context']
        assert (job, context) not in keys
        keys.add((job, context))
        rates = record['all_datasets_per_second']
        assert len(rates) == repeats
        assert all(isinstance(r, (int, float)) and math.isfinite(r) and r > 0 for r in rates)
        assert math.isclose(record['datasets_per_second'], statistics.median(rates), rel_tol=1e-12)
        assert record['loop_count'] > 0
        if section.startswith('strings_'):
            backend, pool = re.fullmatch(r'(dtoa|zmij|fpconv|schubfach)_string_(d\d\d|mixed)', job).groups()
        else:
            backend, pool = context, 'mixed'
        count = metadata['pools'][pool]['count']
        ns = [1e9 / rate / count for rate in rates]
        rows.append({
            'job': job, 'context': context, 'backend': backend, 'pool': pool,
            'values_per_dataset': count,
            'median_ns_per_value': statistics.median(ns),
            'min_ns_per_value': min(ns), 'max_ns_per_value': max(ns),
            'stdev_ns_per_value': statistics.stdev(ns),
            'repetitions': len(ns), 'loop_count': record['loop_count'],
            'all_ns_per_value': ns,
        })
    assert keys == wanted, (section, keys ^ wanted)
    fields = [key for key in rows[0] if key != 'all_ns_per_value']
    with (result_dir / f'{section}.csv').open('w', newline='') as out:
        writer = csv.DictWriter(out, fieldnames=fields, lineterminator='\n')
        writer.writeheader()
        writer.writerows({key: value for key, value in row.items() if key in fields} for row in rows)
    summary[section] = rows
(result_dir / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
print(f"{sum(map(len, summary.values()))} cases, "
      f"{sum(row['repetitions'] for rows in summary.values() for row in rows)} repetitions validated")
for section in ['strings_mixed', 'public_to_s']:
    print(section)
    for row in summary[section]:
        print(row['backend'], f"{row['median_ns_per_value']:.2f}",
              f"[{row['min_ns_per_value']:.2f}, {row['max_ns_per_value']:.2f}] ns/value")
