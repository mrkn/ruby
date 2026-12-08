#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ruby.h"

/* Input generation uses the host libc's decimal formatting and parsing. */
#undef snprintf
#undef strtod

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
Init_dtoa_dataset(VALUE klass)
{
    rb_define_singleton_method(klass, "dtoa_generate", dtoa_generate, 1);
}
