"""Exhaust short decimal pairs from the overflow midpoint through the old %g bound."""
import proof_runtime
import argparse
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import struct
import subprocess


def generate():
    midpoint=Fraction(2**1024-2**970)
    upper=Fraction(2**1024*(10**10+1),10**10)
    words=bytearray();count=0
    for p in range(-343,309):
        unit=Fraction(10)**p
        a,b=midpoint/unit,upper/unit
        lo=max(1,-((-a.numerator)//a.denominator))
        hi=min(10**17-1,b.numerator//b.denominator)
        if lo<=hi:
            words.extend(struct.pack('<QqQQ',0x7ff0000000000000,p,lo,hi))
            count+=2*(hi-lo+1)
    return bytes(words),count


if __name__=='__main__':
    p=argparse.ArgumentParser()
    for name in ('base','current','out'):p.add_argument('--'+name,type=Path,required=True)
    a=p.parse_args();data,count=generate();results={}
    for name,path in (('base',a.base),('current',a.current)):
        actual=json.loads(subprocess.check_output([path],input=data))
        assert actual==dict(rows=len(data)//32,signed_inputs=count)
        results[name]=dict(**actual,executable_sha256=hashlib.sha256(path.read_bytes()).hexdigest())
    ans=dict(lower='2^1024 - 2^970',upper='2^1024 * (1+10^-10)',signed_inputs=count,
             stream_sha256=hashlib.sha256(data).hexdigest(),readers=results)
    a.out.write_text(json.dumps(ans,indent=2)+'\n');print(json.dumps(ans))
