# frozen_string_literal: true
require 'json'
folder = ARGV.fetch(0)
files = ['public_main.json', 'public_g50.json']
runs = files.map {|name| JSON.parse(File.read(File.join(folder, name)))}
raise 'wrong original count' unless runs[0].fetch('results').length == 18
raise 'wrong g50 count' unless runs[1].fetch('results').length == 3
results = runs.flat_map {|run| run.fetch('results')}
raise 'duplicate jobs' unless results.map {|r| [r.fetch('job'), r.fetch('context')]}.uniq.length == 21
out = {
  'started_at' => runs.first.fetch('started_at'),
  'finished_at' => runs.last.fetch('finished_at'),
  'driver_ruby' => runs.first.fetch('driver_ruby'),
  'source_files' => files,
  'results' => results,
}
File.write(File.join(folder, 'public.json'), JSON.pretty_generate(out) + "\n")
