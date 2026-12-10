import GayMatch

namespace MarshalFloat.Gay

/-- Executable version of Gay's multiprecision loop. The guard only defines
    the function on invalid input states. On a continuing run m ≤ r < s. -/
def digits (s p r lo hi : ℕ) (even : Bool) : ℕ × ℕ :=
  match select r s lo hi (p%10) even with
  | .lower => (p,0)
  | .upper => (p+1,0)
  | .nextDigit =>
    if h : 0 < lo ∧ lo < s then
      let (c,n) := digits s (10*p + 10*r/s) (10*r%s) (10*lo) (10*hi) even
      (c,n+1)
    else (p,0)
termination_by s-lo
decreasing_by omega

theorem result_of_run {s p r lo hi c n : ℕ} {even : Bool}
    (em : Emits s even p r lo hi c n) :
    r < s → 0 < lo → digits s p r lo hi even = (c,n) := by
  induction em with
  | lower h => intro _ _; rw [digits,h]
  | upper h => intro _ _; rw [digits,h]
  | @next p r lo hi c n hs _ ih =>
    intro hr hl
    have ha := stop_is_sound r s lo hi (p%10) even
    rw [hs] at ha
    have hx : ¬admissible r lo even := ha.1
    have hm : lo < s := by
      by_contra! h
      exact hx (Or.inl (by omega))
    rw [digits, hs, dif_pos ⟨hl,hm⟩, ih (Nat.mod_lt _ (by omega)) (by omega)]

theorem reduced_times (d n : ℕ) (k : ℤ) (h : d%10 ≠ 0) :
    reduceDecimal (d*10^n) k = (d, k+(n:ℤ)) := by
  induction n generalizing k with
  | zero =>
    simp only [pow_zero, Nat.mul_one, Nat.cast_zero, add_zero]
    rw [reduceDecimal]; simp [h]
  | succ n ih =>
    have hpos : 0 < d*10^n := Nat.mul_pos (by omega) (by positivity)
    rw [pow_succ, ← Nat.mul_assoc, reduceDecimal]
    simp only [Nat.mul_mod_left, and_true, Nat.mul_pos_iff_of_pos_right (by decide : 0 < 10),
      hpos, ↓reduceIte, Nat.mul_div_cancel (d*10^n) (by decide : 0 < 10), ih]
    congr 1
    push_cast
    omega

theorem already_reduced {f d : ℕ} {e j : ℤ} (sh : Shortest f e d j) :
    d%10 ≠ 0 := by
  intro hd
  have h : d/10*10 = d := by omega
  have hq : ((d/10:ℕ):ℚ)*10^(j+1) = (d:ℚ)*10^j := by
    rw [← h] at ⊢
    simp only [Nat.mul_div_cancel _ (by decide : 0 < 10), Nat.cast_mul, Nat.cast_ofNat,
      zpow_add₀ (by norm_num : (10:ℚ) ≠ 0), zpow_one]
    ring
  exact sh.2 (d/10) (hq ▸ sh.1)

/-- The normalized coefficient and decimal exponent returned by the old loop
    equal those of the canonical result at *any* initial grid wider than one
    binary ULP. This includes a carry past the leading scientific digit. -/
theorem normalized_result {f s p r m d : ℕ} {e k j : ℤ} (g : Grid f e k s p r m)
    (hc : ulp e < (10:ℚ)^k) (sh : Shortest f e d j) (rd : CorrectlyRounded f e d j) :
    let (a,n) := digits s p r m m (decide (f%2=0))
    reduceDecimal a (k-(n:ℤ)) = (d,j) := by
  have hr := already_reduced sh
  by_cases hj : j ≤ k
  · let n := (k-j).toNat
    have hk : j+(n:ℤ) = k := by dsimp [n]; omega
    have gg : Grid f e (j+(n:ℤ)) s p r m := hk ▸ g
    have hem := scan_above n gg sh rd
    rw [result_of_run hem g.rem_lt g.margin_pos]
    have he : k-(n:ℤ) = j := by omega
    simp only [he]
    simpa using reduced_times d 0 j hr
  · let n := (j-k).toNat
    have hk : k+(n:ℤ) = j := by dsimp [n]; omega
    have hv : Roundtrips f e ((d:ℚ)*10^(k+n)) := hk ▸ sh.1
    have hem := scan_below g n hc hv
    rw [result_of_run hem g.rem_lt g.margin_pos]
    simpa only [Nat.cast_zero, sub_zero, reduced_times d n k hr, hk]

