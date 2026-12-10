import LegacyWire
import OldFast
import Mathlib.Data.Int.Log

namespace LoadCheck

/-- Round a positive rational to n+1 significant digits in the chosen
    radix. Exponents are unrestricted in this numerical operation. -/
noncomputable def significant (base n : ℕ) (x : ℚ) : ℚ :=
  let step : ℚ:=(base:ℚ)^(Int.log base x-(n:ℤ))
  (GayReader.nearestNat (x/step):ℚ)*step

theorem significant_error (base n : ℕ) (b : 1<base) (x : ℚ) (pos : 0<x) :
    |significant base n x-x| ≤ x/(2*(base:ℚ)^n) := by
  let step : ℚ:=(base:ℚ)^(Int.log base x-(n:ℤ))
  have bp : (0:ℚ)<base := by exact_mod_cast (by omega : 0<base)
  have sp : 0<step := by dsimp [step]; positivity
  have decade := Int.zpow_log_le_self b pos
  have product : (base:ℚ)^n*step=(base:ℚ)^(Int.log base x) := by
    dsimp [step]; rw [←zpow_natCast (base:ℚ) n,←zpow_add₀ bp.ne']; congr 1; omega
  let m := GayReader.nearestNat (x/step)
  have rounded : nearestCell (x/step) m := GayReader.nearest_nat _ (div_pos pos sp).le
  have om : x/step*step=x := div_mul_cancel₀ _ sp.ne'
  change |(m:ℚ)*step-x|≤_
  have err : |(m:ℚ)*step-x|≤step/2 := by
    calc |(m:ℚ)*step-x| = |(m:ℚ)*step-(x/step)*step| :=
           congrArg (fun z : ℚ=>|(m:ℚ)*step-z|) om.symm
         _ = |x/step-m| * step := by rw [←sub_mul,abs_mul,abs_of_pos sp,abs_sub_comm]
         _ ≤ (1/2)*step := mul_le_mul_of_nonneg_right rounded.1 sp.le
         _ = step/2 := by ring
  apply err.trans
  apply (le_div_iff₀ (by positivity)).mpr
  calc step/2*(2*(base:ℚ)^n)=(base:ℚ)^n*step := by ring
       _ ≤ x := product.trans_le decade

theorem rn_relative (x : ℚ) (pos : 0<x) :
    1-GayReader.eps ≤ significant 2 52 x / x ∧
      significant 2 52 x / x ≤ 1+GayReader.eps := by
  obtain ⟨lo,hi⟩:=abs_le.mp (significant_error 2 52 (by decide) x pos)
  constructor
  · apply (le_div_iff₀ pos).mpr; norm_num [GayReader.eps] at lo ⊢; linarith
  · apply (div_le_iff₀ pos).mpr; norm_num [GayReader.eps] at hi ⊢; linarith

/-- The condition on an external libc states the value its %g spelling
    represents. The decimal RNE calculation, binade boundary, suffix
    and restoration of the original value are conclusions in this model. -/
theorem Legacy.standard_print (s : Legacy.Printed) (raw frac : ℕ) (neg : Bool)
    (ok : Legacy.appropriate s) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0)
    (digits : Legacy.textDigits s<10^17)
    (printed : (Legacy.textDigits s:ℚ)*10^(Legacy.textScale s) =
      significant 10 16 (value (if raw=0 then frac else 2^52+frac)
        (if raw=0 then -1074 else (raw:ℤ)-1075))) :
    let f := if raw=0 then frac else 2^52+frac
    let e : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
    Legacy.loadLegacy (Legacy.prefixText s neg++Legacy.saveTail (Legacy.normalized f))=(neg,value f e) := by
  apply Legacy.genuine_legacy s raw frac neg ok hr hf nz
  refine ⟨digits,?_⟩
  rw [printed]
  apply significant_error 10 16 (by decide)
  unfold value; split <;> rename_i h
  · have f : 0<frac := by omega
    positivity
  · positivity

#print axioms rn_relative
#print axioms Legacy.standard_print
end LoadCheck
