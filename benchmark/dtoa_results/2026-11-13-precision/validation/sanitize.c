#include "modified_wrapper.c"
#include <stdlib.h>
int main(void) {
    uint64_t state = 0;
    for (int i = 0; i < 100000; ++i) {
        state = state * UINT64_C(6364136223846793005) + UINT64_C(1442695040888963407);
        double value;
        memcpy(&value, &state, sizeof(value));
        for (int precision = 19; precision <= 50; ++precision) {
            for (int style = 0; style <= 1; ++style) {
                unsigned char buffer[64];
                memset(buffer, 0xa5, sizeof(buffer));
                size_t capacity = (state + (unsigned)precision) % 65;
                int size = convert(value, precision - (style == 0), style, capacity, (char*)buffer);
                if (size < 0 || (size_t)size > capacity) abort();
                for (size_t j = capacity; j < sizeof(buffer); ++j) {
                    if (buffer[j] != 0xa5) abort();
                }
            }
        }
    }
    return 0;
}
