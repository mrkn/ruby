"""Replay the current adapter using both vendor revisions in its real translation unit."""
import argparse
import json
from pathlib import Path
import re
import subprocess

from provenance import BASE, CURRENT, FROZEN_BASE, FROZEN_ZMIJ, SOURCE, blob, digest, module


def emit(build, src, dest, directory, optimization="-O3"):
    flags = optimization + " -fno-fast-math -ffile-prefix-map=" + str(directory) + "=ruby"
    subprocess.run(["make", "-s", "-f", "GNUmakefile", "-f", str(SOURCE / "units.mk"),
                    "proof-ir", "PROOF_FLAGS=" + flags, "PROOF_SOURCE=" + str(src),
                    "PROOF_OUTPUT=" + str(dest)], cwd=build, check=True)
    return dest.read_text()


def function(text, name):
    return re.search(r"^define [^\n@]*@" + re.escape(name) + r"\([^\n]*\n.*?^}",
                     text, re.MULTILINE | re.DOTALL)[0]


def checked_call_sites(ir):
    body = function(ir, "w_float")
    shortest = re.findall(r"^.*call ptr @ruby_zmij_shortest_digits\(.*$", body, re.MULTILINE)
    assert len(shortest) == 1
    assert "alloca [17 x i8]" in body and "ruby_zmij_dtoa" not in body
    exponent = re.findall(r"^.*call [^\n]*@ruby_snprintf\(.*$", body, re.MULTILINE)
    assert len(exponent) == 1
    fmt = re.search(r'@([\w.]+) = private unnamed_addr constant \[4 x i8\] c"e%d\\00"', ir)[1]
    assert re.search(r"@" + re.escape(fmt) + r", i32 noundef %[0-9]+\)", exponent[0])
    return {"shortest": shortest[0].strip(), "exponent": exponent[0].strip()}


def main():
    parser=argparse.ArgumentParser()
    for arg in ("src","build","out"):
        parser.add_argument("--"+arg, type=Path, required=True)
    a=parser.parse_args()
    src, build, out=map(Path.resolve, (a.src, a.build, a.out))
    out.mkdir(parents=True, exist_ok=True)
    for path in ("float_zmij.c","marshal.c","internal/zmij.h","missing/zmij/zmij.c",
                 "missing/zmij/zmij-c.h","internal/bignum.h","bignum.c"):
        assert (src/path).read_bytes()==blob(CURRENT,path),path
    actual=emit(build,src/"float_zmij.c",out/"actual-adapter.ll",src)
    public=("ruby_zmij_shortest_digits","ruby_zmij_integer_digits")
    current=module(actual,public)
    compare={}
    for rev in (FROZEN_ZMIJ,CURRENT):
        overlay=out/rev
        (overlay/"missing/zmij").mkdir(parents=True,exist_ok=True)
        (overlay/"float_zmij.c").write_bytes(blob(CURRENT,"float_zmij.c"))
        # internal/zmij.h uses the current public API (identical operations
        # in the two digit cores); only substitute the vendor implementation.
        (overlay/"missing/zmij/zmij.c").write_bytes(blob(rev,"missing/zmij/zmij.c"))
        (overlay/"missing/zmij/zmij-c.h").write_bytes(blob(CURRENT,"missing/zmij/zmij-c.h"))
        (overlay/"float_zmij_precision.h").write_bytes(blob(rev,"float_zmij_precision.h"))
        got=module(emit(build,overlay/"float_zmij.c",overlay/"adapter.ll",overlay),public)
        if got != current:
            diffs=sorted(k for k in got.keys()|current.keys() if got.get(k)!=current.get(k))
            raise ValueError(("whole reachable adapter mismatch",rev,diffs[:12]))
        compare[rev]=digest(json.dumps(got,sort_keys=True))
    marshal=emit(build,src/"marshal.c",out/"actual-marshal.ll",src)
    checks=checked_call_sites(marshal)
    old_m=blob(FROZEN_BASE,"marshal.c").decode()
    base_m=blob(BASE,"marshal.c").decode()
    for start,stop in (("w_float(double","w_symbol("),("w_bytes(const","w_float(double")):
        pattern=r"(^"+re.escape(start)+r".*?^})"
        f=lambda s: re.search(pattern,s,re.M|re.S)[1]
        assert f(old_m)==f(base_m)
    result={"current":CURRENT,"base":BASE,"vendor_in_current_adapter":compare,"reachable_items":len(current),
            "compiled_target":current["target"],"w_float_calls":checks,
            "old_w_float_source_equal":True,"old_w_bytes_source_equal":True}
    (out/"current-binding.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result))


if __name__=="__main__":
    main()
