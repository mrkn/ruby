/* Only linked into the temporary comparison interpreters, one backend per build. */
#include "ruby.h"
#include "internal.h"
#include "internal/util.h"
#include "internal/float_conv.h"
#include <math.h>

#if defined(SUITE_FPCONV)
# define JSON_DEBUG 0
# include "missing/json-fpconv.c"
#elif defined(SUITE_FPFMT)
# include <errno.h>
# include "internal/bits.h"
# include "ruby/util.h"
# define RUBY_DTOA_BUFSIZE 800
# define ruby_dtoa suite_fpfmt_dtoa
# define ruby_strtod suite_fpfmt_strtod
static int suite_fpfmt_dtoa(double, int, int, int *, int *, char *);
RBIMPL_ATTR_MAYBE_UNUSED() static double suite_fpfmt_strtod(const char *, char **);
# include "ext/-test-/pr20557/vendor/parse_hex_float.inc"
# include "ext/-test-/pr20557/vendor/fpfmt.c"
#endif

/* Return the digits directly; only the Gay API transfers heap ownership. */
char *
suite_shortest(double value, char buf[18], int *decpt, int *sign, char **end, char **owned)
{
    *owned = NULL;
#if defined(SUITE_DTOA)
    return *owned = ruby_dtoa(value, 0, 0, decpt, sign, end);
#elif defined(SUITE_ZMIJ)
    return ruby_zmij_shortest_digits(value, buf, decpt, sign, end);
#elif defined(SUITE_FPFMT)
    *end = buf + suite_fpfmt_dtoa(value, 0, 0, decpt, sign, buf);
    return buf;
#else
    *sign = signbit(value);
    if (value == 0.0) {
        *decpt = 1;
        *end = buf + 1;
        buf[0] = '0';
        return buf;
    }
# if defined(SUITE_FPCONV)
    int exp;
    int n = grisu2(fabs(value), buf, &exp);
    *decpt = exp + n;
    while (n > 1 && buf[n - 1] == '0') --n;
# elif defined(SUITE_SCHUBFACH)
    int n = rb_float_shortest_digits(fabs(value), buf, decpt);
    if (n == 0) rb_bug("suite requires IEEE binary64");
# else
#  error "select one suite backend"
# endif
    *end = buf + n;
    return buf;
#endif
}
