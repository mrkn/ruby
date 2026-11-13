# frozen_string_literal: true
require 'json'
require 'digest'
require 'dtoa_benchmark'

if ARGV.first == 'pr'
  require '-test-/float'
  Bug::Float.use_schubfach_to_s
end
method = Float.instance_method(:to_s)
raise 'expected a native zero-argument receiver' unless method.arity == 0 && method.source_location.nil?
digest = Digest::SHA256.new
values = DtoaBenchmark.values('mixed')
values.concat([0.0, -0.0, Float::MIN, Float::MAX, 0.0.next_float,
               Float::MIN.prev_float, 1e15, 1e15.next_float, -1e15, 0.1,
               1.0 / 3, 1e23])
values.each do |value|
  text = value.to_s
  unless text.encoding == Encoding::US_ASCII && [text.to_f].pack('d') == [value].pack('d')
    raise "invalid native round trip: #{text}"
  end
  digest << text << "\0"
end
[[Float::INFINITY, 'Infinity'], [-Float::INFINITY, '-Infinity'], [Float::NAN, 'NaN']].each do |value, expected|
  raise 'invalid special value' unless value.to_s == expected
end
puts JSON.generate(ruby: RUBY_DESCRIPTION, values: values.length,
                   sha256: digest.hexdigest, zero_argument_native_receiver: true)
