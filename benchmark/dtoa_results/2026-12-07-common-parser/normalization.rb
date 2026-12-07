# frozen_string_literal: true
# Each bundle runs in its own fresh Ruby, so the two copies never share symbols.
require 'json'
bundle, input, round, id = ARGV
require File.join(bundle, 'shortest_kernel.bundle')
values = File.binread(input).unpack('d*').map!(&:abs).pack('d*').freeze
i = Integer(id)
2.times {ShortestKernel.run(values, 1, i)}
GC.start
clock = Process::CLOCK_PROCESS_CPUTIME_ID
t = Process.clock_gettime(clock)
passes = 0
loop do
  ShortestKernel.run(values, 1, i)
  passes += 1
  break if Process.clock_gettime(clock)-t >= 1
end
puts JSON.generate(round: Integer(round), algorithm: %w[zmij pr20557 schubfach][i],
                   passes: passes, values: passes*values.bytesize/8, cpu_seconds: Process.clock_gettime(clock)-t)
