#include "ruby.h"
#include "ruby/util.h"
#include "internal/util.h"
#include "kernel.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#define JSON_DEBUG 0
#include "missing/json-fpconv.c"

static number_fn const numeric[] = {zmij_number, uscale_number, schubfach_number};
typedef int (*digits_fn)(double, char *, int *);

/* For numeric implementations, use the very same integer-to-ASCII step. */
static inline int
emit(decimal d, char *out, int *exp)
{
    char tmp[24], *p = tmp + sizeof(tmp);
    d = canonical(d);
    *exp = d.exponent;
    do {
        *--p = (char)('0' + d.coefficient % 10);
        d.coefficient /= 10;
    } while (d.coefficient);
    int n = (int)(tmp + sizeof(tmp) - p);
    memcpy(out, p, n);
    return n;
}
static int zmij_digits(double v, char *s, int *e) { return emit(zmij_number(v), s, e); }
static int uscale_digits(double v, char *s, int *e) { return emit(uscale_number(v), s, e); }
static int schubfach_digits(double v, char *s, int *e) { return emit(schubfach_number(v), s, e); }
static int
gay_digits(double v, char *s, int *e)
{
    int decpt, sign;
    char *end, *digits = ruby_dtoa(v, 0, 0, &decpt, &sign, &end);
    int n = (int)(end - digits);
    memcpy(s, digits, n);
    free(digits);
    *e = decpt - n;
    return n;
}
static int
grisu_digits(double v, char *s, int *e)
{
    if (v == 0) { s[0] = '0'; *e = 0; return 1; }
    int n = grisu2(v, s, e);
    while (n > 1 && s[n - 1] == '0') { n--; ++*e; }
    return n;
}
static digits_fn const digits[] = {zmij_digits, uscale_digits, schubfach_digits, gay_digits, grisu_digits};

static double
read_value(const char *p)
{
    double v;
    memcpy(&v, p, sizeof(v));
    return v;
}

/* The empty asm makes all returned fields/bytes observable without hashing them.
 * Lookup/dispatch to the selected implementation happens identically for all. */
static VALUE
run(VALUE mod, VALUE packed, VALUE mode, VALUE impl)
{
    int m = NUM2INT(mode), i = NUM2INT(impl);
    StringValue(packed);
    const char *p = RSTRING_PTR(packed);
    long bytes = RSTRING_LEN(packed);
    if (bytes % sizeof(double) || m < 0 || m > 2 || i < 0 || i >= (m == 2 ? 5 : 3)) rb_raise(rb_eArgError, "bad job");
    if (m == 2) {
        digits_fn convert = digits[i];
        for (long j = 0; j < bytes; j += sizeof(double)) {
            char out[32]; int e;
            int n = convert(read_value(p+j), out, &e);
            __asm__ volatile("" : : "r"(out), "r"(n), "r"(e) : "memory");
        }
    }
    else {
        number_fn convert = numeric[i];
        if (m == 0) {
            for (long j = 0; j < bytes; j += sizeof(double)) {
                decimal d = convert(read_value(p+j));
                __asm__ volatile("" : : "r"(d.coefficient), "r"(d.exponent), "r"(d.tail));
            }
        }
        else {
            for (long j = 0; j < bytes; j += sizeof(double)) {
                decimal d = canonical(convert(read_value(p+j)));
                __asm__ volatile("" : : "r"(d.coefficient), "r"(d.exponent));
            }
        }
    }
    RB_GC_GUARD(packed);
    return Qnil;
}

static VALUE
verify(VALUE mod, VALUE packed, VALUE oracle)
{
    StringValue(packed);
    StringValue(oracle);
    long bytes = RSTRING_LEN(packed), other = 0;
    if (bytes % sizeof(double) || RSTRING_LEN(oracle) / 12 != bytes / sizeof(double) ||
        RSTRING_LEN(oracle) % 12 != 0) rb_raise(rb_eArgError, "invalid data");
    const char *p = RSTRING_PTR(packed);
    const char *expected = RSTRING_PTR(oracle);
    for (long j = 0; j < bytes; j += sizeof(double)) {
        double v = read_value(p+j);
        if (!isfinite(v) || signbit(v)) rb_raise(rb_eArgError, "expected a finite magnitude");
        char reference[32]; int ref_exp;
        int len = gay_digits(v, reference, &ref_exp);
        uint64_t coefficient, gay = 0;
        int32_t exponent;
        memcpy(&coefficient, expected, 8);
        memcpy(&exponent, expected + 8, 4);
        expected += 12;
        for (int k = 0; k < len; ++k) gay = gay * 10 + (unsigned)(reference[k] - '0');
        if (gay != coefficient || ref_exp != exponent)
            rb_raise(rb_eRuntimeError, "reference mismatch %a", v);
        for (int i = 0; i < 5; ++i) {
            char out[32], text[64]; int exp;
            int n = digits[i](v, out, &exp);
            if (n != len || exp != ref_exp || memcmp(reference, out, n) != 0) {
                if (i != 4) rb_raise(rb_eRuntimeError, "shortest mismatch %a backend %d", v, i);
                ++other;
            }
            snprintf(text, sizeof(text), "%.*se%d", n, out, exp);
            char *end;
            if (ruby_strtod(text, &end) != v || *end)
                rb_raise(rb_eRuntimeError, "round-trip mismatch %a backend %d", v, i);
        }
    }
    RB_GC_GUARD(packed);
    RB_GC_GUARD(oracle);
    return LONG2NUM(other);
}

RUBY_FUNC_EXPORTED void Init_shortest_kernel(void);
void Init_shortest_kernel(void)
{
    VALUE m = rb_define_module("ShortestKernel");
    rb_define_singleton_method(m, "run", run, 3);
    rb_define_singleton_method(m, "verify", verify, 2);
}
