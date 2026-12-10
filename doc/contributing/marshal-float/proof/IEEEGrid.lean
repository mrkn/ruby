import OldSmall

namespace MarshalFloat.IEEEGrid
open CEstimate

/-- Value in units of 2^-128 after round-to-nearest-even. The reference
    predicates are those in the signed, 144-bit IEEE conversion checks. -/
def gridRound (x : ℤ) : ℤ :=
  let s := tick x
  let q := x / s
  let a := x % s
  (if s < 2*a ∨ (s = 2*a ∧ q%2 = 1) then q+1 else q)*s

theorem grid_eq (x : ℤ) : gridRound x = rne x := by
  simp only [gridRound,rne]
  split <;> split <;> first | rfl | omega

theorem grid_multiple (x : ℤ) (p : ℕ) (bound : x.natAbs < 2^53) :
    gridRound (x*2^p) = x*2^p := by
  by_cases zero : x=0
  · subst x; norm_num [gridRound,tick]
  let y : ℤ := x*2^p
  have mag : y.natAbs=x.natAbs*2^p := by simp [y,Int.natAbs_mul]
  have hi : y.natAbs < 2^(53+p) := by
    rw [mag,pow_add]; exact Nat.mul_lt_mul_of_pos_right bound (by positivity)
  have ynz : y.natAbs ≠ 0 := by rw [mag]; simp [zero]
  have lg := (Nat.log2_lt ynz).mpr hi
  let s := y.natAbs.log2+1-53
  have fits : s ≤ p := by dsimp [s]; omega
  have div : tick y ∣ y := by
    change ((2^s : ℕ) : ℤ) ∣ x*2^p
    push_cast
    exact dvd_mul_of_dvd_right (pow_dvd_pow 2 fits) x
  have rem : y % tick y = 0 := Int.emod_eq_zero_of_dvd div
  have pos : 0 < tick y := by unfold tick; positivity
  have back := Int.ediv_mul_add_emod y (tick y)
  change gridRound y = y
  simp only [gridRound,rem,Int.mul_zero,not_lt_of_ge pos.le,ne_of_gt pos,false_and,or_self,ite_false]
  omega

def ma (fused : Bool) (x y z : ℤ) : ℤ :=
  let product := x*y/unit
  gridRound ((if fused then product else gridRound product) + z)

end MarshalFloat.IEEEGrid
