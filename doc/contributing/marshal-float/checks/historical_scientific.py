"""Exhaust the single-digit scientific spelling from the 2010 Marshal writers."""
import proof_runtime
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

RUBY = r"""
def record(s)
  [4, 8, 102, s.bytesize + 5].pack("C4") + s
end
STDOUT.binmode
(1..9).each do |digit|
  (-324..308).each do |e|
    ["", "-"].each do |sign|
      forms = ["#{sign}#{digit}e#{e}", "#{sign}#{digit}.e#{e}",
               "#{sign}#{digit}.0e#{'%+03d' % e}"]
      words = forms.map { |s| [Marshal.load(record(s))].pack("G") }
      raise "#{forms.inspect}: different readings" unless words.uniq.length == 1
      STDOUT.write(words.first)
    end
  end
end
"""


def main():
    parser = argparse.ArgumentParser()
    for arg in ("base", "current", "out"):
        parser.add_argument("--" + arg, type=Path, required=True)
    args = parser.parse_args()
    result = {}
    previous = None
    for name, exe in (("base", args.base), ("current", args.current)):
        binary = subprocess.check_output([exe, "--disable-gems", "-e", RUBY])
        if len(binary) != 9 * 633 * 2 * 8 or previous is not None and previous != binary:
            raise ValueError("unexpected differences in signed readings")
        result[name] = dict(executable_sha256=hashlib.sha256(exe.read_bytes()).hexdigest(),
                            observations_sha256=hashlib.sha256(binary).hexdigest())
        previous = binary
    result.update(signed_mantissa_exponents=9 * 633 * 2, spellings_per_case=3)
    args.out.write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result))


if __name__ == "__main__":
    main()
