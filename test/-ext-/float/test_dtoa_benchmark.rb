# frozen_string_literal: false
require 'test/unit'
require '-test-/float'

class TestFloatDtoaBenchmark < Test::Unit::TestCase
  BACKENDS = [:dtoa, :zmij, :fpconv, :schubfach]

  def test_schubfach_float_receiver
    assert_separately([], <<-'RUBY')
      require '-test-/float'
      original = Float.instance_method(:to_s)
      Bug::Float.use_schubfach_to_s
      assert_equal(0, Float.instance_method(:to_s).arity)
      assert_nil(Float.instance_method(:to_s).source_location)
      values = [0.0, -0.0, 1.0, -1.25, 1e15, 1e15.next_float, 1e-4, 1e-5,
                1e23, Float::MIN, Float::MIN.prev_float, 0.0.next_float, Float::MAX,
                Float::INFINITY, -Float::INFINITY, Float::NAN, -Float::NAN]
      values.each do |value|
        assert_equal(original.bind_call(value), value.to_s)
        assert_equal(Encoding::US_ASCII, value.to_s.encoding)
      end
    RUBY
  end

  def test_fpconv_float_receiver
    assert_separately([], <<-'RUBY')
      require '-test-/float'
      Bug::Float.use_float_to_s(:fpconv)
      assert_equal("9.999999999999999e+22", 1e23.to_s) # Grisu2 digits
      assert_equal("1.0e-05", 1e-5.to_s)               # Ruby notation
      assert_equal("0.00001", Bug::Float.dtoa_format(:fpconv, 1e-5))
    RUBY
  end

  def test_matching_string_paths
    BACKENDS.each do |backend|
      method = "#{backend}_to_s"
      [[0.0, "0.0"], [-0.0, "-0.0"], [1.0, "1.0"], [1e15, "1.0e+15"],
       [1e15.next_float, "1000000000000000.1"], [1e-5, "1.0e-05"],
       [Float::INFINITY, "Infinity"], [-Float::INFINITY, "-Infinity"],
       [Float::NAN, "NaN"]].each do |value, expected|
        result = Bug::Float.public_send(method, value)
        assert_equal(expected, result, backend.to_s)
        assert_equal(Encoding::US_ASCII, result.encoding)
      end
    end
  end

  def test_pr20557_matches_public_float_conversion
    begin
      require '-test-/pr20557'
    rescue LoadError, NotImplementedError
      omit 'PR #20557 comparison extension unavailable'
    end
    values = [0.0, -0.0, 0.0.next_float, Float::MIN, -Float::MAX, 1e15.next_float,
              1e-4, 1e-5, Float::INFINITY, -Float::INFINITY, Float::NAN]
    values.each do |value|
      result = Bug::PR20557.matched_to_s(value)
      assert_equal(value.to_s, result)
      assert_equal(Encoding::US_ASCII, result.encoding)
    end
    convert = ->(v) {Bug::PR20557.matched_to_s(v)}
    2.times {allocation_count(convert)}
    assert_equal(1000, allocation_count(convert))
    near_midpoint = "0x1.0000000000000801p0"
    assert_equal(1.0.next_float, Float(near_midpoint))
    assert_equal(Float(near_midpoint), Bug::PR20557.parse(near_midpoint))
  end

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

  def test_one_result_object_per_conversion
    BACKENDS.each do |backend|
      convert = eval("->(value) {Bug::Float.#{backend}_to_s(value)}")
      2.times {allocation_count(convert)}
      assert_equal(1000, allocation_count(convert), backend.to_s)
    end
  end

  def allocation_count(convert)
    before = GC.stat(:total_allocated_objects)
    1000.times {convert.call(Float::MAX)}
    GC.stat(:total_allocated_objects) - before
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
