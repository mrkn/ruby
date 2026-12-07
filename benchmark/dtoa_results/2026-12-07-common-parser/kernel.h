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
    while (d.coefficient % 10 == 0) {
        d.coefficient /= 10;
        ++d.exponent;
    }
    return d;
}
