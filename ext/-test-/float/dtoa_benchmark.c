#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "ruby.h"
#include "internal/util.h"
#define rb_float_shortest_digits ruby_dtoa_benchmark_shortest_digits
#include "internal/float_conv.h"

#define JSON_DEBUG 0
#include "../../../missing/json-fpconv.c"

/* Dataset preparation uses libc, independently of the Ruby being measured. */
#undef snprintf
#undef strtod

typedef char *(*dtoa_function)(double, char *);

/* Like dtoa-benchmark's ClobberMemory, retain every output byte. */
static inline void
clobber_memory(const char *buffer, size_t length)
{
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : : "g"(buffer) : "memory");
#else
    const volatile char *p = buffer;
    while (length--) (void)*p++;
#endif
}

static char *
format_digits(char *out, const char *digits, int length, int decpt, int sign)
{
    if (sign) *out++ = '-';
    if (decpt > 0 && decpt < length) {
        memcpy(out, digits, decpt);
        out += decpt;
        *out++ = '.';
        memcpy(out, digits + decpt, length - decpt);
        return out + length - decpt;
    }
    if (decpt > 0 && decpt <= DBL_DIG) {
        memcpy(out, digits, length);
        out += length;
        memset(out, '0', decpt - length);
        out += decpt - length;
        *out++ = '.';
        *out++ = '0';
        return out;
    }
    if (decpt <= 0 && decpt > -4) {
        *out++ = '0';
        *out++ = '.';
        memset(out, '0', -decpt);
        out -= decpt;
        memcpy(out, digits, length);
        return out + length;
    }
    *out++ = digits[0];
    *out++ = '.';
    if (length > 1) {
        memcpy(out, digits + 1, length - 1);
        out += length - 1;
    }
    else {
        *out++ = '0';
    }
    *out++ = 'e';
    int exponent = decpt - 1;
    *out++ = exponent < 0 ? '-' : '+';
    if (exponent < 0) exponent = -exponent;
    char buffer[6], *end = buffer + sizeof(buffer), *p = end;
    do {
        *--p = (char)('0' + exponent % 10);
        exponent /= 10;
    } while (exponent);
    if (end - p == 1) *--p = '0';
    memcpy(out, p, end - p);
    return out + (end - p);
}

static char *
convert_dtoa(double value, char *buffer)
{
    int decpt, sign;
    char *end, *digits = ruby_dtoa(value, 0, 0, &decpt, &sign, &end);
    char *result = format_digits(buffer, digits, (int)(end - digits), decpt, sign);
    free(digits);
    return result;
}

static char *
convert_schubfach(double value, char *buffer)
{
    if (value == 0.0) return format_digits(buffer, "0", 1, 1, signbit(value));
    char digits[RB_FLOAT_SHORTEST_DIGITS_MAX];
    int decpt;
    int length = rb_float_shortest_digits(fabs(value), digits, &decpt);
    if (!length) rb_raise(rb_eNotImpError, "Schubfach requires binary64");
    return format_digits(buffer, digits, length, decpt, signbit(value));
}

static char *
convert_fpconv(double value, char *buffer)
{
    return buffer + fpconv_dtoa(value, buffer);
}

static char *
convert_fpconv_ruby(double value, char *buffer)
{
    char digits[18];
    int exponent;
    int length = grisu2(value, digits, &exponent);
    int decpt = length + exponent;
    while (length > 1 && digits[length - 1] == '0') length--;
    return format_digits(buffer, digits, length, decpt, signbit(value));
}

static inline VALUE
string_from_writer(VALUE number, dtoa_function convert)
{
    double value = NUM2DBL(number);
    char buffer[64], *end;
    if (isnan(value)) {
        memcpy(buffer, "NaN", 3);
        end = buffer + 3;
    }
    else if (isinf(value)) {
        const char *text = signbit(value) ? "-Infinity" : "Infinity";
        size_t length = signbit(value) ? 9 : 8;
        memcpy(buffer, text, length);
        end = buffer + length;
    }
    else if (value == 0.0) {
        const char *text = signbit(value) ? "-0.0" : "0.0";
        size_t length = signbit(value) ? 4 : 3;
        memcpy(buffer, text, length);
        end = buffer + length;
    }
    else {
        end = convert(value, buffer);
    }
    return rb_usascii_str_new(buffer, end - buffer);
}

