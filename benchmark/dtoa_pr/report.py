"""Summarize public API throughput. Run with the directory produced by run.py."""
import csv
import json
from collections import defaultdict
from pathlib import Path
from statistics import median
import sys

from run import CANDIDATES, NATIVE

LABELS = {"gay": "Gay", "schubfach": "#19309", "pr18373": "#18373", "fpfmt": "#20557",
          "fpconv": "json.gem fpconv", "zmij": "Żmij", "master": "master",
          "pr19309": "#19309", "pr20557": "#20557"}


def report(path):
    metadata = json.loads((path / "environment.json").read_text())
    series = defaultdict(list)
    with (path / "samples.csv").open() as stream:
        for row in csv.DictReader(stream):
            key = row["family"], row["workload"], row["build"]
            series[key].append(int(row["values"]) / float(row["seconds"]))
    with (path / "summary.csv").open("w", newline="") as csv_file, (path / "tables.md").open("w") as stream:
        out = csv.writer(csv_file, lineterminator="\n")
        out.writerow(("family", "workload", "build", "rounds", "median_ips", "min_ips", "max_ips"))
        for family, heading, names in (
            ("common", "同じ Ruby と strtod に各方式を組み込んだ比較", CANDIDATES),
            ("native", "各 PR のコミットからビルドした Ruby の比較", NATIVE),
        ):
            jobs = list(dict.fromkeys(job for f, job, _ in series if f == family))
            if not jobs:
                continue
            groups = [(heading, [j for j in jobs if not j.startswith("to_s_digits_")]),
                      ("Float#to_s の出力有効桁数別", [j for j in jobs if j.startswith("to_s_digits_")])]
            for title, workloads in groups:
                if not workloads:
                    continue
                if stream.tell():
                    print(file=stream)
                print(f"## {title}\n", file=stream)
                print(f"{metadata['rounds']}試行の中央値。単位は百万値/秒。\n", file=stream)
                print("| 項目 | " + " | ".join(LABELS[n] for n in names) + " |", file=stream)
                print("|---|" + "---:|" * len(names), file=stream)
                for job in workloads:
                    cells = []
                    for n in names:
                        if n == "fpconv" and job.startswith(("marshal_", "sprintf_")):
                            out.writerow((family, job, n, 0, "NA", "NA", "NA"))
                            cells.append("NA")
                            continue
                        rates = series[family, job, n]
                        if len(rates) != metadata["rounds"]:
                            raise ValueError(f"incomplete sample: {family} {job} {n}")
                        middle = median(rates)
                        out.writerow((family, job, n, len(rates), middle, min(rates), max(rates)))
                        cells.append(f"{middle / 1_000_000:.2f}")
                    print("| " + job + " | " + " | ".join(cells) + " |", file=stream)


if __name__ == "__main__":
    report(Path(sys.argv[1]))
