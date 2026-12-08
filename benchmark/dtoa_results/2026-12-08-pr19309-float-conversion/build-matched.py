"""Build one disposable Ruby with selectable Marshal float output and the benchmark extensions."""
import shlex
import subprocess
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
repository, work = (Path(arg).resolve() for arg in sys.argv[1:])
src, build = work / 'src-switch', work / 'build-switch'
src.mkdir()
build.mkdir()
def run(*cmd, cwd):
    subprocess.run(cmd, cwd=cwd, check=True)

def replace(file, before, after):
    path = src / file
    text = path.read_text()
    if text.count(before) != 1:
        raise ValueError(file + ': expected exactly one patch location')
    path.write_text(text.replace(before, after))

rev = '911edb3bc874ee6bb071059fa9429fdf7b012694'
archive = work / 'switch.tar'
run('git', 'archive', '-o', str(archive), rev, cwd=repository)
run('tar', 'xf', str(archive), cwd=src)

# Float#to_s uses the installed test-extension method. Marshal calls its own
# digit producer internally, so select that separately at interpreter startup.
backends = ['dtoa', 'zmij', 'schubfach', 'fpfmt', 'fpconv']
objects = ['suite_' + b + '.$(OBJEXT)' for b in backends]
replace('common.mk', 'float_conv.$(OBJEXT)', 'float_conv.$(OBJEXT) ' + ' '.join(objects))
body = (here / 'matched_digits.c').read_text()
for backend in backends:
    prefix = '#define SUITE_' + backend.upper() + ' 1\n#define suite_shortest suite_' + backend + '\n'
    (src / ('suite_' + backend + '.c')).write_text(prefix + body)
initialize = '\n'.join('    else if (strcmp(name, "' + b + '") == 0) suite_shortest = suite_' + b + ';' for b in backends)
decls = '\n'.join('extern suite_digits_func suite_' + b + ';' for b in backends)
selector = '''
typedef char *suite_digits_func(double, char [18], int *, int *, char **, char **);
''' + decls + '''
static suite_digits_func *suite_shortest = suite_zmij;

static void
suite_select_marshal_writer(void)
{
    const char *name = getenv("DTOA_SUITE_BACKEND");
    if (name == NULL) return;
''' + initialize + '''
    else rb_bug("unknown DTOA_SUITE_BACKEND");
}

'''
replace('marshal.c', 'static void\nw_float(double d', selector + 'static void\nw_float(double d')
replace('marshal.c', 'VALUE rb_mMarshal = rb_define_module("Marshal");',
        'VALUE rb_mMarshal = rb_define_module("Marshal");\n    suite_select_marshal_writer();')
replace('marshal.c', 'char *e, *p = ruby_zmij_dtoa(d, 0, 0, &decpt, &sign, &e);',
        'char scratch[18], *owned, *e;\n        char *p = suite_shortest(d, scratch, &decpt, &sign, &e, &owned);')
replace('marshal.c', '        free(p);\n        w_bytes(buf, len, arg);',
        '        free(owned);\n        w_bytes(buf, len, arg);')

run('sh', 'autogen.sh', '-i', cwd=src)
args = shlex.split(subprocess.check_output([str(work / 'build-master/config.status'), '--config'], text=True).strip())
run(str(src / 'configure'), *args, cwd=build)
run('make', '-j8', 'ruby', cwd=build)
run('make', '-j8', 'ext/configure-ext.mk', 'HAVE_BASERUBY=no', cwd=build)
run('make', '-f', 'ext/configure-ext.mk', 'srcdir=' + str(src), 'ext/-test-/exts.mk', cwd=build)
for ext in ('float', 'pr20557'):
    run('make', '-j8', cwd=build / 'ext/-test-' / ext)
