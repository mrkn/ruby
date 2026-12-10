import GayInterior

namespace LoadCheck.GayReader

/-- Powers of five are applied before these shifts in the base reader. -/
structure Align where
  b5 : ℤ
  d5 : ℤ
  bb : ℤ
  bd : ℤ
  bs : ℤ

def align (p be scale bits : ℤ) : Align :=
  let b5 := max (-p) 0
  let d5 := max p 0
  let b := b5+max be 0
  let d := d5+max (-be) 0
  let j := halfExponent be scale bits
  let cut := max 0 (min (min (b+j) (d+j+scale)) b)
  ⟨b5,d5,b+j-cut,d+j+scale-cut,b-cut⟩

def mulShift (v : ℕ) (five two : ℤ) : ℕ :=
  v*5^five.toNat*2^two.toNat

def difference (l r : ℕ) : ℕ := if l<r then r-l else l-r

private theorem castShift (v : ℕ) (f t : ℤ) (hf : 0≤f) (ht : 0≤t) :
    (mulShift v f t : ℚ)=(v:ℚ)*5^f*2^t := by
  simp only [mulShift,Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat]
  have ef : (5:ℚ)^f.toNat=5^f := by rw [←zpow_natCast,Int.toNat_of_nonneg hf]
  have et : (2:ℚ)^t.toNat=2^t := by rw [←zpow_natCast,Int.toNat_of_nonneg ht]
  rw [ef,et]

private theorem castDiff (l r : ℕ) : (difference l r : ℚ)=|(l:ℚ)-r| := by
  unfold difference
  by_cases h : l<r
  · have e : (l:ℚ)≤r := by exact_mod_cast h.le
    rw [ite_eq_left h,Nat.cast_sub h.le,abs_of_nonpos (sub_nonpos.mpr e)]; ring
  · have e : (r:ℚ)≤l := by exact_mod_cast (show r≤l by omega)
    rw [ite_eq_right h,Nat.cast_sub (by omega),abs_of_nonneg (sub_nonneg.mpr e)]

theorem aligned_shifts (p be scale bits : ℤ)
    (domain : 1≤bits ∧ bits≤53 ∧ -1074≤be-scale ∧ 0≤scale) :
    let h := align p be scale bits
    0≤h.b5 ∧ 0≤h.d5 ∧ 0≤h.bb ∧ 0≤h.bd ∧ 0≤h.bs := by
  dsimp [align,halfExponent]
  split <;> omega

/-- The three unsigned integers and the sign bit that the physical heap
    calls produce. The common cancellation is the actual minimum selected
    in the compiled routine. Covers both directions and exact equality. -/
theorem physical_operands (a d : ℕ) (p be scale bits : ℤ)
    (domain : 1≤bits ∧ bits≤53 ∧ -1074≤be-scale ∧ 0≤scale) :
    let h := align p be scale bits
    let bb := mulShift a h.b5 h.bb
    let bd := mulShift d h.d5 h.bd
    let bs := mulShift 1 h.b5 h.bs
    let x := (a:ℚ)*2^(be-scale)
    let r := (d:ℚ)*10^p
    0<bs ∧ (bb<bd ↔ x<r) ∧
      (difference bb bd : ℚ)/bs=|r-x|/(ulp (spacing be scale bits)/2) := by
  let h := align p be scale bits
  obtain ⟨fb,fd,hb,hd,hs⟩:=aligned_shifts p be scale bits domain
  change 0<mulShift 1 h.b5 h.bs ∧ _ ∧ _
  refine ⟨by unfold mulShift; positivity,?_,?_⟩
  · rw [←Nat.cast_lt (α:=ℚ),castShift _ _ _ fb hb,castShift _ _ _ fd hd]
    let b := max (-p) 0+max be 0
    let dd := max p 0+max (-be) 0
    let j := halfExponent be scale bits
    let cut := max 0 (min (min (b+j) (dd+j+scale)) b)
    let m := (5:ℚ)^(max (-p) 0)*2^(b+j-cut-(be-scale))
    have mp : 0<m := by dsimp [m]; positivity
    have p5 : max p 0=p+max (-p) 0 := by omega
    have two : dd+j+scale-cut=p+(b+j-cut-(be-scale)) := by dsimp [dd,b]; omega
    have l : (a:ℚ)*5^h.b5*2^h.bb=(a*2^(be-scale))*m := by
      change (a:ℚ)*5^(max (-p) 0)*2^(b+j-cut)=_
      dsimp only [m]
      rw [show b+j-cut=(be-scale)+(b+j-cut-(be-scale)) by omega,
          zpow_add₀ (by norm_num : (2:ℚ)≠0)]
      ring
    have rr : (d:ℚ)*5^h.d5*2^h.bd=(d*10^p)*m := by
      change (d:ℚ)*5^(max p 0)*2^(dd+j+scale-cut)=_
      dsimp only [m]
      rw [p5,two,show (10:ℚ)=2*5 by norm_num,mul_zpow,zpow_add₀ (by norm_num : (2:ℚ)≠0),
          zpow_add₀ (by norm_num : (5:ℚ)≠0)]
      ring
    rw [l,rr,mul_lt_mul_iff_left₀ mp]
  · rw [castDiff,castShift _ _ _ fb hb,castShift _ _ _ fd hd,castShift _ _ _ fb hs]
    simp only [Nat.cast_one,one_mul]
    exact adjustment_is_half_ulps a d p be scale bits _

#print axioms aligned_shifts
#print axioms physical_operands
end LoadCheck.GayReader
