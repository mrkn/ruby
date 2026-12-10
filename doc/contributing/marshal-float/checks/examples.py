"""Read the report's examples with the two pinned Ruby executables."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

from native import LOAD, run


CURRENT_TENTH = "04086608302e31"
HISTORICAL_TENTH = "0408661b302e313030303030303030303030303030303100999a"
HEX = "0x1.0000000000000801p0"


def examples(base, current, legacy):
    records = {"current 0.1": CURRENT_TENTH, "1.8.7-p374 0.1": HISTORICAL_TENTH}
    special = {"0": "0000000000000000", "-0": "8000000000000000",
               "inf": "7ff0000000000000", "-inf": "fff0000000000000", "nan": None}
    for body in [*special, HEX]:
        records[body] = (bytes((4, 8, ord("f"), len(body) + 5)) + body.encode("ascii")).hex()
    dump = 'print Marshal.dump(0.1).unpack("H*").first'
    report = {"records": records}
    for side, exe in (("base", base), ("current", current)):
        dumped = subprocess.check_output([exe, "--disable-gems", "-e", dump], text=True)
        assert dumped == CURRENT_TENTH
        words = {k: w.decode("ascii") for k, w in zip(records, run(exe, LOAD, [
            rec.encode("ascii") for rec in records.values()]), strict=True)}
        assert words["current 0.1"] == words["1.8.7-p374 0.1"] == "3fb999999999999a"
        for body, expected in special.items():
            if expected is None:
                assert int(words[body], 16) & ((1 << 63) - 1) > 0x7ff0000000000000
            else:
                assert words[body] == expected
        assert words[HEX] == ("3ff0000000000000" if side == "base" else "3ff0000000000001")
        report[side] = {"executable_sha256": hashlib.sha256(exe.read_bytes()).hexdigest(),
                        "dump_0.1": dumped, "words": words}
    if legacy:
        version = subprocess.check_output(
            [legacy, "-e", 'print RUBY_VERSION, "-p", RUBY_PATCHLEVEL'], text=True)
        assert version == "1.8.7-p374", version
        dumped = subprocess.check_output([legacy, "-e", dump], text=True)
        assert dumped == HISTORICAL_TENTH
        report["legacy"] = {"version": version, "executable_sha256": hashlib.sha256(legacy.read_bytes()).hexdigest(),
                            "dump_0.1": dumped}
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("base", "current", "out"):
        parser.add_argument("--" + key, type=Path, required=True)
    parser.add_argument("--legacy", type=Path)
    args = parser.parse_args()
    args.out.write_text(json.dumps(examples(args.base, args.current, args.legacy), indent=2) + "\n")
