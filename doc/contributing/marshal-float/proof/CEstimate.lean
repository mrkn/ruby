import CEstimateIR
import AllRegular

namespace MarshalFloat.CEstimate
set_option maxRecDepth 16000
set_option maxHeartbeats 1500000

/-- Interval containing the leading one of any finite positive normalized binary64. -/
abbrev base : ℕ := 4503599627370496
abbrev top : ℕ := 9007199254740992

/-- Round an exact dyadic integer in units of 2^-128 to 53 significant
    binary bits, nearest/even. All nonzero quantities on this slice are
    normal: even one fixed-point unit is much larger than 2^-1022. -/
def tick (x : ℤ) : ℤ := ((2:ℕ) ^ (x.natAbs.log2 + 1 - 53) : ℕ)
def rne (x : ℤ) : ℤ :=
  let s := tick x
  let q := x / s
  let r := x % s
  if 2*r < s ∨ (2*r = s ∧ q%2=0) then q*s else (q+1)*s

theorem round_error {x : ℤ} (lo : -512*unit ≤ x) (hi : x ≤ 512*unit) :
    -oneUlp ≤ rne x - x ∧ rne x - x ≤ oneUlp := by
  have hab : (x.natAbs : ℤ) < (2:ℤ)^138 := by
    rw [Int.natCast_natAbs, abs_lt]
    norm_num [unit] at *; omega
  have hnat : x.natAbs < 2^138 := by exact_mod_cast hab
  have hlog : x.natAbs.log2 < 138 := by
    by_cases h : x.natAbs = 0
    · simp [h]
    · exact (Nat.log2_lt h).mpr hnat
  have hp := Nat.pow_le_pow_right (by decide : 0 < 2) (show x.natAbs.log2+1-53 ≤ 85 by omega)
  have hstep : tick x ≤ oneUlp := by
    change ((2^ (x.natAbs.log2+1-53) : ℕ) : ℤ) ≤ (2:ℤ)^85
    exact_mod_cast hp
  have hs : 0 < tick x := by unfold tick; positivity
  have h0 := Int.emod_nonneg x (ne_of_gt hs)
  have h1 := Int.emod_lt_of_pos x hs
  have he := Int.ediv_mul_add_emod x (tick x)
  simp only [rne]
  split
  · omega
  · rw [Int.add_mul, Int.one_mul]; omega

def normalized (i : ℤ) (m : ℕ) : ℕ := if i < -1022 then m / 2097152 * 2097152 else m
def ideal (i m : ℤ) : ℤ := (m-halfway)*slope + intercept + i*logTwo

/-- Both fmuladd sites may contract or round the product separately. The
    binary subtraction m/2^52 - 1.5 is exact (at most 52 significant bits). -/
def evaluation (i : ℤ) (m : ℕ) (fusedA fusedB : Bool) : ℤ :=
  let a := ((normalized i m : ℤ)-halfway)*slope
  let t := rne ((if fusedA then a else rne a) + intercept)
  let c := i*logTwo
  rne ((if fusedB then c else rne c) + t)

theorem normalization_bounds (i : ℤ) (m : ℕ) :
    (m:ℤ) - (if i < -1022 then 2097152 else 0) ≤ normalized i m ∧
    (normalized i m : ℤ) ≤ m := by
  unfold normalized; split <;> omega

theorem evaluation_error (i : ℤ) (m : ℕ) (fa fb : Bool)
    (il : -1074 ≤ i) (iu : i ≤ 1023) (ml : base ≤ m) (mu : m < top) :
    let v := ideal i (normalized i m);
    -error ≤ evaluation i m fa fb - v ∧ evaluation i m fa fb - v ≤ error := by
  obtain ⟨nl,nu⟩ := normalization_bounds i m
  have nl' : (m:ℤ)-2097152 ≤ (normalized i m : ℤ) := by split at nl <;> omega
  let a := ((normalized i m : ℤ)-halfway)*slope
  let c := i*logTwo
  have ba : -unit ≤ a ∧ a ≤ unit := by
    dsimp [a,unit,halfway,slope,base,top] at *; omega
  have bc : -400*unit ≤ c ∧ c ≤ 400*unit := by dsimp [c,unit,logTwo] at *; omega
  have ae := round_error (x:=a) (by dsimp [unit] at *; omega) (by dsimp [unit] at *; omega)
  have ce := round_error (x:=c) (by dsimp [unit] at *; omega) (by dsimp [unit] at *; omega)
  let a' := if fa then a else rne a
  let c' := if fb then c else rne c
  have ha : -oneUlp ≤ a'-a ∧ a'-a ≤ oneUlp := by dsimp only [a']; split <;> omega
  have hc : -oneUlp ≤ c'-c ∧ c'-c ≤ oneUlp := by dsimp only [c']; split <;> omega
  have te := round_error (x:=a'+intercept) (by dsimp [unit,intercept,oneUlp] at *; omega)
                                          (by dsimp [unit,intercept,oneUlp] at *; omega)
  have re := round_error (x:=c'+rne (a'+intercept))
    (by dsimp [unit,intercept,oneUlp] at *; omega) (by dsimp [unit,intercept,oneUlp] at *; omega)
  change -error ≤ rne (c'+rne (a'+intercept))-(a+intercept+c) ∧
         rne (c'+rne (a'+intercept))-(a+intercept+c) ≤ error
  dsimp only [error,oneUlp] at *; omega

