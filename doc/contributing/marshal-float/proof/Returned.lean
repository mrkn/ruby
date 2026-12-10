import PublicCases

namespace MarshalFloat.Target.NumericJoin
open CDigits

/-- The entire scalar/vector result of the numeric outline, in its LLVM
    signature. Its only other communication is through the immutable table. -/
structure Registers where
  last : ℕ
  keep : Bool
  extra : Bool
  decade : ℤ
  packed : ℕ → ℕ
  length : ℕ

def registers (t : Tuple) : Registers :=
  ⟨t.last % 2^32, t.keep, decide (10^15≤t.sig), pointExp t,
   fun j => 48 + rawByte t.sig j, lengthIR (laneMask t)⟩

def start (r : Registers) : ℕ := if r.extra then 0 else 1
def count (r : Registers) : ℕ := (if r.keep then 17 else r.length) - start r
def outputByte (r : Registers) (j : ℕ) : ℕ :=
  if start r+j < 16 then r.packed (start r+j) else 48 + r.last % 256

structure Observation where
  negative : Bool
  point : ℤ
  endOffset : ℕ
  bytesWithNul : List ℕ
  deriving DecidableEq

/-- The postcondition of the LLVM memory contracts is indexed here by the
    six actual numeric registers; it has no independent digit variables. -/
def memoryOutput (bits : BitVec 64) (r : Registers) : Observation :=
  ⟨decide (2^63 ≤ bits.toNat),r.decade+1,count r,((List.range (count r)).map (outputByte r))++[0]⟩

def publicRun (bits : BitVec 64) : Option Observation :=
  let m := bits.toNat%2^63
  (writerTuple (m/2^52) (m%2^52)).map (memoryOutput bits ∘ registers)

def decimalOutput (bits : BitVec 64) (d : ℕ×ℤ) : Observation :=
  let chars := (toString d.1).toList
  ⟨decide (2^63 ≤ bits.toNat),(chars.length:ℤ)+d.2,chars.length,chars.map Char.toNat ++ [0]⟩

private theorem start_eq (t : Tuple) : start (registers t) = firstSlot t := by
  simp [start,registers,firstSlot]

private theorem count_eq (t : Tuple) (h : FormatInputs t) :
    count (registers t) = countDigits (canonical t).1 := by
  rw [count,start_eq]
  change (if t.keep then 17 else lengthIR (laneMask t)) - firstSlot t = _
  cases k : t.keep with
  | true => have := h.retained.mp k; simp; omega
  | false => have := h.packedLength k; simp; omega

theorem byte_from_registers (t : Tuple) (h : FormatInputs t) (j : ℕ)
    (hj : j<countDigits (canonical t).1) :
    outputByte (registers t) j = 48+digitAt (canonical t).1 j := by
  simp only [outputByte,start_eq]
  split
  · rename_i inside
    have here : firstSlot t ≤ firstSlot t+j ∧ firstSlot t+j < firstSlot t+countDigits (canonical t).1 := by omega
    simp only [registers,h.packed _ inside,ite_eq_left here,Nat.add_sub_cancel_left]
  · rename_i outside
    have fit := h.count
    have eq : firstSlot t+countDigits (canonical t).1=17 := by omega
    have last : j=countDigits (canonical t).1-1 := by omega
    have kept := h.retained.mpr eq
    have tail := h.tail kept
    have bound := h.digitBound j
    simp only [registers,← last] at tail ⊢
    rw [tail,Nat.mod_eq_of_lt (by omega),Nat.mod_eq_of_lt (by omega)]

/-- Exact preconditions placed on the six independently passed LLVM registers.
    The sixteen lane inequalities also establish the ctlz guard used in the
    register computation. Scientific table words are exhaustive in q. -/
