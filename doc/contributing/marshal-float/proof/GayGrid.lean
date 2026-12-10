import GayLoop
import Canonical
import RegularBridge

namespace MarshalFloat.Gay

/-- After the quotient digit, p and p+1 are the grid points straddling the
    exact value. On the regularly spaced binary64 path both margins are m.
    All three integers may have a common factor, as in Gay's scaled bigints. -/
structure Grid (f : ℕ) (e k : ℤ) (s p r m : ℕ) : Prop where
  rem_lt : r < s
  margin_pos : 0 < m
  center : p*s + r = 2*f*m
  scale : (2:ℚ)*m = ulp e * 10^(-k) * s

variable {f s p r m : ℕ} {e k : ℤ}

private theorem spos (g : Grid f e k s p r m) : (0:ℚ) < s := by
  exact_mod_cast (show 0 < s by have := g.rem_lt; omega)

theorem scaled_center (g : Grid f e k s p r m) :
    value f e * 10^(-k) = (p:ℚ) + (r:ℚ)/s := by
  have hz := (spos g).ne'
  have h : (p:ℚ)*s + r = 2*(f:ℚ)*m := by exact_mod_cast g.center
  have v : value f e = (f:ℚ)*ulp e := rfl
  rw [v]
  field_simp [hz]
  linear_combination -h - (f:ℚ)*g.scale

