#ifndef INTERNAL_FLOAT_TO_S_H
#define INTERNAL_FLOAT_TO_S_H
#include <float.h>
#include <string.h>

/*
 * The longest Float#to_s is a sign, 17 significant digits, a point and an
 * exponent, as in "-2.2250738585072014e-308".
 */
#define FLO_TO_S_MAX_LEN (1 + 17 + 1 + 5)

/* Shared by Float#to_s and the comparison-only digit producers. */
static inline char *
rb_float_format_digits(char *p, const char *digits, int digs, int decpt, int sign)
{
    if (sign) *p++ = '-';
    if (0 < decpt && decpt < digs) {
        /* 123.45 */
        memcpy(p, digits, decpt);
        p += decpt;
        *p++ = '.';
        memcpy(p, digits + decpt, digs - decpt);
        p += digs - decpt;
    }
    else if (0 < decpt && decpt <= DBL_DIG) {
        /* 1234500.0 */
        memcpy(p, digits, digs);
        p += digs;
        memset(p, '0', decpt - digs);
        p += decpt - digs;
        *p++ = '.';
        *p++ = '0';
    }
    else if (-4 < decpt && decpt <= 0) {
        /* 0.0012345 */
        *p++ = '0';
        *p++ = '.';
        memset(p, '0', -decpt);
        p += -decpt;
        memcpy(p, digits, digs);
        p += digs;
    }
    else {
        /* 1.2345e+19 */
        int exponent = decpt - 1;
        *p++ = digits[0];
        *p++ = '.';
        if (digs > 1) {
            memcpy(p, digits + 1, digs - 1);
            p += digs - 1;
        }
        else {
            *p++ = '0';
        }
        *p++ = 'e';
        *p++ = exponent < 0 ? '-' : '+';
        if (exponent < 0) exponent = -exponent;
        if (exponent >= 100) *p++ = (char)('0' + exponent / 100);
        *p++ = (char)('0' + exponent / 10 % 10);
        *p++ = (char)('0' + exponent % 10);
    }
    return p;
}

#endif /* INTERNAL_FLOAT_TO_S_H */
