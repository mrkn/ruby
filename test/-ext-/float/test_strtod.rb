# frozen_string_literal: true
require 'test/unit'
require 'envutil'
require '-test-/float'

class TestFloatStrtod < Test::Unit::TestCase
  [:FE_TONEAREST, :FE_DOWNWARD, :FE_UPWARD, :FE_TOWARDZERO].each do |rounding|
    define_method("test_decimal_#{rounding}") do
      cases = {
        "1e-25" => 1e-25,
        "-1e-25" => -1e-25,
        "2754558e-20" => 2754558e-20,
        "428653929993732e21" => 428653929993732e21,
        "1.99999999999999988897769753748434595763683319091796875" => 2.0,
        "1.00000000000000011102230246251565404236316680908203125" => 1.0,
        "1.000000000000000111022302462515654042363166809082031251" => 1.0.next_float,
        "5e-324" => 0.0.next_float,
        "-1e-400" => -0.0,
      }
      check_rounding(rounding, cases) {|s| [Float(s), s.to_f]}
    end

    define_method("test_hex_#{rounding}") do
      cases = {
        "0x1.00000000000018p0" => 1.0.next_float.next_float,
        "0x1.0000000000000cp0" => 1.0.next_float,
        "0x1.8p-1074" => 0.0.next_float.next_float,
        "-0x1p-1075" => -0.0,
        "0x1.fffffffffffff8p1023" => Float::INFINITY,
        "-0x1.fffffffffffff8p1023" => -Float::INFINITY,
      }
      check_rounding(rounding, cases) {|s| [Float(s)]}
    end
  end

  private

  def check_rounding(rounding, cases)
    omit "#{rounding} is unavailable" unless Bug::Float.const_defined?(rounding, false)
    mode = Bug::Float.const_get(rounding)
    saved = Bug::Float.rounding_mode
    begin
      Bug::Float.rounding_mode = mode
      EnvUtil.suppress_warning do
        cases.each do |s, expected|
          yield(s).each do |actual|
            assert_equal([expected].pack("G"), [actual].pack("G"), "#{s} under #{rounding}")
          end
        end
      end
      assert_equal(mode, Bug::Float.rounding_mode)
    ensure
      Bug::Float.rounding_mode = saved
    end
  end
end
