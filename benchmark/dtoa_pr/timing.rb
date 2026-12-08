# frozen_string_literal: true

# The caller prepares the input and warms up before entering this method.
def elapsed_without_gc
  GC.start
  already_disabled = GC.disable
  begin
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    yield
    Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  ensure
    GC.enable unless already_disabled
  end
end

# Keep each window small enough to retain every allocation until it finishes.
# The upstream workloads process 1,000 values per pass.
def measure(name, size)
  passes = 32
  windows = 8
  elapsed_without_gc { passes.times { yield } } # warm the same working heap
  seconds = 0.0
  windows.times do
    seconds += elapsed_without_gc { passes.times { yield } }
  end
  puts [name, size * passes * windows, seconds].join(',')
end

# One pass over a file of little-endian binary64 values in its original order.
# Read and unpack each chunk outside the timer.
def measure_file(name, path)
  count = 0
  seconds = 0.0
  File.open(path, 'rb') do |file|
    while (bytes = file.read(32_000 * 8))
      values = bytes.unpack('E*')
      elapsed_without_gc { yield values } if count.zero?
      seconds += elapsed_without_gc { yield values }
      count += values.size
    end
  end
  puts [name, count, seconds].join(',')
end