structure Eligible (r : Registers) : Prop where
  beginRange : start r=0 ∨ start r=1
  lengthRange : 1≤count r ∧ start r+count r≤17
  keepClass : r.keep=true ↔ start r+count r=17
  shortened : r.keep=false → r.length=start r+count r
  anyLength : r.length≤16
  exponent : familyCovers (exponentFamily r.decade) r.decade
  lastRange : r.keep=true → 1≤r.last ∧ r.last≤9
  lanes : ∀ p, p<16 →
    (if start r≤p ∧ p<start r+count r then
      (if p=start r ∨ p+1=start r+count r then 49 else 48) ≤ r.packed p ∧ r.packed p≤57
    else r.packed p=48)
  activeLane : ∃ p<16, 48<r.packed p

theorem registers_eligible (t : Tuple) (h : FormatInputs t) : Eligible (registers t) := by
  have total := h.count
  have first := h.start
  have endDigit := h.endpoints
  constructor
  · rw [start_eq]; exact first
  · rw [start_eq,count_eq _ h]; exact total
  · rw [start_eq,count_eq _ h]; exact h.retained
  · rw [start_eq,count_eq _ h]; exact h.packedLength
  · exact h.anyLength
  · exact family_covers _ h.exponent.1 h.exponent.2
  · intro kept
    have tail := h.tail kept
    have bound := h.digitBound (countDigits (canonical t).1-1)
    change 1≤t.last%2^32 ∧ t.last%2^32≤9
    omega
  · intro p hp
    rw [start_eq,count_eq _ h]
    change (if firstSlot t≤p ∧ p<firstSlot t+countDigits (canonical t).1 then
      _ ≤ 48+rawByte t.sig p ∧ 48+rawByte t.sig p≤57 else 48+rawByte t.sig p=48)
    rw [h.packed p hp]
    split
    · rename_i inside
      have b := h.digitBound (p-firstSlot t)
      split
      · rename_i endpoint
        rcases endpoint with left|right
        · have : p-firstSlot t=0 := by omega
          rw [this]
          have := h.digitBound 0
          omega
        · have : p-firstSlot t=countDigits (canonical t).1-1 := by omega
          rw [this]
          have := h.digitBound (countDigits (canonical t).1-1)
          omega
      · omega
    · simp
  · refine ⟨firstSlot t,by omega,?_⟩
    have slot : firstSlot t≤firstSlot t ∧ firstSlot t<firstSlot t+countDigits (canonical t).1 := by omega
    change 48 < 48+rawByte t.sig (firstSlot t)
    rw [h.packed _ (by omega),ite_eq_left slot,Nat.sub_self]; omega

/-- Return value for one concrete bit pattern, from the same magnitude through
    the numeric prefix, the formatter, and the certified public-buffer post. -/
theorem zmij_public_result (bits : BitVec 64)
    (finite : bits.toNat % 2^63 < 2047*2^52) (nz : bits.toNat%2^63 ≠ 0) :
    let m := bits.toNat % 2^63
    publicRun bits = some (decimalOutput bits (targetDecimal (m/2^52) (m%2^52))) := by
  dsimp only
  obtain ⟨t,run,dec,fmt,_,_,_,_,_,pt,len,letters⟩ := public_case bits finite nz
  rw [publicRun,run,Option.map_some,Function.comp_apply,← dec]
  have bytes : (List.range (count (registers t))).map (outputByte (registers t)) =
      (toString (canonical t).1).toList.map Char.toNat := by
    apply List.ext_getElem
    · rw [List.length_map,List.length_map,List.length_range,count_eq t fmt,len]
    · intro j a b
      simp only [List.getElem_map,List.getElem_range]
      have jlen : j < (toString (canonical t).1).toList.length := by simpa using b
      rw [letters j jlen]
      exact byte_from_registers t fmt j (by omega)
  unfold memoryOutput decimalOutput
  rw [bytes,count_eq t fmt,← len,show (registers t).decade = pointExp t from rfl,pt]

#print axioms byte_from_registers
#print axioms registers_eligible
#print axioms zmij_public_result
end MarshalFloat.Target.NumericJoin
