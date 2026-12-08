# ruby digits.rb WORK INPUT ORACLES  (in the matched interpreter with its JSON extension)
require 'json'
work, data, oracles = ARGV.map { |path| File.expand_path(path) }
require File.join(work, 'digits.bundle')
raise 'JIT enabled' if %i[YJIT ZJIT RJIT MJIT].any? { |n| RubyVM.const_defined?(n, false) && RubyVM.const_get(n).enabled? }
out = File.join(work, 'results-final')
pools = ['mixed'] + (1..17).map { |n| 'd%02d' % n }
mags = ->(path) {File.binread(path).unpack('d*').map!(&:abs).pack('d*').freeze}
inputs = pools.to_h { |p| [p, mags.call(File.join(data, p+'.bin'))] }
checks = {}
%w[mixed edges].each do |p|
  values = p == 'mixed' ? inputs.fetch(p) : mags.call(File.join(oracles, 'edges.bin'))
  checks[p] = {values: values.bytesize / 8, alternate_fpconv: ComparedDigits.verify(values, File.binread(File.join(oracles, p+'.oracle')))}
end
integral = File.binread(File.join(out, 'native-zmij/integral')).unpack('G*')
inputs['integral'] = integral.pack('d*').freeze
integral_oracle = integral.map do |v|
  c, exp = v.to_i, 0
  while c > 0 && c % 10 == 0
    c /= 10
    exp += 1
  end
  [c, exp].pack('QL<')
end.join
checks['integral'] = {values: integral.length, alternate_fpconv: ComparedDigits.verify(inputs['integral'], integral_oracle)}
File.write(File.join(out, 'digits-verification.json'), JSON.pretty_generate(checks)+"\n")
names = %w[zmij fpfmt schubfach gay fpconv]
clock = Process::CLOCK_PROCESS_CPUTIME_ID
File.open(File.join(out, 'digits-samples.jsonl'), 'wx') do |f|
  7.times do |r|
    order = inputs.keys.rotate(r)
    order.reverse! if r.odd?
    order.each do |pool|
      values = inputs.fetch(pool)
      variants = (0...names.size).to_a.rotate(r)
      variants.reverse! if r.odd?
      variants.each do |i|
        2.times {ComparedDigits.run(values,i)}
        GC.start
        target = pool == 'mixed' ? 1.0 : 0.10
        passes = 0
        cpu0 = Process.clock_gettime(clock)
        wall0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        begin
          ComparedDigits.run(values,i)
          passes += 1
          cpu = Process.clock_gettime(clock) - cpu0
        end while cpu < target
        wall = Process.clock_gettime(Process::CLOCK_MONOTONIC) - wall0
        f.puts JSON.generate(round:r+1, pool:pool, backend:names[i], values:passes*(values.bytesize/8),
                             passes:passes, cpu_seconds:cpu, wall_seconds:wall)
      end
    end
    f.flush
  end
end
