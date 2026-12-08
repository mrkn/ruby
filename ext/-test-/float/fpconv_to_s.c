#include "dtoa_writer.h"

/* Include json.gem's fpconv source to access its static grisu2 function. */
#define JSON_DEBUG 0
#include "../../../missing/json-fpconv.c"

static char *
fpconv_write_ruby(double value, char *buffer)
{
    if (value == 0.0) return rb_float_format_digits(buffer, "0", 1, 1, signbit(value));

    char digits[18];
    int exponent;
    int length = grisu2(value, digits, &exponent);
    /* The exponent applies to all the digits Grisu2 wrote, including trailing zeros. */
    int decpt = length + exponent;
    while (length > 1 && digits[length - 1] == '0') length--;
    return rb_float_format_digits(buffer, digits, length, decpt, signbit(value));
}

VALUE
fpconv_float_to_s(VALUE number)
{
    return string_from_writer(number, fpconv_write_ruby);
}

static VALUE
fpconv_to_s(VALUE klass, VALUE number)
{
    return fpconv_float_to_s(number);
}

/* Bug::Float.dtoa_format and dtoa_batch also expose json.gem's own notation. */
char *
fpconv_write_json(double value, char *buffer)
{
    return buffer + fpconv_dtoa(value, buffer);
}

void
Init_fpconv_to_s(VALUE klass)
{
    rb_define_singleton_method(klass, "fpconv_to_s", fpconv_to_s, 1);
}
