import Decode

namespace LoadCheck.ASCII
open MarshalFloat Gay Target

inductive FloatResult where
  | number (binary64 : ℕ)
  | nan
  deriving DecidableEq

def signWord (neg : Bool) (m : ℕ) := (if neg then 2^63 else 0)+m

/-- The common framing layer has extracted the float payload. Special
    strings use the Marshal literals; all other records use the decimal
    scanner and numerical reader. -/
def loadBytes (wire : List UInt8) : FloatResult :=
  let body := (wire.drop 4).map UInt8.toNat
  if body=[110,97,110] then .nan
  else if body=[105,110,102] then .number (2047*2^52)
  else if body=[45,105,110,102] then .number (2^63+2047*2^52)
  else
    let (neg,rest) := sign (body++[0])
    let (d,p,_) := scan rest
    .number (signWord neg (if d=0 then 0 else fastRead d p))

theorem number_not_special (neg : Bool) (s : Fields) (ok : digits s.whole) (nn : s.whole≠[]) :
    let b := signedBody neg s
    b≠[110,97,110] ∧ b≠[105,110,102] ∧ b≠[45,105,110,102] := by
  have layout : ∃ d ds, d<10 ∧ s.whole=d::ds := by
    cases h : s.whole with
    | nil => contradiction
    | cons d ds => exact ⟨_,_,ok d (by simp [h]),rfl⟩
  obtain ⟨d,ds,small,h⟩ := layout
  have a : d+48≠110 := by omega
  have b : d+48≠105 := by omega
  have c : d+48≠45 := by omega
  cases neg <;> simp [signedBody,payload,ascii,h,a,b,c]

private theorem number_record (neg : Bool) (d : ℕ) (p : ℤ) (hp : d≠0) :
    loadBytes (floatWire neg (d,p)) = .number (signWord neg (fastRead d p)) := by
  obtain ⟨ok,nn,_,_⟩ := decimal_digits d
  obtain ⟨a,_,nz⟩ := layout_digits _ p ok nn
  obtain ⟨n,i,mi⟩ := number_not_special neg _ a nz
  unfold loadBytes
  rw [emitted,ite_eq_right n,ite_eq_right i,ite_eq_right mi]
  unfold signedBody
  simp only [List.append_assoc,sign_layout (decDigits d) p neg [0] ok nn,inverse_layout,hp,ite_false]

theorem result_fields (raw frac : ℕ) (neg : Bool) (hr : raw<2048) (hf : frac<2^52) :
    loadBytes (representedWire raw frac neg) =
      if raw=2047 ∧ frac≠0 then .nan else .number (signWord neg (raw*2^52+frac)) := by
  by_cases top : raw=2047
  · subst raw; by_cases special : frac=0
    · subst frac; cases neg <;> decide +kernel
    · simp [representedWire,special]; rfl
  by_cases zero : raw=0 ∧ frac=0
  · obtain ⟨rfl,rfl⟩:=zero; cases neg <;> decide +kernel
  have nonzero : raw≠0 ∨ frac≠0 := by omega
  have pair : representedWire raw frac neg = floatWire neg (targetDecimal raw frac) := by
    by_cases rz : raw=0
    · have fz : frac≠0 := by omega
      simp [representedWire,targetDecimal,top,rz,fz]
    · have e : ((raw-1:ℕ):ℤ)-1074=(raw:ℤ)-1075 := by omega
      by_cases fz : frac=0 <;> simp [representedWire,targetDecimal,top,rz,e,fz]
  obtain ⟨eq,hp,_,_⟩ := Current.source_tuple raw frac (by omega) hf nonzero
  have dpos : (targetDecimal raw frac).1≠0 := by
    rw [←eq]; exact (Current.reduced_pos _ _ hp).ne'
  rw [pair,number_record _ _ _ dpos]
  simp only [top,false_and,ite_false]
  exact congrArg (fun m=>FloatResult.number (signWord neg m)) (read_master_finite _ _ (by omega) hf nonzero)

/-- A single top-level new reader model on the bytes emitted by the base.
    Every word apart from NaNs is observed bit for bit. -/
theorem all_words (bits : BitVec 64) :
    loadBytes (dumpBits .gay bits) =
      if bits.toNat/2^52%2048=2047 ∧ bits.toNat%2^52≠0 then .nan else .number bits.toNat := by
  rw [master_record,result_fields _ _ _ (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide))]
  have hb := bits.isLt
  unfold signWord; split
  · rfl
  · congr 1; split <;> simp_all only [decide_eq_true_eq] <;> omega

#print axioms all_words
end LoadCheck.ASCII
