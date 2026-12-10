#ifndef RUBY_DTOA_PROBE_H
#define RUBY_DTOA_PROBE_H
#include <stdint.h>

enum ruby_probe_mode {
    RUBY_PROBE_NATIVE, RUBY_PROBE_GAY, RUBY_PROBE_DIGITS,
    RUBY_PROBE_CACHE, RUBY_PROBE_ZERO, RUBY_PROBE_CAP_BIG,
    RUBY_PROBE_CAP, RUBY_PROBE_DIGITS_ZERO, RUBY_PROBE_CACHE_DIGITS
};
struct ruby_probe_capture {
    char *buffer;
    int length, decpt, mode, precision;
    double magnitude;
};
extern _Thread_local struct ruby_probe_capture *ruby_probe_capture;
extern _Thread_local uint64_t ruby_probe_bits;
extern _Thread_local uint64_t ruby_probe_counts[8];
int ruby_dtoa_probe_mode(void);
int ruby_dtoa_probe_fractional_digits(double value);
const char *ruby_dtoa_probe_cache_get(int *length, int *lead_exp);
void ruby_dtoa_probe_cache_put(const char *digits, int length, int lead_exp);
#endif
