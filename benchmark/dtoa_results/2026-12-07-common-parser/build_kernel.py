"""Build the isolated benchmark bundle using the flags of its host Ruby (macOS)."""
from pathlib import Path
import subprocess
import sys

here = Path(__file__).resolve().parent
root, build, out = (Path(p).resolve() for p in sys.argv[1:4])
out.mkdir(parents=True, exist_ok=True)
# Cut at existing numeric/ASCII boundaries. The original calculation is compiled
# directly from its pinned source; only the return type and output stores change.
s = (root / 'float_conv.c').read_text()
signature = 'int\nrb_float_shortest_digits(double d, char *buf, int *decpt)'
start, rest = s.split(signature)
numeric = rest.split('    while (m % 10 == 0)')[0].replace('int q, k, n;', 'int q, k;')
numeric = numeric.replace('    uint64_t bits, c, m;', '    if (d == 0) return (decimal){0, 0, -1};\n    uint64_t bits, c, m;')
(out/'schubfach.c').write_text('#include "kernel.h"\n' + start + 'decimal\nschubfach_number(double d)' +
                              numeric + '    return (decimal){m, k, -1};\n#else\n#error binary64 required\n#endif\n}\n')
vendor = root / 'ext/-test-/pr20557/vendor'
s = (vendor/'fpfmt.c').read_text()
def section(start, stop):
    return s[s.index(start):s.index(stop, s.index(start))]
(out/'uscale.c').write_text('#include "kernel.h"\n#include "ruby.h"\n#include "internal.h"\n' +
    s[:s.index('/* uint64_pow10[x]')] +
    section('static uint64_t\nunpack(', '/*\n * pack takes') +
    section('/* An unrounded', '#define BIG_LIMBS') +
    section('/*\n * shortest computes', 'int\nruby_dtoa(') +
    '''decimal
uscale_number(double d)
{
    if (d == 0) return (decimal){0, 0, -1};
    int e, p;
    uint64_t m = unpack(d, &e);
    uint64_t c = shortest(m, e, &p);
    return (decimal){c, p, -1};
}
''')
sources = [out/'schubfach.c',out/'uscale.c',here/'zmij_number.c',here/'kernel.c']
bundle = 'shortest_kernel'
if sys.argv[4:] == ['precision']:
    bundle = 'precision_kernel'
    # Both implementations already hold the n-digit integer and exponent here.
    # Stop before Żmij pads it for the ASCII writer or PR emits its digits.
    sig = section('        if (n <= 18) {', '            goto fixed;').split('{\n',1)[1]
    powers = section('/* uint64_pow10[x]', '/* count_digits')
    with (out/'uscale.c').open('a') as file:
        file.write(powers + '''decimal
uscale_precision(double v, int n)
{
    if (v == 0) return (decimal){0, 0, -1};
    int e, p;
    uint64_t m = unpack(v, &e), dd;
''' + sig + '    return (decimal){dd,-p,-1};\n}\n')
    z = (root/'missing/zmij/zmij.c').read_text()
    start = z.index('  int dec_exp =', z.index('static ZMIJ_INLINE precision_decimal to_decimal_precision'))
    stop = z.index('  precision_decimal result =',start)
    (out/'zmij_precision.c').write_text('''#include "zmij_number.c"
decimal
zmij_precision(double v, int precision)
{
    if (v == 0) return (decimal){0, 0, -1};
    uint64_t bits = double_to_bits(v), bin_sig = double_get_sig(bits);
    int64_t raw_exp = double_get_exp(bits);
    const int num_sig_bits = 52;
    if (!raw_exp) normalize(&bin_sig, &raw_exp, num_sig_bits);
    bin_sig |= double_implicit_bit;
    int bin_exp = (int)(raw_exp - double_exp_offset);
    const zmij_data *d = &static_data;
''' + z[start:stop] + '  return (decimal){dec_sig,dec_exp,-1};\n}\n')
    sources = [out/'uscale.c',out/'zmij_precision.c',here/'precision.c']
elif sys.argv[4:] not in ([], ['grouped']):
    raise ValueError('unexpected build options')
make = ['.PHONY: shortest-kernel', 'shortest-kernel:']
objects = []
for src in sources:
    obj = out/(src.stem+'.o')
    objects.append(str(obj))
    grouped = '-DGROUPED_TRAILING_ZEROS' if sys.argv[4:] == ['grouped'] else ''
    make.append(f'\t$(CC) $(CFLAGS) $(XCFLAGS) $(CPPFLAGS) -URUBY_EXPORT -DNDEBUG {grouped} -I{here} -I{root} -I{vendor} -c {src} -o {obj}')
make.append('\t$(CC) -bundle -undefined dynamic_lookup ' + ' '.join(objects) + ' -o ' + str(out/(bundle+'.bundle')))
(out/'kernel.mk').write_text('\n'.join(make)+'\n')
subprocess.run(['make','-s','-f','GNUmakefile','-f',str(out/'kernel.mk'),'shortest-kernel'],cwd=build,check=True)
