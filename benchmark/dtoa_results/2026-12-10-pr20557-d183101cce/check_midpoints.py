"""Check decimal midpoint rounding using the Ruby executable(s) on the command line."""
import argparse
from fractions import Fraction
import random
import struct
import subprocess


def exact_value(bits):
    value, = struct.unpack(">d", bits.to_bytes(8, "big"))
    return Fraction.from_float(value)


def midpoint_cases():
    randomizer = random.Random(20557)
    fraction_mask = (1 << 52) - 1
    exponents = (0, 1, 2, 14, 128, 512, 1005, 1022, 1023, 1024, 1042, 1075,
                 1076, 1125, 1500, 2044, 2046)
    lower_endpoints = set()
    for exponent in exponents:
        fractions = [0, 1, 2, fraction_mask - 1, fraction_mask]
        fractions += [randomizer.randrange(fraction_mask + 1) for _ in range(8)]
        for fraction in fractions:
            bits = (exponent << 52) | fraction
            if bits < 0x7fefffffffffffff:
                lower_endpoints.add(bits)

    for lower in sorted(lower_endpoints):
        upper = lower + 1
        midpoint = (exact_value(lower) + exact_value(upper)) / 2
        places = midpoint.denominator.bit_length() - 1
        assert midpoint.denominator == 1 << places
        coefficient = midpoint.numerator * 5**places
        # Add one decimal place to move to either side of the exact midpoint.
        ties_to_even = lower if lower % 2 == 0 else upper
        for delta, expected in [(-1, lower), (0, ties_to_even), (1, upper)]:
            decimal = f"{coefficient * 10 + delta}e-{places + 1}"
            for sign, sign_bit in [("", 0), ("-", 1 << 63)]:
                yield f"{sign}{decimal}\t{expected | sign_bit:016x}\n"


CHECK = r"""
count = 0
STDIN.each_line(chomp: true) do |line|
  decimal, expected = line.split("\t")
  # Marshal Strings and Floats both contain a length-prefixed byte sequence.
  payload = Marshal.dump(decimal.b)
  raise "unexpected Marshal tag" unless payload.getbyte(2) == '"'.ord
  payload.setbyte(2, 'f'.ord)
  [Float(decimal), decimal.to_f, Marshal.load(payload)].each do |value|
    actual = [value].pack('G').unpack1('H*')
    raise "#{decimal} expected #{expected}, got #{actual}" unless actual == expected
  end
  count += 1
end
{"0x1.00000000000008p0" => "3ff0000000000000",
 "0x1.0000000000000801p0" => "3ff0000000000001",
 "0x1.7ffffffffffffffp-1074" => "0000000000000001",
 "-0x1p-1075" => "8000000000000000"}.each do |hex, expected|
  raise hex unless [Float(hex)].pack('G').unpack1('H*') == expected
end
puts "#{count} decimal inputs via Float(), String#to_f and Marshal.load; 4 hexadecimal inputs via Float()"
"""


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ruby", nargs="+", help="path to a Ruby executable")
    args = parser.parse_args()
    corpus = "".join(midpoint_cases())
    for ruby in args.ruby:
        print(ruby, flush=True)
        subprocess.run([ruby, "--disable-gems", "-e", CHECK], input=corpus, text=True, check=True)
