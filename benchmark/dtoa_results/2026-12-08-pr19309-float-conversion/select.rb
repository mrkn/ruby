# Loaded before the unmodified upstream YAML prelude.
require '-test-/float'
require '-test-/pr20557'
require 'dtoa_benchmark'
backend = ENV.fetch('DTOA_SUITE_BACKEND').to_sym
before = Float.instance_method(:to_s)
DtoaBenchmark.use_float_to_s(backend)
installed = Float.instance_method(:to_s)
raise 'receiver installation failed' unless before != installed && installed.arity == 0 && installed.source_location.nil?
