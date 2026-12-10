import CEstimateAll
import FloatDump

namespace MarshalFloat.CEstimate
open Gay
set_option maxHeartbeats 900000

/-- The leading bit of the full significand, prior to removing trailing zeros. -/
def normalizedM (f : ℕ) := f * 2^(52 - f.log2)
def normalizedI (f : ℕ) (e : ℤ) := e + f.log2

theorem normalized_value (f : ℕ) (e : ℤ) (hf : 0 < f) (hu : f < 2^53) :
    base ≤ normalizedM f ∧ normalizedM f < top ∧
    valAt (normalizedI f e) (normalizedM f) = value f e := by
  have hlog := (Nat.log2_lt hf.ne').mpr hu
  have hlo : 2^f.log2 ≤ f := (Nat.le_log2 hf.ne').mp (le_refl _)
  have hhi : f < 2^(f.log2+1) := (Nat.log2_lt hf.ne').mp (by omega)
  have sum : f.log2 + (52 - f.log2) = 52 := by omega
  have extra : f.log2+1 + (52-f.log2) = 53 := by omega
  have hright : 0 < 2^(52-f.log2) := by positivity
  constructor
  · have h := Nat.mul_le_mul_right (2^(52-f.log2)) hlo
    rwa [← pow_add,sum] at h
  constructor
  · have h := Nat.mul_lt_mul_of_pos_right hhi hright
    rwa [← pow_add,extra] at h
  unfold valAt normalizedM normalizedI value
  push_cast
  rw [mul_assoc,← zpow_natCast (2:ℚ) (52-f.log2),← zpow_add₀ (by decide : (2:ℚ) ≠ 0)]
  congr 2
  omega

def correctedLeading (f : ℕ) (e : ℤ) (fa fb : Bool) : ℤ :=
  let k := castAndDecrement (evaluation (normalizedI f e) (normalizedM f) fa fb)
  if value f e < (10:ℚ)^k then k-1 else k

/-- The exponent-estimate SSA and exact power comparison supply the decade
    used in the FloatDump theorem, for every regular or asymmetric input. -/
theorem leading_equal (f : ℕ) (e : ℤ) (hf : 0 < f) (hu : f < 2^53)
    (hl : -1074 ≤ e) (he : e ≤ 971) (fa fb : Bool) :
    correctedLeading f e fa fb = leading f e := by
  obtain ⟨ml,mu,hv⟩ := normalized_value f e hf hu
  have j := (Nat.log2_lt hf.ne').mpr hu
  have hi : -1074 ≤ normalizedI f e := by unfold normalizedI; omega
  have ht : normalizedI f e ≤ 1023 := by unfold normalizedI; omega
  simpa only [correctedLeading,leading, hv] using
    estimated_decade (normalizedI f e) (normalizedM f) hi ht ml mu fa fb

/-- Even before the exact correction, all powers asked for by Gay's
    initialization lie in the domain of the exhaustively observed table. -/
theorem estimate_range (i : ℤ) (m : ℕ) (il : -1074≤i) (iu : i≤1023)
    (ml : base≤m) (mu : m<top) (fa fb : Bool) :
    -324 ≤ castAndDecrement (evaluation i m fa fb) ∧
    castAndDecrement (evaluation i m fa fb) ≤ 309 := by
  rw [cast_floor]
  have g := all_decades i il iu
  simp only [good,Bool.and_eq_true] at g
  by_cases h : m < cut i
  · obtain ⟨_,_,a,b⟩ := cell_sound g.1 ml h il iu ml mu fa fb
    dsimp only [lowDec] at a b; omega
  · obtain ⟨_,_,a,b⟩ := cell_sound g.2 (by omega) mu il iu ml mu fa fb
    dsimp only [lowDec] at a b; omega

theorem regular_bytes (f : ℕ) (e : ℤ) (neg fa fb : Bool) (h : binary64.Regular f e) :
    floatWire neg (withInteger f e (oldRaw f e (correctedLeading f e fa fb))) =
      floatWire neg (newDecimal f e) := by
  rw [leading_equal _ _ h.pos h.sig_lt h.range.1 h.range.2]
  exact withInteger_regular _ _ _ h
#print axioms leading_equal
#print axioms regular_bytes
end MarshalFloat.CEstimate
