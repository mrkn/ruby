import CFinite

namespace MarshalFloat.Target.PadCut

open MarshalFloat.Target

/-- The final four fields at the join in the writer. The 32-bit truncation
    follows a multiply by 0xfffffff6 and an addition in 64 bits. -/
def finish (n : ℕ) (k : ℤ) : Tuple :=
  let q := CProduct.tenth n
  let digit := ((q * 4294967286 % 2^64 + n) % 2^64) % 2^32
  ⟨q, k, digit, decide (digit ≠ 0)⟩

theorem finish_eq (n : ℕ) (k : ℤ) (h : n < 10^17) :
    finish n k = splitDecimal n k := by
  dsimp only [finish]
  rw [CProduct.tenth_exact n (by omega), Nat.mod_add_mod,
    Nat.mod_mod_of_dvd _ (by decide : 2^32 ∣ 2^64)]
  have sum := Nat.mod_add_div n 10
  have eq : n / 10 * 4294967286 + n = n % 10 + n / 10 * 2^32 := by omega
  rw [eq, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt (by omega : n % 10 < 2^32)]
  rfl

/-- 'none' records an exhausted budget on a taken back-edge, failure of the
    signed exponent bound, or the cold assertion after the last multiply. -/
def run : ℕ → ℕ → ℤ → Option Tuple
  | 0, n, k => if n < 10^15 then none else some (finish n k)
  | fuel + 1, n, k =>
    if n < 10^15 then
      let next := n * 10 % 2^64
      if -(2^31 : ℤ) ≤ k - 1 ∧ k - 1 < 2^31 ∧ (next < 10^15 ∨ next ≤ 2^62) then
        run fuel next (k - 1)
      else none
    else some (finish n k)

theorem loop_eq (fuel n : ℕ) (k : ℤ) (hi : n < 10^17)
    (reach : 10^15 ≤ n * 10^fuel) (elo : -(2^31 : ℤ) ≤ k - (fuel : ℤ))
    (ehi : k < 2^31) : run fuel n k = some (pad fuel n k) := by
  induction fuel generalizing n k with
  | zero =>
    have stop : ¬ n < 10^15 := by simpa using (not_lt_of_ge reach)
    simp only [run, pad, ite_eq_right stop, finish_eq _ _ hi]
  | succ fuel ih =>
    by_cases small : n < 10^15
    · have fits : n * 10 < 2^64 := by omega
      have ok : -(2^31 : ℤ) ≤ k - 1 ∧ k - 1 < 2^31 ∧
          (n * 10 < 10^15 ∨ n * 10 ≤ 2^62) := by push_cast at elo; omega
      have reach' : 10^15 ≤ (10*n) * 10^fuel := by
        rw [pow_succ] at reach
        convert reach using 1
        ring
      simp only [run, pad, ite_eq_left small, Nat.mod_eq_of_lt fits, ite_eq_left ok]
      rw [Nat.mul_comm n 10]
      exact ih _ _ (by omega) reach' (by push_cast at elo; omega) (by omega)
    · simp only [run, pad, ite_eq_right small, finish_eq _ _ hi]

/-- Recover the input bounds of the actual loop from the rounded subnormal
    tuple. In particular, zero can never reach its first guard. -/
private theorem input_bounds (f : ℕ) (pos : 0 < f) (hf : f < 2^52) :
    0 < coeff (tuple (params 0) f) ∧ coeff (tuple (params 0) f) < 10^17 := by
  let p := params 0
  have reg : binary64.Regular f (-1074) :=
    { pos := pos, sig_lt := by change f < 2^53; omega, range := by decide, normal_or_min := Or.inr rfl }
  have sub : binary64.Regular f (((0:ℕ):ℤ)-1074) := reg
  have last := kept_digit 0 f (by decide) sub
  have row := row_checked 0 (by decide)
  simp only [cell, decide_eq_true_eq] at row
  have limit : head p (2^53-1)+1 < 10^16 := row.2.2.2.2.2.2.2.2.2.1
  have pref := prefix_bounds p f
  have hi := head_mono p (show f ≤ 2^53-1 by omega)
  have sig : (tuple p f).sig < 10^16 := by omega
  constructor
  · by_cases tiny : f < 10
    · interval_cases f <;> decide +kernel
    · have atTen : 0 < head p 10 := by decide +kernel
      have lo := head_mono p (show 10 ≤ f by omega)
      change 0 < 10*(tuple p f).sig + _
      omega
  · change 10*(tuple p f).sig + (if (tuple p f).keep then (tuple p f).last else 0) < 10^17
    split
    next keep => have h := (last keep).2; change (tuple p f).last < 10 at h; omega
    next => omega

theorem subnormal_run_eq (f : ℕ) (pos : 0 < f) (hf : f < 2^52) :
    let t := tuple (params 0) f
    run 15 (coeff t) t.exp = some (pad 15 (coeff t) t.exp) := by
  dsimp only
  let t := tuple (params 0) f
  have bounds := input_bounds f pos hf
  have exp : t.exp = -324 := by rfl
  apply loop_eq
  · exact bounds.2
  · have h : 0 < coeff t := bounds.1; omega
  · rw [exp]; decide
  · rw [exp]; decide

/-- Starting with the rounded coefficient, the loop terminates and returns
    exactly the digits needed by the writer for every subnormal significand. -/
theorem subnormal_cut (f : ℕ) (pos : 0 < f) (hf : f < 2^52) :
    let t := tuple (params 0) f
    ∃ v, run 15 (coeff t) t.exp = some v ∧ Shape v ∧
      canonical v = Gay.newDecimal f (-1074) :=
  ⟨_, subnormal_run_eq f pos hf, subnormal f pos hf⟩

#print axioms subnormal_cut
end MarshalFloat.Target.PadCut
