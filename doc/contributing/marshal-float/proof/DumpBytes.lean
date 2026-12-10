import BufferEnd

namespace MarshalFloat.Target.Current
open Gay

def packedRecord (neg : Bool) (raw frac : ℕ) :=
  let t := sourceTuple raw frac
  let leading := (lanes 17 (coeff t)).reverse.dropWhile (· == 0)
  writeSpan neg ((returnedDigits t).map Nat.digitChar) (t.exp+17-(17-leading.length:ℕ))

theorem packed_record (neg : Bool) (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw≠0 ∨ frac≠0) :
    packedRecord neg raw frac = floatWire neg (targetDecimal raw frac) := by
  obtain ⟨_,_,_,_,digit⟩ := source_tuple _ _ hr hf nz
  dsimp only [packedRecord]
  rw [returned_eq _ digit]; exact general_record neg raw frac hr hf nz

def selectRecord (neg : Bool) (v : ℚ) (general : List UInt8) : List UInt8 :=
  let n := ⌊v⌋₊
  if 1≤v ∧ v<2^53 ∧ v=(n:ℚ) then integerWire neg n else general

private theorem regular_dispatch (neg : Bool) (f : ℕ) (e : ℤ) (reg : binary64.Regular f e) :
    selectRecord neg (value f e) (floatWire neg (newDecimal f e)) = floatWire neg (newDecimal f e) := by
  dsimp only [selectRecord]
  split
  · rename_i h
    let n := ⌊value f e⌋₊
    have eq : value f e = (n:ℚ) := h.2.2
    have pos : 0<n := by exact_mod_cast (show (0:ℚ)<n by linarith only [eq,h.1])
    have bound : n<2^53 := by exact_mod_cast (show (n:ℚ)<(2:ℚ)^53 by linarith only [eq,h.2.1])
    rw [integer_record _ _ pos bound,normalized_integer reg eq bound]
  · rfl

private theorem power_dispatch (neg : Bool) (e : ℤ) :
    selectRecord neg (value (2^52) e) (floatWire neg (newPower e)) = floatWire neg (newPower e) := by
  dsimp only [selectRecord]
  split
  · rename_i h
    let n := ⌊value (2^52) e⌋₊
    have v : value (2^52) e=(2:ℚ)^(e+52) := by
      unfold value; rw [zpow_add₀ (by norm_num : (2:ℚ)≠0)]
      push_cast; ring
    have eq : (2:ℚ)^(e+52)=(n:ℚ) := v.symm.trans h.2.2
    have low : 0≤e+52 := by
      have ha := h.1; rw [v] at ha
      exact (zpow_le_zpow_iff_right₀ (by norm_num : (1:ℚ)<2)).mp (by simpa using ha : (2:ℚ)^(0:ℤ)≤_)
    have hi : e+52<53 := by
      have ha := h.2.1; rw [v] at ha
      exact (zpow_lt_zpow_iff_right₀ (by norm_num : (1:ℚ)<2)).mp (show (2:ℚ)^(e+52)<2^(53:ℤ) from ha)
    let k := (e+52).toNat
    have ki : (k:ℤ)=e+52 := Int.toNat_of_nonneg low
    have repr : n=2^k := by
      have q : (n:ℚ)=(2:ℚ)^k := by rw [←eq,←zpow_natCast,ki]
      exact_mod_cast q
    have hkn : k<53 := by omega
    have bound : n<2^53 := by rw [repr]; exact Nat.pow_lt_pow_right (by decide) hkn
    have nv : 0<n := by rw [repr]; positivity
    rw [integer_record _ _ nv bound,repr,normalized_integer_power k hkn,show (k:ℤ)-52=e by omega]
  · rfl

def adapterRecord (raw frac : ℕ) (neg : Bool) :=
  if raw=2047 then
    if frac=0 then LoadCheck.specialRecord (if neg then "-inf" else "inf")
    else LoadCheck.specialRecord "nan"
  else if raw=0 ∧ frac=0 then LoadCheck.specialRecord (if neg then "-0" else "0")
  else
    let v := if raw=0 then value frac (-1074) else value (2^52+frac) ((raw:ℤ)-1075)
    selectRecord neg v (packedRecord neg raw frac)

attribute [local irreducible] selectRecord packedRecord newDecimal newPower

theorem adapter_fields (raw frac : ℕ) (neg : Bool) (hr : raw<2048) (hf : frac<2^52) :
    adapterRecord raw frac neg = LoadCheck.representedWire raw frac neg := by
  by_cases top : raw=2047
  · simp only [adapterRecord,LoadCheck.representedWire,top,ite_true]
  by_cases zero : raw=0 ∧ frac=0
  · obtain ⟨rfl,rfl⟩ := zero; rfl
  have nz : raw≠0 ∨ frac≠0 := by omega
  simp only [adapterRecord,LoadCheck.representedWire,top,zero,ite_false,packed_record neg raw frac (by omega) hf nz]
  by_cases rn : raw=0
  · have fn : frac≠0 := by omega
    simp only [targetDecimal,rn,fn,ite_true,ite_false]
    apply regular_dispatch
    exact {pos:=by omega, sig_lt:=by change frac<2^53; omega
           range:=by decide, normal_or_min:=Or.inr rfl}
  · by_cases fn : frac=0
    · simp only [targetDecimal,rn,fn,ite_false,ite_true,Nat.add_zero]
      rw [show ((raw-1:ℕ):ℤ)-1074=(raw:ℤ)-1075 by omega]
      exact power_dispatch _ _
    · simp only [targetDecimal,rn,fn,ite_false]
      apply regular_dispatch
      exact {pos:=by positivity, sig_lt:=by change 2^52+frac<2^53; omega
             range:=by change -1074≤(raw:ℤ)-1075 ∧ (raw:ℤ)-1075≤971; omega
             normal_or_min:=Or.inl (by change 2^52<2^52+frac; omega)}

/-- Scalar wire equality for every input word. The new side uses backwards
    base-100 stores or the sixteen actual lanes, mask length and kept digit. -/
theorem all_adapter_bytes (bits : BitVec 64) :
    dumpBits .gay bits = adapterRecord (bits.toNat/2^52%2048) (bits.toNat%2^52) (decide (bits.toNat≥2^63)) := by
  rw [LoadCheck.master_record,adapter_fields _ _ _ (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide))]

#print axioms all_adapter_bytes
end MarshalFloat.Target.Current
