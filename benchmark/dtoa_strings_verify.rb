# frozen_string_literal: true
require '-test-/float'
require 'dtoa_benchmark'
require 'json'

counts = Hash.new(0)
differences = Hash.new(0)
examples = []
methods = DtoaBenchmark::BACKENDS.to_h {|backend| [backend, "#{backend}_to_s"]}
verify = lambda do |values|
  values.each do |value|
    expected_bits = [value].pack('d')
    reference = Bug::Float.dtoa_to_s(value)
    methods.each do |backend, method|
      result = Bug::Float.public_send(method, value)
      unless result.encoding == Encoding::US_ASCII &&
             /\A-?\d+\.\d+(?:e[+-]\d{2,3})?\z/.match?(result) &&
             [result.to_f].pack('d') == expected_bits
        raise "invalid #{backend} result for #{value.inspect}: #{result.inspect}"
      end
      if result != reference
        differences[backend] += 1
        if backend != :fpconv
          raise "#{backend} differs from Gay dtoa: #{result} != #{reference}"
        end
        examples << {'value_bits' => expected_bits.unpack1('H*'), 'dtoa' => reference, 'fpconv' => result} if examples.length < 5
      end
      counts[backend] += 1
    end
  end
end
values = [0.0, -0.0, Float::MIN, Float::MAX, 0.0.next_float, Float::MIN.prev_float,
          1e15, 1e15.next_float, -1e15, 0.1, 1.0 / 3, 1e23]
(-323..308).each do |exponent|
  value = "1e#{exponent}".to_f
  values.concat([value.prev_float, value, value.next_float]) if value.finite?
end
state = 0
100_000.times do
  state = (214013 * state + 2531011) & 0xffffffff
  high = state
  state = (214013 * state + 2531011) & 0xffffffff
  value = [(high << 32) | state].pack('Q<').unpack1('E')
  values << value if value.finite?
end
verify.call(values)
1.upto(17) {|digit| verify.call(DtoaBenchmark.values('d%02d' % digit))}
puts JSON.pretty_generate({
  'ruby' => RUBY_DESCRIPTION,
  'checked_per_backend' => counts,
  'text_differences_from_dtoa' => differences,
  'fpconv_difference_examples' => examples,
  'checks' => ['Ruby notation', 'US-ASCII', 'bitwise round trip including negative zero',
               'Gay/zmij/Schubfach exact output equality'],
})
