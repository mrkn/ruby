#include "kernel.h"
#include <float.h>
#ifndef DBL_DECIMAL_DIG
# define DBL_DECIMAL_DIG 17
# define FLT_DECIMAL_DIG 9
#endif
#include "missing/zmij/zmij.c"

decimal
zmij_number(double v)
{
    uint64_t bits = double_to_bits(v);
    uint64_t fraction = double_get_sig(bits);
    int exponent = (int)double_get_exp(bits);
    if (!bits) return (decimal){0, 0, -1};
    const zmij_data *data = &static_data;
    ZMIJ_ASM(("" : "+r"(data)));
    to_decimal_result d = exponent
        ? to_decimal_double(fraction | double_implicit_bit, exponent, fraction != 0, data)
        : to_decimal_double(fraction, 1, true, data);
    return (decimal){(uint64_t)d.sig, d.exp + 1, d.has_last_digit ? d.last_digit : -1};
}
