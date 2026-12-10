import CurrentDump

namespace MarshalFloat.Target.Current
open Gay

private theorem decimal_core (fuel n : ℕ) (acc : List Char) (hn : 0<n) (hf : n+1≤fuel) :
    Nat.toDigitsCore 10 fuel n acc = (Nat.digits 10 n).reverse.map Nat.digitChar ++ acc := by
  induction fuel generalizing n acc with
  | zero => omega
  | succ fuel ih =>
    rw [Nat.toDigitsCore, Nat.digits_eq_cons_digits_div (by decide) hn.ne']
    by_cases one : n/10=0
    · simp [one]
    · rw [ite_eq_right one]
      rw [ih _ _ (by omega) (by omega)]
      simp

theorem rendered (n : ℕ) (hn : 0<n) :
    (toString n).toList = (Nat.digits 10 n).reverse.map Nat.digitChar := by
  change (String.ofList (Nat.toDigits 10 n)).toList=_
  rw [String.toList_ofList,Nat.toDigits,decimal_core _ _ _ hn (by omega),List.append_nil]

/-- C w_float gets its decimal point and digits independently. Its
    scientific, fixed, sign, type, length and version bytes are explicit. -/
def writeSpan (neg : Bool) (digits : List Char) (pt : ℤ) : List UInt8 :=
  let fract := fun (cs : List Char) => if cs.isEmpty then [] else '.'::cs
  let body :=
    if pt < -3 ∨ (digits.length:ℤ)<pt then
      digits.take 1 ++ fract (digits.drop 1) ++ ['e'] ++ (toString (pt-1)).toList
    else if 0<pt then digits.take pt.toNat ++ fract (digits.drop pt.toNat)
    else ['0','.'] ++ List.replicate (-pt).toNat '0' ++ digits
  let payload := (if neg then ['-'] else []) ++ body
  [4,8,102,(payload.length+5).toUInt8] ++ payload.map (fun c=>c.toNat.toUInt8)

theorem frame (neg : Bool) (n : ℕ) (e : ℤ) (hp : 0<n) :
    writeSpan neg ((Nat.digits 10 n).reverse.map Nat.digitChar) ((Nat.digits 10 n).length+e) =
      floatWire neg (n,e) := by
  unfold writeSpan floatWire
  rw [rendered n hp]
  simp only [List.length_map,List.length_reverse]

theorem reduced_pos (n : ℕ) (e : ℤ) (hp : 0<n) : 0<(reduceDecimal n e).1 := by
  rw [reduceDecimal]
  split
  · apply reduced_pos; omega
  · exact hp
termination_by n
decreasing_by omega

def integerWire (neg : Bool) (n : ℕ) : List UInt8 :=
  let stored := pairStores n
  writeSpan neg ((stored.dropWhile (· == 0)).reverse.map Nat.digitChar) stored.length

theorem integer_record (neg : Bool) (n : ℕ) (hn : 0<n) (bound : n<2^53) :
    integerWire neg n = floatWire neg (reduceDecimal n 0) := by
  obtain ⟨_,span,point⟩ := integer_span n hn bound
  dsimp only [integerWire]
  rw [span,point]
  exact frame _ _ _ (reduced_pos n 0 hn)

#print axioms integer_record
end MarshalFloat.Target.Current
