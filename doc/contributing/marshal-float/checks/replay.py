"""Replay the C correspondence checks using the four Ruby builds in REPRODUCE.md."""
import argparse
from pathlib import Path
import subprocess
import sys

from bind_current import emit
from provenance import BASE, CURRENT, SOURCE


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("work", type=Path, help="directory containing {base,conversion,formatter,tip}/{src,build}")
    cli.add_argument("--legacy-ruby", type=Path, help="also cross-load records written by Ruby 1.8.7-p374")
    cli.add_argument("--saw", type=Path, help="also check the Marshal/String and dtoa numerical contracts with SAW 1.6")
    args = cli.parse_args()
    work = args.work.resolve()
    out = work / "results"
    out.mkdir(exist_ok=True)
    proof = SOURCE.parent / "proof"

    def step(script, *argv, label=None):
        path = out / ((label or script) + ".log")
        print(f"{label or script} ...", flush=True)
        with path.open("w") as log:
            result = subprocess.run([sys.executable, SOURCE / (script + ".py"), *argv], cwd=SOURCE,
                                    stdout=log, stderr=subprocess.STDOUT)
        if result.returncode:
            sys.exit(f"{path}\n{path.read_text()[-2400:]}")

    base, conversion, formatter, tip = [work / name for name in ("base", "conversion", "formatter", "tip")]
    for directory in (base, conversion, formatter, tip):
        if not (directory / "build/miniruby").is_file():
            cli.error(f"missing {directory / 'build/miniruby'}")
    base_ruby, tip_ruby = base / "build/miniruby", tip / "build/miniruby"
    legacy_option = ["--legacy", args.legacy_ruby.resolve()] if args.legacy_ruby else []
    step("examples", "--base", base_ruby, "--current", tip_ruby, "--out", out / "marshal-special-and-hex.json",
         *legacy_option)
    step("provenance", "--out", out / "inputs")
    step("old_ir", "--base-src", base / "src", "--base-build", base / "build", "--out", out / "gay")
    old = out / "gay" / BASE[:12] / "util.ll"
    step("gay_tables", old, proof / "GayTables.lean", "--check")
    step("bind_current", "--src", conversion / "src", "--build", conversion / "build", "--out", out / "binding")
    adapter = out / "binding/actual-adapter.ll"
    observer = out / "inputs" / CURRENT[:12] / "probe.ll"
    step("test_controls")
    solver = ["--saw", args.saw.resolve()] if args.saw else []
    step("old_writer_ir", "--out", out / "old-writer", *solver)
    step("writer_integer_ir", "--ir", adapter, "--out", out / "writer-integer.json")
    step("writer_tuple_ir", "--observer", observer, "--out", out / "tuple")
    step("writer_span_ir", "--ir", adapter, "--observer", observer, "--out", out / "writer-span.json")
    step("writer_frame_ir", "--base-src", base / "src", "--base-build", base / "build",
         "--current-src", conversion / "src", "--current-build", conversion / "build", "--out", out / "frame")
    if args.saw:
        step("saw_frame", "--frame", out / "frame", "--saw", args.saw.resolve())
        step("saw_carry", "--out", out / "carry", "--saw", args.saw.resolve())
    for name, directory in (("base", base), ("conversion", conversion), ("tip", tip)):
        src = (directory / "src").resolve()
        emit((directory / "build").resolve(), src / "util.c", out / (name + ".ll"), src, "-O1 -fno-inline")
    step("reader_scan_ir", "--ir", out / "tip.ll", "--out", out / "reader-scan.json")
    step("reader_ssa", "--base", out / "base.ll", "--current", out / "tip.ll", "--output", out / "reader-ssa.json")
    step("old_digits_ssa", "--base", out / "base.ll", "--out", out / "old-digits.json")
    step("gay_primitives_ir", "--ir", old, "--out", out / "gay-primitives.json")
    for name in ("scan", "heap", "grid", "entry", "initial", "ratio", "branch", "update", "site"):
        step("old_" + name + "_ir", "--ir", old, "--out", out / ("old-" + name + ".json"))
    step("legacy_tail_ir", "--base", out / "frame/base-marshal.ll",
         "--current", out / "frame/current-marshal.ll", "--out", out / "legacy-tail")
    for name, directory in (("base", base), ("tip", tip)):
        subprocess.run(["make", "-s", "-f", "GNUmakefile", "-f", SOURCE / "units.mk", "proof-edge-reader",
                        "PROOF_SOURCE=" + str(SOURCE / "edge_decimal.c"),
                        "PROOF_OUTPUT=" + str(out / ("edge-" + name))], cwd=directory / "build", check=True)
    readers = ["--base", out / "edge-base", "--current", out / "edge-tip"]
    step("edge_decimals", *readers, "--stream", out / "cells.bin", "--out", out / "decimal-cells.json")
    step("overflow_cells", *readers, "--out", out / "overflow-cells.json")
    step("historical_fixed", "--old", old, "--new", out / "tip.ll", "--base", base_ruby, "--current", tip_ruby,
         "--cells", out / "cells.bin", "--out", out / "historical-fixed.json")
    step("historical_scientific", "--base", base_ruby, "--current", tip_ruby, "--out", out / "historical-scientific.json")
    step("historical_records", "--base", base_ruby, "--current", tip_ruby, "--out", out / "historical")
    step("controls", "--adapter", adapter, "--observer", observer, "--reader", out / "conversion.ll",
         "--marshal", out / "frame/current-marshal.ll", "--base", old, "--out", out / "controls.json")
    step("sprintf_delta", "--previous-src", conversion / "src", "--previous-build", conversion / "build",
         "--current-src", formatter / "src", "--current-build", formatter / "build",
         "--binding", out / "binding/current-binding.json", "--out", out / "sprintf")
    step("tip_delta", "--base-ir", old, "--previous-src", formatter / "src", "--previous-build", formatter / "build",
         "--current-src", tip / "src", "--current-build", tip / "build", "--out", out / "tip")
    if args.legacy_ruby:
        step("native", "--base", base_ruby, "--current", tip_ruby, "--legacy", args.legacy_ruby.resolve(),
             "--binade-radius", "128", "--out", out / "cross-load.json")
    print(f"All requested checks passed. Results: {out}")


if __name__ == "__main__":
    main()
