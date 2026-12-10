import WriterLayout

namespace MarshalFloat.Target.NumericJoin

private def places (d k : ℕ) : List Char :=
  (List.range k).reverse.map fun j => Nat.digitChar (d/10^j%10)

private theorem peel (d k : ℕ) :
    places d (k+1) = places (d/10) k ++ [Nat.digitChar (d%10)] := by
  simp only [places,List.range_succ_eq_map,List.reverse_cons,List.map_append,List.map_singleton,
    pow_zero,Nat.div_one,List.map_reverse,List.map_map]
  congr 2
  apply List.map_congr_left
  intro j _
  simp [pow_succ',Nat.div_div_eq_div_mul]

private theorem core_digits (fuel d : ℕ) (acc : List Char) (hd : 0<d) (fits : countDigits d≤fuel) :
    Nat.toDigitsCore 10 fuel d acc = places d (countDigits d) ++ acc := by
  induction fuel generalizing d acc with
  | zero => simp [countDigits] at fits
  | succ fuel ih =>
    rw [Nat.toDigitsCore]
    by_cases small : d/10=0
    · have lo : d<10 := by omega
      simp [small,countDigits,Nat.log_of_lt lo,places]
    · have lg := Nat.log_pos (by decide : 1<10) (show 10≤d by omega)
      have eq : countDigits d=countDigits (d/10)+1 := by unfold countDigits; rw [Nat.log_div_base]; omega
      rw [ite_eq_right small, ih (d/10) _ (by omega) (by omega),eq,peel,List.append_assoc]
      rfl

private theorem repr_eq (d : ℕ) (hd : 0<d) : (toString d).toList = places d (countDigits d) := by
  change (String.ofList (Nat.toDigits 10 d)).toList = _
  rw [String.toList_ofList,Nat.toDigits,core_digits _ _ _ hd (by
    unfold countDigits
    exact Nat.succ_le_succ (Nat.log_le_self ..)),List.append_nil]

/-- Identify the writer's indexed digits with the standard decimal string used in floatWire. -/
theorem decimal_string (d : ℕ) (hd : 0<d) :
    (toString d).toList.length = countDigits d ∧
    ∀ j, (hj : j < (toString d).toList.length) →
      (toString d).toList[j] = Nat.digitChar (digitAt d j) := by
  rw [repr_eq d hd]
  constructor
  · simp [places]
  · intro j hj
    simp only [places,List.getElem_map,List.getElem_reverse,List.getElem_range,List.length_range]
    congr 3

theorem digit_ascii (d : ℕ) (h : d<10) : (Nat.digitChar d).toNat = 48+d := by
  interval_cases d <;> decide

/-- The normalized point and digit characters required by the Marshal byte model. -/
theorem writer_decimal_string (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    ∃ t, writerTuple raw frac = some t ∧ FormatInputs t ∧ canonical t = targetDecimal raw frac ∧
      pointExp t+1 = ((toString (canonical t).1).toList.length:ℤ) + (canonical t).2 ∧
      ∀ j, (hj : j < (toString (canonical t).1).toList.length) →
        ((toString (canonical t).1).toList[j]).toNat = 48 + digitAt (canonical t).1 j := by
  obtain ⟨t,eq,h,canon⟩ := writer_shape_and_decimal raw frac hr hf nz
  have fmt := format_inputs t h
  have chars := decimal_string _ (layout_digits t h).1
  refine ⟨t,eq,fmt,canon,?_,?_⟩
  · rw [chars.1]; exact fmt.point
  · intro j hj; rw [chars.2 _ hj]; exact digit_ascii _ (fmt.digitBound j)

#print axioms writer_decimal_string
end MarshalFloat.Target.NumericJoin
