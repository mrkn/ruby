#include <stdio.h>
#include <string.h>

int ruby_snprintf(char *, size_t, const char *, ...);

int
main(void)
{
    int cases = 0;
    for (int exponent = -324; exponent <= 308; ++exponent) {
        char digits[16];
        int length = snprintf(digits, sizeof(digits), "e%d", exponent);
        /* w_float's binary64 buffer is 32 bytes. Vary the prefix length too. */
        for (int capacity = 1; capacity <= 32; ++capacity) {
            unsigned char expected[64], actual[64];
            int offset = 32 - capacity;
            int copied = length < capacity ? length : capacity - 1;
            memset(expected, 0xa5, sizeof(expected));
            memset(actual, 0xa5, sizeof(actual));
            memcpy(expected + offset, digits, copied);
            expected[offset + copied] = 0;
            int written = ruby_snprintf((char *)actual + offset, capacity, "e%d", exponent);
            if (written != length || memcmp(actual, expected, sizeof(actual)) != 0) {
                fprintf(stderr, "exponent %d, capacity %d\n", exponent, capacity);
                return 1;
            }
            ++cases;
        }
    }
    printf("%d\n", cases);
    return 0;
}
