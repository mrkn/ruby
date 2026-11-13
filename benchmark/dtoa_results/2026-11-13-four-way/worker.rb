# frozen_string_literal: true
require 'json'

path, selection, target = ARGV
document = JSON.parse(File.read(path))
job = document.fetch('benchmark').fetch(Integer(selection))
scope = Object.new.instance_eval {binding}
scope.eval(document.fetch('prelude'))
# YAML performs two untimed input passes and GC.start in this process.
scope.eval(job.fetch('prelude'))
convert = scope.eval("-> { #{job.fetch('script')} }")
values_per_pass = scope.eval('values_per_pass')
operations_per_pass = scope.eval('operations_per_pass')
GC.measure_total_time = true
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
