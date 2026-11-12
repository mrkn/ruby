# frozen_string_literal: true
# Core-only worker: also runs under the diagnostic miniruby.
case_name, route, action, target = ARGV
CASES = {
  'g50' => ['wide', '%.50g', 2, 50],
  'f50' => ['wide', '%.50f', 3, 50],
  'f1000' => ['typical', '%.1000f', 3, 1000],
  'g50_long' => ['g_long', '%.50g', 2, 50],
  'g50_short' => ['g_short', '%.50g', 2, 50],
  'f50_zero' => ['f_zero', '%.50f', 3, 50],
  'f50_other' => ['f_other', '%.50f', 3, 50],
  'edge_g50' => ['edges', '%.50g', 2, 50],
  'edge_f50' => ['edges', '%.50f', 3, 50],
  'edge_f1000' => ['edges', '%.1000f', 3, 1000],
}.freeze
pool, format, mode, precision = CASES.fetch(case_name)
packed = File.binread(File.join(ENV.fetch('RUBY_DTOA_PROBE_DATA'), pool + '.bin'))
values = packed.unpack('d*')

if action == 'verify'
  STDOUT.binmode
  values.each do |value|
    text = sprintf(format, value)
    raw = if defined?(DtoaProbe)
            DtoaProbe.raw(value, mode, precision)
          else
            Bug::Float.zmij_dtoa(value, mode, precision)
          end
    STDOUT.write([text.bytesize].pack('L<'), text,
                 [raw[0].bytesize].pack('L<'), raw[0], [raw[1], raw[2]].pack('l<l<'))
  end
elsif action == 'sample'
  convert = if route == 'api'
              -> {values.each {|value| sprintf(format, value)}}
            else
              -> {DtoaProbe.batch(packed, mode, precision)}
            end
  2.times {convert.call}
  GC.start
  DtoaProbe.reset
  passes = 0
  target_cpu = Float(target)
  cpu_start = Process.clock_gettime(Process::CLOCK_PROCESS_CPUTIME_ID)
  cpu_now = cpu_start
  wall_start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  loop do
    convert.call
    passes += 1
    cpu_now = Process.clock_gettime(Process::CLOCK_PROCESS_CPUTIME_ID)
    break if cpu_now - cpu_start >= target_cpu
  end
  wall = Process.clock_gettime(Process::CLOCK_MONOTONIC) - wall_start
  cpu = cpu_now - cpu_start
  counters = DtoaProbe.stats
  puts [passes * values.length, passes, cpu, wall, *counters].join("\t")
else
  raise ArgumentError, 'action must be verify or sample'
end
