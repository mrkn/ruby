require '-test-/float'
count = 0
verify = lambda do |value|
  expected = value.to_s
  actual = Bug::Float.zmij_to_s(value)
  raise "mismatch #{expected} != #{actual}" unless actual == expected && actual.encoding == Encoding::US_ASCII
  count += 1
end
state = 0
100_000.times do
  state = (214013 * state + 2531011) & 0xffffffff
  high = state
  state = (214013 * state + 2531011) & 0xffffffff
  value = [(high << 32) | state].pack('Q<').unpack1('E')
  verify.call(value) if value.finite?
end
Dir['build-benchmark/dtoa-data/d??.bin'].sort.each do |path|
  File.binread(path).unpack('d*').each {|v| verify.call(v)}
end
puts "#{count} outputs matched the legacy Ruby to_s path"
