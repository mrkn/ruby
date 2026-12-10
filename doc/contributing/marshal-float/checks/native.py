"""Cross-load genuine nearest-mode records with the three specified Ruby builds."""
import proof_runtime
import argparse
import hashlib
import json
from pathlib import Path
import subprocess


SIGN = 1 << 63
INF = 0x7ff0000000000000
DUMP = """STDIN.each_line do |s|
  x = [s.chomp].pack('H*').unpack('G')[0]
  puts Marshal.dump(x).unpack('H*')[0]
end"""
LOAD = """STDIN.each_line do |s|
  x = Marshal.load([s.chomp].pack('H*'))
  puts [x].pack('G').unpack('H*')[0]
end"""


def run(ruby, program, items, *, legacy=False):
    data = b"\n".join(items) + b"\n"
    options = [] if legacy else ["--disable-gems"]
    output = subprocess.run([ruby, *options, "-e", program], input=data, capture_output=True, check=True)
    result = output.stdout.splitlines()
    assert len(result) == len(items)
    return result


def words(binade_radius=4):
    seeds = {0, INF, INF + 1, INF + (1 << 51), SIGN - 1}
    for e in range(1, 2047):
        seeds.update((e << 52) + d for d in range(-binade_radius, binade_radius + 1))
    # All 2^16 low-bit combinations in each selected binade. Include both
    # sides of the greatest subnormal and the 2^53 integer-dispatch cutoff.
    for block in (0, 1, (1<<36)-1, 1<<36, (1023<<36), (1076<<36)-1,
                  1076<<36, (2047<<36)-1):
        seeds.update((block<<16) + j for j in range(65536))
    return sorted({s | sign for s in seeds for sign in (0,SIGN)})


def main():
    p = argparse.ArgumentParser()
    for name in ("base", "current", "legacy", "out"):
        p.add_argument("--"+name, required=True, type=Path)
    p.add_argument("--binade-radius", type=int, default=4)
    args = p.parse_args()
    if not 0 <= args.binade_radius < 65536:
        p.error("binade radius must be in 0..65535")
    samples = words(args.binade_radius)
    read_cases = 0
    lengths = {}
    counts = dict(dump=0, base_load=0, current_load=0, cross_load=0)
    examples = []
    digest = hashlib.sha256()
    for i in range(0, len(samples), 8192):
        batch = samples[i:i+8192]
        text = [f"{n:016x}".encode() for n in batch]
        bd = run(args.base, DUMP, text)
        cd = run(args.current, DUMP, text)
        ld = run(args.legacy, DUMP, text, legacy=True)
        for n, base, current, legacy in zip(batch,bd,cd,ld,strict=True):
            stream = bytes.fromhex(legacy.decode())
            assert stream[:3] == bytes([4,8,102]) and stream[3]-5 == len(stream)-4
            pos = stream.find(0,4)
            length = 0 if pos == -1 else len(stream)-pos-1
            lengths[length] = lengths.get(length,0) + 1
            digest.update(n.to_bytes(8, "big"))
            if base != current:
                counts["dump"] += 1
                if len(examples)<8:
                    examples.append([f"{n:016x}",base.decode(),current.decode()])
        for records in (bd, ld):
            read_cases += len(records)
            for n, old, new, rec in zip(batch,run(args.base,LOAD,records),
                                        run(args.current,LOAD,records),records,strict=True):
                # NaNs have one observation. All other words include the sign.
                def obs(w):
                    return -1 if (w & (SIGN-1))>INF else w
                a,b,w = obs(int(old,16)),obs(int(new,16)),obs(n)
                counts["base_load"] += a != w
                counts["current_load"] += b != w
                counts["cross_load"] += a != b
                if (a != w or b != w) and len(examples)<8:
                    examples.append([f"{n:016x}",rec.decode(),old.decode(),new.decode()])
    result = dict(samples=len(samples), per_reader=read_cases, binade_radius=args.binade_radius, indices_sha256=digest.hexdigest(),
                  suffix_byte_histogram=lengths, differences=counts, examples=examples,
                  binary_sha256={k:hashlib.sha256(v.read_bytes()).hexdigest() for k,v in
                                 (("base",args.base),("current",args.current),("legacy",args.legacy))})
    args.out.write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,sort_keys=True))
    return int(any(counts.values()))


if __name__ == "__main__":
    raise SystemExit(main())
