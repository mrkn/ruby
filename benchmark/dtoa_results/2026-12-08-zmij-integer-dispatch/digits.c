#include "ruby.h"
#include "ruby/util.h"
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* These are the same objects linked into the comparison interpreter for Marshal. */
typedef char *digits_func(double, char[18], int *, int *, char **, char **);
extern digits_func suite_zmij, suite_fpfmt, suite_schubfach, suite_dtoa, suite_fpconv;
static digits_func *const writers[] = {suite_zmij, suite_fpfmt, suite_schubfach, suite_dtoa, suite_fpconv};

static VALUE
run(VALUE self, VALUE data, VALUE backend)
{
    int idx = NUM2INT(backend);
    if (idx < 0 || idx >= 5) rb_raise(rb_eArgError, "backend");
    StringValue(data);
    long len = RSTRING_LEN(data);
    if (len % sizeof(double)) rb_raise(rb_eArgError, "invalid binary64 input");
    const char *values = RSTRING_PTR(data);
    digits_func *writer = writers[idx];
    for (long i = 0; i < len; i += sizeof(double)) {
        char buf[18], *end, *owned;
        int decpt, sign;
        double v;
        memcpy(&v, values + i, sizeof(v));
        char *digits = writer(v, buf, &decpt, &sign, &end, &owned);
        int n = (int)(end - digits);
        int exp = decpt - n;
        __asm__ volatile("" : : "r"(digits), "r"(n), "r"(exp) : "memory");
        if (owned) free(owned);
    }
    RB_GC_GUARD(data);
    return Qnil;
}

/* Compare each normalized digit sequence and exponent to the independent oracle. */
static VALUE
verify(VALUE self, VALUE data, VALUE expected)
{
    StringValue(data);
    StringValue(expected);
    long len = RSTRING_LEN(data);
    if (len % 8 || RSTRING_LEN(expected) != len / 8 * 12) rb_raise(rb_eArgError, "oracle length");
    const char *values = RSTRING_PTR(data), *oracle = RSTRING_PTR(expected);
    long alternate = 0;
    for (long i = 0; i < len; i += 8, oracle += 12) {
        double v;
        uint64_t want;
        int32_t want_exp;
        memcpy(&v, values + i, 8);
        memcpy(&want, oracle, 8);
        memcpy(&want_exp, oracle + 8, 4);
        for (int k = 0; k < 5; ++k) {
            char buf[18], *end, *owned;
            int decpt, sign;
            char *digits = writers[k](v, buf, &decpt, &sign, &end, &owned);
            int n = (int)(end - digits);
            if (sign || n < 1 || n > 17 || (n > 1 && (digits[0] == '0' || end[-1] == '0'))) {
                rb_raise(rb_eRuntimeError, "invalid digits %a backend %d", v, k);
            }
            uint64_t coeff = 0;
            for (int j = 0; j < n; ++j) {
                if (digits[j] < '0' || digits[j] > '9') rb_raise(rb_eRuntimeError, "non-digit");
                coeff = coeff * 10 + (unsigned)(digits[j] - '0');
            }
            if (coeff != want || decpt - n != want_exp) {
                char str[32], *tail;
                snprintf(str, sizeof(str), "%.*se%d", n, digits, decpt - n);
                if (k != 4 || ruby_strtod(str, &tail) != v || *tail) {
                    rb_raise(rb_eRuntimeError, "decimal mismatch %a backend %d", v, k);
                }
                ++alternate;
            }
            if (owned) free(owned);
        }
    }
    RB_GC_GUARD(expected);
    RB_GC_GUARD(data);
    return LONG2NUM(alternate);
}

RUBY_FUNC_EXPORTED void Init_digits(void);
void Init_digits(void)
{
    VALUE klass = rb_define_module("ComparedDigits");
    rb_define_singleton_method(klass, "run", run, 2);
    rb_define_singleton_method(klass, "verify", verify, 2);
}
