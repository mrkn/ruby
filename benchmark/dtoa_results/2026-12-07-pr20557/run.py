"""Verify the frozen inputs and run one Ruby process at a time on macOS."""
import datetime
import hashlib
import json
import os
import platform
import struct
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from jobs import BUILDS, FORMATS, definitions
from prepare import generate

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
WORK = Path(os.getenv("DTOA_WORK", ROOT / "build-pr20557-20261207"))
OUT = WORK / "run"
DATA = Path(os.getenv("RUBY_DTOA_DATA", ROOT / "build-benchmark/dtoa-data"))
API = Path(os.getenv("RUBY_DTOA_API_DATA", ROOT / "build-api-benchmark-20261112/data"))
PARSE = OUT / "parse"
DRIVER = os.getenv("BASERUBY", "/Users/mrkn/.rbenv/versions/4.0.5/bin/ruby")
FOUR = HERE.parent / "2026-11-13-four-way"
WORKER = FOUR / "worker.rb"
ROUNDS = 7
SECONDS = 1.0


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def output(*cmd):
    return subprocess.check_output(cmd, text=True).strip()


def save(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def source(build):
    return ROOT if build == "bench" else WORK / (build + "-src")


def ruby(build):
    folder = WORK / build
    arch, = (folder / ".ext").glob("*-darwin*")
    return [str(folder / "ruby"), "--disable-gems", "-I" + str(source(build) / "lib"),
            "-I" + str(folder), "-I" + str(folder / ".ext/common"), "-I" + str(arch),
            "-I" + str(ROOT / "benchmark/lib")]


def utc():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def collect():
    generate(PARSE, API)
    formats = []
    for pool, fmt in FORMATS:
        values = struct.iter_unpack("=d", (API / (pool + ".bin")).read_bytes())
        expected = None if fmt.endswith("a") else [format(v, fmt[1:]) for v, in values]
        formats.append([pool, fmt, expected])
    save(PARSE / "formats.json", formats)
    inputs = {}
    for folder, path in [(DATA, FOUR / "input_metadata.json"),
                         (API, HERE.parent / "2026-11-12-api/input_metadata.json")]:
        metadata = json.loads(path.read_text())
        for name, entry in metadata["pools"].items():
            file = folder / (name + ".bin")
            assert file.stat().st_size == entry["count"] * 8 and sha(file) == entry["sha256"], file
            inputs[name] = entry
        if "marshal_payload_sha256" in metadata:
            assert sha(API / "marshal.dump") == metadata["marshal_payload_sha256"]
            inputs["marshal.dump"] = metadata["marshal_payload_sha256"]
    inputs["parsing"] = {f.name: sha(f) for f in sorted(PARSE.iterdir())}
    builds = {}
    for b in ["bench", *BUILDS]:
        folder = WORK / b
        config = output(*ruby(b), "-rrbconfig", "-rjson", "-e",
                        "puts JSON.generate([RUBY_DESCRIPTION,JSON::VERSION,RbConfig::CONFIG.values_at('CC','CFLAGS','optflags','configure_args')])")
        src = source(b)
        builds[b] = dict(revision=output("git", "-C", src, "rev-parse", "HEAD"),
                         ruby_sha256=sha(folder / "ruby"), config=json.loads(config))
        if b == "pr20557":
            files = output("git", "-C", src, "diff", "--cached", "--name-only").splitlines()
            assert len(files) == 12, files
            builds[b]["index"] = {p: sha(src / p) if (src / p).exists() else None for p in files}
            builds[b]["upstream_pr"] = "8dfcb44c7ccfd89d41108b6b91f62524966655c9"
    assert builds["master"]["revision"] == builds["pr20557"]["revision"] == "511e1841c83e9a933b1086c3d0608bb44157a27d"
    assert builds["zmij"]["revision"] == "416a65c3b86d5b66b9c8a6dbc38fe03b61c72f1d"
    bundle, = (WORK / "bench/.ext").glob("*-darwin*/-test-/pr20557.bundle")
    symbols = output("nm", "-gU", bundle)
    assert "Init_pr20557" in symbols and "ruby_dtoa" not in symbols and "ruby_strtod" not in symbols
    save(OUT / "environment.json", dict(recorded_utc=utc(), cpu=output("sysctl", "-n", "machdep.cpu.brand_string"),
         memory_bytes=output("sysctl", "-n", "hw.memsize"), cores=output("sysctl", "-n", "hw.ncpu"),
         system=output("sw_vers"), power=output("pmset", "-g", "batt"), compiler=output("clang", "--version"),
         python=platform.python_version(), rounds=ROUNDS, target_process_cpu_seconds=SECONDS,
         worker_sha256=sha(WORKER), comparator_bundle_sha256=sha(bundle), symbols=symbols,
         inputs=inputs, builds=builds))
    results = {}
    for b in ["bench", *BUILDS]:
        results[b] = json.loads(output(*ruby(b), HERE / "verify.rb", b))
    save(OUT / "verification.json", results)
    for key in ("shortest_sha256", "marshal_scalar_sha256", "marshal_array_sha256"):
        assert len({results[b][key] for b in BUILDS}) == 1, key
    for b in ("pr20557", "bench"):
        assert all(r["mismatches"] == 0 for r in results[b]["parse"].values()), b
    assert results["bench"]["after"]["zmij_to_s"] == results["zmij"]["shortest_sha256"]
    print("verified", flush=True)


def measure():
    document, groups = definitions(ROOT, DRIVER)
    jobs = document["benchmark"]
    path = OUT / "jobs.json"
    save(path, document)
    results = OUT / "samples.jsonl"
    env = json.loads((OUT / "environment.json").read_text())
    assert (OUT / "verification.json").exists()
    for b, config in env["builds"].items():
        assert sha(WORK / b / "ruby") == config["ruby_sha256"]
    with results.open("x") as stream:
        for r in range(ROUNDS):
            ordered = groups[r:] + groups[:r]
            for positions in (ordered[::-1] if r % 2 else ordered):
                n = r % len(positions)
                indices = positions[n:] + positions[:n]
                for index in (indices[::-1] if r % 2 else indices):
                    job = jobs[index]
                    begin = utc()
                    row = json.loads(output(*ruby(job["build"]), WORKER, path, str(index), str(SECONDS)))
                    assert row["job"] == job["name"] and row["cpu_seconds"] >= SECONDS and row["values"] > 0
                    assert row["ruby"] == env["builds"][job["build"]]["config"][0]
                    row.update({k: job[k] for k in ("group", "case", "backend", "build")})
                    row.update(round=r + 1, started_utc=begin, finished_utc=utc())
                    stream.write(json.dumps(row, separators=(",", ":")) + "\n")
                    stream.flush()
            print(f"round {r + 1}/{ROUNDS} complete {utc()}", flush=True)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    os.environ.update(PARSE_DATA=str(PARSE), RUBY_DTOA_DATA=str(DATA), RUBY_DTOA_API_DATA=str(API))
    action, = sys.argv[1:]
    {"verify": collect, "measure": measure}[action]()
