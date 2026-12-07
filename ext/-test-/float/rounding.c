#include "ruby.h"

#if defined(HAVE_FEGETROUND) && defined(HAVE_FESETROUND)
# include <fenv.h>
# if RBIMPL_COMPILER_IS(MSVC)
#  pragma fenv_access(on)
# elif RBIMPL_COMPILER_IS(GCC)
#  pragma GCC optimize ("rounding-math")
# else
#  pragma STDC FENV_ACCESS ON
# endif

static VALUE
get_rounding_mode(VALUE klass)
{
    return INT2NUM(fegetround());
}

static VALUE
set_rounding_mode(VALUE klass, VALUE mode)
{
    if (fesetround(NUM2INT(mode)) != 0) {
        rb_raise(rb_eArgError, "unsupported rounding mode");
    }
    return mode;
}
#endif

void
Init_rounding(VALUE klass)
{
#if defined(HAVE_FEGETROUND) && defined(HAVE_FESETROUND)
    rb_define_singleton_method(klass, "rounding_mode", get_rounding_mode, 0);
    rb_define_singleton_method(klass, "rounding_mode=", set_rounding_mode, 1);
# ifdef FE_TONEAREST
    rb_define_const(klass, "FE_TONEAREST", INT2NUM(FE_TONEAREST));
# endif
# ifdef FE_TOWARDZERO
    rb_define_const(klass, "FE_TOWARDZERO", INT2NUM(FE_TOWARDZERO));
# endif
# ifdef FE_UPWARD
    rb_define_const(klass, "FE_UPWARD", INT2NUM(FE_UPWARD));
# endif
# ifdef FE_DOWNWARD
    rb_define_const(klass, "FE_DOWNWARD", INT2NUM(FE_DOWNWARD));
# endif
#endif
}
