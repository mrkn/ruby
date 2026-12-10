#ifndef DTOA_WRITER_H
#define DTOA_WRITER_H

#include <math.h>
#include "ruby.h"
#include "internal/float_to_s.h"

typedef char *(*dtoa_function)(double value, char *buffer);

char *dtoa_write_ruby(double value, char *buffer);
char *schubfach_write_ruby(double value, char *buffer);
char *fpconv_write_json(double value, char *buffer);
VALUE fpconv_float_to_s(VALUE number);

static inline VALUE
string_from_writer(VALUE number, dtoa_function convert)
{
    double value = NUM2DBL(number);
    if (isinf(value)) {
        return value > 0 ? rb_usascii_str_new2("Infinity") : rb_usascii_str_new2("-Infinity");
    }
    if (isnan(value)) return rb_usascii_str_new2("NaN");
    /* Grisu2 takes an 18-byte digit buffer, one more than shortest binary64. */
    char buffer[FLO_TO_S_MAX_LEN + 1];
    char *end = convert(value, buffer);
    return rb_usascii_str_new(buffer, end - buffer);
}

#endif /* DTOA_WRITER_H */
