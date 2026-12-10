#include <float.h>
#include <stdlib.h>
#include "dtoa_writer.h"
#include "internal/util.h"
#define rb_float_shortest_digits ruby_dtoa_benchmark_shortest_digits
#include "internal/float_conv.h"

char *
dtoa_write_ruby(double value, char *buffer)
{
    int decpt, sign;
    char *end, *digits = ruby_dtoa(value, 0, 0, &decpt, &sign, &end);
    char *result = rb_float_format_digits(buffer, digits, (int)(end - digits), decpt, sign);
    free(digits);
    return result;
}

char *
schubfach_write_ruby(double value, char *buffer)
{
    if (value == 0.0) return rb_float_format_digits(buffer, "0", 1, 1, signbit(value));
    char digits[RB_FLOAT_SHORTEST_DIGITS_MAX];
    int decpt;
    int length = rb_float_shortest_digits(fabs(value), digits, &decpt);
    if (!length) rb_raise(rb_eNotImpError, "Schubfach requires binary64");
    return rb_float_format_digits(buffer, digits, length, decpt, signbit(value));
}

static char *
zmij_write_ruby(double value, char *buffer)
{
#if SIZEOF_DOUBLE == 8 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024 && FLT_RADIX == 2
    char scratch[17], *end;
    int sign, decpt;
    char *digits = ruby_zmij_shortest_digits(value, scratch, &decpt, &sign, &end);
    return rb_float_format_digits(buffer, digits, (int)(end - digits), decpt, sign);
#else
    return dtoa_write_ruby(value, buffer);
#endif
}

static VALUE
zmij_float_to_s(VALUE number)
{
    return string_from_writer(number, zmij_write_ruby);
}

static VALUE
zmij_to_s(VALUE klass, VALUE number)
{
    return zmij_float_to_s(number);
}

static VALUE
dtoa_float_to_s(VALUE number)
{
    return string_from_writer(number, dtoa_write_ruby);
}

static VALUE
dtoa_to_s(VALUE klass, VALUE number)
{
    return dtoa_float_to_s(number);
}

static VALUE
schubfach_float_to_s(VALUE number)
{
    return string_from_writer(number, schubfach_write_ruby);
}

static VALUE
schubfach_to_s(VALUE klass, VALUE number)
{
    return schubfach_float_to_s(number);
}

static VALUE
use_float_to_s(VALUE klass, VALUE backend)
{
    ID id = SYM2ID(backend);
    VALUE (*method)(VALUE);
    if (id == rb_intern("dtoa")) method = dtoa_float_to_s;
    else if (id == rb_intern("zmij")) method = zmij_float_to_s;
    else if (id == rb_intern("schubfach")) method = schubfach_float_to_s;
    else if (id == rb_intern("fpconv")) method = fpconv_float_to_s;
    else rb_raise(rb_eArgError, "unknown Float#to_s backend");
    rb_define_method(rb_cFloat, "to_s", method, 0);
    return Qnil;
}

void
Init_dtoa_to_s(VALUE klass)
{
    rb_define_singleton_method(klass, "use_float_to_s", use_float_to_s, 1);
    rb_define_singleton_method(klass, "zmij_to_s", zmij_to_s, 1);
    rb_define_singleton_method(klass, "dtoa_to_s", dtoa_to_s, 1);
    rb_define_singleton_method(klass, "schubfach_to_s", schubfach_to_s, 1);
}