static VALUE
dtoa_to_s(VALUE klass, VALUE number)
{
    return string_from_writer(number, convert_dtoa);
}

static VALUE
fpconv_to_s(VALUE klass, VALUE number)
{
    return string_from_writer(number, convert_fpconv_ruby);
}

static VALUE
schubfach_to_s(VALUE klass, VALUE number)
{
    return string_from_writer(number, convert_schubfach);
}

static dtoa_function
backend_function(VALUE backend)
{
    ID id = SYM2ID(backend);
    if (id == rb_intern("dtoa")) return convert_dtoa;
    if (id == rb_intern("zmij")) return ruby_zmij_write;
    if (id == rb_intern("fpconv")) return convert_fpconv;
    if (id == rb_intern("schubfach")) return convert_schubfach;
    rb_raise(rb_eArgError, "unknown dtoa backend");
}

static VALUE
dtoa_format(VALUE klass, VALUE backend, VALUE number)
{
    dtoa_function convert = backend_function(backend);
    double value = NUM2DBL(number);
    if (!isfinite(value)) rb_raise(rb_eArgError, "expected a finite double");
    char buffer[64];
    char *end = convert(value, buffer);
    return rb_usascii_str_new(buffer, end - buffer);
}

static VALUE
dtoa_batch(VALUE klass, VALUE backend, VALUE packed)
{
    dtoa_function convert = backend_function(backend);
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

/*
 * The LCG and digit-reduction procedure follow fmtlib/dtoa-benchmark,
 * src/benchmark.cc at 5c3e325f9b100d4207fbee105fbd704588dcd87e.
 * Copyright (c) 2025 - present, Victor Zverovich, MIT license.
 */
static VALUE
dtoa_generate(VALUE klass, VALUE per_digit)
{
    long count = NUM2LONG(per_digit);
    if (count < 1 || count > 1000000) rb_raise(rb_eArgError, "invalid pool size");
    VALUE packed = rb_str_new(NULL, 17 * count * sizeof(double));
    char *out = RSTRING_PTR(packed);
    uint32_t state = 0;
    for (int digit = 1; digit <= 17; digit++) {
        for (long i = 0; i < count; i++) {
            double value;
            do {
                state = 214013u * state + 2531011u;
                uint64_t bits = (uint64_t)state << 32;
                state = 214013u * state + 2531011u;
                bits |= state;
                memcpy(&value, &bits, sizeof(value));
            } while (!isfinite(value));
            char text[64];
            snprintf(text, sizeof(text), "%.*g", digit, value);
            value = strtod(text, NULL);
            /* Rounding DBL_MAX to fewer digits can overflow, as upstream can. */
            if (!isfinite(value)) {
                i--;
                continue;
            }
            memcpy(out, &value, sizeof(value));
            out += sizeof(value);
        }
    }
    return packed;
}

void
Init_dtoa_benchmark(VALUE klass)
{
    rb_define_singleton_method(klass, "dtoa_to_s", dtoa_to_s, 1);
    rb_define_singleton_method(klass, "fpconv_to_s", fpconv_to_s, 1);
    rb_define_singleton_method(klass, "schubfach_to_s", schubfach_to_s, 1);
    rb_define_singleton_method(klass, "dtoa_format", dtoa_format, 2);
    rb_define_singleton_method(klass, "dtoa_batch", dtoa_batch, 2);
    rb_define_singleton_method(klass, "dtoa_precision_batch", dtoa_precision_batch, 4);
    rb_define_singleton_method(klass, "dtoa_generate", dtoa_generate, 1);
}
