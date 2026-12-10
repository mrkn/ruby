"""Patch an archived, ignored source copy; the worktree's Ruby code stays intact."""
import difflib
import json
import math
import shutil
import subprocess
from pathlib import Path

out = Path(__file__).resolve().parent
root = out.parents[2]
work = root / 'build-sprintf-diagnosis-20261112'
state = json.loads((work / 'state.json').read_text())
src = Path(state['source'])
base = state['base']
originals = {}
for name in ['float_dtoa.c', 'numeric.c', 'missing/zmij/zmij.c']:
    originals[name] = subprocess.check_output(['git', 'show', base + ':' + name], cwd=root, text=True)
    assert (src / name).read_text() == originals[name]

shutil.copy2(out / 'probe.h', src / 'internal/dtoa_probe.h')
shutil.copy2(out / 'probe_support.c', src / 'internal/dtoa_probe_support.c')
text = originals['float_dtoa.c'].replace('#include "internal/util.h"', '#include "internal/util.h"\n#include "internal/dtoa_probe.h"')
text = text.replace('    char buffer[DTOA_BUFFER_SIZE], *end, *p, *out, *first;',
'''    int probe = ruby_dtoa_probe_mode();
    ruby_probe_counts[0]++;
    if (probe == RUBY_PROBE_GAY)
        return ruby_dtoa(value, mode, ndigits, decpt, sign, rve);
    char buffer[DTOA_BUFFER_SIZE], *end, *p, *out, *first;''')
cutoff = math.nextafter(5e-51, 0.0).hex()
text = text.replace('    double magnitude = fabs(value);', '''    double magnitude = fabs(value);
    memcpy(&ruby_probe_bits, &magnitude, sizeof(magnitude));
    if ((probe == RUBY_PROBE_ZERO || probe == RUBY_PROBE_DIGITS_ZERO) &&
        mode == 3 && ndigits == 50 && magnitude > 0.0 && magnitude <= CUTOFF) {
        ruby_probe_counts[1]++;
        out = malloc(1);
        if (!out) rb_memerror();
        out[0] = '\\0';
        *decpt = -ndigits;
        if (rve) *rve = out;
        return out;
    }
    if ((probe == RUBY_PROBE_DIGITS || probe == RUBY_PROBE_DIGITS_ZERO ||
         probe == RUBY_PROBE_CACHE_DIGITS) && (mode == 2 || mode == 3)) {
        struct ruby_probe_capture capture = {buffer, -1, 0, mode, ndigits, magnitude};
        ruby_probe_capture = &capture;
        if (mode == 2) {
            int precision = ndigits <= 1 ? 0 : ndigits - 1;
            ruby_zmij_detail_write_scientific_big(buffer, sizeof(buffer), magnitude, precision);
        }
        else {
            ruby_zmij_detail_write_fixed_big(buffer, sizeof(buffer), magnitude, ndigits);
        }
        ruby_probe_capture = NULL;
        if (capture.length < 0) abort();
        *decpt = capture.decpt;
        first = buffer;
        length = (size_t)capture.length;
        goto allocate_digits;
    }'''.replace('CUTOFF', cutoff))
old = '''        end = zmij_write_fixed(buffer, sizeof(buffer), magnitude, precision);'''
new = '''        if (probe == RUBY_PROBE_CAP || probe == RUBY_PROBE_CAP_BIG) {
            int exact = ruby_dtoa_probe_fractional_digits(magnitude);
            if (precision > exact) {
                precision = exact;
                ruby_probe_counts[6]++;
            }
        }
        if (probe == RUBY_PROBE_CAP_BIG) {
            size_t size = ruby_zmij_detail_write_fixed_big(buffer, sizeof(buffer), magnitude, precision);
            end = buffer + size;
        }
        else {
            end = zmij_write_fixed(buffer, sizeof(buffer), magnitude, precision);
        }'''
assert text.count(old) == 1
text = text.replace(old, new).replace('    out = malloc(length + 1);\n    if (!out) rb_memerror();\n    memcpy(out, first, length);',
                                    '  allocate_digits:\n    out = malloc(length + 1);\n    if (!out) rb_memerror();\n    memcpy(out, first, length);')
text += '\n#include "internal/dtoa_probe_support.c"\n'
(src / 'float_dtoa.c').write_text(text)

text = originals['numeric.c'].replace('void\nInit_Numeric(void)\n{',
    'void ruby_dtoa_probe_init(void);\n\nvoid\nInit_Numeric(void)\n{\n    ruby_dtoa_probe_init();')
assert text != originals['numeric.c']
(src / 'numeric.c').write_text(text)

text = originals['missing/zmij/zmij.c'].replace('#include <assert.h>', '#include "internal/dtoa_probe.h"\n\n#include <assert.h>')
start = '    // Represent the value exactly as an integer num times a power of ten:'
finish = '    // Significant digits to keep: precision for %g.'
left, tail = text.split(start, 1)
middle, right = tail.split(finish, 1)
arithmetic = start + middle
wrapped = '''    int probe_mode = ruby_dtoa_probe_mode();
    const char* cached = NULL;
    if (probe_mode == RUBY_PROBE_CACHE || probe_mode == RUBY_PROBE_CACHE_DIGITS)
      cached = ruby_dtoa_probe_cache_get(&num_digits, &lead_exp);
    if (cached) {
      p = digits + digits_size - num_digits;
      memcpy(p, cached, (size_t)num_digits);
    } else {
ARITHMETIC
      ruby_probe_counts[7]++;
      ruby_probe_counts[4] += (uint64_t)num_digits;
      if ((uint64_t)num_digits > ruby_probe_counts[5]) ruby_probe_counts[5] = (uint64_t)num_digits;
      if (probe_mode == RUBY_PROBE_CACHE || probe_mode == RUBY_PROBE_CACHE_DIGITS)
        ruby_dtoa_probe_cache_put(p, num_digits, lead_exp);
    }

'''.replace('ARITHMETIC', arithmetic.rstrip())
text = left + wrapped + finish + right
needle = '  int decimal_places = precision;  // fractional digit positions to emit'
capture = '''  if (ruby_probe_capture) {
    struct ruby_probe_capture* capture = ruby_probe_capture;
    while (num_digits > 1 && p[num_digits - 1] == '0') --num_digits;
    capture->decpt = lead_exp + 1;
    if (capture->mode == 3 && capture->magnitude != 0.0 && num_digits == 1 && p[0] == '0') {
      capture->length = 0;
      capture->decpt = -capture->precision;
    } else {
      capture->length = num_digits;
      memcpy(capture->buffer, p, (size_t)num_digits);
    }
    return 0;
  }

'''
assert text.count(needle) == 1
text = text.replace(needle, capture + needle)
(src / 'missing/zmij/zmij.c').write_text(text)

patch = []
for name in list(originals) + ['internal/dtoa_probe.h', 'internal/dtoa_probe_support.c']:
    before = originals.get(name, '')
    patch += difflib.unified_diff(before.splitlines(True), (src / name).read_text().splitlines(True),
                                 fromfile='a/' + name if before else '/dev/null', tofile='b/' + name)
(out / 'probe.patch').write_text(''.join(patch))
print('Patched diagnostic source only:', src)
