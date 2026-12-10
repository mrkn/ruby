import PairBuffer

namespace MarshalFloat.Gay

def currentRegular (f : ℕ) (e : ℤ) : ℕ × ℤ :=
  let v := value f e
  let n := ⌊v⌋₊
  if v = (n:ℚ) ∧ 0<n ∧ n<2^53 then reduceDecimal n 0 else newDecimal f e

def currentPower (e : ℤ) : ℕ × ℤ :=
  if 0 ≤ e+52 ∧ e+52 < 53 then reduceDecimal (2^(e+52).toNat) 0 else newPower e

theorem regular_span_agrees (f : ℕ) (e : ℤ) (hr : binary64.Regular f e) :
    currentRegular f e = newDecimal f e := by
  unfold currentRegular
  dsimp only
  split
  · next h => exact normalized_integer hr h.1 h.2.2
  · rfl

theorem power_span_agrees (e : ℤ) : currentPower e = newPower e := by
  unfold currentPower
  split
  · next h =>
      have hp := normalized_integer_power (e+52).toNat (by omega)
      simpa only [Int.toNat_of_nonneg h.1, add_sub_cancel_right] using hp
  · rfl

def currentRecord (raw frac : ℕ) (neg : Bool) : List UInt8 :=
  if raw = 2047 then
    if frac = 0 then LoadCheck.specialRecord (if neg then "-inf" else "inf")
    else LoadCheck.specialRecord "nan"
  else if raw = 0 then
    if frac = 0 then LoadCheck.specialRecord (if neg then "-0" else "0")
    else floatWire neg (currentRegular frac (-1074))
  else if frac = 0 then floatWire neg (currentPower (((raw-1:ℕ):ℤ)-1074))
  else floatWire neg (currentRegular (2^52+frac) ((raw:ℤ)-1075))

theorem current_fields (raw frac : ℕ) (neg : Bool) (hr : raw<2048) (hf : frac<2^52) :
    currentRecord raw frac neg = LoadCheck.representedWire raw frac neg := by
  unfold currentRecord LoadCheck.representedWire
  by_cases top : raw=2047
  · simp [top]
  by_cases subn : raw=0
  · by_cases z : frac=0
    · simp [top,subn,z]
    · simp only [top,subn,z,↓reduceIte]
      apply congrArg (floatWire neg)
      apply regular_span_agrees
      exact {pos := by omega, sig_lt := by change frac<2^53; omega,
             range := by decide, normal_or_min := Or.inr rfl}
  · by_cases z : frac=0
    · simp [top,subn,z,power_span_agrees]
    · simp only [top,subn,z,↓reduceIte]
      apply congrArg (floatWire neg)
      apply regular_span_agrees
      exact {pos := by omega, sig_lt := by change 2^52+frac<2^53; omega,
             range := by change -1074≤(raw:ℤ)-1075 ∧ (raw:ℤ)-1075≤971; omega,
             normal_or_min := Or.inl (by change 2^52<2^52+frac; omega)}

theorem all_current_dump_bytes (bits : BitVec 64) :
    dumpBits .gay bits =
      currentRecord (bits.toNat/2^52%2048) (bits.toNat%2^52) (decide (bits.toNat≥2^63)) := by
  rw [LoadCheck.master_record, current_fields _ _ _ (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide))]

#print axioms all_current_dump_bytes
end MarshalFloat.Gay
