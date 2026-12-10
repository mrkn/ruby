#define DBL_DECIMAL_DIG 17
#define FLT_DECIMAL_DIG 9
#include "zmij.c"

void observe_decimal(uint64_t fraction, int exponent, uint64_t *out)
{
    to_decimal_result dec = exponent
        ? to_decimal_double(fraction | double_implicit_bit, exponent, fraction != 0, &static_data)
        : to_decimal_double(fraction, 1, true, &static_data);
    out[0] = (uint64_t)dec.sig;
    out[1] = (uint64_t)(int64_t)dec.exp;
    out[2] = (uint64_t)dec.last_digit;
    out[3] = dec.has_last_digit;
}

void observe_digits(uint64_t magnitude, char *out, int *len)
{
    dec_digits_double digits = to_digits_double(magnitude, &static_data);
    memcpy(out, &digits.digits, 16);
    *len = digits.num_digits;
}
