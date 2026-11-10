/* Float#to_s from ruby/ruby PR #19309, 3bb2186c3a:numeric.c.
 * Keep its body intact apart from the function name, to compare receiver paths.
 */
#include <float.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "ruby.h"
#include "internal.h"
#include "internal/numeric.h"
#include "internal/util.h"
#define rb_float_shortest_digits ruby_dtoa_benchmark_shortest_digits
#include "internal/float_conv.h"

static VALUE
schubfach_float_to_s(VALUE flt)
{
    enum {decimal_mant = DBL_MANT_DIG-DBL_DIG};
    enum {float_dig = DBL_DIG+1};
    /* a sign, digits, a point, zeros or an exponent, and a terminator */
    char buf[1 + (float_dig + roomof(decimal_mant, CHAR_BIT)) + 1 + 10];
    char digits[float_dig + roomof(decimal_mant, CHAR_BIT) + 10];
    double value = RFLOAT_VALUE(flt);
    char *p = buf;
    int decpt, digs;

    if (isinf(value)) {
        static const char minf[] = "-Infinity";
        const int pos = (value > 0); /* skip "-" */
        return rb_usascii_str_new(minf+pos, strlen(minf)-pos);
    }
    else if (isnan(value))
        return rb_usascii_str_new2("NaN");

    if (signbit(value)) {
        *p++ = '-';
        value = -value;
    }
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

    if (decpt > 0) {
        if (decpt < digs) {
            memcpy(p, digits, decpt);
            p += decpt;
            *p++ = '.';
            memcpy(p, digits + decpt, digs - decpt);
            p += digs - decpt;
        }
        else if (decpt <= DBL_DIG) {
            memcpy(p, digits, digs);
            p += digs;
            memset(p, '0', decpt - digs);
            p += decpt - digs;
            *p++ = '.';
            *p++ = '0';
        }
        else {
            goto exp;
        }
    }
    else if (decpt > -4) {
        *p++ = '0';
        *p++ = '.';
        memset(p, '0', -decpt);
        p -= decpt;
        memcpy(p, digits, digs);
        p += digs;
    }
    else {
        goto exp;
    }
    return rb_usascii_str_new(buf, p - buf);

  exp:
    *p++ = digits[0];
    *p++ = '.';
    if (digs > 1) {
        memcpy(p, digits + 1, digs - 1);
        p += digs - 1;
    }
    else {
        *p++ = '0';
    }
    *p++ = 'e';
    decpt--;
    if (decpt < 0) {
        *p++ = '-';
        decpt = -decpt;
    }
    else {
        *p++ = '+';
    }
    if (decpt >= 100) {
        *p++ = (char)('0' + decpt / 100);
        decpt %= 100;
    }
    *p++ = (char)('0' + decpt / 10);
    *p++ = (char)('0' + decpt % 10);
    return rb_usascii_str_new(buf, p - buf);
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
