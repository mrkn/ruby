# frozen_string_literal: false
require 'test/unit'
require '-test-/float'

class TestFloatDtoaBenchmark < Test::Unit::TestCase
  BACKENDS = [:dtoa, :zmij, :fpconv, :schubfach]

  def test_round_trip
    values = [0.0, -0.0, Float::MIN, Float::MAX, 0.0.next_float,
              0.1, -1.25, 2.675, 1e23]
    BACKENDS.each do |backend|
      values.each do |value|
        result = Bug::Float.dtoa_format(backend, value)
        assert_equal([value].pack('d'), [result.to_f].pack('d'), "#{backend}: #{result}")
      end
    end
  end

  def test_dataset_generation
    result = Bug::Float.dtoa_generate(32)
    assert_equal(17 * 32 * 8, result.bytesize)
    assert_equal(result, Bug::Float.dtoa_generate(32))
    assert(result.unpack('d*').all?(&:finite?))
  end

  def test_invalid_input
    assert_raise(ArgumentError) {Bug::Float.dtoa_format(:unknown, 1.0)}
    BACKENDS.each do |backend|
      assert_raise(ArgumentError) {Bug::Float.dtoa_format(backend, Float::INFINITY)}
      assert_raise(ArgumentError) {Bug::Float.dtoa_format(backend, Float::NAN)}
      assert_raise(ArgumentError) {Bug::Float.dtoa_batch(backend, "x")}
    end
    assert_raise(ArgumentError) {Bug::Float.dtoa_precision_batch(:fpconv, [1.0].pack('d'), 2, 6)}
  end
end
