# This script follows the upstream prelude in a validation-only process.
dir = ARGV.fetch(0)
abort 'JIT enabled' if %i[YJIT ZJIT RJIT MJIT].any? { |n| RubyVM.const_defined?(n, false) && RubyVM.const_get(n).enabled? }
pools = {short: short, integral: integral, unit: unit, wide: wide, subnormal: subnormal}
strings = {short_s: short_s, integral_s: integral_s, unit_s: unit_s, wide_s: wide_s,
           subnormal_s: subnormal_s, long_s: long_s, unit_dump: unit_dump}
pools.each do |name, xs|
  raise 'wrong input size' unless xs.size == 1000 && xs.all?(&:finite?)
  File.binwrite(File.join(dir, name.to_s), xs.pack('G*'))
  raise "marshal round trip #{name}" unless xs.all? { |x| [Marshal.load(Marshal.dump(x))].pack('G') == [x].pack('G') }
end
strings.each do |name, xs|
  raise 'wrong input size' unless xs.size == 1000
  File.binwrite(File.join(dir, name.to_s), xs.map { |s| [s.bytesize].pack('N') + s.b }.join)
end
if ENV.key?('DTOA_SUITE_BACKEND')
  backend = ENV.fetch('DTOA_SUITE_BACKEND')
  reference = if backend == 'fpfmt'
                Bug::PR20557.method(:matched_to_s)
              else
                Bug::Float.method("#{backend}_to_s")
              end
  all = pools.values.flatten + [0.0, -0.0, Float::MAX, Float::MIN, Float::INFINITY, -Float::INFINITY, Float::NAN]
  raise 'wrong receiver output' unless all.all? { |f| f.to_s == reference.call(f) && f.to_s.encoding.name == 'US-ASCII' }
  calls = 0
  TracePoint.new(:c_call) { |tp| calls += 1 if tp.method_id == :to_s && tp.defined_class == Float }.enable do
    wide.each { |f| f.to_s }
  end
  raise 'wrong native call count' unless calls == wide.size
end
File.binwrite(File.join(dir, 'parsed'), [*short_s, *integral_s, *unit_s, *wide_s, *subnormal_s, *long_s].map(&:to_f).pack('G*'))
File.binwrite(File.join(dir, 'Float_unit_output'), unit_s.map { |s| Float(s) }.pack('G*'))
File.binwrite(File.join(dir, 'marshal_load_output'), unit_dump.map { |s| Marshal.load(s) }.pack('G*'))
