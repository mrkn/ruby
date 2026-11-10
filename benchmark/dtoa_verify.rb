# frozen_string_literal: true
require '-test-/float'
require 'dtoa_benchmark'
require 'json'

counts = Hash.new(0)
verify = lambda do |values|
  values.each do |value|
    expected = [value].pack('d')
    DtoaBenchmark::BACKENDS.each do |backend|
      text = Bug::Float.dtoa_format(backend, value)
      unless /\A-?(?:\d+(?:\.\d+)?)(?:e[+-]?\d+)?\z/.match?(text) && [text.to_f].pack('d') == expected
        raise "#{backend}: failed round trip for #{value.inspect}: #{text.inspect}"
      end
      if [:dtoa, :schubfach].include?(backend) && text != value.to_s
        raise "#{backend}: differs from Ruby output: #{value.inspect}: #{text.inspect}"
      end
      if backend == :fpconv && text != JSON.generate(value)
        raise "fpconv: differs from json.gem: #{value.inspect}: #{text.inspect}"
      end
      counts[backend] += 1
    end
  end
end
raise "expected json.gem 3.1.0" unless JSON::VERSION == '3.1.0'
values = [0.0, -0.0, Float::MIN, Float::MAX, 0.0.next_float, Float::MIN.prev_float,
          0.1, 1.0 / 3, 2.675, 5.015, 5.025, 1e23]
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
  'json_version' => JSON::VERSION,
  'checked_per_backend' => counts,
  'checks' => ['finite syntax', 'bitwise round trip including negative zero',
               'Gay/Schubfach Ruby output equality', 'fpconv/json.gem output equality'],
})
