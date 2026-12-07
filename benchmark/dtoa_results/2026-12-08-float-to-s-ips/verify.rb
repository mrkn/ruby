# frozen_string_literal: true
require 'json'
require 'digest'
require 'digest/sha2'
require '-test-/float'
require '-test-/pr20557'
require 'dtoa_benchmark'

matched = {zmij: Bug::Float.method(:zmij_to_s), pr20557: Bug::PR20557.method(:matched_to_s),
           schubfach: Bug::Float.method(:schubfach_to_s), fpconv: Bug::Float.method(:fpconv_to_s),
           gay: Bug::Float.method(:dtoa_to_s)}
values = DtoaBenchmark.values('mixed')
known = JSON.parse(File.read(ARGV.fetch(0)))
hash_keys = %w[zmij_to_s pr20557 schubfach_to_s fpconv_to_s dtoa_to_s]
differences = Hash.new(0)
hashes = matched.to_h { |name, _| [name, Digest::SHA256.new] }
values.each do |v|
  reference = v.to_s
  matched.each do |name, method|
    s = method.call(v)
    raise "encoding: #{name}" unless s.encoding == Encoding::US_ASCII
    raise "round-trip: #{name}" unless [s.to_f].pack('G') == [v].pack('G')
    if s != reference
      raise "digits: #{name}" unless name == :fpconv
      differences[name] += 1
    end
    hashes.fetch(name) << s << "\n"
  end
end
hashes.transform_values!(&:hexdigest)
matched.keys.zip(hash_keys).each { |name, key| raise key unless hashes.fetch(name) == known.fetch(key) }
public_zmij = Float.instance_method(:to_s)
Bug::Float.use_schubfach_to_s
raise 'receiver' unless Float.instance_method(:to_s) != public_zmij && Float.instance_method(:to_s).arity == 0
raise 'receiver output' unless values.all? { |v| v.to_s == public_zmij.bind_call(v) }
[0.0, -0.0, Float::MIN, Float::MAX, -Float::INFINITY, Float::INFINITY, Float::NAN].each do |v|
  raise 'special value' unless matched.values.all? { |method| method.call(v) == v.to_s }
end
puts JSON.generate(values_per_backend: values.size, fpconv_differences: differences.fetch(:fpconv, 0),
                   sha256: hashes, receiver_outputs_equal: true)
