"""Summarize paired interventions; do not treat ablations as production speedups."""
import csv
import json
import math
import statistics
from pathlib import Path

out = Path(__file__).resolve().parent


def stats(values):
    assert values and all(math.isfinite(v) and v >= 0 for v in values)
    return {'median': statistics.median(values), 'min': min(values), 'max': max(values), 'all': values}


rows = json.loads((out / 'samples.json').read_text())['results']
groups = json.loads((out / 'subgroups.json').read_text())['results']
mixtures = json.loads((out / 'mixtures.json').read_text())['results']
balanced = json.loads((out / 'balanced_mixtures.json').read_text())['results']
assert len(rows) == 364 and len(groups) == 40
assert len(mixtures) == 30
assert len(balanced) == 30
keys = {(r['case'], r['route'], r['comparison']) for r in rows}
assert len(keys) == 26
summary = {'comparisons': {}, 'subgroups': {}, 'mixtures': {}, 'samples': len(rows),
           'balanced_mixtures': {}, 'subgroup_samples': len(groups), 'mixture_samples': len(mixtures),
           'balanced_mixture_samples': len(balanced),
           'cpu_seconds': stats([r['cpu_seconds'] for r in rows + groups + mixtures + balanced]),
           'wall_over_cpu': stats([r['wall_seconds'] / r['cpu_seconds'] for r in rows + groups + mixtures + balanced])}
for r in rows + groups + mixtures + balanced:
    assert r['cpu_seconds'] >= 0.6 and r['calls'] == r['values']
    if r['variant'] in ['coeff_cache', 'coeff_digits']:
        assert r['coefficient_cache_misses'] == 0

for case, route, variant in sorted(keys):
    selected = [r for r in rows if (r['case'], r['route'], r['comparison']) == (case, route, variant)]
    by_key = {(r['repetition'], r['variant']): r for r in selected}
    assert len(selected) == len(by_key) == 14
    assert set(by_key) == {(i, name) for i in range(7) for name in ['native', variant]}
    ratios = [by_key[i, variant]['cpu_ns_per_value'] / by_key[i, 'native']['cpu_ns_per_value'] for i in range(7)]
    entry = {'cpu_ratio_variant_over_native': stats(ratios), 'variant_faster_pairs': sum(r < 1 for r in ratios),
             'variant': variant, 'route': route, 'case': case}
    for name in ['native', variant]:
        samples = [by_key[i, name] for i in range(7)]
        entry[name] = {field: stats([r[field] for r in samples]) for field in ['cpu_ns_per_value', 'wall_ns_per_value']}
        entry[name]['per_call_counters'] = {field: stats([r[field] / r['calls'] for r in samples]) for field in [
            'early_zero_hits', 'coefficient_cache_hits', 'exact_digits_generated', 'precision_cap_hits', 'full_coefficient_calls']}
        entry[name]['maximum_exact_digits'] = max(r['maximum_exact_digits'] for r in samples)
    key = f'{case}/{route}/{variant}'
    summary['comparisons'][key] = entry
    print(f"{key}: CPU variant/native {statistics.median(ratios):.3f} "
          f"({min(ratios):.3f}-{max(ratios):.3f}), faster {entry['variant_faster_pairs']}/7")

for case in ['g50_long', 'g50_short', 'f50_zero', 'f50_other']:
    selected = [r for r in groups if r['case'] == case]
    by_key = {(r['repetition'], r['variant']): r for r in selected}
    assert len(selected) == len(by_key) == 10
    assert set(by_key) == {(i, name) for i in range(5) for name in ['native', 'gay']}
    entry = {'cpu_ratio_native_over_gay': stats([by_key[i, 'native']['cpu_ns_per_value'] /
                  by_key[i, 'gay']['cpu_ns_per_value'] for i in range(5)])}
    for name in ['native', 'gay']:
        samples = [by_key[i, name] for i in range(5)]
        entry[name] = {'cpu_ns_per_value': stats([r['cpu_ns_per_value'] for r in samples]),
                       'maximum_exact_digits': max(r['maximum_exact_digits'] for r in samples),
                       'exact_digits_per_value': stats([r['exact_digits_generated'] / r['values'] for r in samples])}
    summary['subgroups'][case] = entry
    print(f"{case}: CPU native/Gay {entry['cpu_ratio_native_over_gay']['median']:.3f}; "
          f"native {entry['native']['cpu_ns_per_value']['median']:.2f}, Gay {entry['gay']['cpu_ns_per_value']['median']:.2f} ns/value")

for percent in [25, 50, 75]:
    samples = [r for r in mixtures if r['zero_percent'] == percent]
    by_key = {(r['repetition'], r['variant']): r for r in samples}
    assert len(samples) == len(by_key) == 10
    assert set(by_key) == {(i, name) for i in range(5) for name in ['native', 'gay']}
    ratio = stats([by_key[i, 'native']['cpu_ns_per_value'] / by_key[i, 'gay']['cpu_ns_per_value'] for i in range(5)])
    summary['mixtures'][str(percent)] = {'cpu_ratio_native_over_gay': ratio}
    print(f"f50 mixture {percent}%: CPU native/Gay {ratio['median']:.3f}")

for percent in [25, 50, 75]:
    samples = [r for r in balanced if r['zero_percent'] == percent]
    by_key = {(r['repetition'], r['variant']): r for r in samples}
    assert len(samples) == len(by_key) == 10
    assert set(by_key) == {(i, name) for i in range(5) for name in ['native', 'gay']}
    ratio = stats([by_key[i, 'native']['cpu_ns_per_value'] / by_key[i, 'gay']['cpu_ns_per_value'] for i in range(5)])
    summary['balanced_mixtures'][str(percent)] = {'cpu_ratio_native_over_gay': ratio}
    print(f"f50 balanced mixture {percent}%: CPU native/Gay {ratio['median']:.3f}")

(out / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
with (out / 'comparisons.csv').open('w') as f:
    writer = csv.writer(f, lineterminator='\n')
    writer.writerow(['case', 'route', 'variant', 'cpu_variant_over_native_median', 'min', 'max', 'variant_faster_pairs'])
    for entry in summary['comparisons'].values():
        ratio = entry['cpu_ratio_variant_over_native']
        writer.writerow([entry['case'], entry['route'], entry['variant'], ratio['median'], ratio['min'], ratio['max'], entry['variant_faster_pairs']])
