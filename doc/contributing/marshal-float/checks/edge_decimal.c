#include "ruby.h"
#include <fenv.h>
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

extern double ruby_strtod(const char *, char **);

/* Records consist of four little-endian 64-bit fields: expected positive
 * binary64, signed decimal exponent (in two's complement), first and last
 * inclusive coefficient. The driver validates the host byte order. */
int
main(int argc, char **argv)
{
    uint64_t row[4], cases = 0, rows = 0;
    const uint16_t little = 1;
    if (*(const unsigned char *)&little != 1 || sizeof(double) != 8) return 2;
    ruby_sysinit(&argc, &argv);
    RUBY_INIT_STACK;
    ruby_init();
    if (fesetround(FE_TONEAREST) || fegetround() != FE_TONEAREST) return 3;
    size_t n;
    while ((n = fread(row, 1, sizeof(row), stdin)) == sizeof(row)) {
        const int64_t p = (int64_t)row[1];
        if (row[2] == 0 || row[2] > row[3] || row[3] >= UINT64_C(100000000000000000) ||
                p < -343 || p > 308) return 4;
        for (uint64_t d = row[2]; d <= row[3]; ++d) {
            char buf[40], *end;
            int len = snprintf(buf, sizeof(buf), "-%" PRIu64 "e%" PRId64, d, p);
            if (len < 2 || len >= (int)sizeof(buf)) return 5;
            for (unsigned neg = 0; neg <= 1; ++neg) {
                const char *text = buf + (neg ? 0 : 1);
                double parsed = ruby_strtod(text, &end);
                uint64_t bits;
                memcpy(&bits, &parsed, sizeof(bits));
                const uint64_t expected = row[0] | ((uint64_t)neg << 63);
                if (bits != expected || end != buf + len) {
                    fprintf(stderr, "%s expected %016" PRIx64 " got %016" PRIx64 " consumed %td\n",
                            text, expected, bits, end - text);
                    return 1;
                }
                ++cases;
            }
        }
        ++rows;
    }
    if (!rows || n != 0 || ferror(stdin) || fegetround() != FE_TONEAREST) return 6;
    printf("{\"rows\":%" PRIu64 ",\"signed_inputs\":%" PRIu64 "}\n", rows, cases);
    return 0;
}