theorem scaled_half (g : Grid f e k s p r m) :
    ulp e * 10^(-k)/2 = (m:ℚ)/s := by
  field_simp [(spos g).ne']
  linarith only [g.scale]

private theorem lower_distance (g : Grid f e k s p r m) :
    |(p:ℚ) - value f e * 10^(-k)| = (r:ℚ)/s := by
  rw [scaled_center g, sub_add_cancel_left, abs_neg, abs_of_nonneg (by positivity)]

private theorem upper_metric (g : Grid f e k s p r m) :
    |((p+1:ℕ):ℚ) - value f e * 10^(-k)| = ((s-r:ℕ):ℚ)/s := by
  have he : ((p+1:ℕ):ℚ) - value f e * 10^(-k) = ((s-r:ℕ):ℚ)/s := by
    rw [scaled_center g, Nat.cast_sub (Nat.le_of_lt g.rem_lt)]
    push_cast
    field_simp [(spos g).ne']
    ring
  rw [he, abs_of_nonneg (by positivity)]

private theorem rational_ok (a m s f : ℕ) (hs : (0:ℚ) < s) :
    (if f%2=0 then (a:ℚ)/s ≤ (m:ℚ)/s else (a:ℚ)/s < (m:ℚ)/s) ↔
      admissible a m (decide (f%2=0)) := by
  by_cases h : f%2=0
  · simp [h, admissible, div_le_div_iff_of_pos_right hs, le_iff_lt_or_eq]
  · simp [h, admissible, div_lt_div_iff_of_pos_right hs]

theorem lower_ok (g : Grid f e k s p r m) :
    Roundtrips f e ((p:ℚ)*10^k) ↔ admissible r m (decide (f%2=0)) := by
  apply (roundtrips_iff_scaled f e k p).trans
  rw [lower_distance g, scaled_half g]
  exact rational_ok _ _ _ _ (spos g)

theorem upper_ok (g : Grid f e k s p r m) :
    Roundtrips f e (((p+1:ℕ):ℚ)*10^k) ↔ admissible (s-r) m (decide (f%2=0)) := by
  apply (roundtrips_iff_scaled f e k (p+1)).trans
  rw [upper_metric g, scaled_half g]
  exact rational_ok _ _ _ _ (spos g)

abbrev upward (p r s : ℕ) : Prop := s < 2*r ∨ (s = 2*r ∧ p%2 = 1)
def nearest (p r s : ℕ) := if upward p r s then p+1 else p
def digitDistance (p r s : ℕ) := if upward p r s then s-r else r

theorem nearest_correct (g : Grid f e k s p r m) :
    CorrectlyRounded f e (nearest p r s) k := by
  have hr := g.rem_lt
  have hd : 2 * digitDistance p r s ≤ s ∧
      (2 * digitDistance p r s = s → nearest p r s % 2 = 0) := by
    unfold digitDistance nearest upward
    split <;> omega
  have hdq : |((nearest p r s : ℕ):ℚ) - value f e * 10^(-k)| =
      (digitDistance p r s:ℚ)/s := by
    by_cases h : upward p r s
    · simpa [digitDistance, nearest, h] using upper_metric g
    · simpa [digitDistance, nearest, h] using lower_distance g
  apply correctly_rounded_of_le_half
  · rw [hdq, div_le_div_iff₀ (spos g) (by norm_num)]
    exact_mod_cast (by omega : digitDistance p r s * 2 ≤ 1*s)
  · rw [hdq]
    intro h
    have he := (div_eq_div_iff (spos g).ne' (by norm_num : (2:ℚ) ≠ 0)).mp h
    apply hd.2
    have he' : digitDistance p r s * 2 = 1*s := by exact_mod_cast he
    omega

/-- When both binary boundaries coincide with the two neighbouring decimal
    candidates, the grid spacing would equal the binary ULP. The binary value
    is then the integer f on that grid, contradicting a midpoint remainder. -/
private theorem not_double_boundary (g : Grid f e k s p r m) :
    ¬(r = m ∧ s-r = m) := by
  rintro ⟨ha,hb⟩
  have hr := g.rem_lt
  have hm := g.margin_pos
  have hs : s = 2*m := by omega
  have h : p*s+r = f*s := by rw [g.center,hs]; ring
  have z := congrArg (fun n => n % s) h
  simp [Nat.add_mod, Nat.mod_eq_of_lt hr] at z
  omega

/-- At the finest admissible grid under consideration, an admissible upper
    coefficient ending in zero would already have worked one digit earlier.
    With that case excluded, the old stopping rule picks the nearest, ties-to-
    even digit. No correctness assumption on its chosen coefficient is used. -/
theorem select_nearest (g : Grid f e k s p r m)
    (fits : admissible (digitDistance p r s) m (decide (f%2=0)))
    (noCarry : p%10 = 9 → ¬admissible (s-r) m (decide (f%2=0))) :
    select r s m m (p%10) (decide (f%2=0)) =
      if upward p r s then .upper else .lower := by
  have hn := not_double_boundary g
  have hr := g.rem_lt
  have hm := g.margin_pos
  have parity : p % 10 % 2 = p % 2 := by omega
  by_cases hu : upward p r s <;> by_cases he : f%2=0 <;>
    simp only [digitDistance, hu, he, ↓reduceIte, decide_true, decide_false, admissible,
      Bool.false_eq_true, and_true, and_false, or_false] at fits noCarry ⊢ <;>
    unfold select <;> unfold upward at hu <;>
    (repeat' split) <;> first | rfl | (exfalso; simp_all only [Bool.false_eq_true,
      and_true, and_false, or_false, not_false_eq_true] <;> try omega)
  all_goals simp_all <;> omega

theorem advance (g : Grid f e k s p r m) :
    Grid f e (k-1) s (10*p + 10*r/s) (10*r%s) (10*m) := by
  have q := Nat.mod_add_div (10*r) s
  refine ⟨Nat.mod_lt _ (by have := g.rem_lt; omega), by have := g.margin_pos; omega, ?_, ?_⟩
  · have step : (10*p+10*r/s)*s+10*r%s = 10*(p*s+r) := by
      rw [Nat.add_mul, Nat.mul_assoc, Nat.mul_comm (10*r/s) s]; omega
    rw [step, g.center]; ring
  · rw [show -(k-1) = -k+1 by omega, zpow_add₀ (by norm_num : (10:ℚ) ≠ 0),
        zpow_one, Nat.cast_mul, Nat.cast_ofNat]
    linear_combination 10*g.scale

end MarshalFloat.Gay
