import Wire

namespace MarshalFloat.Gay

/-- Exact integer form of the early-exit loop in missing/dtoa.c. Reading the
    next digit with a divisor one tenth as large is equivalent to the C loop
    multiplying its remainder by ten while retaining the original divisor. -/
def integerDigits : ℕ → ℕ → ℕ → ℕ × ℕ
  | 0, v, p => (10*p+v, 0)
  | j+1, v, p =>
    let divisor := 10^(j+1)
    let nextPrefix := 10*p+v/divisor
    if v%divisor = 0 then (nextPrefix,j+1) else integerDigits j (v%divisor) nextPrefix

theorem integer_exact (j v p : ℕ) (hpos : 0 < v) (hv : v < 10^(j+1)) :
    let (c,n) := integerDigits j v p
    c%10 ≠ 0 ∧ c*10^n = p*10^(j+1)+v := by
  induction j generalizing p v with
  | zero =>
    simp only [integerDigits, pow_zero, mul_one, pow_one]
    norm_num at hv
    omega
  | succ j ih =>
    let base := 10^(j+1)
    have hb : 0 < base := by dsimp [base]; positivity
    have he : 10^(j+1+1) = base*10 := by rw [pow_succ]
    have hq : v/base < 10 := (Nat.div_lt_iff_lt_mul hb).mpr (by rw [he,Nat.mul_comm] at hv; exact hv)
    have hdiv : v/base*base + v%base = v := by
      rw [Nat.mul_comm, Nat.add_comm, Nat.mod_add_div]
    have hz : (10*p+v/base)*base+v%base = p*10^(j+1+1)+v := by
      rw [he]
      calc
        _ = p*(base*10)+(v/base*base+v%base) := by ring
        _ = _ := by rw [hdiv]
    by_cases hr : v%base = 0
    · have hnonzero : v/base ≠ 0 := by intro h; simp [h,hr] at hdiv; omega
      have hdigit : (10*p + v/base)%10 = v/base := by
        rw [Nat.add_mod]
        simp [Nat.mod_eq_of_lt hq]
      simp only [integerDigits, ← show base=10^(j+1) from rfl, hr, ↓reduceIte]
      exact ⟨by rw [hdigit]; exact hnonzero, by simpa only [hr, Nat.add_zero] using hz⟩
    · have res := ih (v%base) (10*p+v/base) (by omega) (Nat.mod_lt _ hb)
      simpa only [integerDigits, ← show base=10^(j+1) from rfl, hr, ↓reduceIte, ← hz] using res

theorem small_spacing {f n : ℕ} {e : ℤ} (hr : binary64.Regular f e)
    (hv : value f e = n) (hn : n < 10^15) : ulp e < 1 := by
  rcases hr.normal_or_min with hf|he
  · change 2^52 < f at hf
    by_contra! hu
    have hh := mul_le_mul_of_nonneg_left hu (by positivity : 0 ≤ (f:ℚ))
    change (f:ℚ)*ulp e = n at hv
    rw [mul_one,hv] at hh
    have hl : f ≤ n := by exact_mod_cast hh
    norm_num at hn hf
    omega
  · subst e
    decide +kernel

private theorem exact_grid {f n : ℕ} {e : ℤ} (hr : binary64.Regular f e)
    (hv : value f e = n) (hu : ulp e < 1) :
    reduceDecimal n 0 = newDecimal f e := by
  let s := den e 0
  let m := margin e 0
  have hs : 0 < s := by dsimp [s,den]; positivity
  have hm : 0 < m := by dsimp [m,margin]; positivity
  have hs' : (0:ℚ) < s := by exact_mod_cast hs
  have hscale : (2:ℚ)*m = ulp e * s := by simpa [s,m] using (initial f e 0).scale
  have hbound : (2:ℚ)*m < s := by
    rw [hscale]; simpa using mul_lt_mul_of_pos_right hu hs'
  have hlt : 2*m < s := by exact_mod_cast hbound
  have hcenter : (n:ℚ)*s = 2*(f:ℚ)*m := by
    change (f:ℚ)*ulp e = n at hv
    rw [← hv]; linear_combination -(f:ℚ)*hscale
  have g : Grid f e 0 s n 0 m := by
    refine ⟨hs, hm, ?_, by simpa using hscale⟩
    rw [Nat.add_zero]; exact_mod_cast hcenter
  obtain ⟨sh,rd⟩ := new_canonical f e hr
  have ha := normalized_result g (by simpa using hu) sh rd
  have hsel : select 0 s m m (n%10) (decide (f%2=0)) = .lower := by
    simp [select,show s≠m by omega, hm]
  rw [result_of_run (Emits.lower hsel) hs hm] at ha
  simpa using ha

/-- On the small-integer fast path, the actual retained coefficient (including
    all interior zeros) produces the same bytes as the new regular algorithm. -/
theorem integer_float_wire (f n k : ℕ) (e : ℤ) (sign : Bool) (hr : binary64.Regular f e)
    (hv : value f e = n) (hn : 0 < n) (hdecade : n < 10^(k+1)) (hk : k ≤ 14) :
    let (c,j) := integerDigits k n 0
    floatWire sign (c,(j:ℤ)) = floatWire sign (newDecimal f e) := by
  have hsmall : n < 10^15 := lt_of_lt_of_le hdecade (Nat.pow_le_pow_right (by decide) (by omega))
  have hh := exact_grid hr hv (small_spacing hr hv hsmall)
  have hi := integer_exact k n 0 hn hdecade
  rcases hpair : integerDigits k n 0 with ⟨c,j⟩
  simp only [hpair, zero_mul, zero_add] at hi
  have he := reduced_times c j 0 hi.1
  rw [hi.2, zero_add] at he
  exact congrArg (floatWire sign) (he.symm.trans hh)

/-- The fractional part of a non-integral C quotient is at least 1/divisor
    away from either neighbouring integer. For a divisor ≤ 10^14 this exceeds
    even a full binary64 ULP on [0,10). -/
theorem division_gap (d r : ℕ) (hd : 0 < d) (hmax : d ≤ 10^14) (hr : 0 < r) (hrem : r < d) :
    (1:ℚ) / 2^49 < (r:ℚ)/d ∧ (1:ℚ) / 2^49 < ((d-r:ℕ):ℚ)/d := by
  have hd' : (0:ℚ) < d := by exact_mod_cast hd
  have hwide : (d:ℚ) < 2^49 := by exact_mod_cast (lt_of_le_of_lt hmax (by decide : (10:ℕ)^14 < 2^49))
  have hgap : (1:ℚ)/2^49 < 1/d := (div_lt_div_iff₀ (by positivity) hd').mpr (by linarith)
  constructor <;> apply hgap.trans_le <;> apply (div_le_div_iff_of_pos_right hd').mpr
  · exact_mod_cast hr
  · exact_mod_cast (show 1 ≤ d-r by omega)

#print axioms integer_float_wire
end MarshalFloat.Gay
