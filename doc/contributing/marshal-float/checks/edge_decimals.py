"""Exhaust the decimal pairs in each selected rounding cell, using exact endpoints."""
import proof_runtime
import argparse
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import struct
import subprocess


HIDDEN = 1 << 52
LIMIT = 10**17 - 1


def cell(f, raw):
    low = 4*f - (1 if raw > 1 and f == HIDDEN else 2)
    return low, 4*f + 2, f % 2 == 0


def coefficients(f, raw, a, b):
    low, high, even = cell(f, raw)
    # When odd, both ties belong to the even neighbor. This handles the
    # greatest finite word as well, with a virtual successor 2^1024.
    first = (low*a+b-1)//b if even else (low*a)//b+1
    last = (high*a)//b if even else (high*a-1)//b
    return max(1,first), min(LIMIT,last)


def generate(path, radius):
    if not 1 <= radius <= 65536:
        raise ValueError("radius outside 1..65536")
    powers = {p: Fraction(10)**p for p in range(-343,309)}
    nrows = count = words = 0
    digest = hashlib.sha256()
    out = bytearray()
    with path.open("wb") as fobj:
        for raw in range(2047):
            e = max(raw-1075,-1074)
            unit = Fraction(2)**(e-2)
            windows = ([(HIDDEN-radius,HIDDEN-1)] if raw==0 else
                       [(HIDDEN,HIDDEN+radius),(2*HIDDEN-radius,2*HIDDEN-1)])
            for f0,f1 in windows:
                words += f1-f0+1
                lo,hi=cell(f0,raw)[0],cell(f1,raw)[1]
                for p,ten in powers.items():
                    ab=unit/ten
                    a,b=ab.numerator,ab.denominator
                    # Outside this test no valid coefficient can touch this
                    # window, including equality at either extreme.
                    if hi*a < b or lo*a > LIMIT*b:
                        continue
                    for f in range(f0,f1+1):
                        first,last=coefficients(f,raw,a,b)
                        if last<first:
                            continue
                        w=raw*HIDDEN+(f-HIDDEN if raw else f)
                        out.extend(struct.pack("<QqQQ",w,p,first,last))
                        nrows+=1
                        count+=last-first+1
                if len(out)>=2**20:
                    fobj.write(out);digest.update(out);out.clear()
        fobj.write(out);digest.update(out)
    return dict(radius=radius,positive_binary64_cells=words,rows=nrows,signed_inputs=2*count,
                stream_sha256=digest.hexdigest(),coefficient_max=LIMIT,p_min=-343,p_max=308)


def main():
    p=argparse.ArgumentParser()
    for arg in ("stream","base","current","out"):
        p.add_argument("--"+arg,type=Path,required=True)
    p.add_argument("--radius",type=int,default=128)
    a=p.parse_args()
    report=generate(a.stream,a.radius)
    expected={k:report[k] for k in ("rows","signed_inputs")}
    report["readers"]={}
    for name,exe in (("base",a.base),("current",a.current)):
        with a.stream.open("rb") as source:
            got=json.loads(subprocess.check_output([exe],stdin=source))
        if got!=expected:
            raise ValueError((name,got,expected))
        report["readers"][name]=dict(**got,executable_sha256=hashlib.sha256(exe.read_bytes()).hexdigest())
    a.out.write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report))


if __name__=="__main__":
    main()
