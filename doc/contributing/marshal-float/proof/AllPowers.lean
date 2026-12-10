import PowerAlgorithms

namespace MarshalFloat.Gay

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private theorem all_blocks (b : ℕ) (hb : b < 64) :
    blockPowers (32*b) (min 32 (2046-32*b)) = true := by
  interval_cases b <;> decide +kernel

/-- Complete, kernel-checked evaluation of the two algorithms for all
    normal powers, including the smallest normal. i indexes the unbiased
    significand exponent from -1074 through +971. -/
theorem all_power_wire (i : ℕ) (neg : Bool) (hi : i < 2046) :
    let e : ℤ := (i:ℤ)-1074
    floatWire neg (withInteger (2^52) e (oldPower e)) = floatWire neg (newPower e) := by
  let b := i/32
  let j := i%32
  have hb : b < 64 := by dsimp [b]; omega
  have hj : j < min 32 (2046-32*b) := by dsimp [j,b]; omega
  have he : 32*b+j = i := by dsimp [b,j]; omega
  have ha := all_blocks b hb
  have h := List.all_eq_true.mp ha j (List.mem_range.mpr hj)
  rw [he] at h
  exact congrArg (floatWire neg) (powerCheck_sound i h)

#print axioms all_power_wire
end MarshalFloat.Gay
