"""Sensitivity check: vary only the fraction of inputs rounding to zero."""
import hashlib
import importlib.util
import json
import struct
from pathlib import Path

out = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('probe_run', out / 'run.py')
probe = importlib.util.module_from_spec(spec)
spec.loader.exec_module(probe)
base_data = probe.data_dir
zero = list(struct.unpack('d' * 464, (base_data / 'f_zero.bin').read_bytes()))
other = list(struct.unpack('d' * 536, (base_data / 'f_other.bin').read_bytes()))
paths = {}
metadata = {}
for percent in [25, 50, 75]:
    path = base_data / f'mixture_{percent}'
    path.mkdir(exist_ok=True)
    # Spread the selected categories evenly; retain each category's input order.
    values, iz, io = [], 0, 0
    for i in range(1000):
        choose_zero = (i + 1) * percent // 100 > i * percent // 100
        if choose_zero:
            values.append(zero[iz % len(zero)])
            iz += 1
        else:
            values.append(other[io % len(other)])
            io += 1
    content = struct.pack('d' * len(values), *values)
    (path / 'wide.bin').write_bytes(content)
    paths[percent] = path
    metadata[percent] = {'zero_count': iz, 'other_count': io, 'count': len(values),
                         'sha256': hashlib.sha256(content).hexdigest()}
probe.save(out / 'mixture_inputs.json', metadata)
output = out / 'mixtures.json'
assert not output.exists()
rows = []
for repetition in range(5):
    order = [25, 50, 75] if repetition % 2 == 0 else [75, 50, 25]
    for percent in order:
        probe.data_dir = paths[percent]
        names = ['native', 'gay'] if (repetition + percent) % 2 else ['gay', 'native']
        for name in names:
            row = probe.sample('f50', 'api', name, repetition, f'mixture_{percent}')
            row['zero_percent'] = percent
            rows.append(row)
            probe.save(output, {'results': rows})
    print('mixture', repetition, flush=True)
