"""Summarize the seven process-CPU samples per pool and implementation."""
import csv
import json
import statistics
import sys
from pathlib import Path

folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
pools = ["mixed", *(f"d{n:02}" for n in range(1, 18))]
algorithms = ("zmij", "pr20557", "schubfach", "fpconv", "gay")
times = {(pool, algo): {} for pool in pools for algo in algorithms}
with (folder / "samples.jsonl").open() as samples:
    for line in samples:
        row = json.loads(line)
        pool, algo, r = row["pool"], row["algorithm"], row["round"]
        group = times[pool, algo]
        size = 1_700_000 if pool == "mixed" else 100_000
        assert row["stage"] == "digits" and 1 <= r <= 7 and r not in group
        assert row["cpu_seconds"] >= (1.0 if pool == "mixed" else 0.1)
        assert row["passes"] > 0 and row["values"] == size * row["passes"]
        group[r] = row["cpu_seconds"] * 1e9 / row["values"]

assert all(len(group) == 7 for group in times.values())
with (folder / "summary.csv").open("w") as output:
    writer = csv.writer(output, lineterminator="\n")
    writer.writerow(["pool", "algorithm", "median_ns_per_value", "min_ns_per_value",
                     "max_ns_per_value", "median_paired_ratio_to_zmij",
                     "rounds_faster_than_zmij"])
    for (pool, algo), group in times.items():
        ratios = [v / times[pool, "zmij"][r] for r, v in group.items()]
        values = (statistics.median(group.values()), min(group.values()),
                  max(group.values()), statistics.median(ratios))
        writer.writerow([pool, algo, *(f"{v:.6f}" for v in values),
                         sum(ratio < 1 for ratio in ratios)])
