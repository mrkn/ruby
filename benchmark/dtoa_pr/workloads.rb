# frozen_string_literal: true
require_relative 'timing'

# Same random draws and Ruby expressions as PR #19309's float_conversion.yml.
# Every process resets the seed. Each Ruby builds its own input strings.
scope, data = ARGV
srand(42)
n = 1_000
short = Array.new(n) { rand(100_000) / 100.0 }
integral = Array.new(n) { rand(1_000_000).to_f }
unit = Array.new(n) { rand }
wide = Array.new(n) { (rand - 0.5) * 10.0**rand(-300..300) }
subnormal = Array.new(n) { rand * 1e-310 }
short_s = short.map(&:to_s)
integral_s = integral.map(&:to_s)
unit_s = unit.map(&:to_s)
wide_s = wide.map(&:to_s)
subnormal_s = subnormal.map(&:to_s)
long_s = unit.map { |f| "%.25f" % f }

measure('to_s_short', n)     { short.each { |f| f.to_s } }
measure('to_s_integral', n)  { integral.each { |f| f.to_s } }
measure('to_s_unit', n)      { unit.each { |f| f.to_s } }
measure('to_s_wide', n)      { wide.each { |f| f.to_s } }
measure('to_s_subnormal', n) { subnormal.each { |f| f.to_s } }

measure('to_f_short', n)     { short_s.each { |s| s.to_f } }
measure('to_f_integral', n)  { integral_s.each { |s| s.to_f } }
measure('to_f_unit', n)      { unit_s.each { |s| s.to_f } }
measure('to_f_wide', n)      { wide_s.each { |s| s.to_f } }
measure('to_f_long', n)      { long_s.each { |s| s.to_f } }
measure('to_f_subnormal', n) { subnormal_s.each { |s| s.to_f } }
measure('Float_unit', n)     { unit_s.each { |s| Float(s) } }

# fpconv is a json.gem writer. Only PR builds supply a production Marshal
# or sprintf path. Always call Ruby's own methods in those builds.
unless scope == 'fpconv'
  unit_dump = unit.map { |f| Marshal.dump(f) }
  measure('marshal_dump_unit', n)     { unit.each { |f| Marshal.dump(f) } }
  measure('marshal_load_unit', n)     { unit_dump.each { |s| Marshal.load(s) } }
  measure('marshal_dump_integral', n) { integral.each { |f| Marshal.dump(f) } }
  measure('sprintf_g3_integral', n)   { integral.each { |f| sprintf("%.3g", f) } }
end

# The historical PR-head comparison ends at the upstream and integral workloads.
if data
  measure_file('to_s_mixed', File.join(data, 'mixed.bin')) do |values|
    values.each { |f| f.to_s }
  end
  (1..17).each do |digits|
    name = format('to_s_digits_%02d', digits)
    measure_file(name, File.join(data, name + '.bin')) do |values|
      values.each { |f| f.to_s }
    end
  end
end
