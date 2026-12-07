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
        # A midpoint next to zero needs over 750 significant decimal digits.
        ctx.prec = 2048
        for v in typical:
            if v == 0.0:
                v = 0.0  # Both signed zeros approach the positive subnormal here.
            hi = math.nextafter(v, math.inf)
            mid = (Decimal.from_float(v) + Decimal.from_float(hi)) / 2
            delta = Decimal(1).scaleb(mid.as_tuple().exponent - 60)
            tie = hi if struct.unpack(">Q", struct.pack(">d", v))[0] & 1 else v
            for literal, rounded in [(mid - delta, v), (mid, tie), (mid + delta, hi)]:
                text = format(literal, "f")
                assert struct.pack(">d", float(text)) == struct.pack(">d", rounded)
                strings["halfway"].append(text)
                expected["halfway"].append(rounded)
    for name, rows in strings.items():
        (directory / (name + ".txt")).write_text("\n".join(rows) + "\n", encoding="ascii")
        (directory / (name + ".bits")).write_bytes(b"".join(struct.pack(">d", v) for v in expected[name]))
