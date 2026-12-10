/* Comparison-only copy of ruby/ruby#20557, d183101cce. */
#include <errno.h>
#include <float.h>
#include <limits.h>
#include <math.h>
#include <string.h>
#include "ruby.h"
#include "internal.h"
#include "internal/bignum.h"
#include "internal/bits.h"
#include "ruby/util.h"

#if SIZEOF_DOUBLE == 8 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024 && FLT_RADIX == 2
/* Keep the PR's caller-owned buffer ABI local to this translation unit. */
#define RUBY_DTOA_BUFSIZE 800
#define ruby_dtoa pr20557_dtoa
#define ruby_strtod pr20557_strtod
static int pr20557_dtoa(double, int, int, int *, int *, char *);
RBIMPL_ATTR_MAYBE_UNUSED() static double pr20557_strtod(const char *, char **);
#include "vendor/parse_hex_float.inc"
#include "vendor/fpfmt.c"
#undef ruby_strtod
#include "../float/dtoa_writer.h"
#include "../float/dtoa_benchmark.h"

static char *
write_shortest(double value, char *buffer)
{
    char digits[32];
    int decpt, sign;
    int length = pr20557_dtoa(value, 0, 0, &decpt, &sign, digits);
    return rb_float_format_digits(buffer, digits, length, decpt, sign);
}

static VALUE
fpfmt_float_to_s(VALUE number)
{
    return string_from_writer(number, write_shortest);
}

static VALUE
matched_to_s(VALUE self, VALUE number)
{
    return fpfmt_float_to_s(number);
}

static VALUE
use_float_to_s(VALUE self)
{
    rb_define_method(rb_cFloat, "to_s", fpfmt_float_to_s, 0);
    return Qnil;
}

static void
check_precision(int mode, int precision)
{
    if (mode != 2 && mode != 3) rb_raise(rb_eArgError, "expected mode 2 or 3");
    /* Leave room for the binary64 decimal exponent in mode 3. */
    if (precision < INT_MIN + 1024 || precision > INT_MAX - 1024)
        rb_raise(rb_eRangeError, "precision out of range");
}

static VALUE
precision_digits(VALUE self, VALUE number, VALUE mode, VALUE precision)
{
    int m = NUM2INT(mode), n = NUM2INT(precision);
    double value = NUM2DBL(number);
    char digits[RUBY_DTOA_BUFSIZE];
    int decpt, sign;
    check_precision(m, n);
    if (!isfinite(value)) rb_raise(rb_eArgError, "expected a finite double");
    int len = pr20557_dtoa(value, m, n, &decpt, &sign, digits);
    VALUE parts[] = {rb_usascii_str_new(digits, len), INT2NUM(decpt), INT2NUM(sign)};
    return rb_ary_new_from_values(3, parts);
}

static VALUE
precision_batch(VALUE self, VALUE packed, VALUE mode, VALUE precision)
{
    int m = NUM2INT(mode), n = NUM2INT(precision);
    check_precision(m, n);
    StringValue(packed);
    long bytes = RSTRING_LEN(packed);
    if (bytes % sizeof(double)) rb_raise(rb_eArgError, "invalid packed doubles");
    const char *data = RSTRING_PTR(packed);
    uint64_t checksum = 0;
    for (long offset = 0; offset < bytes; offset += sizeof(double)) {
        double value;
        char digits[RUBY_DTOA_BUFSIZE];
        int decpt, sign;
        memcpy(&value, data + offset, sizeof(value));
        if (!isfinite(value)) rb_raise(rb_eArgError, "expected finite doubles");
        int len = pr20557_dtoa(value, m, n, &decpt, &sign, digits);
        clobber_memory(digits, (size_t)len);
        checksum += (uint64_t)len + (len ? (unsigned char)digits[0] : 0) + (unsigned int)decpt + sign;
    }
    RB_GC_GUARD(packed);
    return ULL2NUM(checksum);
}

static VALUE
parse(VALUE self, VALUE text)
{
    const char *start = StringValueCStr(text);
    char *end;
    double value = ruby_strtod(start, &end);
    if (end == start || end != start + RSTRING_LEN(text)) rb_raise(rb_eArgError, "expected a float");
    return DBL2NUM(value);
}
#endif

void
Init_pr20557(void)
{
#if SIZEOF_DOUBLE == 8 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024 && FLT_RADIX == 2
    VALUE mod = rb_define_module_under(rb_define_module("Bug"), "PR20557");
    rb_define_singleton_method(mod, "use_float_to_s", use_float_to_s, 0);
    rb_define_singleton_method(mod, "matched_to_s", matched_to_s, 1);
    rb_define_singleton_method(mod, "precision_digits", precision_digits, 3);
    rb_define_singleton_method(mod, "precision_batch", precision_batch, 3);
    rb_define_singleton_method(mod, "parse", parse, 1);
#else
    rb_raise(rb_eNotImpError, "PR 20557 requires binary64");
#endif
}
