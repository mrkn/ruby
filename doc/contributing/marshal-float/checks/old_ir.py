"""Use the base build flags to compare the pinned and rebased Gay implementations."""
import argparse
import json
from pathlib import Path
import subprocess

from provenance import BASE, FROZEN_BASE, SOURCE, blob, digest, module


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--base-src",type=Path,required=True)
    parser.add_argument("--base-build",type=Path,required=True)
    parser.add_argument("--out",type=Path,required=True)
    a=parser.parse_args()
    out=a.out.resolve()
    out.mkdir(parents=True,exist_ok=True)
    src=a.base_src.resolve()
    build=a.base_build.resolve()
    assert (src/"util.c").read_bytes()==blob(BASE,"util.c")
    compilations={}
    for commit in (FROZEN_BASE,BASE):
        d=out/commit[:12]
        (d/"missing").mkdir(parents=True,exist_ok=True)
        (d/"util.c").write_bytes(blob(BASE,"util.c"))
        (d/"missing/dtoa.c").write_bytes(blob(commit,"missing/dtoa.c"))
        # Compile each overlay at the same file names relative to the build
        # directory and supply an identical __FILE__ spelling to the compiler.
        subprocess.run(["make","-s","-f","GNUmakefile","-f",str(SOURCE/"units.mk"),"proof-ir",
                        "PROOF_FLAGS=-O3 -fno-fast-math -ffile-prefix-map="+str(d)+"=ruby",
                        "PROOF_SOURCE="+str(d/"util.c"),"PROOF_OUTPUT="+str(d/"util.ll")],
                       cwd=build,check=True)
        data=(d/"util.ll").read_text()
        compilations[commit]={entry:module(data,[entry]) for entry in ("ruby_dtoa","ruby_strtod")}
    old,new=compilations.values()
    report={}
    for entry in old:
        assert old[entry].keys()==new[entry].keys(),entry
        for k in old[entry]:
            if old[entry][k]!=new[entry][k]:
                for name,s in (("old",old[entry][k]),("new",new[entry][k])):
                    (out/(name+"-mismatch")).write_text(s)
                raise ValueError((entry,k))
        report[entry]=dict(reachable=len(old[entry]),
                           sha256=digest(json.dumps(old[entry],sort_keys=True)))
    (out/"gay-ir.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report))


if __name__=="__main__":
    main()
