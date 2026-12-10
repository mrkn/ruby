# frozen_string_literal: true
require_relative 'dtoa_paths_probe'
Float.class_eval {alias_method :dtoa_probe_original_to_s, :to_s}
values = DtoaBenchmark.values('mixed')
GC.measure_total_time = true
routes = ['core', 'pr_receiver', 'zmij_helper', 'schubfach_helper']
# The optional candidate requires dtoa_results/2026-11-10-paths/fused-trial.patch.
routes.insert(1, 'fused') if ENV['RUBY_DTOA_INCLUDE_FUSED'] == '1'
select = lambda do |name|
  Float.class_eval {alias_method :to_s, :dtoa_probe_original_to_s}
  case name
  when 'fused' then Bug::Float.use_zmij_fused_to_s
  when 'pr_receiver' then Bug::Float.use_schubfach_to_s
  end
  script = case name
           when 'zmij_helper' then 'values.each {|value| Bug::Float.zmij_to_s(value)}'
           when 'schubfach_helper' then 'values.each {|value| Bug::Float.schubfach_to_s(value)}'
           else 'values.each {|value| value.to_s}'
           end
  Object.class_eval("def convert(values); #{script}; end")
end
routes.each do |route|
  select.call(route)
  2.times {convert(values)}
end
rows = []
Integer(ARGV.fetch(0, '12')).times do |round|
  order = routes.rotate(round % routes.length)
  order.reverse! if round.odd?
  order.each do |route|
    select.call(route)
    convert(values)
    GC.start
    row = measure(values, route, Integer(ARGV.fetch(1, '4')))
    row['round'] = round
    rows << row
    warn "#{round}/#{route}: wall #{row['wall_ns_per_value'].round(2)}, cpu #{row['cpu_ns_per_value'].round(2)}, gc #{row['gc_ns_per_value'].round(2)}"
    File.write(ENV.fetch('RUBY_DTOA_PAIRED_RESULT', 'dtoa-paired.json'), JSON.pretty_generate({'ruby'=>RUBY_DESCRIPTION,'results'=>rows})+"\n")
  end
end
