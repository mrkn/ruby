"""Derive identical parsing inputs for all three public Ruby builds."""
import math
import struct
from decimal import Decimal, localcontext
from pathlib import Path


def generate(directory, api_data):
    directory.mkdir(parents=True, exist_ok=True)
    wide = [v for (v,) in struct.iter_unpack("=d", (api_data / "wide.bin").read_bytes())]
    typical = [v for (v,) in struct.iter_unpack("=d", (api_data / "typical.bin").read_bytes())]
    strings = {
        "decimal17": [format(v, ".17g") for v in wide],
        "hex": [v.hex() for v in wide],
        "halfway": [],
    }
    expected = {"decimal17": wide, "hex": wide, "halfway": []}
    with localcontext() as ctx:
        ctx.prec = 256
        for v in typical:
            hi = math.nextafter(v, math.inf)
            mid = (Decimal.from_float(v) + Decimal.from_float(hi)) / 2
            delta = Decimal(1).scaleb(mid.as_tuple().exponent - 60)
            for literal, rounded in [(mid - delta, v), (mid, float(mid)), (mid + delta, hi)]:
                strings["halfway"].append(format(literal, "f"))
                expected["halfway"].append(rounded)
    for name, rows in strings.items():
        (directory / (name + ".txt")).write_text("\n".join(rows) + "\n", encoding="ascii")
        (directory / (name + ".bits")).write_bytes(b"".join(struct.pack(">d", v) for v in expected[name]))
