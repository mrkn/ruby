#ifndef DTOA_BENCHMARK_H
#define DTOA_BENCHMARK_H

#include <stddef.h>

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

#endif /* DTOA_BENCHMARK_H */
