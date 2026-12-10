import NumericJoin
import CDigits

namespace MarshalFloat.Target.NumericJoin
open MarshalFloat.CDigits

/-- Slot zero is padding when the packed coefficient has only fifteen digits. -/
def firstSlot (t : Tuple) : ℕ := if 10^15 ≤ t.sig then 0 else 1
def countDigits (d : ℕ) : ℕ := Nat.log 10 d + 1
def digitAt (d i : ℕ) : ℕ := d / 10^(Nat.log 10 d - i) % 10

private theorem lengths (t : Tuple) (h : Shape t) :
    (firstSlot t = 0 ∨ firstSlot t = 1) ∧
    (t.keep = true → firstSlot t + countDigits (canonical t).1 = 17) ∧
    (t.keep = false → ∃ z, t.sig = (canonical t).1 * 10^z ∧
        firstSlot t + countDigits (canonical t).1 + z = 16) := by
  have d := layout_digits t h
  have p := printer_point t h
  unfold pointExp at p
  constructor
  · unfold firstSlot; split <;> simp
  constructor
  · intro keep
    have ex := (d.2.2.2.1 keep).2.1
    unfold countDigits firstSlot
    split <;> rename_i flag <;> simp only [flag, ite_true, ite_false] at p <;> omega
  · intro keep
    obtain ⟨z,factor,ex⟩ := d.2.2.2.2 keep
    refine ⟨z,factor,?_⟩
    unfold countDigits firstSlot
    split <;> rename_i flag <;> simp only [flag, ite_true, ite_false] at p <;> omega

private theorem zero_padding (d z k : ℕ) (hk : k<z) :
    (d*10^z)/10^k%10 = 0 := by
  have eq : z=(z-k-1+1)+k := by omega
  nth_rw 1 [eq]
  rw [pow_add, ←Nat.mul_assoc, Nat.mul_div_cancel _ (by positivity), pow_succ]
  simp [←Nat.mul_assoc]

/-- Each of the sixteen SIMD bytes is a canonical digit or ASCII zero after adding 48. -/
theorem packed_digits (t : Tuple) (h : Shape t) (j : ℕ) (hj : j<16) :
    let d := (canonical t).1
    rawByte t.sig j = if firstSlot t ≤ j ∧ j < firstSlot t + countDigits d
      then digitAt d (j-firstSlot t) else 0 := by
  dsimp only
  rw [byte_eq _ _ h.2.1 hj]
  have sizes := lengths t h
  have dec := layout_digits t h
  by_cases lead : j < firstSlot t
  · have small : ¬10^15 ≤ t.sig := by
      intro big; simp only [firstSlot,ite_eq_left big,Nat.not_lt_zero] at lead
    have jz : j=0 := by simp only [firstSlot,ite_eq_right small] at lead; omega
    rw [ite_eq_right (by omega),jz,Nat.sub_zero,Nat.div_eq_of_lt (Nat.lt_of_not_ge small)]
  · have start : firstSlot t ≤ j := by omega
    cases keep : t.keep with
    | true =>
      have len := sizes.2.1 keep
      obtain ⟨coeffEq,_,_,tail⟩ := dec.2.2.2.1 keep
      have leadingCoeff : (canonical t).1 / 10 = t.sig := by rw [coeffEq]; omega
      have slot : j < firstSlot t + countDigits (canonical t).1 := by omega
      rw [ite_eq_left ⟨start,slot⟩]
      have exp : Nat.log 10 (canonical t).1 - (j-firstSlot t) = 1+(15-j) := by
        unfold countDigits at len; omega
      rw [digitAt,exp,pow_add,Nat.pow_one,←Nat.div_div_eq_div_mul,leadingCoeff]
    | false =>
      obtain ⟨z,factor,total⟩ := sizes.2.2 keep
      by_cases slot : j < firstSlot t + countDigits (canonical t).1
      · rw [ite_eq_left ⟨start,slot⟩,factor,digitAt]
        have exp : 15-j = z+(Nat.log 10 (canonical t).1-(j-firstSlot t)) := by
          unfold countDigits at *; omega
        rw [exp,padded_digit]
      · rw [ite_eq_right (by simp [slot]),factor]
        apply zero_padding
        omega

