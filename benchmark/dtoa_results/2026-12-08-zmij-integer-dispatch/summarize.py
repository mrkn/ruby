"""Validate and aggregate the upstream, integral, Float receiver, and ASCII runs."""
import csv
import json
import statistics
import sys
from collections import defaultdict
from pathlib import Path

def read_csv(path):
    with path.open() as stream:
        return list(csv.DictReader(stream))

def read_jsonl(path):
    return [json.loads(line) for line in path.read_text().splitlines()]

def save(path, fields, rows):
    with path.open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(fields)
        writer.writerows(rows)

def aggregate(folder):
    groups = defaultdict(dict)
    loops = defaultdict(set)
    for file, n in [("samples.csv", 840), ("integral-samples.csv", 90)]:
        rows = read_csv(folder / file)
        assert len(rows) == n, file
        for row in rows:
            key = tuple(row[k] for k in ("family", "workload", "implementation"))
            r = int(row["round"])
            assert r not in groups[key] and 1 <= r <= 6
            rate = float(row["trips_per_second"])
            assert 0 < rate <= float(row["best_trips_per_second"])
            groups[key][r] = rate
            loops[key[:2]].add(int(row["loop_count"]))
    assert len(groups) == 155 and all(len(x) == 1 and min(x) > 0 for x in loops.values())
    assert all(len(samples) == 6 for samples in groups.values())
    save(folder/"summary.csv", ["family","workload","implementation","n","best_trips_per_second","median_trips_per_second","min_trips_per_second"], [
        (*k, len(s), max(s.values()), statistics.median(s.values()), min(s.values())) for k,s in groups.items()])

    for kind, files in [("receiver",["mixed-samples.jsonl","receiver-samples.jsonl"]), ("digits",["digits-samples.jsonl"])]:
        times = defaultdict(dict)
        for file in files:
            for row in read_jsonl(folder/file):
                pool = row.get("pool","mixed")
                n = 1_700_000 if pool=="mixed" else 1000 if pool=="integral" else 100_000
                k = (pool, row["backend"].replace("dtoa", "gay"))
                r = row["round"]
                assert n * row["passes"] == row["values"] and row["values"] > 0
                assert r not in times[k] and 1 <= r <= 7
                target = (1.5 if pool=="mixed" else 0.15) if kind=="receiver" else (1 if pool=="mixed" else 0.1)
                assert row["cpu_seconds"] >= target and row["wall_seconds"] > 0
                times[k][r] = row["values"]/row["wall_seconds"] if kind=="receiver" else row["cpu_seconds"]*1e9/row["values"]
        assert len(times) == (90 if kind=="receiver" else 95) and all(len(s)==7 for s in times.values())
        unit = "values_per_second" if kind=="receiver" else "ns_per_value"
        save(folder/(kind+"-summary.csv"), ["pool","backend","n","median_"+unit,"min_"+unit,"max_"+unit], [
            (*k,len(s),statistics.median(s.values()),min(s.values()),max(s.values())) for k,s in times.items()])

if __name__ == "__main__":
    aggregate(Path(sys.argv[1]))
