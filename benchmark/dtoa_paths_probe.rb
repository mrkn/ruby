# frozen_string_literal: true
require 'dtoa_benchmark'
require 'json'
require '-test-/float'

def measure(values, name, passes)
  before = GC.stat
  gc_before = GC.total_time
  cpu_before = Process.clock_gettime(Process::CLOCK_PROCESS_CPUTIME_ID)
  wall_before = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  passes.times {convert(values)}
  wall_after = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  cpu_after = Process.clock_gettime(Process::CLOCK_PROCESS_CPUTIME_ID)
  gc_after = GC.total_time
  after = GC.stat
  count = values.length * passes
  {
    'phase' => name, 'passes' => passes, 'values' => count,
    'wall_ns_per_value' => (wall_after - wall_before) * 1e9 / count,
    'cpu_ns_per_value' => (cpu_after - cpu_before) * 1e9 / count,
    'gc_ns_per_value' => (gc_after - gc_before).to_f / count,
    'allocated_objects' => after[:total_allocated_objects] - before[:total_allocated_objects],
    'minor_gc_count' => after[:minor_gc_count] - before[:minor_gc_count],
    'major_gc_count' => after[:major_gc_count] - before[:major_gc_count],
    'heap_allocated_pages_before' => before[:heap_allocated_pages],
    'heap_allocated_pages_after' => after[:heap_allocated_pages],
    'heap_free_slots_before' => before[:heap_free_slots],
    'heap_free_slots_after' => after[:heap_free_slots],
    'old_objects_before' => before[:old_objects],
    'old_objects_after' => after[:old_objects],
  }
end

if $0 == __FILE__
  # Keep the per-value call literal, just as in the YAML measurements.
  scripts = {
    'core' => 'values.each {|value| value.to_s}',
    'zmij' => 'values.each {|value| Bug::Float.zmij_to_s(value)}',
    'schubfach' => 'values.each {|value| Bug::Float.schubfach_to_s(value)}',
  }
  method = ARGV.fetch(0)
  passes = Integer(ARGV.fetch(1, '16'))
  raise ArgumentError, 'passes must be positive' unless passes > 0
  Object.class_eval("def convert(values); #{scripts.fetch(method)}; end")

  values = DtoaBenchmark.values('mixed')
  GC.measure_total_time = true
  GC.start
  rows = [measure(values, 'cold_one_pass', 1)]
  2.times {convert(values)}
  GC.start
  rows << measure(values, 'warm_one_pass', 1)
  GC.start
  rows << measure(values, 'warm_many_passes', passes)
  puts JSON.generate({'ruby' => RUBY_DESCRIPTION, 'method' => method, 'results' => rows})
end
