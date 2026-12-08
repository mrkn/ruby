# Compare the native PR builds immediately before and after the integer-path commits.
if ARGV.first == '--worker'
  _, integral_file, unit_file, mixed_file, rotation = ARGV
  abort 'JIT enabled' if %i[YJIT ZJIT RJIT MJIT].any? { |n| RubyVM.const_defined?(n, false) && RubyVM.const_get(n).enabled? }
  integers = File.binread(integral_file).unpack('G*')
  fractions = File.binread(unit_file).unpack('G*')
  mixed = File.binread(mixed_file).unpack('d*')
  jobs = [
    ['to_s_integral', 1000, 2800, -> { integers.each {|v| v.to_s} }],
    ['marshal_dump_integral', 1000, 450, -> { integers.each {|v| Marshal.dump(v)} }],
    ['sprintf_g3_integral', 1000, 750, -> { integers.each {|v| sprintf("%.3g",v)} }],
    ['to_s_unit', 1000, 1800, -> { fractions.each {|v| v.to_s} }],
    ['marshal_dump_unit', 1000, 450, -> { fractions.each {|v| Marshal.dump(v)} }],
    ['to_s_mixed', 1_700_000, 7, -> { mixed.each {|v| v.to_s} }],
  ]
  jobs.rotate(Integer(rotation)).each do |name, size, passes, run|
    [2,passes/4].max.times {run.call}
    GC.start
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    passes.times {run.call}
    seconds = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
    puts [name, passes, size, seconds].join(',')
  end
  exit
end
require 'csv'
require 'open3'
require 'digest'
work, old, data = ARGV.map { |p| File.expand_path(p) }
out = File.join(work,'results-final')
env = {'RUBYOPT'=>nil, 'RUBYLIB'=>nil, 'RUBY_YJIT_ENABLE'=>nil, 'RUBY_ZJIT_ENABLE'=>nil}
ENV.each_key { |k| env[k]=nil if k.start_with?('RUBY_GC_') }
bins = {'before'=>old, 'after'=>File.join(work,'build-zmij/ruby')}
mixed = File.join(data,'mixed.bin')
abort 'mixed input' unless Digest::SHA256.file(mixed).hexdigest == '3fa1219dde197cc36813b7fca78ddc7b6ef2c8a3a8fb901a4649e936abef1e3b'
CSV.open(File.join(out,'paired-samples.csv'),'wx') do |csv|
  csv << %w[round order build workload passes values_per_pass elapsed_seconds values_per_second]
  6.times do |r|
    order = r.even? ? bins.keys : bins.keys.reverse
    order.each_with_index do |name,pos|
      args = %w[integral unit].map {|p| File.join(out,'native-zmij',p)}
      raw,status = Open3.capture2(env,bins.fetch(name),'--disable-gems',__FILE__,'--worker',*args,mixed,r.to_s)
      raise name unless status.success? && raw.lines.size==6
      raw.each_line do |line|
        job,passes,size,seconds = line.chomp.split(',')
        rate = Integer(passes)*Integer(size)/Float(seconds)
        raise job unless rate.finite? && rate.positive?
        csv << [r+1,pos+1,name,job,passes,size,seconds,rate]
      end
    end
    csv.flush
  end
end
