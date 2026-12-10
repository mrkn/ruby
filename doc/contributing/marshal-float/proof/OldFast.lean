import GayTables
import Restore

namespace LoadCheck.GayReader

def nearestNat (y : ℚ) : ℕ :=
  let n := ⌊y⌋₊
  if (n:ℚ)+1/2<y ∨ (y=(n:ℚ)+1/2 ∧ n%2=1) then n+1 else n

theorem nearest_nat (y : ℚ) (pos : 0≤y) : nearestCell y (nearestNat y) := by
  let n:=⌊y⌋₊
  have lo : (n:ℚ)≤y := Nat.floor_le pos
  have hi : y<(n:ℚ)+1 := Nat.lt_floor_add_one _
  dsimp only [nearestNat]
  split
  · rename_i incr
    change (n:ℚ)+1/2<y ∨ (y=(n:ℚ)+1/2 ∧ n%2=1) at incr
    change nearestCell y (n+1)
    unfold nearestCell; rw [Nat.cast_add_one,abs_of_nonpos (by linarith)]
    rcases incr with lt|⟨tie,odd⟩
    · exact ⟨by linarith,fun eq=>by exfalso; linarith⟩
    · exact ⟨by linarith,fun _=>by omega⟩
  · rename_i stay
    change ¬((n:ℚ)+1/2<y ∨ (y=(n:ℚ)+1/2 ∧ n%2=1)) at stay
    change nearestCell y n
    unfold nearestCell; rw [abs_of_nonneg (by linarith)]
    constructor
    · have := le_of_not_gt (fun h=>stay (Or.inl h)); linarith
    · intro equal
      have notOdd : n%2≠1 := fun odd=>stay (Or.inr ⟨by linarith,odd⟩)
      omega

/-- Mathematical nearest-even specification of a single positive binary64
    multiply or divide. Its exponent is uniquely determined by r. -/
noncomputable def hardwareWord (r : ℚ) : ℕ := by
  classical
  exact if h : ∃ e, exponentBand r e then
    let e := Classical.choose h
    pack (nearestNat (r*2^(-e))) e
  else 2047*2^52

theorem hardware_agrees (d : ℕ) (p : ℤ) (pos : 0<d) (small : d<10^17) (lo : -343≤p) (hi : p≤308) :
    hardwareWord ((d:ℚ)*10^p)=fastRead d p := by
  let r : ℚ := (d:ℚ)*10^p
  let u:=rawWord d p
  let b:=mantScale u (binaryShift d p)
  have band : exponentBand r (-b) := selected_band _ _ pos small lo hi
  have existsBand : ∃ e, exponentBand r e := ⟨_,band⟩
  have ex := unique_band _ _ _ (Classical.choose_spec existsBand) band
  obtain ⟨packed,cell⟩:=fast_numeric _ _ pos small lo hi
  change fastRead d p=pack (resultMant u) (-b) at packed
  change nearestCell (r*2^b) (resultMant u) at cell
  change hardwareWord r=fastRead d p
  unfold hardwareWord
  rw [dif_pos existsBand]
  dsimp only
  rw [ex,neg_neg,packed,nearest_unique _ _ _ (nearest_nat _ (by dsimp [r]; positivity)) cell]

private theorem ten_entry (k : ℕ) (hk : k≤22) : startWord (tens[k]!)=(10:ℚ)^k :=
  of_decide_eq_true (List.all_eq_true.mp actual_start_tables.1 k (List.mem_range.mpr (by omega)))

/-- The fast exits in Gay's parser with DBL_DIG=15 and Ten_pmax=22.
    Exact integer reconstruction precedes a single hardware rounding. -/
noncomputable def quickWord (d nd : ℕ) (p : ℤ) : Option ℕ :=
  if nd>15 then none
  else if p=0 then some (hardwareWord d)
  else if 0<p then
    if p≤22 then some (hardwareWord (d*startWord (tens[p.toNat]!)))
    else
      let i:=15-nd
      if p≤22+i then some (hardwareWord (((d*10^i:ℕ):ℚ)*startWord (tens[(p-i).toNat]!)))
      else none
  else if -22≤p then some (hardwareWord ((d:ℚ)/startWord (tens[(-p).toNat]!)))
  else none

theorem returned_quick (d nd : ℕ) (p : ℤ) (pos : 0<d) (digits : d<10^nd) (ndb : nd≤15)
    (domain : -22≤p ∧ p≤22+(15-nd:ℕ)) : quickWord d nd p=some (fastRead d p) := by
  have ub := lt_of_lt_of_le digits (Nat.pow_le_pow_right (by decide) (by omega : nd≤17))
  have ref := hardware_agrees d p pos ub (by omega) (by omega)
  have ePower (k : ℤ) (nk : 0≤k) (hb : k≤22) :
      startWord (tens[k.toNat]!)=(10:ℚ)^k := by
    rw [ten_entry _ (by omega),←zpow_natCast,Int.toNat_of_nonneg nk]
  unfold quickWord
  rw [ite_eq_right (by omega)]
  by_cases zero : p=0
  · subst p; simpa using ref
  rw [ite_eq_right zero]
  by_cases positive : 0<p
  · rw [ite_eq_left positive]
    by_cases small : p≤22
    · rw [ite_eq_left small,ePower p positive.le small,ref]
    · rw [ite_eq_right small,ite_eq_left domain.2]
      let i:=15-nd
      have sum : (i:ℤ)+(p-i)=p := by omega
      rw [ePower (p-(15-nd:ℕ)) (by omega) (by omega)]
      push_cast
      change some (hardwareWord ((d:ℚ)*10^i*10^(p-i)))=_
      rw [mul_assoc,←zpow_natCast (10:ℚ) i,←zpow_add₀ (by norm_num : (10:ℚ)≠0),sum,ref]
  · rw [ite_eq_right positive,ite_eq_left domain.1,ePower (-p) (by omega) (by omega),
       zpow_neg,div_inv_eq_mul,ref]

#print axioms hardware_agrees
#print axioms returned_quick
end LoadCheck.GayReader
