# frozen_string_literal: true
require 'json'
require 'digest'
require 'dtoa_api_benchmark'

def context(document, job)
  scope = Object.new.instance_eval {binding}
  scope.eval(document.fetch('prelude'))
  scope.eval(job.fetch('prelude'))
  scope
end

def same_float?(left, right)
  left.nan? ? right.nan? : [left].pack('d') == [right].pack('d')
end

mode, path, selection, target = ARGV
document = JSON.parse(File.read(path))
if mode == 'verify'
  oracle = JSON.parse(File.read(File.join(ENV.fetch('RUBY_DTOA_API_DATA'), 'expected.json')))
  cases = document.fetch('benchmark').filter_map do |job|
    next unless job.fetch('name').start_with?('sprintf_')
    scope = context(document, job)
    values = scope.eval('values')
    format = scope.eval('format')
    strings = values.map {|value| sprintf(format, value)}
    expected = oracle[job.fetch('name')]
    differences = []
    count = 0
    if expected
      strings.zip(expected, values) do |actual, reference, value|
        next if actual == reference
        count += 1
        if differences.length < 3
          differences << {bits: [value].pack('d').unpack1('H*'),
                          actual: actual[0, 160], expected: reference[0, 160],
                          actual_length: actual.length, expected_length: reference.length}
        end
      end
    end
    {name: job.fetch('name'), values: values.length,
     sha256: Digest::SHA256.hexdigest(strings.join("\0")),
     oracle_differences: expected ? count : nil, examples: differences}
  end
  values = DtoaApiBenchmark.values('marshal')
  bytes = Marshal.dump(values)
  restored = Marshal.load(bytes)
  raise 'Marshal array round trip failed' unless restored.length == values.length &&
    values.zip(restored).all? {|a, b| same_float?(a, b)}
  raise 'Marshal scalar round trip failed' unless values.all? {|v| same_float?(v, Marshal.load(Marshal.dump(v)))}
  puts JSON.generate({ruby: RUBY_DESCRIPTION, sprintf: cases,
                      marshal_values: values.length, marshal_bytes: bytes.bytesize,
                      marshal_sha256: Digest::SHA256.hexdigest(bytes),
                      marshal_scalar_and_array_round_trip: true})
elsif mode == 'sample'
  job = document.fetch('benchmark').fetch(Integer(selection))
  scope = context(document, job)
  convert = scope.eval("-> { #{job.fetch('script')} }")
  values_per_pass = scope.eval('values_per_pass')
  operations_per_pass = scope.eval('operations_per_pass')
  2.times {convert.call}
  GC.measure_total_time = true
  GC.start
  before = GC.stat
  gc_before = GC.total_time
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
  gc = GC.total_time - gc_before
  after = GC.stat
  puts JSON.generate({ruby: RUBY_DESCRIPTION, job: job.fetch('name'), passes: passes,
    values: values_per_pass * passes, operations: operations_per_pass * passes,
    wall_seconds: wall, cpu_seconds: cpu, gc_seconds: gc / 1e9,
    allocated_objects: after[:total_allocated_objects] - before[:total_allocated_objects],
    minor_gc_count: after[:minor_gc_count] - before[:minor_gc_count],
    major_gc_count: after[:major_gc_count] - before[:major_gc_count],
    heap_pages_before: before[:heap_allocated_pages], heap_pages_after: after[:heap_allocated_pages]})
else
  raise ArgumentError, 'mode must be verify or sample'
end
