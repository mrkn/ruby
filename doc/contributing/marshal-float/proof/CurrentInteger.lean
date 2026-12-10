import MasterLoad
import Canonical

namespace MarshalFloat.Gay

/-- At a positive integral binary64 below 2^53 even the widest regular
    rounding cell has radius at most 1/2. -/
theorem integer_ulp {f n : ℕ} {e : ℤ} (hr : binary64.Regular f e)
    (hv : value f e = n) (hn : n < 2^53) : ulp e ≤ 1 := by
  by_cases he : e ≤ 0
  · change (2:ℚ)^e ≤ 1
    simpa using (zpow_le_zpow_right₀ (by norm_num : (1:ℚ) ≤ 2) he)
  rcases hr.normal_or_min with hf|hmin
  · change 2^52 < f at hf
    have hp : (2:ℚ) ≤ 2^e := by
      simpa using (zpow_le_zpow_right₀ (by norm_num : (1:ℚ) ≤ 2) (show (1:ℤ) ≤ e by omega))
    change (f:ℚ)*2^e = n at hv
    have h : f*2 ≤ n := by exact_mod_cast (hv ▸ mul_le_mul_of_nonneg_left hp (Nat.cast_nonneg f))
    omega
  · change e = -1074 at hmin
    omega

theorem normalized_integer {f n : ℕ} {e : ℤ} (hr : binary64.Regular f e)
    (hv : value f e = n) (hn : n < 2^53) :
    reduceDecimal n 0 = newDecimal f e := by
  obtain ⟨d, j, hd⟩ : ∃ d j, newDecimal f e = (d,j) := ⟨_,_,rfl⟩
  obtain ⟨hs,_⟩ := new_canonical f e hr
  rw [hd] at hs ⊢
  change Shortest f e d j at hs
  have hu := integer_ulp hr hv hn
  have hj : 0 ≤ j := by
    by_contra! hj
    obtain ⟨m,hm⟩ := coarserGrid n (j+1) 0 (by omega)
    have hup : 0 < ulp e := by unfold ulp; positivity
    apply hs.2 m
    rw [hm, zpow_zero, mul_one]
    unfold Roundtrips
    rw [hv, sub_self, abs_zero]
    split <;> linarith
  have hex : (d:ℚ)*10^j = ((d * 10^j.toNat : ℕ):ℚ) := by
    push_cast
    rw [← zpow_natCast (10:ℚ), Int.toNat_of_nonneg hj]
  have hdist : |((d * 10^j.toNat : ℕ):ℚ) - n| ≤ ulp e / 2 := by
    have hh := hs.1
    unfold Roundtrips at hh
    rw [hv, hex] at hh
    split at hh <;> first | exact hh | exact hh.le
  obtain ⟨hl,hh⟩ := abs_le.mp hdist
  have h1 : d * 10^j.toNat < n + 1 := by
    exact_mod_cast (show ((d * 10^j.toNat : ℕ):ℚ) < (n:ℚ)+1 by linarith)
  have h2 : n < d * 10^j.toNat + 1 := by
    exact_mod_cast (show (n:ℚ) < ((d * 10^j.toNat : ℕ):ℚ)+1 by linarith)
  have heq : n = d * 10^j.toNat := by omega
  rw [heq, reduced_times d j.toNat 0 (already_reduced hs)]
  simp [Int.toNat_of_nonneg hj]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
/-- All integral asymmetric powers selected by the C guard have precisely
    the same reduced decimal as the old general power algorithm. -/
theorem normalized_integer_power (k : ℕ) (hk : k < 53) :
    reduceDecimal (2^k) 0 = newPower ((k:ℤ)-52) := by
  interval_cases k <;> decide +kernel

#print axioms normalized_integer
#print axioms normalized_integer_power
end MarshalFloat.Gay
