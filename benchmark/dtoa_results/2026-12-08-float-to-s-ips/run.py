"""Measure completed Ruby Strings per elapsed second. Run each sample in a fresh Ruby."""
import datetime
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

root, build, data, out = (Path(arg).resolve() for arg in sys.argv[1:])
here = Path(__file__).resolve().parent
bench = root / "benchmark"
results = bench / "dtoa_results"
worker = results / "2026-11-13-four-way/worker.rb"
arch, = (build / ".ext").glob("*-darwin*")
ruby = [str(build / "ruby"), "--disable-gems", *["-I" + str(path) for path in
        (root / "lib", build, build / ".ext/common", arch, bench / "lib")]]
env = {k: v for k, v in os.environ.items() if k not in
       ("RUBYOPT", "RUBYLIB", "RUBY_YJIT_ENABLE", "RUBY_ZJIT_ENABLE") and not k.startswith("RUBY_GC_")}
env["RUBY_DTOA_DATA"] = str(data)

def ruby_json(*args):
    return json.loads(subprocess.check_output([*ruby, *args], env=env))

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def save(name, payload):
    (out / name).write_text(json.dumps(payload, indent=2) + "\n")

def yaml(name):
    return ruby_json("-ryaml", "-rjson", "-e", "puts JSON.generate(YAML.load_file(ARGV.fetch(0)))",
                     str(bench / name))

out.mkdir(parents=True, exist_ok=False)
pools = ["mixed", *(f"d{n:02}" for n in range(1, 18))]
names = ["zmij", "pr20557", "pr19309", "fpconv", "dtoa"]
metadata = json.loads((results / "2026-11-13-four-way/input_metadata.json").read_text())
for pool in pools:
    entry = metadata["pools"][pool]
    assert sha(data / (pool + ".bin")) == entry["sha256"]
    assert entry["count"] == (1_700_000 if pool == "mixed" else 100_000)

guard = """jit = %i[YJIT ZJIT RJIT MJIT].to_h {|n| [n, RubyVM.const_defined?(n, false) ? RubyVM.const_get(n).enabled? : 'unavailable']};
abort 'JIT enabled' if jit.value?(true)"""
config = ruby_json("-rrbconfig", "-rjson", "-e", guard + """
puts JSON.generate(description: RUBY_DESCRIPTION, engines: jit, config: RbConfig::CONFIG.slice('CC','CFLAGS','configure_args'))
""")
assert all("--disable-" + jit in config["config"]["configure_args"] for jit in ("yjit", "zjit"))
suites = [yaml("dtoa_four_way_20261113.yml"), yaml("dtoa_pr20557.yml")]
common = guard + "\n" + "\n".join(s["prelude"] for s in suites)
definitions = {j["name"]: j for s in suites for j in s["benchmark"]}
receiver = yaml("dtoa_paths.yml")
jobs = []
groups = {}
for pool in pools:
    ids = []
    for name in names:
        job = definitions.pop(f"{name}_string_{pool}").copy()
        ids.append(len(jobs))
        jobs.append(dict(job, pool=pool, path="matched", algo=name))
    if pool == "mixed":
        for job in receiver["benchmark"]:
            name = job["name"].split("_")[0]
            assert name in ("zmij", "schubfach") and job["script"] == "values.each {|value| value.to_s}"
            ids.append(len(jobs))
            setup = receiver["prelude"] + "\nvalues_per_pass = operations_per_pass = values.length\n" + job["prelude"]
            jobs.append(dict(job, prelude=setup, pool=pool, path="receiver", algo=name))
    groups[pool] = ids
assert not definitions
save("jobs.json", dict(prelude=common, benchmark=jobs))
verified = ruby_json(str(here / "verify.rb"), str(results / "2026-12-07-common-parser/existing-formatters.json"))
save("verification.json", verified)
save("environment.json", dict(ruby=config, sha256={str(path.relative_to(build)): sha(path) for path in
     (build / "ruby", arch / "-test-/float.bundle", arch / "-test-/pr20557.bundle")},
     worker=str(worker.relative_to(root)), worker_sha256=sha(worker), jobs_sha256=sha(out / "jobs.json"),
     input_manifest="../2026-11-13-four-way/input_metadata.json", rounds=7, mixed_target_cpu_s=1.5,
     digit_target_cpu_s=0.15, rate="values / wall_seconds", start_utc=datetime.datetime.now(datetime.timezone.utc).isoformat()))
print("output verified", flush=True)
with (out / "samples.jsonl").open("x", buffering=1) as stream:
    for r in range(7):
        pool_order = pools[r:] + pools[:r]
        if r % 2: pool_order.reverse()
        for pool in pool_order:
            ids = groups[pool]
            offset = (r + pools.index(pool)) % len(ids)
            order = ids[offset:] + ids[:offset]
            if r % 2: order = order[::-1]
            for i in order:
                target = 1.5 if pool == "mixed" else 0.15
                row = ruby_json(str(worker), str(out / "jobs.json"), str(i), str(target))
                assert row["ruby"] == config["description"] and row["job"] == jobs[i]["name"]
                assert row["values"] == row["operations"] == metadata["pools"][pool]["count"] * row["passes"]
                assert row["cpu_seconds"] >= target and row["wall_seconds"] > 0
                row.update(round=r+1, pool=pool, path=jobs[i]["path"], algo=jobs[i]["algo"])
                stream.write(json.dumps(row, separators=(",", ":")) + "\n")
        print(f"round {r+1}/7 complete", flush=True)
subprocess.run([*ruby, str(here / "dispatch.rb"), str(out), str(worker), *ruby], env=env, check=True)
subprocess.run([sys.executable, str(here / "summarize.py"), str(out)], check=True)
