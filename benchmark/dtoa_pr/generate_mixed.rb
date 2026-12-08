# frozen_string_literal: true
# Use the same finite binary64 pool and shuffle as benchmark/lib/dtoa_benchmark.rb.
require '-test-/float'
values = Bug::Float.dtoa_generate(100_000).unpack('d*')
File.binwrite(ARGV.fetch(0), values.shuffle(random: Random.new(0)).pack('E*'))
