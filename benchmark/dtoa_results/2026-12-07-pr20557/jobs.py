"""Construct jobs for the existing one-process-per-sample Ruby worker."""
import json
import subprocess
from pathlib import Path

BACKENDS = ("dtoa", "zmij", "pr19309", "fpconv", "pr20557")
BUILDS = ("master", "zmij", "pr20557")
POOLS = [f"d{n:02d}" for n in range(1, 18)] + ["mixed"]
PRECISIONS = (0, 6, 17, 18, 19, 50, 200, 1000)
FORMATS = [
    ("wide", "%.16e"), ("wide", "%.6f"), ("typical", "%.6f"),
    ("wide", "%.18g"), ("wide", "%.19g"), ("wide", "%.50g"),
    ("typical", "%.50g"), ("wide", "%.1000f"), ("typical", "%.13a"),
]


def load_yaml(ruby, path):
    script = 'puts JSON.generate(YAML.load_file(ARGV.fetch(0)))'
    return json.loads(subprocess.check_output([ruby, "-ryaml", "-rjson", "-e", script, str(path)]))


def definitions(root, ruby):
    bench = root / "benchmark"
    matched = load_yaml(ruby, bench / "dtoa_four_way_20261113.yml")
    extra = load_yaml(ruby, bench / "dtoa_pr20557.yml")
    matched["prelude"] += "\n" + extra["prelude"]
    matched["benchmark"].extend(extra["benchmark"])
    matched_jobs = {j["name"]: j for j in matched["benchmark"]}
    groups = []
    jobs = []

    def register(group, case, candidates):
        indices = []
        for backend, build, prelude, script in candidates:
            indices.append(len(jobs))
            jobs.append(dict(name=f"{group}/{case}/{backend}", prelude=prelude, script=script,
                             group=group, case=case, backend=backend, build=build))
        groups.append(indices)

    for pool in POOLS:
        candidates = []
        for backend in BACKENDS:
            job = matched_jobs.pop(f"{backend}_string_{pool}")
            candidates.append((backend, "bench", matched["prelude"] + "\n" + job["prelude"], job["script"]))
        register("matched", pool, candidates)
    assert not matched_jobs

    def warmed(setup, script):
        return setup + "\n2.times { " + script + " }\nGC.start"

    common = "require 'dtoa_benchmark'\nrequire 'dtoa_api_benchmark'\n"
    for mode, kind in [(2, "significant"), (3, "fractional")]:
        for n in PRECISIONS:
            candidates = []
            for backend in ("dtoa", "zmij", "pr20557"):
                args = f"data, {mode}, {n}"
                script = (f"Bug::PR20557.precision_batch({args})" if backend == "pr20557" else
                          f"Bug::Float.dtoa_precision_batch(:{backend}, {args})")
                setup = (matched["prelude"] + "\ndata = DtoaBenchmark.packed('precision')\n"
                         "values_per_pass = operations_per_pass = data.bytesize / 8")
                candidates.append((backend, "bench", warmed(setup, script), script))
            register("digits", f"{kind}_{n}", candidates)

    def public(name, setup, script, operations="values.length"):
        prelude = common + setup + "\nvalues_per_pass = values.length\noperations_per_pass = " + operations
        register("public", name, [(b, b, warmed(prelude, script), script) for b in BUILDS])

    public("float_to_s", "values = DtoaBenchmark.values('mixed')", "values.each {|v| v.to_s}")
    for pool, fmt in FORMATS:
        public(f"{fmt}_{pool}", f"values = DtoaApiBenchmark.values('{pool}'); fmt = '{fmt}'.freeze",
               "values.each {|v| sprintf(fmt, v)}")
    public("marshal_dump", "values = DtoaApiBenchmark.values('marshal')", "values.each {|v| Marshal.dump(v)}")
    public("marshal_load_array", "values = DtoaApiBenchmark.values('marshal'); payload = DtoaApiBenchmark.payload",
           "Marshal.load(payload)", "1")
    for dataset in ("decimal17", "halfway", "hex"):
        setup = f"values = File.readlines(File.join(ENV.fetch('PARSE_DATA'), '{dataset}.txt'), chomp: true)"
        script = "values.each {|s| Float(s)}" if dataset == "hex" else "values.each {|s| s.to_f}"
        public(f"parse_{dataset}", setup, script)
    return {"prelude": "", "benchmark": jobs}, groups
