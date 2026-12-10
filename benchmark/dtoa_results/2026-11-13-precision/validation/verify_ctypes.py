"""Check the C implementation against CPython and the original vendor path."""
import ctypes as c
import hashlib
import json
import math
from pathlib import Path

out = Path(__file__).resolve().parent
root = out.parent
model_path = root / 'build-sprintf-g50-plan-20261113/interval_model.py'
namespace = {'__file__': str(model_path)}
exec(compile(model_path.read_text().split('results = {')[0], str(model_path), 'exec'), namespace)
libs = {}
for name in ['original', 'off', 'on', 'portable', 'undefined']:
    lib = c.CDLL(str(out / (name + '.dylib')))
    lib.convert.argtypes = [c.c_double, c.c_int, c.c_int, c.c_size_t, c.c_void_p]
    lib.convert.restype = c.c_int
    lib.certified.argtypes = [c.c_double, c.c_int, c.POINTER(c.c_uint64), c.POINTER(c.c_int)]
    lib.certified.restype = c.c_int
    libs[name] = lib
buffer = c.create_string_buffer(1600)
words = (c.c_uint64 * 3)()
exponent = c.c_int()
digest = hashlib.sha256()
rows = {}

def text(lib, value, precision, style, capacity=1500):
    size = lib.convert(value, precision, style, capacity, buffer)
    assert 0 <= size <= capacity
    return buffer.raw[:size]

for label, values, precisions in [
    ('wide', namespace['wide'], range(19, 51)),
    ('random', namespace['random'], [50]),
    ('boundaries', namespace['edges'], range(19, 51)),
]:
    counts = {'cases': 0, 'certified': 0, 'fallback': 0}
    for value in values:
        if not math.isfinite(value) or value == 0:
            continue
        for precision in precisions:
            scientific = format(value, f'.{precision - 1}e').encode()
            general = format(value, f'.{precision}g').encode()
            for name in ['original', 'off', 'on', 'portable']:
                assert text(libs[name], value, precision - 1, 0) == scientific, (label, name, value.hex(), precision, 'e')
                assert text(libs[name], value, precision, 1) == general, (label, name, value.hex(), precision, 'g')
            certified = libs['on'].certified(value, precision, words, c.byref(exponent))
            saved = list(words), exponent.value
            assert libs['portable'].certified(value, precision, words, c.byref(exponent)) == certified
            if certified:
                assert (list(words), exponent.value) == saved
                coefficient = sum(int(word) << (64 * i) for i, word in enumerate(words))
                mantissa, lead = scientific.lstrip(b'-').split(b'e')
                assert coefficient == int(mantissa.replace(b'.', b''))
                assert exponent.value == int(lead) - (precision - 1)
            counts['cases'] += 1
            counts['certified' if certified else 'fallback'] += 1
            digest.update(scientific + b'\0' + general + b'\0')
    rows[label] = counts
    print(label, counts, flush=True)

bounded = 0
specials = [0.0, -0.0, float('inf'), -float('inf'), float('nan'), -float('nan'),
            math.ulp(0.0), float.fromhex('0x1.fffffffffffffp+1023'), 0.1, 1.0, -1e-200]
for value in specials:
    for style in range(4):
        for precision in [0, 17, 18, 19, 49, 50, 51, 200, 1000]:
            expected = text(libs['original'], value, precision, style)
            for capacity in [0, 1, 2, 7, 18, 49, 50, 56, 70, 1500]:
                for name, lib in libs.items():
                    c.memset(buffer, 0xa5, len(buffer))
                    actual = text(lib, value, precision, style, capacity)
                    assert actual == expected[:capacity], (name, value, precision, style, capacity)
                    assert buffer.raw[capacity:] == b'\xa5' * (len(buffer) - capacity)
                    bounded += 1
result = {'cases': rows, 'scientific_and_general_outputs_sha256': digest.hexdigest(),
          'bounded_buffer_checks': bounded, 'all_outputs_match_cpython': True,
          'on_off_original_and_portable_match': True,
          'libraries': {name: hashlib.sha256((out / (name + '.dylib')).read_bytes()).hexdigest() for name in libs}}
(out / 'c_verification.json').write_text(json.dumps(result, indent=2) + '\n')
print(result, flush=True)
