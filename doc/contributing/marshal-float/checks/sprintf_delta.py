"""Check the Marshal proof across the direct-to-sprintf-buffer change."""
import argparse
import json
from pathlib import Path
import re
import subprocess

from bind_current import checked_call_sites, emit
from provenance import CURRENT, SOURCE, blob, digest, module


TIP = "ac78debea573936cd25771613d23db47dbbea01c"
ROOTS = {
    "float_zmij": ("ruby_zmij_shortest_digits", "ruby_zmij_integer_digits"),
    "marshal": ("w_float", "r_object_for"),
    "util": ("ruby_strtod",),
}


def canonical_integer_line(line):
    # Predecessor comments and phi alternatives can list the same edges in any order.
    label = re.fullmatch(r"(\d+:\s+; preds = )(%\d+(?:, %\d+)*)", line)
    if label:
        return label[1] + ", ".join(sorted(label[2].split(", ")))
    pair = r"\[ (?:null|%\d+), %\d+ \]"
    phi = re.fullmatch(r"(\s*%\d+ = phi ptr )(" + pair + "(?:, " + pair + ")*)", line)
    if phi:
        return phi[1] + ", ".join(sorted(re.findall(pair, phi[2])))
    return line


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("previous-src", "previous-build", "current-src", "current-build", "binding", "out"):
        p.add_argument("--" + name, type=Path, required=True)
    args = p.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    changed = set(subprocess.check_output(
        ["git", "diff", "--name-only", CURRENT, TIP], text=True).splitlines())
    assert changed == {"float_zmij.c", "internal/util.h", "sprintf.c", "vsnprintf.c",
                       "test/ruby/test_sprintf.rb"}
    baseline = json.loads(args.binding.read_text())
    assert baseline["current"] == CURRENT
    checks = {}
    for rev, src, build in ((CURRENT, args.previous_src, args.previous_build),
                            (TIP, args.current_src, args.current_build)):
        src, build = src.resolve(), build.resolve()
        for path in changed | {"marshal.c", "util.c", "internal/bignum.h", "bignum.c",
                               "internal/zmij.h", "missing/zmij/zmij.c", "missing/dtoa.c"}:
            assert (src / path).read_bytes() == blob(rev, path), (rev, path)
        directory = out / rev[:12]
        directory.mkdir(exist_ok=True)
        result = {}
        for unit, roots in ROOTS.items():
            ir = emit(build, src / (unit + ".c"), directory / (unit + ".ll"), src)
            graph = module(ir, roots)
            if unit == "marshal":
                assert checked_call_sites(ir) == baseline["w_float_calls"]
            if unit == "float_zmij":
                if rev == CURRENT:
                    assert digest(json.dumps(graph, sort_keys=True)) == baseline["vendor_in_current_adapter"][CURRENT]
                key = "ruby_zmij_integer_digits"
                graph[key] = "\n".join(map(canonical_integer_line, graph[key].split("\n")))
            result[unit] = {"items": len(graph), "sha256": digest(json.dumps(graph, sort_keys=True))}
        # Link the actual formatter and adapter just emitted from this revision.
        formatter = directory / "sprintf.ll"
        emit(build, src / "sprintf.c", formatter, src)
        libraries = list(build.glob("libruby.*-static.a"))
        assert len(libraries) == 1, libraries
        probe = directory / "check-exponents"
        subprocess.run(["clang", "-O3", str(SOURCE / "sprintf_exponents.c"), str(formatter),
                        str(directory / "float_zmij.ll"), str(libraries[0]), "-framework",
                        "CoreFoundation", "-ldl", "-lobjc", "-lpthread", "-o", str(probe)], check=True)
        result["exponent_buffer_cases"] = int(subprocess.check_output([probe], text=True))
        assert result["exponent_buffer_cases"] == 633 * 32
        checks[rev] = result
    assert checks[CURRENT] == checks[TIP], checks
    report = {"previous": CURRENT, "current": TIP, "equal": checks[TIP]}
    (out / "sprintf-delta.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report))


if __name__ == "__main__":
    main()
