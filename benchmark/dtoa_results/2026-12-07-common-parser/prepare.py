"""Verify the frozen data and make an independent shortest-decimal oracle."""
import hashlib
import json
import math
import random
import struct
import sys
from pathlib import Path

root, pooldir, out = (Path(s).resolve() for s in sys.argv[1:])
out.mkdir(exist_ok=True, parents=True)
metadata = json.loads((root/'benchmark/dtoa_results/2026-11-13-four-way/input_metadata.json').read_text())
for name, info in metadata['pools'].items():
    data = (pooldir/(name+'.bin')).read_bytes()
    assert len(data) == info['count']*8 and hashlib.sha256(data).hexdigest() == info['sha256'], name

edges = {0., math.ulp(0.), sys.float_info.max}
for v in [math.ldexp(1.,i) for i in range(-1074,1024)] + [float('1e%d'%i) for i in range(-323,309)]:
    edges.update([math.nextafter(v,0.),v,math.nextafter(v,math.inf)])
rng = random.Random(20557)
for i in range(100000):
    value, = struct.unpack('=d',struct.pack('=Q',rng.getrandbits(63)))
    if math.isfinite(value): edges.add(value)
(out/'edges.bin').write_bytes(b''.join(struct.pack('=d',v) for v in sorted(edges)))
for name,path in [('mixed',pooldir/'mixed.bin'),('edges',out/'edges.bin')]:
    with (out/(name+'.oracle')).open('wb') as dst:
        for v, in struct.iter_unpack('=d',path.read_bytes()):
            text, _, e = repr(abs(v)).partition('e')
            integer, _, fraction = text.partition('.')
            sig = (integer + fraction).rstrip('0')
            coefficient = int(sig or '0')
            exponent = int(e or '0') + len(integer) - len(sig) if coefficient else 0
            dst.write(struct.pack('=Qi',coefficient,exponent))
values = [abs(v) for v, in struct.iter_unpack('=d', (pooldir/'precision.bin').read_bytes())]
for n in range(1,19):
    with (out/f'precision-{n}.oracle').open('wb') as dst:
        for value in values:
            text, exp = format(value, f'.{n-1}e').split('e')
            c = int(text.replace('.', ''))
            dst.write(struct.pack('=Qi', c, int(exp)-n+1 if c else 0))
