import DigitString

namespace MarshalFloat.Target.NumericJoin

/-- The twenty fixed exponents and the four signed scientific exponent families
    in the public memory contracts (the number records the representative q). -/
def exponentFamily (q : ℤ) : ℤ :=
  if q < -4 then (if q ≤ -100 then -100 else -5)
  else if 15 < q then (if 100 ≤ q then 100 else 16)
  else q

def familyCovers (k q : ℤ) : Prop :=
  (-4 ≤ k ∧ k ≤ 15 ∧ q=k) ∨
  (k= -100 ∧ -324 ≤ q ∧ q ≤ -100) ∨ (k= -5 ∧ -99 ≤ q ∧ q ≤ -5) ∨
  (k=16 ∧ 16 ≤ q ∧ q ≤ 99) ∨ (k=100 ∧ 100 ≤ q ∧ q ≤ 308)

theorem family_covers (q : ℤ) (lo : -324 ≤ q) (hi : q ≤ 308) :
    familyCovers (exponentFamily q) q := by
  by_cases neg : q < -4
  · by_cases three : q ≤ -100
    · exact Or.inr (Or.inl ⟨by simp [exponentFamily,neg,three],lo,three⟩)
    · exact Or.inr (Or.inr (Or.inl ⟨by simp [exponentFamily,neg,three],by omega,by omega⟩))
  · by_cases pos : 15 < q
    · by_cases three : 100 ≤ q
      · exact Or.inr (Or.inr (Or.inr (Or.inr ⟨by simp [exponentFamily,neg,pos,three],three,hi⟩)))
      · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨by simp [exponentFamily,neg,pos,three],by omega,by omega⟩)))
    · simp [exponentFamily,neg,pos,familyCovers,show -4 ≤ q by omega,show q ≤ 15 by omega]

/-- Every finite nonzero bit pattern selects one of the 792 memory contracts.
    Its symbolic digit witnesses can be chosen so that every returned ASCII
    character and the reported decimal point are those of the numeric model. -/
theorem public_case (bits : BitVec 64)
    (finite : bits.toNat % 2^63 < 2047 * 2^52) (nonzero : bits.toNat % 2^63 ≠ 0) :
    let m := bits.toNat % 2^63
    let raw := m / 2^52
    let frac := m % 2^52
    ∃ t, writerTuple raw frac = some t ∧ canonical t = targetDecimal raw frac ∧
      FormatInputs t ∧
      (let n := countDigits (canonical t).1
       let extra := 1-firstSlot t
       (extra=0 ∨ extra=1) ∧ 1≤n ∧ n≤16+extra ∧ (t.keep=true ↔ n=16+extra) ∧
         familyCovers (exponentFamily (pointExp t)) (pointExp t) ∧
         pointExp t+1 = ((toString (canonical t).1).toList.length:ℤ) + (canonical t).2 ∧
         (toString (canonical t).1).toList.length = n ∧
         ∀ j, (hj : j<(toString (canonical t).1).toList.length) →
           ((toString (canonical t).1).toList[j]).toNat = 48+digitAt (canonical t).1 j) := by
  dsimp only
  let m := bits.toNat % 2^63
  change m < 2047 * 2^52 at finite
  change m ≠ 0 at nonzero
  have raw : m/2^52 < 2047 := (Nat.div_lt_iff_lt_mul (by decide)).mpr finite
  have frac : m%2^52 < 2^52 := Nat.mod_lt _ (by decide)
  have nz : m/2^52 ≠ 0 ∨ m%2^52 ≠ 0 := by
    have h := Nat.mod_add_div m (2^52)
    omega
  obtain ⟨t, wt, fmt, dec, point, ascii⟩ := writer_decimal_string _ _ raw frac nz
  obtain ⟨t', eq', shape, _⟩ := writer_shape_and_decimal _ _ raw frac nz
  have same : t=t' := Option.some.inj (wt.symm.trans eq')
  subst t'
  have len := (decimal_string _ (layout_digits t shape).1).1
  have count := fmt.count
  have start := fmt.start
  have kept := fmt.retained
  refine ⟨t, wt, dec, fmt, ?_, count.1, ?_, ?_, family_covers _ fmt.exponent.1 fmt.exponent.2,
    point, len, ascii⟩
  · omega
  · omega
  · exact kept.trans (by omega)

#print axioms public_case
end MarshalFloat.Target.NumericJoin
