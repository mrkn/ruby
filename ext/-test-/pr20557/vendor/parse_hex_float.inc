static inline int
hex_digit(int c)
{
    int d = ruby_digit36_to_number_table[(unsigned char)c];
    return d < 16 ? d : -1;
}

/*
 * parse_hex_float parses the hex digits and binary exponent of a hex float,
 * after the "0x", and rounds them once to the nearest double. It sets *endp
 * past what it parsed, or to NULL if s isn't a valid hex float.
 */
static double
parse_hex_float(const char *s, const char **endp)
{
    uint64_t m = 0;
    double rv = 0;
    int sticky = 0, d;
    int64_t e = 0;

    if (hex_digit(*s) < 0 && *s != '.') goto invalid;
    for (; (d = hex_digit(*s)) >= 0; s++) {
        if (m >> 60 == 0) m = m * 16 + d;
        else e += 4, sticky |= d;
    }
    if (*s == '.') {
        for (s++; (d = hex_digit(*s)) >= 0; s++) {
            if (m >> 60 == 0) m = m * 16 + d, e -= 4;
            else sticky |= d;
        }
    }
    if (*s == 'P' || *s == 'p') {
        int64_t nd = 0;
        int neg = 0;

        s++;
        if (*s == '-' || *s == '+') neg = *s++ == '-';
        if (!ISDIGIT(*s)) goto invalid;
        do {
            if (nd < 100000000) nd = nd * 10 + (*s - '0');
        } while (ISDIGIT(*++s));
        e += neg ? -nd : nd;
    }
    if (m) {
        int z = (int)nlz_int64(m), shift = 11;
        uint64_t rest;

        /* Normalize so bit 63 of m is set: the value is 1.xxx * 2**(e + 63) */
        m <<= z;
        e -= z;
        if (e + 63 > 1023) {
            rv = HUGE_VAL;
        }
        else {
            /* Keep 53 bits, or fewer for subnormals, which end at 2**-1074 */
            if (e + 63 < -1022) {
                /* Smaller values all round to 0; clamp to keep the shift small */
                if (e + 63 < -1022 - 54) e = -1022 - 54 - 63;
                shift += (int)(-1022 - (e + 63));
            }
            /* rest is the dropped bits, aligned so 1 << 63 is exactly half */
            if (shift < 64) rest = m << (64 - shift), m >>= shift;
            else if (shift == 64) rest = m, m = 0;
            else rest = 0, m = 0, sticky = 1;
            e += shift;
            /* Round to nearest, ties to even */
            if (rest > (UINT64_C(1) << 63) ||
                (rest == (UINT64_C(1) << 63) && (sticky || (m & 1)))) {
                m++;
            }
            /* Exact, unless rounding up overflowed to Infinity */
            RUBY_ASSERT(m <= UINT64_C(1) << 53 && e >= -1074);
            rv = ldexp((double)m, (int)e);
        }
        if (rv == 0 || isinf(rv)) errno = ERANGE;
    }
    *endp = s;
    return rv;

  invalid:
    *endp = NULL;
    return 0;
}