private theorem end_digits (d : ℕ) (pos : 0<d) (units : d%10≠0) :
    0<digitAt d 0 ∧ 0<digitAt d (countDigits d-1) := by
  have pw : 0 < (10:ℕ)^Nat.log 10 d := by positivity
  have lo := Nat.pow_log_le_self 10 pos.ne'
  have hi := Nat.lt_pow_succ_log_self (by decide : 1<10) d
  rw [pow_succ, Nat.mul_comm] at hi
  have quot := (Nat.div_lt_iff_lt_mul pw).mpr hi
  have nonzero := (Nat.le_div_iff_mul_le pw).mpr (show 1*10^Nat.log 10 d ≤ d by simpa)
  simp only [digitAt,countDigits,Nat.sub_zero,Nat.add_one_sub_one,Nat.sub_self,pow_zero,
    Nat.div_one,Nat.mod_eq_of_lt quot]
  omega

private def upto (mask k : ℕ) :=
  ((List.range k).filter (fun i => mask.testBit i)).foldl (fun _ i => i+1) 0

private theorem upto_succ (mask k : ℕ) :
    upto mask (k+1) = if mask.testBit k then k+1 else upto mask k := by
  cases eq : mask.testBit k <;> simp [upto,List.range_succ,List.filter_append,eq]

private theorem upto_stop (mask stop bound : ℕ) (positive : 0<stop) (fits : stop≤bound)
    (last : mask.testBit (stop-1) = true)
    (zeros : ∀ i, stop≤i → i<bound → mask.testBit i = false) : upto mask bound = stop := by
  induction bound with
  | zero => omega
  | succ bound ih =>
    rw [upto_succ]
    by_cases here : stop=bound+1
    · subst stop; rw [Nat.add_one_sub_one] at last; simp only [last,ite_true]
    · rw [ite_eq_right (by simp [zeros bound (by omega) (by omega)])]
      exact ih (by omega) (fun i lo hi => zeros i lo (by omega))

private def maskFrom (f : ℕ → Bool) : ℕ → ℕ
  | 0 => 0
  | k+1 => 2 * maskFrom (fun i => f (i+1)) k + if f 0 then 1 else 0

private theorem mask_bits (k : ℕ) (f : ℕ → Bool) :
    maskFrom f k < 2^k ∧ ∀ i, i<k → (maskFrom f k).testBit i = f i := by
  induction k generalizing f with
  | zero => simp [maskFrom]
  | succ k ih =>
    obtain ⟨lt,bit⟩ := ih (fun i => f (i+1))
    constructor
    · simp only [maskFrom,pow_succ]
      split <;> omega
    · intro i hi
      cases i with
      | zero => cases eq : f 0 <;> simp [maskFrom,eq,Nat.add_mod]
      | succ i =>
        simp only [maskFrom,Nat.testBit_succ]
        have half (a : ℕ) : (2*a+(if f 0 then 1 else 0))/2=a := by split <;> omega
        rw [half]; exact bit i (by omega)

def laneMask (t : Tuple) := maskFrom (fun j => decide (rawByte t.sig j ≠ 0)) 16

/-- The producer satisfies the digit, count, keep-bit and signed-exponent
    inputs of the actual formatter's 33 layout families. -/
