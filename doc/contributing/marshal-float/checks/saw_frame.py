"""Recheck the saved scalar Float-to-RString memory contracts on a freshly extracted module."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import subprocess

from ir_common import assemble
from record import cases, saw_source
from writer_frame_ir import find_record


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--frame", type=Path, required=True)
    cli.add_argument("--saw", type=Path, required=True)
    cli.add_argument("--jobs", type=int, default=4)
    args = cli.parse_args()
    frame, saw = args.frame.resolve(), args.saw.resolve()
    certificate = Path(__file__).with_name("evidence") / "writer-contracts.json"
    previous, = find_record(json.loads(certificate.read_text()))
    source = frame / "common.ll"
    assert hashlib.sha256(source.read_bytes()).hexdigest() == previous["common_module_sha256"]
    assemble(source, frame / "common.bc")
    env = dict(os.environ, PATH=str(saw.parent) + os.pathsep + os.environ["PATH"])

    def check(case):
        length, kind, boxed = case
        folder = frame / (("boxed" if boxed else "immediate") + f"-{kind}-{length}")
        folder.mkdir(exist_ok=True)
        (folder / "proof.saw").write_text(saw_source(length, kind, boxed))
        with (folder / "proof.log").open("w") as log:
            result = subprocess.run([saw, "proof.saw"], cwd=folder, env=env,
                                    stdout=log, stderr=subprocess.STDOUT)
        if result.returncode or (folder / "proof.log").read_text().count("Proof succeeded! observe\n") != 2:
            raise RuntimeError(f"SAW rejected {folder / 'proof.saw'}; see proof.log")
        return 2

    with ThreadPoolExecutor(max_workers=args.jobs) as workers:
        count = sum(workers.map(check, cases()))
    assert count == previous["saw_contracts"] == 140
    print(json.dumps({"common_module_sha256": previous["common_module_sha256"], "saw_contracts": count}))


if __name__ == "__main__":
    main()
