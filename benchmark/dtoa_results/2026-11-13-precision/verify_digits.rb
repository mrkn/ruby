# frozen_string_literal: true
require 'json'
require 'digest'
require '-test-/float'

# Exercise every binary exponent, neighbours of powers of two, both signs,
# random significands, signed zeros, and special values. Stream the dtoa tuple
# into a digest rather than retaining hundreds of megabytes of decimal digits.
bits = [0, 1 << 63, 0x7ff0000000000000, 0xfff0000000000000,
        0x7ff8000000000001, 0xfff8000000000001]
state = 0
5000.times do
  state = (6364136223846793005 * state + 1442695040888963407) & ((1 << 64) - 1)
  bits << state unless (state >> 52) & 0x7ff == 0x7ff
end
(-1074..1023).each do |exponent|
  value = Math.ldexp(1.0, exponent)
  [value.prev_float, value, value.next_float].each do |edge|
    bits << [edge].pack('d').unpack1('Q')
    bits << [-edge].pack('d').unpack1('Q')
  end
end
bits.uniq!
values = bits.pack('Q*').unpack('d*')
digest = Digest::SHA256.new
count = 0
[[0, [0]], [2, [1, 2, 6, 17, 18, 50, 200, 1000, 2000]],
 [3, [-2, 0, 1, 2, 6, 17, 18, 50, 200, 1000, 2000]]].each do |mode, precisions|
  precisions.each do |precision|
    values.each do |value|
      digits, decimal_point, sign = Bug::Float.zmij_dtoa(value, mode, precision)
      digest << [mode, precision, decimal_point, sign, digits.bytesize].pack('l<l<l<l<L<')
      digest << digits
      count += 1
    end
  end
end
puts JSON.generate(ruby: RUBY_DESCRIPTION, values: values.length,
                   tuples: count, sha256: digest.hexdigest)
