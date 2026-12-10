"""Replay the Marshal paths across the change to the exact strtod fallback."""
import argparse
import json
from pathlib import Path
import subprocess

from bind_current import emit, function
from historical_fixed import scans
from provenance import blob, digest, module
from reader_scan_ir import verify
from sprintf_delta import TIP as PARENT


TIP = "74f78e00cbc09baa50bfa98f7b64a0cd8046ea20"


def decimal_graph(ir):
    # The scanner checks establish trunc == 0, so the exact fallback cannot
    # execute. Keep its declaration and all instructions in the caller.
    fallback = function(ir, "parse_exact")
    assert function(ir, "ruby_strtod").count("@parse_exact(") == 1
    cut = fallback.splitlines()[0] + "\n  unreachable\n}"
    return module(ir.replace(fallback, cut), ["ruby_strtod"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("base-ir", "previous-src", "previous-build", "current-src", "current-build", "out"):
        parser.add_argument("--" + key, type=Path, required=True)
    args = parser.parse_args()
    assert subprocess.check_output(["git", "diff", "--name-only", PARENT, TIP], text=True).splitlines() == [
        "missing/strtod_uscale.c"]
    base_ir = args.base_ir.read_text()
    results = {}
    for revision, src, build in ((PARENT, args.previous_src, args.previous_build),
                                 (TIP, args.current_src, args.current_build)):
        src, build = src.resolve(), build.resolve()
        for path in ("marshal.c", "util.c", "float_zmij.c", "missing/strtod_uscale.c",
                     "missing/fpfmt_pow10.h", "internal/bignum.h", "internal/zmij.h"):
            assert (src / path).read_bytes() == blob(revision, path), (revision, path)
        out = args.out.resolve() / revision[:12]
        out.mkdir(parents=True, exist_ok=True)
        ir = emit(build, src / "util.c", out / "util.ll", src, "-O1 -fno-inline")
        graphs = {"decimal_reader_without_fallback": decimal_graph(ir)}
        for unit, roots in (("marshal", ["w_float", "r_object_for"]),
                            ("float_zmij", ["ruby_zmij_shortest_digits", "ruby_zmij_integer_digits"])):
            code = emit(build, src / (unit + ".c"), out / (unit + ".ll"), src)
            graphs[unit] = module(code, roots)
        results[revision] = {
            "ordinary_symbolic_layouts": verify(ir)["symbolic_text_layouts"],
            "padded_symbolic_layouts": scans(base_ir, ir),
            "reachable_ir": {key: {"items": len(graph), "sha256": digest(json.dumps(graph, sort_keys=True))}
                             for key, graph in graphs.items()},
        }
    assert results[PARENT] == results[TIP], results
    assert results[TIP]["ordinary_symbolic_layouts"] == 4422
    assert results[TIP]["padded_symbolic_layouts"] == 1088
    report = {"previous": PARENT, "current": TIP, "equal": results[TIP]}
    (args.out / "tip-delta.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report))


if __name__ == "__main__":
    main()
