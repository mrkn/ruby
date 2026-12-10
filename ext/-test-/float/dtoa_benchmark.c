/* C-level conversion benchmarks used by the earlier dtoa experiments. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "dtoa_writer.h"
#include "dtoa_benchmark.h"
#include "internal/util.h"

static dtoa_function
batch_writer(VALUE backend)
{
    ID id = SYM2ID(backend);
    if (id == rb_intern("dtoa")) return dtoa_write_ruby;
    if (id == rb_intern("zmij")) return ruby_zmij_write;
    if (id == rb_intern("fpconv")) return fpconv_write_json;
    if (id == rb_intern("schubfach")) return schubfach_write_ruby;
    rb_raise(rb_eArgError, "unknown dtoa backend");
}

static VALUE
dtoa_format(VALUE klass, VALUE backend, VALUE number)
{
    dtoa_function convert = batch_writer(backend);
    double value = NUM2DBL(number);
    if (!isfinite(value)) rb_raise(rb_eArgError, "expected a finite double");
    char buffer[64];
    char *end = convert(value, buffer);
    return rb_usascii_str_new(buffer, end - buffer);
}

static VALUE
dtoa_batch(VALUE klass, VALUE backend, VALUE packed)
{
    dtoa_function convert = batch_writer(backend);
    StringValue(packed);
    long bytes = RSTRING_LEN(packed);
    if (bytes % sizeof(double)) rb_raise(rb_eArgError, "invalid packed doubles");
    const char *data = RSTRING_PTR(packed);
    uint64_t checksum = 0;
    char buffer[64];
    for (long offset = 0; offset < bytes; offset += sizeof(double)) {
        double value;
        memcpy(&value, data + offset, sizeof(value));
        if (!isfinite(value)) rb_raise(rb_eArgError, "expected finite doubles");
        char *end = convert(value, buffer);
        clobber_memory(buffer, (size_t)(end - buffer));
        checksum += (uint64_t)(end - buffer) + (unsigned char)buffer[0] + (unsigned char)end[-1];
    }
    RB_GC_GUARD(packed);
    return ULL2NUM(checksum);
}

static VALUE
dtoa_precision_batch(VALUE klass, VALUE backend, VALUE packed, VALUE mode, VALUE precision)
{
    ID id = SYM2ID(backend);
    char *(*convert)(double, int, int, int *, int *, char **);
    if (id == rb_intern("dtoa")) convert = ruby_dtoa;
    else if (id == rb_intern("zmij")) convert = ruby_zmij_dtoa;
    else rb_raise(rb_eArgError, "backend has no precision formatting");
    int conversion_mode = NUM2INT(mode), ndigits = NUM2INT(precision);
    if (conversion_mode != 2 && conversion_mode != 3) rb_raise(rb_eArgError, "expected mode 2 or 3");
    StringValue(packed);
    long bytes = RSTRING_LEN(packed);
    if (bytes % sizeof(double)) rb_raise(rb_eArgError, "invalid packed doubles");
    const char *data = RSTRING_PTR(packed);
    uint64_t checksum = 0;
    for (long offset = 0; offset < bytes; offset += sizeof(double)) {
        double value;
        memcpy(&value, data + offset, sizeof(value));
        if (!isfinite(value)) rb_raise(rb_eArgError, "expected finite doubles");
        int decpt, sign;
        char *end, *digits = convert(value, conversion_mode, ndigits, &decpt, &sign, &end);
        clobber_memory(digits, (size_t)(end - digits));
        checksum += (uint64_t)(end - digits) + (unsigned char)digits[0] + (unsigned int)decpt + sign;
        free(digits);
    }
    RB_GC_GUARD(packed);
    return ULL2NUM(checksum);
}

void
Init_dtoa_benchmark(VALUE klass)
{
    rb_define_singleton_method(klass, "dtoa_format", dtoa_format, 2);
    rb_define_singleton_method(klass, "dtoa_batch", dtoa_batch, 2);
    rb_define_singleton_method(klass, "dtoa_precision_batch", dtoa_precision_batch, 4);
}
