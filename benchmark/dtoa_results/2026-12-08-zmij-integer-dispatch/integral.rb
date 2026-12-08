# Run after the upstream suite, using its verified input pool and implementations.
require 'csv'
require 'digest'
require 'json'
require 'rbconfig'
require 'shellwords'
require 'yaml'

work, driver = ARGV.map { |arg| File.expand_path(arg) }
suite = File.expand_path(ENV.fetch('DTOA_SUITE_DIR', __dir__))
out = File.join(work, 'results-final')
input = File.join(out, 'native-zmij/integral')
abort 'unexpected upstream integral pool' unless Digest::SHA256.file(input).hexdigest ==
  '281409163931b890e736c44a4ecff2b143a7d40c56c49cc8166aef2ca65d2ee7'
ENV.delete_if { |k,_| %w[RUBYOPT RUBYLIB RUBY_YJIT_ENABLE RUBY_ZJIT_ENABLE DTOA_SUITE_BACKEND].include?(k) || k.start_with?('RUBY_GC_') }
build = File.join(work, 'build-switch')
arch, = Dir.glob(File.join(build, '.ext/*-darwin*'))
families = {
  'native' => %w[master pr19309 pr18373 pr20557 zmij].to_h { |n| [n, [File.join(work, "build-#{n}/ruby"), '--disable-gems']] },
  'matched' => %w[gay schubfach fpfmt fpconv zmij].to_h { |n|
    backend = n == 'gay' ? 'dtoa' : n
    [n, ['/usr/bin/env', "DTOA_SUITE_BACKEND=#{backend}", File.join(build, 'ruby'), '--disable-gems',
         '-I'+arch, '-I'+File.join(work, 'src-switch/benchmark/lib'), '-r'+File.join(suite, 'select.rb')]]
  }
}
prelude = <<~CODE
  abort 'JIT enabled' if %i[YJIT ZJIT RJIT MJIT].any? {|n| RubyVM.const_defined?(n, false) && RubyVM.const_get(n).enabled? }
  values = File.binread(#{input.dump}).unpack('G*')
CODE
$LOAD_PATH.unshift(File.expand_path('../lib', File.dirname(driver)))
require 'benchmark_driver'
CSV.open(File.join(out, 'integral-samples.csv'), 'wx') do |csv|
  csv << %w[family workload implementation loop_count round trips_per_second best_trips_per_second]
  families.each do |family, variants|
    jobs = {'marshal_dump_integral' => 'values.each {|v| Marshal.dump(v)}'}
    jobs['sprintf_g3_integral'] = 'values.each {|v| sprintf("%.3g", v)}' if family == 'native'
    dir = File.join(out, 'integral-'+family)
    Dir.mkdir(dir)
    yaml = File.join(dir, 'jobs.yml')
    File.write(yaml, {'prelude'=>prelude, 'benchmark'=>jobs}.to_yaml)
    variants.each_value do |cmd|
      system(*cmd, '-e', prelude + "values.each {|v| abort unless v == v.to_i && Marshal.load(Marshal.dump(v)) == v}", exception: true)
    end
    cmd = [RbConfig.ruby, driver, yaml, '-r','ips','-o','record','--repeat-count','6','--repeat-result','best']
    variants.each { |n,args| cmd.concat(['-e', "#{n}::#{Shellwords.join(args)}"]) }
    system(*cmd, chdir: dir, exception: true)
    records = YAML.unsafe_load_file(File.join(dir, 'benchmark_driver.record.yml')).fetch('job_warmup_context_result')
    raise 'missing workloads' unless records.keys.map(&:name) == jobs.keys
    records.each do |job, phases|
      cases = phases.fetch(false)
      raise 'missing columns' unless cases.keys.map(&:name) == variants.keys
      cases.each do |ctx,row|
        rates = row.all_values.values.fetch(0)
        raise 'invalid samples' unless rates.length == 6 && rates.all? { |v| v.finite? && v.positive? } &&
          rates.max == row.values.values.fetch(0) && ctx.executable.command == variants.fetch(ctx.name)
        rates.each_with_index { |rate,i| csv << [family, job.name, ctx.name, row.loop_count, i+1, rate, rates.max] }
      end
    end
    csv.flush
  end
end
