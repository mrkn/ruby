"""Run the public Ruby workloads sequentially. See README.md for the build commands."""
import argparse
import csv
import hashlib
import json
import os
from contextlib import ExitStack
from pathlib import Path
import platform
import shutil
import subprocess

HERE = Path(__file__).resolve().parent
CANDIDATES = ("gay", "schubfach", "pr18373", "fpfmt", "fpconv", "zmij")
NATIVE = ("master", "pr19309", "pr18373", "pr20557", "zmij")
ROUNDS = 6


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def prepare_digit_pools(commands, data, mixed, env):
    """Bucket identical binary64 inputs by the significant digits actually printed."""
    data.mkdir()
    source = data / "mixed.bin"
    if mixed:
        shutil.copyfile(mixed, source)
    else:
        subprocess.run([*commands["fpconv"], HERE / "generate_mixed.rb", source], env=env, check=True)
    lengths = [
        subprocess.check_output([*cmd, HERE / "output_lengths.rb", source], env=env)
        for cmd in commands.values()
    ]
    bits = memoryview(source.read_bytes())
    if any(len(column) * 8 != len(bits) for column in lengths):
        raise ValueError("incomplete output length data")
    counts = {n: 0 for n in range(1, 18)}
    excluded = 0
    with ExitStack() as stack:
        files = {n: stack.enter_context((data / f"to_s_digits_{n:02}.bin").open("wb")) for n in counts}
        for index, row in enumerate(zip(*lengths)):
            n = row[0]
            if n not in files or any(other != n for other in row[1:]):
                excluded += 1
                continue
            files[n].write(bits[8 * index:8 * index + 8])
            counts[n] += 1
    if not all(counts.values()):
        raise ValueError("empty output length group")
    return {"mixed_count": len(bits) // 8, "mixed_sha256": sha256(source),
            "digit_counts": counts, "outside_digit_groups": excluded}


def run_family(family, commands, data, env, samples):
    names = list(commands)
    for round_number in range(ROUNDS):
        start = round_number % len(names)
        order = names[start:] + names[:start]
        for position, name in enumerate(order, 1):
            command = [*commands[name], HERE / "workloads.rb", name]
            if data:
                command.append(data)
            output = subprocess.check_output(command, env=env, text=True)
            for workload, count, elapsed in csv.reader(output.splitlines()):
                samples.writerow((family, round_number + 1, position, name, workload, count, elapsed))
        print(f"{family}: {round_number + 1}/{ROUNDS}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("builds", type=Path, help="output directory of build.sh")
    parser.add_argument("output", type=Path, help="a new directory for inputs and results")
    parser.add_argument("--mixed", type=Path, help="reuse an existing little-endian mixed.bin")
    parser.add_argument("--native", action="store_true", help="also measure the five original executables (build-native-NAME/ruby)")
    args = parser.parse_args()
    builds = args.builds.resolve()
    out = args.output.resolve()
    out.mkdir()
    env = os.environ.copy()
    for key in list(env):
        if key in ("RUBYOPT", "RUBYLIB", "DTOA_SUITE_BACKEND") or key.startswith(("RUBY_GC_", "RUBY_YJIT_", "RUBY_ZJIT_")):
            del env[key]
    candidates = {n: [builds / f"build-{n}" / "ruby", "--disable-gems"] for n in CANDIDATES}
    extensions = (builds / "build-fpconv/.ext").glob("*/-test-/float.*")
    (extension,) = [p for p in extensions if p.is_file() and p.suffix in (".bundle", ".so", ".dll")]
    candidates["fpconv"] += ["-I", extension.parent.parent, "-r", HERE / "fpconv.rb"]
    families = {"common": candidates}
    if args.native:
        families["native"] = {n: [builds / f"build-native-{n}" / "ruby", "--disable-gems"] for n in NATIVE}
    fixtures = prepare_digit_pools(candidates, out / "inputs", args.mixed, env)
    binaries = {}
    for family, commands in families.items():
        binaries[family] = {}
        for name, command in commands.items():
            ruby = command[0]
            version = subprocess.check_output([ruby, "-v"], text=True, env=env).strip()
            binaries[family][name] = {"sha256": sha256(ruby), "version": version}
    metadata = {"platform": platform.platform(), "rounds": ROUNDS, "inputs": fixtures,
                "binaries": binaries, "fpconv_extension_sha256": sha256(extension)}
    (out / "environment.json").write_text(json.dumps(metadata, indent=2) + "\n")
    with (out / "samples.csv").open("x", newline="") as stream:
        samples = csv.writer(stream, lineterminator="\n")
        samples.writerow(("family", "round", "order", "build", "workload", "values", "seconds"))
        for family, commands in families.items():
            run_family(family, commands, out / "inputs" if family == "common" else None, env, samples)
            stream.flush()


if __name__ == "__main__":
    main()
