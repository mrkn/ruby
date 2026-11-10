state = 0
values = [0.0, -0.0, Float::MIN, Float::MAX, 0.0.next_float,
          Float::MIN.prev_float, 1e23, 1e-4, 1e-5, 1e15]
100_000.times do
  state = (214013 * state + 2531011) & 0xffffffff
  high = state
  state = (214013 * state + 2531011) & 0xffffffff
  value = [(high << 32) | state].pack('Q<').unpack1('E')
  values << value if value.finite?
end
values.each do |value|
  text = value.to_s
  raise "roundtrip: #{text}" unless [value].pack('E') == [text.to_f].pack('E')
  puts "#{[value].pack('E').unpack1('H*')} #{text} #{Marshal.dump(value).unpack1('H*')}"
end
