"""Extract the base parser's actual LLVM floating constants as binary64 words."""
import proof_runtime
import argparse
from pathlib import Path
import re
import struct


def emit(ir):
    source = ir.read_text()
    lines = ["import GayApprox", "", "namespace LoadCheck.GayReader", "",
             "def startWord (n : ℕ) : ℚ :=",
             "  let raw : ℕ := n/2^52%2048",
             "  value (2^52+n%2^52) ((raw:ℤ)-1075)", ""]
    for name in ("tens","bigtens","tinytens"):
        row = re.search(r"^@" + name + r" = .*?constant \[(\d+) x double\] \[([^\]]+)\]",source,re.M)
        words = []
        for token in row[2].split(", "):
            typ, x = token.split()
            assert typ == "double"
            words.append(int(x,16) if x.startswith("0x") else
                         struct.unpack(">Q",struct.pack(">d",float(x)))[0])
        assert len(words) == int(row[1]) == (23 if name=="tens" else 5)
        lines += ["def "+name+" : List ℕ := ["+",".join(map(hex,words))+"]"]
    lines += ["", "/-- Each compiled constant agrees with its intended decimal scale to one",
              "    binary64 relative epsilon. The lowest tiny entry includes 2^106. -/",
              "theorem actual_start_tables :",
              "    (List.range 23).all (fun i => decide (startWord (tens[i]!)=(10:ℚ)^i)) = true ∧",
              "    (List.range 5).all (fun i =>",
              "      let e : ℤ := 16*(2:ℤ)^i",
              "      let a := (10:ℚ)^e",
              "      let b := (10:ℚ)^(-e)*(if i=4 then 2^106 else 1)",
              "      decide (|startWord (bigtens[i]!)/a-1|≤eps ∧ |startWord (tinytens[i]!)/b-1|≤eps)) = true := by",
              "  decide +kernel", "", "#print axioms actual_start_tables", "end LoadCheck.GayReader", ""]
    return "\n".join(lines)


if __name__ == "__main__":
    p=argparse.ArgumentParser()
    p.add_argument("ir",type=Path)
    p.add_argument("result",type=Path)
    p.add_argument("--check",action="store_true")
    a=p.parse_args()
    value=emit(a.ir)
    if a.check:
        if value!=a.result.read_text():
            raise SystemExit("Lean constants differ from LLVM")
    else:
        a.result.write_text(value)
