import GayHeapRatio

namespace LoadCheck.GayReader

theorem binary_scale (x : ℚ) (hx : 0<x) (k : ℤ) :
    significant 2 52 (x*2^k)=significant 2 52 x*2^k := by
  have nz : (2:ℚ)≠0 := by norm_num
  have kp : 0<(2:ℚ)^k := by positivity
  have xp : 0<x*2^k := mul_pos hx kp
  have le : Int.log 2 x+k≤Int.log 2 (x*2^k) := by
    apply (Int.zpow_le_iff_le_log (by decide) xp).mp
    simp only [Nat.cast_ofNat,zpow_add₀ nz]
    exact mul_le_mul_of_nonneg_right (Int.zpow_log_le_self (by decide : 1<2) hx) kp.le
  have lt : Int.log 2 (x*2^k)<Int.log 2 x+k+1 := by
    apply (Int.lt_zpow_iff_log_lt (by decide) xp).mp
    simp only [Nat.cast_ofNat,show Int.log 2 x+k+1=Int.log 2 x+1+k by omega,zpow_add₀ nz]
    exact mul_lt_mul_of_pos_right (by simpa only [Nat.cast_ofNat,zpow_add₀ nz] using
      (Int.lt_zpow_succ_log_self (by decide : 1<2) x)) kp
  have e : Int.log 2 (x*2^k)-(52:ℤ)=Int.log 2 x-52+k := by omega
  unfold significant
  simp only [Nat.cast_ofNat,e,zpow_add₀ nz]
  rw [mul_div_mul_right _ _ kp.ne',mul_assoc]

set_option exponentiation.threshold 2048 in
/-- A midpoint on the subnormal lattice has an odd numerator over
    2^1075. No short decimal with the bounded exponent has that form. -/
theorem no_subnormal_midpoint (d n : ℕ) (p : ℤ) (hp : -343≤p) :
    (d:ℚ)*10^p ≠ (2*(n:ℚ)+1)*2^(-1075:ℤ) := by
  intro bad
  have e : (d:ℚ)*10^(p+343)*2^(732:ℕ)=(2*n+1)*5^(343:ℕ) := by
    rw [zpow_add₀ (by norm_num : (10:ℚ)≠0),←mul_assoc,bad]
    norm_num
    ring
  have pos : 0≤p+343 := by omega
  have lift : (10:ℚ)^(p+343)=10^(p+343).toNat := by rw [←zpow_natCast,Int.toNat_of_nonneg pos]
  rw [lift] at e
  have ne : d*10^(p+343).toNat*(2:ℕ)^732=(2*n+1)*5^343 := by exact_mod_cast e
  have even : Even (d*10^(p+343).toNat*2^732) :=
    (Even.pow_of_ne_zero (by decide : Even (2:ℕ)) (by decide : 732≠0)).mul_left _
  have odd : Odd ((2*n+1)*5^343) := (show Odd (2*n+1) from ⟨n,by omega⟩).mul ((by decide : Odd (5:ℕ)).pow)
  exact (Nat.not_even_iff_odd.mpr odd) (ne ▸ even)

#print axioms binary_scale
#print axioms no_subnormal_midpoint
end LoadCheck.GayReader
