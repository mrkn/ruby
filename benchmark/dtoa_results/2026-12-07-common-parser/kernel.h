#include <stdint.h>
#include <string.h>

/* Native significand and power of ten. Żmij can return a separate final digit. */
typedef struct { uint64_t coefficient; int exponent, tail; } decimal;
typedef decimal (*number_fn)(double);

decimal zmij_number(double);
decimal schubfach_number(double);
decimal uscale_number(double);

static inline decimal
canonical(decimal d)
{
    if (d.tail >= 0) {
        d.coefficient = d.coefficient * 10 + (unsigned)d.tail;
        --d.exponent;
        d.tail = -1;
    }
    if (d.coefficient == 0) return (decimal){0, 0, -1};
#ifdef GROUPED_TRAILING_ZEROS
    if (d.coefficient % 10 == 0) {
        while (d.coefficient % 100000000 == 0) { d.coefficient /= 100000000; d.exponent += 8; }
        if (d.coefficient % 10000 == 0) { d.coefficient /= 10000; d.exponent += 4; }
        if (d.coefficient % 100 == 0) { d.coefficient /= 100; d.exponent += 2; }
        if (d.coefficient % 10 == 0) { d.coefficient /= 10; ++d.exponent; }
    }
#else
    while (d.coefficient % 10 == 0) {
        d.coefficient /= 10;
        ++d.exponent;
    }
#endif
    return d;
}
