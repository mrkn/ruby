# ruby run.rb WORK DRIVER [EXISTING_NATIVE_RECORD]
require 'csv'
require 'digest'
require 'fileutils'
require 'json'
require 'rbconfig'
require 'shellwords'
require 'yaml'

work, driver, native_record = ARGV.map { |arg| File.expand_path(arg) }
here = __dir__
out = File.join(work, 'results-final')
Dir.mkdir(out)
ENV.delete_if { |k, _| %w[RUBYOPT RUBYLIB RUBY_YJIT_ENABLE RUBY_ZJIT_ENABLE DTOA_SUITE_BACKEND].include?(k) || k.start_with?('RUBY_GC_') }
yaml = File.join(here, 'float_conversion.yml')
suite = YAML.load_file(yaml)
native = %w[master pr19309 pr18373 pr20557 zmij].to_h do |name|
  [name, [File.join(work, "build-#{name}/ruby"), '--disable-gems']]
end
build = File.join(work, 'build-switch')
ruby = File.join(build, 'ruby')
arch, = Dir.glob(File.join(build, '.ext/*-darwin*'))
extension = %w[float pr20557].to_h do |ext|
  [ext, Digest::SHA256.file(File.join(arch, "-test-/#{ext}.bundle")).hexdigest]
end
matched = %w[gay schubfach fpfmt fpconv zmij].to_h do |name|
  backend = name == 'gay' ? 'dtoa' : name
  args = ['/usr/bin/env', "DTOA_SUITE_BACKEND=#{backend}", ruby, '--disable-gems',
          '-I' + arch, '-I' + File.join(work, 'src-switch/benchmark/lib'), '-r' + File.join(here, 'select.rb')]
  [name, args]
end
families = {'native' => native, 'matched' => matched}
all = {}
families.each do |family, columns|
  columns.each do |name, command|
    key = "#{family}-#{name}"
    dir = File.join(out, key)
    Dir.mkdir(dir)
    code = suite.fetch('prelude') + "\n" + File.read(File.join(here, 'fixtures.rb'))
    system(*command, '-e', code, dir, exception: true)
    exe = family == 'native' ? command.first : ruby
    hashes = Dir.children(dir).sort.to_h { |f| [f, Digest::SHA256.file(File.join(dir, f)).hexdigest] }
    all[key] = {binary_sha256: Digest::SHA256.file(exe).hexdigest, hashes: hashes}
  end
end
%w[short integral unit wide subnormal].each do |k|
  raise "numeric inputs differ for #{k}" unless all.values.map { |x| x[:hashes][k] }.uniq.size == 1
end
def strings(path)
  File.open(path, 'rb') do |f|
    Array.new(1000) { f.read(f.read(4).unpack1('N')) }.tap { raise 'unexpected trailing bytes' unless f.eof? }
  end
end
def differences(out, key, reference)
  %w[short_s integral_s unit_s wide_s subnormal_s long_s unit_dump].to_h do |pool|
    rows = strings(File.join(out, key, pool))
    base = strings(File.join(out, reference, pool))
    [pool, rows.zip(base).count { |a,b| a != b }]
  end
end
all.each_key { |k| all[k][:input_differences_from_native_zmij] = differences(out, k, 'native-zmij') }
File.write(File.join(out, 'verification.json'), JSON.pretty_generate({yaml_sha256: Digest::SHA256.file(yaml).hexdigest,
           extensions_sha256: extension, receiver_c_calls_per_1000: 1000, builds: all}) + "\n")

$LOAD_PATH.unshift(File.expand_path('../lib', File.dirname(driver)))
require 'benchmark_driver'
CSV.open(File.join(out, 'samples.csv'), 'w') do |csv|
  csv << %w[family workload implementation loop_count round trips_per_second best_trips_per_second]
  families.each do |family, columns|
    dir = File.join(out, family)
    Dir.mkdir(dir)
    record = File.join(dir, 'benchmark_driver.record.yml')
    if family == 'native' && native_record
      FileUtils.cp(native_record, record)
    else
      command = [RbConfig.ruby, '-e', '$stdout.sync = true; load ARGV.shift', driver, yaml,
                 '-r', 'ips', '-o', 'record', '--repeat-count', '6', '--repeat-result', 'best']
      columns.each { |name, args| command.concat(['-e', "#{name}::#{Shellwords.join(args)}"]) }
      puts "#{Time.now} start #{family}"
      $stdout.flush
      system(*command, chdir: dir, exception: true)
    end
    raw = YAML.unsafe_load_file(record).fetch('job_warmup_context_result')
    raise 'unexpected workloads' unless raw.keys.map(&:name) == suite.fetch('benchmark').keys
    raw.each do |job, phases|
      cases = phases.fetch(false)
      raise 'unexpected columns' unless cases.keys.map(&:name) == columns.keys
      cases.each do |context, row|
        raise 'unexpected executable' unless context.executable.command == columns.fetch(context.name)
        rates, best = row.all_values.values.fetch(0), row.values.values.fetch(0)
        raise 'incomplete results' unless rates.length == 6 && rates.all? { |v| v.finite? && v > 0 } && rates.max == best
        rates.each_with_index { |rate, i| csv << [family, job.name, context.name, row.loop_count, i + 1, rate, best] }
      end
    end
  end
end
