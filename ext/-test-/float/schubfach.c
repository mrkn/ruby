/* Compile the unchanged PR implementation into the benchmark extension. */
#define rb_float_shortest_digits ruby_dtoa_benchmark_shortest_digits
#define rb_float_scan_decimal ruby_dtoa_benchmark_scan_decimal
#include "../../../float_conv.c"

void
Init_schubfach(VALUE klass)
{
}
