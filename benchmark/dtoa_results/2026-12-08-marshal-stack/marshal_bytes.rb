# frozen_string_literal: true

# Output length-prefixed Marshal.dump records for bytewise comparison with cmp.
def write_records(values)
  records = ''.b
  values.each do |value|
    bytes = Marshal.dump(value)
    records << bytes.bytesize << bytes
  end
  STDOUT.write(records)
end

STDOUT.binmode
mixed_count = 0
File.open(ARGV.fetch(0), 'rb') do |file|
  while (bytes = file.read(32_000 * 8))
    values = bytes.unpack('E*')
    write_records(values)
    mixed_count += values.size
  end
end

# Both signs at every normal power of two and its two nearest neighbors.
magnitudes = (1..2046).flat_map do |exponent|
  power = exponent << 52
  [power - 1, power, power + 1]
end
magnitudes.concat([0, 1, 2, 0x7fefffffffffffff, 0x7ff0000000000000, 0x7ff8000000000001])
signed = magnitudes.flat_map { |bits| [bits, bits | (1 << 63)] }
edges = signed.pack('Q<*').unpack('E*')

# Marshal's fixed/scientific cutoffs, trailing zeros, and the integer dispatch boundary.
[0.0001, 0.00001, 0.1, 1.0, 10.0, 100.0, 123_450.0, (2**53).to_f].each do |value|
  neighbors = [value.prev_float, value, value.next_float]
  edges.concat(neighbors)
  edges.concat(neighbors.map(&:-@))
end
write_records(edges)
warn "#{mixed_count} mixed, #{edges.size} edge cases"
