# frozen_string_literal: true
require 'json'
require '-test-/float'
require 'dtoa_api_benchmark'

result = {}
[['wide', 50], ['typical', 1000]].each do |pool, precision|
  calls = Hash.new(0)
  requested = Hash.new(0)
  DtoaApiBenchmark.values(pool).each do |value|
    count, digits = Bug::Float.zmij_fixed_work(value, precision)
    calls[count] += 1
    requested[digits] += 1 if digits
  end
  result["#{pool}_#{precision}"] = {writer_calls: calls,
                                      precision_histogram: requested.sort.to_h}
end
puts JSON.generate(result)
