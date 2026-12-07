# frozen_string_literal: true
require 'json'
require 'time'

# Preserve every repetition in portable JSON, alongside the selected rate.
class BenchmarkDriver::Output::DtoaJson
  def initialize(metrics:, jobs:, contexts:)
    @metrics = metrics
    @results = []
    @warmup = false
    $stdout.sync = true
  end

  def with_warmup
    @warmup = true
    yield
  ensure
    @warmup = false
  end

  def with_benchmark
    @started_at = Time.now.utc.iso8601
    yield
  ensure
    path = ENV.fetch('RUBY_DTOA_RESULT', 'dtoa-results.json')
    File.write(path, JSON.pretty_generate({
      'started_at' => @started_at,
      'finished_at' => Time.now.utc.iso8601,
      'driver_ruby' => RUBY_DESCRIPTION,
      'results' => @results,
    }) + "\n")
  end

  def with_job(job)
    @job = job
    yield
  end

  def with_context(context)
    @context = context
    yield
  end

  def report(result)
    return if @warmup
    metric = @metrics.fetch(0)
    rate = result.values.fetch(metric)
    raise "failed benchmark: #{@job.name}/#{@context.name}" unless rate.is_a?(Numeric)
    @results << {
      'job' => @job.name,
      'context' => @context.name,
      'command' => @context.executable.command,
      'datasets_per_second' => rate,
      'all_datasets_per_second' => result.all_values ? result.all_values.fetch(metric) : [rate],
      'duration_seconds' => result.duration,
      'loop_count' => result.loop_count,
    }
    puts "#{@job.name}/#{@context.name}: #{rate.round(6)} datasets/s"
  end
end
