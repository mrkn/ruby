/* Receiver benchmark: PR #19309 digits with the same layout as Float#to_s. */
#include <float.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "ruby.h"
#include "internal.h"
#include "internal/numeric.h"
#include "internal/float_to_s.h"
#include "internal/util.h"
#define rb_float_shortest_digits ruby_dtoa_benchmark_shortest_digits
#include "internal/float_conv.h"

static VALUE
schubfach_float_to_s(VALUE flt)
{
    enum {decimal_mant = DBL_MANT_DIG-DBL_DIG};
    enum {float_dig = DBL_DIG+1};
    char buf[FLO_TO_S_MAX_LEN];
    char digits[float_dig + roomof(decimal_mant, CHAR_BIT) + 10];
    double value = RFLOAT_VALUE(flt);
    int decpt, digs;

    if (isinf(value)) {
        static const char minf[] = "-Infinity";
        const int pos = (value > 0); /* skip "-" */
        return rb_usascii_str_new(minf+pos, strlen(minf)-pos);
    }
    else if (isnan(value))
        return rb_usascii_str_new2("NaN");

    int negative = signbit(value);
    value = fabs(value);
    if (value == 0.0) {
        digits[0] = '0';
        digs = 1;
        decpt = 1;
    }
    else if ((digs = rb_float_shortest_digits(value, digits, &decpt)) == 0) {
        int sign;
        char *e, *d = ruby_dtoa(value, 0, 0, &decpt, &sign, &e);
        digs = (int)(e - d);
        if (digs >= (int)sizeof(digits)) digs = (int)sizeof(digits) - 1;
        memcpy(digits, d, digs);
        free(d);
    }

    char *end = rb_float_format_digits(buf, digits, digs, decpt, negative);
    return rb_usascii_str_new(buf, end - buf);
}

static VALUE
use_schubfach_to_s(VALUE klass)
{
    rb_define_method(rb_cFloat, "to_s", schubfach_float_to_s, 0);
    return Qnil;
}

void
Init_schubfach_to_s(VALUE klass)
{
    rb_define_singleton_method(klass, "use_schubfach_to_s", use_schubfach_to_s, 0);
}
