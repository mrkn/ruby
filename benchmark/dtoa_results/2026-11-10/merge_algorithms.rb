# frozen_string_literal: true
require 'json'
folder = ARGV.fetch(0)
files = ['algorithms_digits.json', 'algorithms_mixed.json']
runs = files.map {|name| JSON.parse(File.read(File.join(folder, name)))}
raise 'wrong digit count' unless runs[0].fetch('results').length == 68
raise 'wrong mixed count' unless runs[1].fetch('results').length == 4
results = runs.flat_map {|run| run.fetch('results')}
raise 'duplicate jobs' unless results.map {|r| [r.fetch('job'), r.fetch('context')]}.uniq.length == 72
out = {
  'started_at' => runs.first.fetch('started_at'),
  'finished_at' => runs.last.fetch('finished_at'),
  'driver_ruby' => runs.first.fetch('driver_ruby'),
  'source_files' => files,
  'results' => results,
}
File.write(File.join(folder, 'algorithms.json'), JSON.pretty_generate(out) + "\n")
