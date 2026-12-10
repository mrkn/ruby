import CEstimate
namespace MarshalFloat.CEstimate
set_option maxRecDepth 32000
set_option maxHeartbeats 0

private def block (b : ℕ) := (List.range (min 32 (2098-32*b))).all fun j =>
  good (((32*b+j:ℕ):ℤ)-1074)

private theorem block_checked (b : ℕ) (h : b < 66) : block b = true := by
  interval_cases b <;> decide +kernel

theorem all_decades (i : ℤ) (lo : -1074 ≤ i) (hi : i ≤ 1023) : good i = true := by
  let n := (i+1074).toNat
  let b := n/32
  let j := n%32
  have hb : b<66 := by dsimp [n,b]; omega
  have hj : j < min 32 (2098-32*b) := by dsimp [n,b,j]; omega
  have eq : ((32*b+j:ℕ):ℤ)-1074=i := by dsimp [n,b,j]; omega
  have h := List.all_eq_true.mp (block_checked b hb) j (List.mem_range.mpr hj)
  simpa only [eq] using h

/-- The C cast truncates toward zero. Its comparisons with zero and the
    integer converted back to double implement the mathematical floor. -/
def castAndDecrement (x : ℤ) : ℤ :=
  let t := x.tdiv unit
  if x < 0 ∧ x ≠ t*unit then t-1 else t

theorem cast_floor (x : ℤ) : castAndDecrement x = x/unit := by
  simp only [castAndDecrement,Int.tdiv_eq_ediv,Int.dvd_iff_emod_eq_zero]
  have splitEq := Int.ediv_mul_add_emod x unit
  have hpos := Int.emod_nonneg x (show unit ≠ 0 by decide)
  have hlt := Int.emod_lt_of_pos x (show 0 < unit by decide)
  have signEq : Int.sign unit = 1 := by decide
  simp only [signEq]
  split <;> rename_i hh <;> split <;> dsimp only [unit] at * <;> omega

/-- The decimal exponent after Gay's comparison against the power of ten,
    for every normalized binary exponent and significand, including both
    contracted and separately rounded multiply/add sites. -/
theorem estimated_decade (i : ℤ) (m : ℕ) (il : -1074 ≤ i) (iu : i ≤ 1023)
    (ml : base ≤ m) (mu : m < top) (fa fb : Bool) :
    let est := castAndDecrement (evaluation i m fa fb)
    (if valAt i m < (10:ℚ)^est then est-1 else est) = Int.log 10 (valAt i m) := by
  dsimp only
  rw [cast_floor]
  exact corrected (all_decades i il iu) il iu ml mu fa fb
#print axioms estimated_decade
end MarshalFloat.CEstimate
