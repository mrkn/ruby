"""Validate the complete experiment and generate the per-condition CSV."""
import csv
import json
import statistics
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path

sys.dont_write_bytecode = True
from jobs import BACKENDS, BUILDS, FORMATS, POOLS, PRECISIONS


def summarize(folder):
    env = json.loads((folder / "environment.json").read_text())
    iterations = env["rounds"]
    public = ["float_to_s", *(f"{fmt}_{pool}" for pool, fmt in FORMATS),
              "marshal_dump", "marshal_load_array", "parse_decimal17", "parse_halfway", "parse_hex"]
    digits = [f"{name}_{n}" for name in ("significant", "fractional") for n in PRECISIONS]
    expected = [(group, case, backend) for group, cases, backends in [
        ("matched", POOLS, BACKENDS), ("digits", digits, ("dtoa", "zmij", "pr20557")), ("public", public, BUILDS)]
        for case in cases for backend in backends]
    samples = defaultdict(dict)
    last = None
    counts = env["inputs"]
    for line in (folder / "samples.jsonl").read_text().splitlines():
        row = json.loads(line)
        group, case, backend = key = tuple(row[k] for k in ("group", "case", "backend"))
        r = row["round"]
        assert r not in samples[key] and 1 <= r <= iterations, (key, r)
        assert row["job"] == "/".join(key)
        start, end = (datetime.fromisoformat(row[k]) for k in ("started_utc", "finished_utc"))
        assert start < end and (last is None or start >= last)
        last = end
        assert row["ruby"] == env["builds"][row["build"]]["config"][0]
        assert row["cpu_seconds"] >= env["target_process_cpu_seconds"]
        if group == "matched":
            size = counts[case]["count"]
        elif group == "digits":
            size = counts["precision"]["count"]
        elif case == "float_to_s":
            size = counts["mixed"]["count"]
        elif case.startswith("marshal_"):
            size = counts["marshal"]["count"]
        elif case.startswith("parse_"):
            size = 3 * counts["typical"]["count"] if case == "parse_halfway" else counts["wide"]["count"]
        else:
            size = counts[case.split("_")[-1]]["count"]
        assert row["values"] == size * row["passes"]
        assert row["operations"] == (row["passes"] if case == "marshal_load_array" else row["values"])
        samples[key][r] = row
    assert set(samples) == set(expected) and all(len(v) == iterations for v in samples.values())
    median = statistics.median

    def nanos(row):
        return 1e9 * row["cpu_seconds"] / row["values"]

    fields = ("group", "case", "backend", "repetitions", "cpu_ns_value_median", "cpu_ns_value_min",
              "cpu_ns_value_max", "wall_ns_value_median", "paired_cpu_ratio_to_zmij_median",
              "paired_cpu_ratio_to_zmij_min", "paired_cpu_ratio_to_zmij_max", "rounds_faster_than_zmij",
              "allocated_objects_per_value_median", "gc_cpu_interval_fraction_median")
    with (folder / "summary.csv").open("w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(fields)
        for key in expected:
            rounds = samples[key]
            times = [nanos(row) for row in rounds.values()]
            baseline = samples[(*key[:2], "zmij")]
            ratios = [nanos(row) / nanos(baseline[r]) for r, row in rounds.items()]
            stats = [median(times), min(times), max(times),
                     median(1e9 * row["wall_seconds"] / row["values"] for row in rounds.values()),
                     median(ratios), min(ratios), max(ratios)]
            writer.writerow([*key, iterations, *(round(x, 6) for x in stats), sum(x < 1 for x in ratios),
                             round(median(row["allocated_objects"] / row["values"] for row in rounds.values()), 8),
                             round(median(row["gc_seconds"] / row["cpu_seconds"] for row in rounds.values()), 8)])
    print(f"{len(samples)} conditions × {iterations} rounds = {sum(map(len, samples.values()))} samples")


if __name__ == "__main__":
    summarize(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent)
