#include <math.h>
#include "/Users/mrkn/.codex/worktrees/ruby-zmij/ruby/build-sprintf-g50-20261113/original/zmij.c"
int convert(double value, int precision, int style, size_t capacity, char *out) {
    char *end;
    if (style == 0) end = zmij_write_scientific(out, capacity, value, precision);
    else if (style == 1) end = zmij_write_general(out, capacity, value, precision);
    else if (style == 2) end = zmij_write_fixed(out, capacity, value, precision);
    else end = zmij_write(out, capacity, value);
    return (int)(end - out);
}
int certified(double value, int precision, uint64_t *out, int *exponent) {
#if defined(ZMIJ_RUBY_PRECISION) && ZMIJ_RUBY_PRECISION
    if (!isfinite(value) || value == 0) return 0;
    uint64_t bits = double_to_bits(value), sig = double_get_sig(bits);
    int64_t exp = double_get_exp(bits);
    if (exp == 0) { normalize(&sig, &exp, double_num_sig_bits); sig ^= double_implicit_bit; }
    sig ^= double_implicit_bit;
    ruby_zmij_decimal result;
    if (!ruby_zmij_precision(sig, (int)(exp - double_exp_offset), precision, &result)) return 0;
    memcpy(out, result.sig, sizeof(result.sig));
    *exponent = result.exp;
    return 1;
#else
    return 0;
#endif
}
