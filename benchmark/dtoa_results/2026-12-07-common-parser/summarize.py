import csv
import json
import statistics
import sys
from collections import defaultdict
from pathlib import Path

folder = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parent
pools = ['mixed', *['d%02d' % i for i in range(1,18)]]
stages = ['native','canonical','digits']
implementations = ['zmij','pr20557','schubfach','gay','fpconv']
samples = defaultdict(dict)
for line in (folder/'samples.jsonl').read_text().splitlines():
    r = json.loads(line)
    k = tuple(r[n] for n in ('pool','stage','algorithm'))
    assert r['round'] not in samples[k] and 1 <= r['round'] <= 7
    size = 1700000 if k[0]=='mixed' else 100000
    assert r['cpu_seconds'] >= (1.0 if k[0]=='mixed' else 0.1) and r['values'] == size*r['passes']
    samples[k][r['round']] = 1e9*r['cpu_seconds']/r['values']
expected = [(p,s,a) for p in pools for s in stages for a in (implementations if s=='digits' else implementations[:3])]
assert set(samples)==set(expected) and all(len(group)==7 for group in samples.values())
with (folder/'summary.csv').open('w') as f:
    w = csv.writer(f,lineterminator='\n')
    w.writerow(['pool','stage','algorithm','ns_per_value_median','min','max','paired_ratio_to_zmij_median','paired_ratio_min','paired_ratio_max','rounds_faster_than_zmij'])
    for p,s,a in expected:
        times = samples[p,s,a]
        ratios = [v / samples[p,s,'zmij'][i] for i,v in times.items()]
        w.writerow([p,s,a,*[f'{v:.6f}' for v in (statistics.median(times.values()),min(times.values()),max(times.values()),statistics.median(ratios),min(ratios),max(ratios))],sum(r<1 for r in ratios)])
print(f'{len(expected)} conditions, {sum(len(v) for v in samples.values())} samples')
precision = defaultdict(dict)
for l in (folder/'precision.jsonl').read_text().splitlines():
    r = json.loads(l)
    key, rep = (r['digits'],r['algorithm']),r['round']
    assert 1 <= rep <= 7 and rep not in precision[key] and r['cpu_seconds'] >= 0.2
    assert r['values'] == 1000*r['passes']
    precision[key][rep] = 1e9*r['cpu_seconds']/r['values']
assert set(precision) == {(n,a) for n in range(1,19) for a in ('zmij','pr20557')}
assert all(len(s)==7 for s in precision.values())
with (folder/'precision.csv').open('w') as f:
    w = csv.writer(f,lineterminator='\n')
    w.writerow(['digits','zmij_ns_median','pr20557_ns_median','paired_pr_to_zmij_median','paired_min','paired_max'])
    for n in range(1,19):
        z, p = precision[n,'zmij'],precision[n,'pr20557']
        ratios = [p[i]/z[i] for i in range(1,8)]
        w.writerow([n,*[f'{v:.6f}' for v in (statistics.median(z.values()),statistics.median(p.values()),statistics.median(ratios),min(ratios),max(ratios))]])
print('36 precision conditions, 252 samples')
trials = defaultdict(dict)
for l in (folder/'normalization.jsonl').read_text().splitlines():
    r=json.loads(l)
    key=(r['normalization'],r['algorithm'])
    assert 1 <= r['round'] <= 7 and r['round'] not in trials[key]
    assert r['cpu_seconds'] >= 1.0 and r['values'] == 1700000*r['passes']
    trials[key][r['round']]=1e9*r['cpu_seconds']/r['values']
assert set(trials)=={(v,a) for v in ('digit','grouped') for a in implementations[:3]}
assert all(len(x)==7 for x in trials.values())
with (folder/'normalization.csv').open('w') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['algorithm','digit_ns_median','grouped_ns_median','paired_grouped_vs_zmij','paired_min','paired_max'])
    for a in implementations[:3]:
        single, grouped = trials['digit',a],trials['grouped',a]
        ratios = [grouped[i]/trials['grouped','zmij'][i] for i in range(1,8)]
        w.writerow([a,*[f'{v:.6f}' for v in (statistics.median(single.values()),statistics.median(grouped.values()),statistics.median(ratios),min(ratios),max(ratios))]])
print('6 normalization controls, 42 samples')
