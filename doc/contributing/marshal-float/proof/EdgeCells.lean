import GayReader

namespace LoadCheck

/-- Integer limits used by the independent decimal-cell enumerator. -/
def firstD (a b : ℕ) (even : Bool) := if even then (a+b-1)/b else a/b+1
def lastD (a b : ℕ) (even : Bool) := if even then a/b else (a-1)/b

theorem integer_cell (lo hi b d : ℕ) (even : Bool) (bp : 0<b) (hp : 0<hi) :
    (firstD lo b even≤d ∧ d≤lastD hi b even) ↔
    (if even then lo≤d*b ∧ d*b≤hi else lo<d*b ∧ d*b<hi) := by
  cases even with
  | true =>
    simp only [firstD,lastD,ite_true,Nat.le_div_iff_mul_le bp]
    have eq : (lo+b-1)/b≤d ↔ lo≤d*b := by
      rw [show (lo+b-1)/b≤d ↔ (lo+b-1)/b<d+1 by omega,Nat.div_lt_iff_lt_mul bp,Nat.add_mul]
      simp only [Nat.one_mul]; omega
    rw [eq]
  | false =>
    simp only [firstD,lastD,Bool.false_eq_true,ite_false,Nat.le_div_iff_mul_le bp]
    rw [show lo/b+1≤d ↔ lo/b<d by omega,Nat.div_lt_iff_lt_mul bp]
    omega

/-- The midpoint distance below an exact power of two (apart from
    the least normal) is a quarter of its upper ULP. Both endpoints
    of an odd significand's cell are open. -/
theorem quarter_units (f : ℕ) (e : ℤ) (short : Bool) (r : ℚ) :
    let u : ℚ:=(2:ℚ)^e
    let low := (4*(f:ℚ)-(if short then 1 else 2))*(2:ℚ)^(e-2)
    let high := (4*(f:ℚ)+2)*(2:ℚ)^(e-2)
    (low≤r ∧ r≤high) ↔ ((f:ℚ)*u-(if short then u/4 else u/2)≤r ∧ r≤(f:ℚ)*u+u/2) := by
  dsimp only
  rw [zpow_sub₀ (by norm_num : (2:ℚ)≠0)]
  cases short <;> norm_num <;> constructor <;> rintro ⟨lo,hi⟩ <;> constructor <;> linarith

#print axioms integer_cell
#print axioms quarter_units
end LoadCheck
