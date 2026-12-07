#ifndef DTOA_BENCHMARK_H
#define DTOA_BENCHMARK_H
#include <math.h>
#include "ruby.h"
#include "internal/float_to_s.h"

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

#endif /* DTOA_BENCHMARK_H */
