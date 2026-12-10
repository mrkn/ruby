#include <assert.h>
#include <limits.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../../float_dtoa.c"
#undef snprintf
void rb_memerror(void) { abort(); }
char *ruby_dtoa(double d, int m, int n, int *p, int *s, char **e) { abort(); }
int main(void) {
    const int precisions[] = {0, 1, 2, 6, 17, 18, 20, 50, 200, 1000, INT_MAX};
    const double edges[] = {0.0, -0.0, 0.1, 2.675, 5.015, 5.025, DBL_MIN, DBL_MAX, 0x1p-1074};
    uint32_t state = 0;
    size_t checks = 0;
    for (int i = 0; i < 1010; i++) {
        state = 214013u * state + 2531011u;
        uint64_t bits = (uint64_t)state << 32;
        state = 214013u * state + 2531011u;
        bits |= state;
        double d;
        memcpy(&d, &bits, sizeof(d));
        if (i < (int)(sizeof(edges) / sizeof(*edges))) d = edges[i];
        if (!isfinite(d)) continue;
        for (int mode = 0; mode <= 3; mode++) {
            if (mode == 1) continue;
            for (size_t j = 0; j < sizeof(precisions) / sizeof(*precisions); j++) {
                int n = precisions[j], decpt, sign;
                char *end;
                char *s = ruby_zmij_dtoa(d, mode, n, &decpt, &sign, &end);
                assert(end >= s && *end == '\0' && end - s < 1400);
                char text[2048], reference[2048];
                snprintf(text, sizeof(text), "%s%se%d", sign ? "-" : "", *s ? s : "0", decpt - (int)(end - s));
                double actual = strtod(text, 0), expected = d;
                if (mode != 0 && n != INT_MAX) {
                    if (mode == 2) snprintf(reference, sizeof(reference), "%.*e", n <= 1 ? 0 : n - 1, d);
                    else snprintf(reference, sizeof(reference), "%.*f", n, d);
                    expected = strtod(reference, 0);
                }
                if (memcmp(&actual, &expected, sizeof(actual))) {
                    fprintf(stderr, "mismatch: %a mode=%d n=%d result=%s\n", d, mode, n, text);
                    abort();
                }
                free(s);
                checks++;
            }
        }
    }
    printf("%zu conversions matched libc / round-trip checks under ASan+UBSan\n", checks);
}