/-- Exact common-denominator initialization for x / 10^k and half-ULP / 10^k.
    Unlike the C work arrays this choice does not cancel common factors. -/
def margin (e k : ℤ) : ℕ := 2^e.toNat * 10^(-k).toNat
def den (e k : ℤ) : ℕ := 2 * (2^(-e).toNat * 10^k.toNat)

private theorem split_power (b : ℚ) (hb : b≠0) (i : ℤ) :
    b^i * b^(-i).toNat = b^i.toNat := by
  rw [← zpow_natCast b (-i).toNat, ← zpow_add₀ hb, ← zpow_natCast b i.toNat]
  congr 1
  omega

theorem initial (f : ℕ) (e k : ℤ) :
    let s := den e k
    let m := margin e k
    let a := 2*f*m
    Grid f e k s (a/s) (a%s) m := by
  intro s m a
  have hs : 0 < s := by dsimp [s,den]; positivity
  refine ⟨Nat.mod_lt _ hs, by dsimp [m,margin]; positivity, ?_, ?_⟩
  · change a/s*s+a%s = a
    rw [Nat.mul_comm, Nat.add_comm, Nat.mod_add_div]
  · dsimp only [s,m,den,margin,ulp]
    push_cast
    have h2 := split_power 2 (by norm_num) e
    have h10 := split_power 10 (by norm_num) (-k)
    rw [neg_neg] at h10
    rw [← h2, ← h10]
    ring

def oldDecimal (f : ℕ) (e k : ℤ) : ℕ × ℤ :=
  let s := den e k
  let m := margin e k
  let a := 2*f*m
  let (c,n) := digits s (a/s) (a%s) m m (decide (f%2=0))
  reduceDecimal c (k-(n:ℤ))

def newDecimal (f : ℕ) (e : ℤ) : ℕ × ℤ :=
  let (d,k) := regularC f (Zmij.p10 e) (Zmij.exponentShift e - 3) (binary64.decimalExponent e)
  reduceDecimal d k

theorem new_canonical (f : ℕ) (e : ℤ) (hr : binary64.Regular f e) :
    Shortest f e (newDecimal f e).1 (newDecimal f e).2 ∧
    CorrectlyRounded f e (newDecimal f e).1 (newDecimal f e).2 := by
  have hn := regular_correct f e hr
  generalize hraw : regularC f (Zmij.p10 e) (Zmij.exponentShift e - 3)
      (binary64.decimalExponent e) = raw at hn
  obtain ⟨a,b⟩ := raw
  change Shortest f e (reduceDecimal a b).1 (reduceDecimal a b).2 ∧
    CorrectlyRounded f e (reduceDecimal a b).1 (reduceDecimal a b).2 at hn
  unfold newDecimal
  rw [hraw]
  exact hn

/-- This equality compares two algorithms on the same binary input. The old
    digits are computed independently; no postcondition on oldDecimal is a premise. -/
theorem regular_digits_equal (f : ℕ) (e k : ℤ) (hr : binary64.Regular f e)
    (hk : ulp e < (10:ℚ)^k) : oldDecimal f e k = newDecimal f e := by
  obtain ⟨sh,rd⟩ := new_canonical f e hr
  exact normalized_result (initial f e k) hk sh rd

/-- Gay estimates the leading decimal exponent in C. Every normalized initial
    decade has the required width for a significand of ten or greater. -/
theorem leading_wider {f : ℕ} {e k : ℤ} (hf : 10 ≤ f) (h : value f e < (10:ℚ)^(k+1)) :
    ulp e < (10:ℚ)^k := by
  have hf' : (10:ℚ) ≤ f := by exact_mod_cast hf
  have hh := mul_le_mul_of_nonneg_right hf' (by dsimp [ulp]; positivity : 0 ≤ ulp e)
  change (f:ℚ)*ulp e < (10:ℚ)^(k+1) at h
  rw [zpow_add₀ (by norm_num : (10:ℚ) ≠ 0), zpow_one] at h
  linarith

/-- A single coarser grid covers all regular binary64 magnitudes, including
    the tiny subnormals. Leading zero iterations do not change a decimal. -/
theorem coarse310 {e : ℤ} (he : e ≤ 971) : ulp e < (10:ℚ)^(310:ℤ) := by
  have h : (2:ℚ)^e ≤ (2:ℚ)^(971:ℤ) := zpow_le_zpow_right₀ (by norm_num) he
  exact h.trans_lt (by decide +kernel)

end MarshalFloat.Gay
