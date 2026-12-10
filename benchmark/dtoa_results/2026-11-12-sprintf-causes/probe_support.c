/* Diagnostic-only support, included at the end of float_dtoa.c. */
_Thread_local struct ruby_probe_capture *ruby_probe_capture;
_Thread_local uint64_t ruby_probe_bits;
_Thread_local uint64_t ruby_probe_counts[8];

int
ruby_dtoa_probe_mode(void)
{
    static int selected = -1;
    static const char *names[] = {
        "native", "gay", "digits", "coeff_cache", "early_zero",
        "cap_big", "cap_fixed", "digits_early", "coeff_digits"
    };
    if (selected >= 0) return selected;
    const char *name = getenv("RUBY_DTOA_PROBE");
    if (!name) return selected = RUBY_PROBE_NATIVE;
    for (int i = 0; i < (int)(sizeof(names) / sizeof(names[0])); i++) {
        if (strcmp(name, names[i]) == 0) return selected = i;
    }
    abort();
}

int
ruby_dtoa_probe_fractional_digits(double value)
{
    uint64_t bits, sig;
    memcpy(&bits, &value, sizeof(bits));
    int exponent = (int)((bits >> 52) & 2047);
    sig = bits & ((UINT64_C(1) << 52) - 1);
    if (exponent) sig |= UINT64_C(1) << 52;
    if (!sig) return 0;
    int power = exponent ? exponent - 1023 - 52 : -1074;
    int needed = -power - __builtin_ctzll(sig);
    return needed > 0 ? needed : 0;
}

struct ruby_probe_cache_entry {
    uint64_t bits;
    char *digits;
    int length, lead_exp;
};
static _Thread_local struct ruby_probe_cache_entry ruby_probe_cache[8192];

static struct ruby_probe_cache_entry *
ruby_probe_cache_slot(void)
{
    uint64_t hash = ruby_probe_bits ^ (ruby_probe_bits >> 32);
    unsigned slot = (unsigned)(hash * UINT64_C(11400714819323198485)) & 8191;
    while (ruby_probe_cache[slot].digits && ruby_probe_cache[slot].bits != ruby_probe_bits)
        slot = (slot + 1) & 8191;
    return &ruby_probe_cache[slot];
}

const char *
ruby_dtoa_probe_cache_get(int *length, int *lead_exp)
{
    struct ruby_probe_cache_entry *slot = ruby_probe_cache_slot();
    if (!slot->digits) {
        ruby_probe_counts[3]++;
        return NULL;
    }
    ruby_probe_counts[2]++;
    *length = slot->length;
    *lead_exp = slot->lead_exp;
    return slot->digits;
}

void
ruby_dtoa_probe_cache_put(const char *digits, int length, int lead_exp)
{
    struct ruby_probe_cache_entry *slot = ruby_probe_cache_slot();
    slot->bits = ruby_probe_bits;
    slot->digits = malloc((size_t)length);
    if (!slot->digits) rb_memerror();
    memcpy(slot->digits, digits, (size_t)length);
    slot->length = length;
    slot->lead_exp = lead_exp;
}

static VALUE
ruby_probe_raw(VALUE klass, VALUE number, VALUE mode, VALUE precision)
{
    int decpt, sign;
    char *end, *digits = ruby_zmij_dtoa(NUM2DBL(number), NUM2INT(mode), NUM2INT(precision),
                                      &decpt, &sign, &end);
    VALUE string = rb_str_new(digits, end - digits);
    free(digits);
    return rb_ary_new_from_args(3, string, INT2NUM(decpt), INT2NUM(sign));
}

static VALUE
ruby_probe_batch(VALUE klass, VALUE packed, VALUE mode, VALUE precision)
{
    int conversion_mode = NUM2INT(mode), p = NUM2INT(precision);
    Check_Type(packed, T_STRING);
    long length = RSTRING_LEN(packed);
    if (length % 8) rb_raise(rb_eArgError, "invalid binary64 pool");
    const char *bytes = RSTRING_PTR(packed);
    uint64_t checksum = 0;
    for (long i = 0; i < length; i += 8) {
        double value;
        int decpt, sign;
        char *end;
        memcpy(&value, bytes + i, 8);
        char *digits = ruby_zmij_dtoa(value, conversion_mode, p, &decpt, &sign, &end);
        checksum += (uint64_t)(end - digits) + (unsigned char)digits[0] + (unsigned)decpt + sign;
        free(digits);
    }
    RB_GC_GUARD(packed);
    return ULL2NUM(checksum);
}

static VALUE
ruby_probe_reset(VALUE klass)
{
    memset(ruby_probe_counts, 0, sizeof(ruby_probe_counts));
    return Qnil;
}

static VALUE
ruby_probe_stats(VALUE klass)
{
    VALUE array = rb_ary_new_capa(8);
    for (int i = 0; i < 8; i++) rb_ary_push(array, ULL2NUM(ruby_probe_counts[i]));
    return array;
}

void
ruby_dtoa_probe_init(void)
{
    VALUE probe = rb_define_module("DtoaProbe");
    rb_define_singleton_method(probe, "raw", ruby_probe_raw, 3);
    rb_define_singleton_method(probe, "batch", ruby_probe_batch, 3);
    rb_define_singleton_method(probe, "reset", ruby_probe_reset, 0);
    rb_define_singleton_method(probe, "stats", ruby_probe_stats, 0);
}
