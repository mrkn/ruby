# frozen_string_literal: true
require 'json'
require 'digest'
require 'digest/sha2'
require 'dtoa_benchmark'
require 'dtoa_api_benchmark'

def digest_lines(values)
  digest = Digest::SHA256.new
  values.each { |v| digest << yield(v) << "\n" }
  digest.hexdigest
end

def parse_check(name)
  dir = ENV.fetch('PARSE_DATA')
  texts = File.readlines(File.join(dir, "#{name}.txt"), chomp: true)
  expected = File.binread(File.join(dir, "#{name}.bits")).unpack('Q>*')
  raise 'length mismatch' unless expected.size == texts.size
  mismatches = 0
  texts.each_with_index do |text, i|
    mismatches += 1 unless [yield(text)].pack('G').unpack1('Q>') == expected[i]
  end
  {count: texts.size, mismatches: mismatches}
end

mixed = DtoaBenchmark.values('mixed')
result = {}
if ARGV.first == 'bench'
  require '-test-/float'
  methods = %i[dtoa_to_s zmij_to_s schubfach_to_s fpconv_to_s]
  fingerprints = -> { methods.to_h { |m| [m, digest_lines(mixed, &Bug::Float.method(m))] } }
  original = Float.instance_method(:to_s)
  result[:before] = fingerprints.call
  require '-test-/pr20557'
  result[:after] = fingerprints.call
  raise 'existing methods changed' unless result[:before] == result[:after] && original == Float.instance_method(:to_s)
  mixed.each do |v|
    text = Bug::PR20557.matched_to_s(v)
    raise 'matched shortest mismatch' unless text == Bug::Float.zmij_to_s(v) &&
      text.encoding == Encoding::US_ASCII && [v].pack('G') == [text.to_f].pack('G')
  end
  result[:shortest_verified] = mixed.length
  [0.0, -0.0, Float::INFINITY, -Float::INFINITY, Float::NAN].each do |v|
    raise 'special value' unless Bug::PR20557.matched_to_s(v) == v.to_s
  end
  def allocations
    before = GC.stat(:total_allocated_objects)
    1000.times { Bug::PR20557.matched_to_s(Float::MAX) }
    GC.stat(:total_allocated_objects) - before
  end
  2.times { allocations }
  raise 'allocation count' unless (result[:allocations_per_1000] = allocations) == 1000
  data = DtoaBenchmark.values('precision')
  result[:precision] = []
  [2, 3].each do |mode|
    [0, 6, 17, 18, 19, 50, 200, 1000].each do |n|
      different = 0
      equivalent = 0
      data.each do |v|
        a = Bug::Float.zmij_dtoa(v, mode, n)
        b = Bug::PR20557.precision_digits(v, mode, n)
        next if a == b
        different += 1
        # Preserve the sign while accepting alternative encodings of decimal zero.
        as_rational = ->(x) {x[0].to_i * 10.to_r ** (x[1] - x[0].size)}
        equivalent += 1 if a[2] == b[2] && as_rational.call(a) == as_rational.call(b)
      end
      result[:precision] << {mode: mode, n: n, count: data.size, different: different, equivalent: equivalent}
    end
  end
  result[:parse] = %w[decimal17 halfway hex].to_h { |name| [name, parse_check(name, &Bug::PR20557.method(:parse))] }
else
  result[:shortest_sha256] = digest_lines(mixed, &:to_s)
  data = DtoaApiBenchmark.values('marshal')
  bytes = DtoaApiBenchmark.payload
  raise 'marshal values' unless Marshal.load(bytes).pack('G*') == data.pack('G*')
  raise 'marshal round trip' unless data.all? { |v| [Marshal.load(Marshal.dump(v))].pack('G') == [v].pack('G') }
  result[:marshal_array_sha256] = Digest::SHA256.hexdigest(Marshal.dump(data))
  result[:marshal_scalar_sha256] = Digest::SHA256.hexdigest(data.map { |v| Marshal.dump(v) }.join)
  result[:parse] = %w[decimal17 halfway hex].to_h do |name|
    [name, parse_check(name) { |text| name == 'hex' ? Float(text) : text.to_f }]
  end
  result[:formats] = JSON.parse(File.read(File.join(ENV.fetch('PARSE_DATA'), 'formats.json'))).map do |pool, fmt, expected|
    formatted = DtoaApiBenchmark.values(pool).map { |v| sprintf(fmt, v) }
    {pool: pool, format: fmt, count: formatted.length, sha256: digest_lines(formatted, &:itself),
     different_from_python: expected && expected.zip(formatted).count { |x, y| x != y }}
  end
end
puts JSON.generate(result)
