# frozen_string_literal: true
require 'test/unit'
require '-test-/float'

class TestMarshalFloat < Test::Unit::TestCase
  def load_with_rounding(dump, rounding)
    omit "#{rounding} is unavailable" unless Bug::Float.const_defined?(rounding, false)
    mode = Bug::Float.const_get(rounding)
    previous = Bug::Float.rounding_mode
    begin
      Bug::Float.rounding_mode = mode
      value = Marshal.load(dump)
      assert_equal(mode, Bug::Float.rounding_mode, "Marshal.load changed the rounding mode")
      value
    ensure
      Bug::Float.rounding_mode = previous
    end
  end

  def test_load_legacy_subnormal
    # Ruby 1.8.7-p374's dump of the largest binary64 subnormal.
    dump = "\x04\x08f\x1f2.2250738585072009e-308\x00\xff\xfe".b
    assert_equal(Float::MIN.prev_float, load_with_rounding(dump, :FE_UPWARD))
  end

  def test_load_float
    dump = Marshal.dump(1e-25)
    assert_equal(1e-25, load_with_rounding(dump, :FE_DOWNWARD))
  end

  def test_load_legacy_mantissa_halfway
    # The extra mantissa bits put the value halfway between 1 and its successor.
    dump = "\x04\x08f\x0a1\x00\x00\x00\x80".b
    assert_equal(1.0, load_with_rounding(dump, :FE_UPWARD))
  end

  def test_legacy_mantissa_rounds_each_chunk
    # The first four bytes reach a midpoint. Later bytes were added separately.
    dump = "\x04\x08f\x0c1\x00\x00\x00\x80\x00\xff".b
    assert_equal(1.0, load_with_rounding(dump, :FE_UPWARD))
  end

  def test_legacy_mantissa_scales_to_zero
    # The suffix on a zero prefix becomes 2**-1075 after the final scaling.
    dump = "\x04\x08f\x01\x84".b + "0\x00" + "\x00" * 129 + "\x04"
    assert_equal([0.0].pack("G"), [load_with_rounding(dump, :FE_UPWARD)].pack("G"))
  end
end
