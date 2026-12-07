"""Compute iterations/second from the number of converted Floats and elapsed wall time."""
import csv
import json
import statistics
import sys
from pathlib import Path

out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
pools = ["mixed", *(f"d{n:02}" for n in range(1, 18))]
by_group = {(p, "matched", a): {} for p in pools
            for a in ("zmij", "pr20557", "pr19309", "fpconv", "dtoa")}
for algo in ("zmij", "schubfach"):
    for path in ("receiver", "dispatch_default", "dispatch_generic"):
        by_group["mixed", path, algo] = {}

for filename in ("samples.jsonl", "dispatch-samples.jsonl"):
    for line in (out / filename).read_text().splitlines():
        row = json.loads(line)
        if filename == "samples.jsonl":
            pool, path = row["pool"], row["path"]
        else:
            pool = "mixed"
            path = "dispatch_default" if row["specialized"] else "dispatch_generic"
        group = by_group[pool, path, row["algo"]]
        r = row["round"]
        size = 1_700_000 if pool == "mixed" else 100_000
        assert 1 <= r <= 7 and r not in group and row["passes"] > 0
        assert row["values"] == row["operations"] == size * row["passes"]
        assert row["cpu_seconds"] >= (1.5 if pool == "mixed" else 0.15)
        assert row["wall_seconds"] > 0 and row["allocated_objects"] >= row["values"]
        group[r] = (row["values"] / row["wall_seconds"], row["allocated_objects"] / row["values"])

assert all(len(g) == 7 for g in by_group.values())
with (out / "summary.csv").open("w") as f:
    writer = csv.writer(f, lineterminator="\n")
    writer.writerow(["pool", "path", "algorithm", "ips_median", "ips_min", "ips_max",
                     "median_paired_ips_over_zmij", "rounds_faster_than_zmij", "median_objects_per_value"])
    for (pool, path, algo), rows in by_group.items():
        rates = [s[0] for s in rows.values()]
        reference = by_group[pool, path, "zmij"]
        ratios = [s[0] / reference[r][0] for r, s in rows.items()]
        writer.writerow([pool, path, algo, *(f"{v:.3f}" for v in (statistics.median(rates), min(rates), max(rates))),
                         f"{statistics.median(ratios):.6f}", sum(x > 1 for x in ratios),
                         f"{statistics.median(s[1] for s in rows.values()):.8f}"])
