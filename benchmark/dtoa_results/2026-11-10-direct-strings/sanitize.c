#include <assert.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
char *ruby_zmij_write_float(double, char *);
char *ruby_zmij_detail_write(double, char *);
char *zmij_detail_write(double, char *);
int main(void) {
    const double edges[] = {0.0, -0.0, 0.1, -1.0, 1e14, 1e15, 0x1.c6bf526340001p49,
                           1e16, 1e23, 1e-4, 1e-5, 0x1p-1074, 0x1p-1022,
                           0x1.fffffffffffffp1023, INFINITY, -INFINITY, NAN, -NAN};
    uint32_t state = 0;
    size_t count = 0;
    for (int i = 0; i < 100000; i++) {
        state = 214013u * state + 2531011u;
        uint64_t bits = (uint64_t)state << 32;
        state = 214013u * state + 2531011u;
        bits |= state;
        double value;
        memcpy(&value, &bits, sizeof(value));
        if (i < (int)(sizeof(edges) / sizeof(*edges))) value = edges[i];
        char buffer[34], upstream[34], raw[34];
        char *end = ruby_zmij_write_float(value, buffer);
        assert(end >= buffer && end < buffer + sizeof(buffer));
        *end = 0;
        double back = strtod(buffer, NULL);
        if (isnan(value)) assert(strcmp(buffer, "NaN") == 0);
        else assert(memcmp(&back, &value, sizeof(back)) == 0);
        *ruby_zmij_detail_write(value, raw) = 0;
        *zmij_detail_write(value, upstream) = 0;
        assert(strcmp(raw, upstream) == 0);
        count++;
    }
    printf("%zu direct writer round trips and unchanged upstream outputs passed\n", count);
}