def valAt (i : ℤ) (m : ℕ) : ℚ := (m:ℚ)*(2:ℚ)^(i-52)
def lowDec (i : ℤ) : ℤ := i*78913 / 262144
def cut (i : ℤ) : ℕ :=
  min top (max base (⌈(10:ℚ)^(lowDec i+1)/(2:ℚ)^(i-52)⌉).toNat)

/-- Endpoint checks: exact decade of every input in [l,u), plus outward
    bounds on both evaluations of its rounded estimate. -/
def cell (i k : ℤ) (l u : ℕ) : Bool :=
  decide (u ≤ l ∨ ((10:ℚ)^k ≤ valAt i l ∧ valAt i (u-1) < (10:ℚ)^(k+1) ∧
    k*unit ≤ ideal i ((l:ℤ)-(if i < -1022 then 2097152 else 0)) - error ∧
    ideal i (u-1 : ℕ) + error < (k+2)*unit))

def good (i : ℤ) : Bool :=
  cell i (lowDec i) base (cut i) && cell i (lowDec i+1) (cut i) top

theorem cell_sound {i k : ℤ} {l u m : ℕ} (h : cell i k l u = true)
    (hm1 : l ≤ m) (hm2 : m < u) (il : -1074 ≤ i) (iu : i ≤ 1023)
    (ml : base ≤ m) (mu : m < top) (fa fb : Bool) :
    (10:ℚ)^k ≤ valAt i m ∧ valAt i m < (10:ℚ)^(k+1) ∧
    k ≤ evaluation i m fa fb / unit ∧ evaluation i m fa fb / unit ≤ k+1 := by
  simp only [cell,decide_eq_true_eq] at h
  rcases h with h|⟨h0,h1,h2,h3⟩
  · omega
  have hu : m ≤ u-1 := by omega
  have leV : valAt i l ≤ valAt i m := by
    unfold valAt; exact mul_le_mul_of_nonneg_right (by exact_mod_cast hm1) (by positivity)
  have geV : valAt i m ≤ valAt i (u-1) := by
    unfold valAt; exact mul_le_mul_of_nonneg_right (by exact_mod_cast hu) (by positivity)
  refine ⟨h0.trans leV, geV.trans_lt h1, ?_⟩
  have he := evaluation_error i m fa fb il iu ml mu
  obtain ⟨nl,nu⟩ := normalization_bounds i m
  have lz : (l:ℤ) ≤ m := by exact_mod_cast hm1
  have uz : (m:ℤ) ≤ ((u-1 : ℕ):ℤ) := by exact_mod_cast hu
  have bottom : k*unit ≤ evaluation i m fa fb := by
    dsimp only [ideal, slope, halfway, intercept, logTwo] at h2 he; omega
  have hi : evaluation i m fa fb < (k+2)*unit := by
    dsimp only [ideal, slope, halfway, intercept, logTwo] at h3 he; omega
  dsimp only [unit] at *; omega

theorem corrected {i : ℤ} {m : ℕ} (gi : good i = true)
    (il : -1074 ≤ i) (iu : i ≤ 1023) (ml : base ≤ m) (mu : m < top) (fa fb : Bool) :
    let est := evaluation i m fa fb / unit
    (if valAt i m < (10:ℚ)^est then est-1 else est) = Int.log 10 (valAt i m) := by
  simp only [good,Bool.and_eq_true] at gi
  have hv : 0 < valAt i m := by
    have mh : 0 < m := by dsimp [base] at ml; omega
    unfold valAt; positivity
  have finish (k : ℤ) (h : (10:ℚ)^k ≤ valAt i m ∧ valAt i m < (10:ℚ)^(k+1) ∧
      k ≤ evaluation i m fa fb / unit ∧ evaluation i m fa fb / unit ≤ k+1) :
      (if valAt i m < (10:ℚ)^(evaluation i m fa fb / unit)
       then evaluation i m fa fb / unit-1 else evaluation i m fa fb / unit) = Int.log 10 (valAt i m) := by
    rcases h with ⟨hl,hu,e0,e1⟩
    have log0 := (Int.zpow_le_iff_le_log (b:=10) (by decide) hv).mp hl
    have log1 := (Int.lt_zpow_iff_log_lt (b:=10) (by decide) hv).mp hu
    rcases (show evaluation i m fa fb / unit = k ∨ evaluation i m fa fb / unit = k+1 by omega) with a|a
    · rw [a,if_neg (not_lt.mpr hl)]; omega
    · rw [a,if_pos hu]; omega
  by_cases hc : m < cut i
  · exact finish _ (cell_sound gi.1 ml hc il iu ml mu fa fb)
  · exact finish _ (cell_sound gi.2 (by omega) mu il iu ml mu fa fb)
end MarshalFloat.CEstimate
