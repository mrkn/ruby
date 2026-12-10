import CPowerData
import AllRegular
namespace MarshalFloat.CPowers

private def block (b : ℕ) := (List.range (min 16 (326-16*b))).all fun j =>
  decide (observed[16*b+j]? = some (5^(16*b+j)))

private theorem checked (b : ℕ) (h : b<21) : block b = true := by
  interval_cases b <;> decide +kernel

/-- Exhaustive over the power-of-five inputs from this binary64 estimate.
    The data are the actual limb arrays, checked for canonical length by
    the C driver and observed with empty and populated sequential caches. -/
theorem all_observed (k : ℕ) (hk : k ≤ 325) : observed[k]? = some (5^k) := by
  let b := k/16
  let j := k%16
  have hb : b < 21 := by dsimp [b]; omega
  have hj : j < min 16 (326-16*b) := by dsimp [b,j]; omega
  have hh := List.all_eq_true.mp (checked b hb) j (List.mem_range.mpr hj)
  have eq : 16*b+j=k := by dsimp [b,j]; omega
  exact of_decide_eq_true (by simpa only [eq] using hh)
#print axioms all_observed
end MarshalFloat.CPowers
