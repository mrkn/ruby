import AllPowers

namespace MarshalFloat.Gay

inductive Writer where | gay | zmij

private def special (s : String) : List UInt8 :=
  [4,8,102,(s.length+5).toUInt8] ++ s.toList.map (fun c => c.toNat.toUInt8)

private def regularBytes (w : Writer) (f : ℕ) (e : ℤ) (neg : Bool) : List UInt8 :=
  match w with
  | .gay => floatWire neg (withInteger f e (oldRaw f e (leading f e)))
  | .zmij => floatWire neg (newDecimal f e)

private def powerBytes (w : Writer) (i : ℕ) (neg : Bool) : List UInt8 :=
  let e := (i:ℤ)-1074
  match w with
  | .gay => floatWire neg (withInteger (2^52) e (oldPower e))
  | .zmij => floatWire neg (newPower e)

private def fromFields (w : Writer) (raw frac : ℕ) (neg : Bool) : List UInt8 :=
  if raw = 2047 then
    if frac = 0 then special (if neg then "-inf" else "inf") else special "nan"
  else if raw = 0 then
    if frac = 0 then special (if neg then "-0" else "0") else regularBytes w frac (-1074) neg
  else if frac = 0 then powerBytes w (raw-1) neg
  else regularBytes w (2^52+frac) ((raw:ℤ)-1075) neg

/-- Standalone Marshal 4.8 Float record for an IEEE binary64 bit pattern.
    The legacy writer uses a mathematically correct first decade. Integer,
    symmetric, asymmetric, and special branches are explicit. -/
def dumpBits (w : Writer) (bits : BitVec 64) : List UInt8 :=
  let n := bits.toNat
  fromFields w (n/2^52 % 2048) (n%2^52) (decide (n ≥ 2^63))

private theorem fields_equal (raw frac : ℕ) (neg : Bool) (hr : raw < 2048) (hf : frac < 2^52) :
    fromFields .gay raw frac neg = fromFields .zmij raw frac neg := by
  unfold fromFields
  by_cases hs : raw=2047
  · simp [hs]
  simp only [hs,↓reduceIte]
  by_cases hz : raw=0
  · simp only [hz, ↓reduceIte]
    by_cases h0 : frac=0
    · simp [h0]
    simp only [h0,↓reduceIte]
    apply withInteger_regular
    refine { pos := by omega, sig_lt := ?_, range := by decide, normal_or_min := Or.inr rfl }
    change frac < 2^53
    omega
  simp only [hz,↓reduceIte]
  by_cases h0 : frac=0
  · simp only [h0,↓reduceIte]
    exact all_power_wire (raw-1) neg (by omega)
  simp only [h0,↓reduceIte]
  apply withInteger_regular
  refine { pos := by omega, sig_lt := ?_, range := ?_, normal_or_min := Or.inl ?_ }
  · change 2^52+frac < 2^53
    omega
  · change -1074 ≤ (raw:ℤ)-1075 ∧ (raw:ℤ)-1075 ≤ 971
    omega
  · change 2^52 < 2^52+frac
    omega

theorem bytes_equal (bits : BitVec 64) : dumpBits .gay bits = dumpBits .zmij bits :=
  fields_equal _ _ _ (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide))

theorem no_byte_witness : ¬∃ bits : BitVec 64, dumpBits .gay bits ≠ dumpBits .zmij bits := by
  rintro ⟨bits,h⟩
  exact h (bytes_equal bits)

example : dumpBits .gay 0x4059000000000000 = [4,8,102,8,49,101,50] := by decide +kernel
example : dumpBits .zmij 0x8000000000000000 = [4,8,102,7,45,48] := by decide +kernel
example : dumpBits .zmij 0xfff0000000000001 = [4,8,102,8,110,97,110] := by decide +kernel

#print axioms no_byte_witness
end MarshalFloat.Gay
