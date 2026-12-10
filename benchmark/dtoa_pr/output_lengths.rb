# frozen_string_literal: true
# Used once to group a shared input corpus before benchmarking any of it.
# Count the significant digits in the actual Float#to_s, e.g. -120.0 => 2.
STDOUT.binmode
File.open(ARGV.fetch(0), 'rb') do |input|
  while (bytes = input.read(32_000 * 8))
    lengths = bytes.unpack('E*').map do |value|
      mantissa = value.to_s.partition('e').first
      digits = mantissa.delete('-.').sub(/\A0+/, '').sub(/0+\z/, '')
      digits.empty? ? 1 : digits.length
    end
    STDOUT.write(lengths.pack('C*'))
  end
end
