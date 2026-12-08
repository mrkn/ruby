# Measure Float#to_s on the frozen d01..d17 pools, one fresh process per sample.
require 'digest'
require 'json'
require 'open3'
work, data = ARGV.map { |arg| File.expand_path(arg) }
src = File.join(work, 'src-switch')
build = File.join(work, 'build-switch')
arch, = Dir.glob(File.join(build,'.ext/*-darwin*'))
out = File.join(work, 'results-final')
history = File.join(src, 'benchmark/dtoa_results/2026-11-13-four-way')
manifest = JSON.parse(File.read(File.join(history, 'input_metadata.json'))).fetch('pools')
pools = (1..17).map { |n| 'd%02d' % n }
names = %w[dtoa schubfach fpfmt fpconv zmij]
suite = File.expand_path(ENV.fetch('DTOA_SUITE_DIR', __dir__))
ENV.delete_if { |k,_| %w[RUBYOPT RUBYLIB RUBY_YJIT_ENABLE RUBY_ZJIT_ENABLE].include?(k) || k.start_with?('RUBY_GC_') }
ENV['RUBY_DTOA_DATA'] = data
ruby = [File.join(build,'ruby'),'--disable-gems','-I'+arch,'-I'+File.join(src,'lib'),
        '-I'+File.join(src,'ext/json/lib'),'-I'+File.join(src,'benchmark/lib'),'-r'+File.join(suite,'select.rb')]
guard = "abort 'JIT' if %i[YJIT ZJIT RJIT MJIT].any? {|n| RubyVM.const_defined?(n, false) && RubyVM.const_get(n).enabled? }"
jobs = pools.map do |p|
  meta = manifest.fetch(p)
  raise 'input changed' unless meta.fetch('count') == 100_000 && Digest::SHA256.file(File.join(data,p+'.bin')).hexdigest == meta.fetch('sha256')
  {name:p, prelude:"values = DtoaBenchmark.values('#{p}'); values_per_pass = operations_per_pass = values.length; 2.times {values.each {|v| v.to_s}}; GC.start", script:'values.each {|v| v.to_s}'}
end
file = File.join(out,'receiver-jobs.json')
File.write(file,JSON.generate(prelude:guard,benchmark:jobs))
File.open(File.join(out,'receiver-samples.jsonl'),'wx') do |f|
  7.times do |r|
    order = pools.rotate(r)
    order.reverse! if r.odd?
    order.each do |p|
      idx = pools.index(p)
      variants = names.rotate(r+idx)
      variants.reverse! if r.odd?
      variants.each do |name|
        line,status = Open3.capture2({'DTOA_SUITE_BACKEND'=>name},*ruby,File.join(history,'worker.rb'),file,idx.to_s,'0.15')
        raise "failed #{name}" unless status.success?
        row = JSON.parse(line)
        raise 'invalid sample' unless row['job'] == p && row['values'] == row['operations'] &&
          row['values'] == row['passes']*100_000 && row['cpu_seconds'] >= 0.15 &&
          row['wall_seconds'].positive? && row['allocated_objects'] >= row['values']
        f.puts JSON.generate(row.merge('round'=>r+1,'backend'=>name,'pool'=>p))
      end
    end
    f.flush
  end
end
