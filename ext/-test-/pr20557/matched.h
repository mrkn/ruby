/* Same conversion and checksum helpers as -test-/float/dtoa_benchmark.c. */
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

static char *
format_digits(char *out, const char *digits, int length, int decpt, int sign)
{
    if (sign) *out++ = '-';
    if (decpt > 0 && decpt < length) {
        memcpy(out, digits, decpt);
        out += decpt;
        *out++ = '.';
        memcpy(out, digits + decpt, length - decpt);
        return out + length - decpt;
    }
    if (decpt > 0 && decpt <= DBL_DIG) {
        memcpy(out, digits, length);
        out += length;
        memset(out, '0', decpt - length);
        out += decpt - length;
        *out++ = '.';
        *out++ = '0';
        return out;
    }
    if (decpt <= 0 && decpt > -4) {
        *out++ = '0';
        *out++ = '.';
        memset(out, '0', -decpt);
        out -= decpt;
        memcpy(out, digits, length);
        return out + length;
    }
    *out++ = digits[0];
    *out++ = '.';
    if (length > 1) {
        memcpy(out, digits + 1, length - 1);
        out += length - 1;
    }
    else {
        *out++ = '0';
    }
    *out++ = 'e';
    int exponent = decpt - 1;
    *out++ = exponent < 0 ? '-' : '+';
    if (exponent < 0) exponent = -exponent;
    char buffer[6], *end = buffer + sizeof(buffer), *p = end;
    do {
        *--p = (char)('0' + exponent % 10);
        exponent /= 10;
    } while (exponent);
    if (end - p == 1) *--p = '0';
    memcpy(out, p, end - p);
    return out + (end - p);
}

static inline VALUE
string_from_writer(VALUE number, dtoa_function convert)
{
    double value = NUM2DBL(number);
    char buffer[64], *end;
    if (isnan(value)) {
        memcpy(buffer, "NaN", 3);
        end = buffer + 3;
    }
    else if (isinf(value)) {
        const char *text = signbit(value) ? "-Infinity" : "Infinity";
        size_t length = signbit(value) ? 9 : 8;
        memcpy(buffer, text, length);
        end = buffer + length;
    }
    else if (value == 0.0) {
        const char *text = signbit(value) ? "-0.0" : "0.0";
        size_t length = signbit(value) ? 4 : 3;
        memcpy(buffer, text, length);
        end = buffer + length;
    }
    else {
        end = convert(value, buffer);
    }
    return rb_usascii_str_new(buffer, end - buffer);
}
