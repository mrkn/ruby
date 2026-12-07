# frozen_string_literal: true
require 'json'
bundle, pool, output = ARGV
require File.join(bundle, 'precision_kernel.bundle')
values = File.binread(File.join(pool, 'precision.bin')).unpack('d*').map!(&:abs)
packed = values.pack('d*').freeze
(1..18).each do |n|
  oracle = File.binread(File.join(output, "precision-#{n}.oracle"))
  2.times {|i| PrecisionKernel.run(packed, n, i, oracle)}
end
clock = Process::CLOCK_PROCESS_CPUTIME_ID
File.open(File.join(output, 'precision.jsonl'), 'wx') do |f|
  7.times do |round|
    order = (1..18).to_a.rotate(round)
    order.reverse! if round.odd?
    order.each do |digits|
      backends = (round + digits).odd? ? [1,0] : [0,1]
      backends.each do |i|
        2.times {PrecisionKernel.run(packed, digits, i, nil)}
        GC.start
        passes = 0
        t = Process.clock_gettime(clock)
        loop do
          PrecisionKernel.run(packed, digits, i, nil)
          passes += 1
          break if Process.clock_gettime(clock)-t >= 0.20
        end
        elapsed = Process.clock_gettime(clock)-t
        f.puts(JSON.generate(round: round+1, digits: digits, algorithm: %w[zmij pr20557][i],
                             values: values.size*passes, passes: passes, cpu_seconds: elapsed))
        f.flush
      end
    end
  end
end
