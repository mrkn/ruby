#include "ruby.h"
#include "kernel.h"
#include <math.h>

decimal uscale_precision(double, int);
decimal zmij_precision(double, int);

static VALUE
run(VALUE mod, VALUE data, VALUE precision, VALUE which, VALUE oracle)
{
    int n = NUM2INT(precision), i = NUM2INT(which);
    StringValue(data);
    long size = RSTRING_LEN(data);
    if (n < 1 || n > 18 || size % 8 || i < 0 || i > 1) rb_raise(rb_eArgError, "invalid job");
    decimal (*convert)(double, int) = i ? uscale_precision : zmij_precision;
    const char *p = RSTRING_PTR(data);
    if (NIL_P(oracle)) {
        for (long pos = 0; pos < size; pos += 8) {
            double v;
            memcpy(&v, p+pos, 8);
            decimal d = convert(v, n);
            __asm__ volatile("" : : "r"(d.coefficient), "r"(d.exponent));
        }
    }
    else {
        StringValue(oracle);
        if (RSTRING_LEN(oracle) != size/8*12) rb_raise(rb_eArgError, "wrong oracle length");
        const char *ref = RSTRING_PTR(oracle);
        for (long pos = 0; pos < size; pos += 8, ref += 12) {
            uint64_t c; int32_t e; double v;
            memcpy(&v,p+pos,8);
            if (!isfinite(v) || signbit(v)) rb_raise(rb_eArgError, "expected a finite magnitude");
            memcpy(&c,ref,8); memcpy(&e,ref+8,4);
            decimal d = convert(v,n);
            if (c != d.coefficient || e != d.exponent)
                rb_raise(rb_eRuntimeError,"precision mismatch for %a at %d digits",v,n);
        }
    }
    RB_GC_GUARD(data);
    RB_GC_GUARD(oracle);
    return Qnil;
}

RUBY_FUNC_EXPORTED void Init_precision_kernel(void);
void Init_precision_kernel(void)
{
    rb_define_singleton_method(rb_define_module("PrecisionKernel"), "run", run, 4);
}
