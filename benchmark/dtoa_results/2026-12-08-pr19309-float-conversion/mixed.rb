# Re-run the earlier 1.7M-value workload with a real receiver for all five writers.
require 'json'
require 'digest'
require 'open3'
require 'csv'

work, data = ARGV.map { |arg| File.expand_path(arg) }
build, src = %w[build-switch src-switch].map { |p| File.join(work, p) }
arch, = Dir.glob(File.join(build, '.ext/*-darwin*'))
out = File.join(work, 'results-final')
worker = File.join(src, 'benchmark/dtoa_results/2026-11-13-four-way/worker.rb')
meta = JSON.parse(File.read(File.join(File.dirname(worker), 'input_metadata.json'))).fetch('pools').fetch('mixed')
raise 'unexpected input' unless meta.fetch('count') == 1_700_000 && Digest::SHA256.file(File.join(data, 'mixed.bin')).hexdigest == meta.fetch('sha256')
ENV.delete_if { |k, _| %w[RUBYOPT RUBYLIB RUBY_YJIT_ENABLE RUBY_ZJIT_ENABLE].include?(k) || k.start_with?('RUBY_GC_') }
ENV['RUBY_DTOA_DATA'] = data
names = %w[dtoa schubfach fpfmt fpconv zmij]
yaml = {prelude: "values = DtoaBenchmark.values('mixed')\nvalues_per_pass = operations_per_pass = values.length",
        benchmark: [{name: 'receiver', prelude: "2.times {values.each {|value| value.to_s}}\nGC.start",
                     script: 'values.each {|value| value.to_s}'}]}
jobs = File.join(out, 'mixed-jobs.json')
File.write(jobs, JSON.generate(yaml))
ruby = [File.join(build, 'ruby'), '--disable-gems', '-I' + arch, '-I' + File.join(build, '.ext/common'),
        '-I' + File.join(src, 'lib'), '-I' + File.join(src, 'ext/json/lib'),
        '-I' + File.join(src, 'benchmark/lib'), '-r' + File.join(__dir__, 'select.rb')]
File.open(File.join(out, 'mixed-samples.jsonl'), 'wx') do |file|
  7.times do |i|
    order = names.rotate(i)
    order.reverse! if i.odd?
    order.each do |name|
      line, status = Open3.capture2({'DTOA_SUITE_BACKEND' => name}, *ruby, worker, jobs, '0', '1.5')
      raise "failed #{name}" unless status.success?
      row = JSON.parse(line)
      raise 'invalid sample' unless row['values'] == row['operations'] && row['values'] == 1_700_000 * row['passes'] &&
                                   row['cpu_seconds'] >= 1.5 && row['wall_seconds'] > 0 && row['allocated_objects'] >= row['values']
      file.puts(JSON.generate(row.merge('round' => i + 1, 'backend' => name)))
      file.flush
    end
  end
end
