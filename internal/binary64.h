#ifndef INTERNAL_BINARY64_H
#define INTERNAL_BINARY64_H

#include <float.h>
#include <stdint.h>
#include <string.h>
#include "internal/bits.h"

#if SIZEOF_DOUBLE == 8 && FLT_RADIX == 2 && DBL_MANT_DIG == 53 && DBL_MIN_EXP == -1021 && DBL_MAX_EXP == 1024
# define RUBY_BINARY64 1

#define BINARY64_IMPLICIT (UINT64_C(1) << 52)
#define BINARY64_INFINITY UINT64_C(0x7ff0000000000000)

static inline uint64_t
binary64_word_order(uint64_t bits)
{
#if defined(__arm__) && !defined(__VFP_FP__) && !defined(WORDS_BIGENDIAN)
    /* Old ARM soft-float ABI: the high 32-bit word of a double comes first. */
    return (bits << 32) | (bits >> 32);
#else
    return bits;
#endif
}

static inline uint64_t
binary64_bits(double d)
{
    uint64_t bits;
    memcpy(&bits, &d, sizeof(bits));
    return binary64_word_order(bits);
}

static inline double
binary64_from_bits(uint64_t bits)
{
    double d;
    bits = binary64_word_order(bits);
    memcpy(&d, &bits, sizeof(d));
    return d;
}

/* The value is the integer significand times two to this exponent. */
static inline int
binary64_exponent(uint64_t bits)
{
    int field = (int)((bits >> 52) & 0x7ff);
    return field ? field - 1075 : -1074;
}

static inline uint64_t
binary64_significand(uint64_t bits)
{
    uint64_t m = bits & (BINARY64_IMPLICIT - 1);
    return (bits & BINARY64_INFINITY) ? m | BINARY64_IMPLICIT : m;
}

/* Shift right by at least one bit, resolving an exact tie by the low bit. */
static inline uint64_t
binary64_rshift(uint64_t m, unsigned shift)
{
    if (shift > 64) return 0;
    uint64_t half = UINT64_C(1) << (shift - 1);
    uint64_t q = shift == 64 ? 0 : m >> shift;
    return q + ((m & half) && ((m & (half - 1)) || (q & 1)));
}

/* Encode the nonnegative dyadic m * 2**e, including subnormals and carry to infinity. */
static inline uint64_t
binary64_scaled(uint64_t m, int64_t e)
{
    if (!m || e < -1138) return 0;
    if (e > 1023) return BINARY64_INFINITY;
    int shift = 11 - (int)nlz_int64(m);
    if (e + shift < -1074) shift = (int)(-1074 - e);
    m = shift > 0 ? binary64_rshift(m, (unsigned)shift) : m << -shift;
    e += shift;
    if (m == 2 * BINARY64_IMPLICIT) {
        m >>= 1;
        e++;
    }
    if (e > 971) return BINARY64_INFINITY;
    return ((uint64_t)(e + 1074) << 52) + m;
}
#endif /* RUBY_BINARY64 */
#endif /* INTERNAL_BINARY64_H */
