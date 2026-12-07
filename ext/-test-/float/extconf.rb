# frozen_string_literal: false
require_relative "../auto_ext.rb"
if have_header("fenv.h")
  have_func("fegetround", "fenv.h")
  have_func("fesetround", "fenv.h")
end
auto_ext(inc: true)
