import GayInit
import Mathlib.Data.Int.Log

namespace MarshalFloat.Gay

/-- The decade containing the first significant digit, computed exactly. -/
def leading (f : ℕ) (e : ℤ) := Int.log 10 (value f e)

/-- On the minimum exponent the leading grid can be narrower than a binary
    ULP. There are at most nine small significands; evaluate the actual old
    stopping rule and the independent new integer arithmetic on each. -/
theorem tiny_digits (f : ℕ) (hp : 0 < f) (hf : f < 10) :
    oldRaw f (-1074) (leading f (-1074)) = newDecimal f (-1074) := by
  interval_cases f <;> decide +kernel

theorem all_regular_wire (f : ℕ) (e : ℤ) (negative : Bool) (hr : binary64.Regular f e) :
    floatWire negative (oldRaw f e (leading f e)) = floatWire negative (newDecimal f e) := by
  by_cases hf : 10 ≤ f
  · have h := Int.lt_zpow_succ_log_self (b:=10) (by decide) (value f e)
    exact regular_float_wire f e (leading f e) negative hr hf (by exact_mod_cast h)
  · rcases hr.normal_or_min with h|h
    · change 2^52 < f at h
      norm_num at h
      omega
    · change e = -1074 at h
      subst e
      exact congrArg (floatWire negative) (tiny_digits f hr.pos (by omega))

theorem no_regular_witness :
    ¬ ∃ (f : ℕ) (e : ℤ) (negative : Bool), binary64.Regular f e ∧
      floatWire negative (oldRaw f e (leading f e)) ≠ floatWire negative (newDecimal f e) := by
  rintro ⟨f,e,negative,hr,ne⟩
  exact ne (all_regular_wire f e negative hr)

#print axioms no_regular_witness
end MarshalFloat.Gay