structure FormatInputs (t : Tuple) : Prop where
  start : firstSlot t = 0 ∨ firstSlot t = 1
  count : 1 ≤ countDigits (canonical t).1 ∧ firstSlot t + countDigits (canonical t).1 ≤ 17
  retained : t.keep = true ↔ firstSlot t + countDigits (canonical t).1 = 17
  tail : t.keep = true → t.last = digitAt (canonical t).1 (countDigits (canonical t).1-1)
  packed : ∀ j, j<16 → rawByte t.sig j =
    if firstSlot t ≤ j ∧ j < firstSlot t + countDigits (canonical t).1
      then digitAt (canonical t).1 (j-firstSlot t) else 0
  packedLength : t.keep = false → lengthIR (laneMask t) = firstSlot t + countDigits (canonical t).1
  anyLength : lengthIR (laneMask t) ≤ 16
  endpoints : 0<digitAt (canonical t).1 0 ∧ 0<digitAt (canonical t).1 (countDigits (canonical t).1-1)
  digitBound : ∀ j, digitAt (canonical t).1 j < 10
  exponent : -324 ≤ pointExp t ∧ pointExp t ≤ 308
  point : pointExp t+1 = (countDigits (canonical t).1:ℤ)+(canonical t).2

theorem format_inputs (t : Tuple) (h : Shape t) : FormatInputs t := by
  have s := lengths t h
  have d := layout_digits t h
  have ends := end_digits _ d.1 d.2.1
  have bits := mask_bits 16 (fun j => decide (rawByte t.sig j ≠ 0))
  change laneMask t < 2^16 ∧ _ at bits
  have countPos : 0<countDigits (canonical t).1 := Nat.zero_lt_succ _
  have short (off : t.keep=false) : firstSlot t+countDigits (canonical t).1 ≤ 16 := by
    obtain ⟨_,_,eq⟩ := s.2.2 off; omega
  refine ⟨s.1,⟨countPos,?_⟩,⟨s.2.1,?_⟩,?_,packed_digits t h,?_,?_,ends,
    fun j => Nat.mod_lt _ (by decide), h.2.2.2,?_⟩
  · cases eq : t.keep
    · exact (short eq).trans (by decide)
    · exact (s.2.1 eq).le
  · intro full
    cases eq : t.keep
    · have := short eq; omega
    · rfl
  · intro keep
    obtain ⟨ce,_,_,tail⟩ := d.2.2.2.1 keep
    simp only [digitAt,countDigits,Nat.add_one_sub_one,Nat.sub_self,pow_zero,Nat.div_one]
    rw [ce]; omega
  · intro off
    let stop := firstSlot t+countDigits (canonical t).1
    have fit : stop≤16 := short off
    have pos : 0<stop := by dsimp [stop]; omega
    rw [length_eq _ bits.1]
    apply upto_stop _ _ _ pos fit
    · have i : stop-1<16 := by omega
      have slot : firstSlot t≤stop-1 ∧ stop-1 < firstSlot t+countDigits (canonical t).1 := by
        dsimp [stop]; omega
      have idx : stop-1-firstSlot t = countDigits (canonical t).1-1 := by dsimp [stop]; omega
      simpa only [laneMask, bits.2 _ i, decide_eq_true_eq,packed_digits t h _ i,ite_eq_left slot,idx]
        using ends.2.ne'
    · intro i after within
      have outside : ¬(firstSlot t≤i ∧ i<firstSlot t+countDigits (canonical t).1) := by
        dsimp only [stop] at after; omega
      simp only [laneMask, bits.2 _ within,packed_digits t h i within,ite_eq_right outside]
      decide
  · rw [length_eq _ bits.1]
    have bounded (k : ℕ) : upto (laneMask t) k ≤ k := by
      induction k with
      | zero => simp [upto]
      | succ k ih => rw [upto_succ]; split <;> omega
    exact bounded 16
  · have := printer_point t h; unfold countDigits; push_cast; omega

theorem writer_format_inputs (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    ∃ t, writerTuple raw frac = some t ∧ FormatInputs t ∧ canonical t = targetDecimal raw frac := by
  obtain ⟨t,eq,h,dec⟩ := writer_shape_and_decimal raw frac hr hf nz
  exact ⟨t,eq,format_inputs t h,dec⟩

#print axioms writer_format_inputs
end MarshalFloat.Target.NumericJoin
