import ReaderCover

namespace LoadCheck.GayReader

def overflowMid : ℚ := (2:ℚ)^(1024:ℤ)-2^(970:ℤ)
def historicalMax : ℚ := (2:ℚ)^(1024:ℤ)*(1+1/10^10)

theorem overflow_scales :
    lowerCut*(2:ℚ)^(972:ℤ)=overflowMid ∧ upperCut*(2:ℚ)^(971:ℤ)=overflowMid := by
  decide +kernel

theorem prefix_bounds (v r : ℚ) (lo : (2:ℚ)^(-1074:ℤ)≤v) (hi : v≤2^(1024:ℤ))
    (acc : |r-v|≤v/(2*10^11)) :
    (2:ℚ)^(-1074:ℤ)/2<r ∧ r≤historicalMax := by
  obtain ⟨a,b⟩:=abs_le.mp acc
  have pos : (0:ℚ)<2^(-1074:ℤ) := by positivity
  unfold historicalMax
  constructor
  · linarith
  · calc
      r ≤ v*(1+1/(2*10^11)) := by linarith
      _ ≤ (2:ℚ)^(1024:ℤ)*(1+1/(2*10^11)) := mul_le_mul_of_nonneg_right hi (by norm_num)
      _ ≤ _ := mul_le_mul_of_nonneg_left (by norm_num) (by positivity)

theorem prefix_exponents (d : ℕ) (p : ℤ) (hs : d<10^17)
    (rl : (2:ℚ)^(-1074:ℤ)/2<(d:ℚ)*10^p) (rh : (d:ℚ)*10^p≤historicalMax) :
    0<d ∧ -343≤p ∧ p≤308 := by
  have dp : 0<d := by
    by_contra! h; have eq : d=0 := by omega
    rw [eq,Nat.cast_zero,zero_mul] at rl; exact (not_lt.mpr (by positivity)) rl
  refine ⟨dp,?_,?_⟩
  · by_contra! h
    have le: (10:ℚ)^p≤10^(-344:ℤ) := zpow_le_zpow_right₀ (by norm_num) (by omega)
    have m:=mul_le_mul (show (d:ℚ)≤10^17 by exact_mod_cast hs.le) le (by positivity) (by positivity)
    have bound : (10:ℚ)^17*10^(-344:ℤ)<2^(-1074:ℤ)/2 := by decide +kernel
    linarith
  · by_contra! h
    have le : (10:ℚ)^(309:ℤ)≤10^p := zpow_le_zpow_right₀ (by norm_num) (by omega)
    have m:=mul_le_mul (show (1:ℚ)≤d by exact_mod_cast dp) le (by positivity) (by positivity)
    have bound : historicalMax<(10:ℚ)^(309:ℤ) := by decide +kernel
    linarith

/-- Every admitted positive decimal either overflows, or belongs to
    a finite word. This includes short historical texts that lost bits
    before Marshal's optional binary correction. -/
theorem decimal_classes (d : ℕ) (p : ℤ) (hs : d<10^17)
    (rl : (2:ℚ)^(-1074:ℤ)/2<(d:ℚ)*10^p) (rh : (d:ℚ)*10^p≤historicalMax) :
    let x := (d:ℚ)*10^p
    (overflowMid≤x ∧ fastRead d p=2047*2^52) ∨
      ∃ (f : ℕ) (e : ℤ), 0<f ∧ f<2^53 ∧ -1074≤e ∧ e≤971 ∧
        (f<2^52 → e= -1074) ∧ cell (x/2^e) f ∧
        (f=2^52 → powerInterval e x) ∧ fastRead d p=pack f e := by
  obtain ⟨dp,pl,ph⟩:=prefix_exponents d p hs rl rh
  let x:ℚ:=(d:ℚ)*10^p
  let u:=rawWord d p
  let e := -(mantScale u (binaryShift d p))
  let v : ℚ := (2:ℚ)^e
  let f := resultMant u
  have vp : 0<v := by dsimp [v]; positivity
  have hb : exponentBand x e := selected_band d p dp hs pl ph
  obtain ⟨packed,nearest⟩:=fast_numeric d p dp hs pl ph
  change fastRead d p=pack f e at packed
  change nearestCell (x*2^(mantScale u (binaryShift d p))) f at nearest
  have rr : x/v=x*2^(mantScale u (binaryShift d p)) := by
    dsimp only [v,e]; rw [zpow_neg,div_inv_eq_mul]
  rw [←rr] at nearest
  have h : cell (x/v) (f:ℤ) := by
    change |x/v-((f:ℤ):ℚ)|≤1/2 ∧ (|x/v-((f:ℤ):ℚ)|=1/2 → (f:ℤ)%2=0)
    push_cast
    exact ⟨nearest.1,fun j=>by exact_mod_cast nearest.2 j⟩
  obtain ⟨hl,hu⟩:=abs_le.mp nearest.1
  have top : x/v<upperCut := (div_lt_iff₀ vp).mpr hb.2.2
  have small : f<2^53 := by
    have hi : (f:ℚ)<2^53 := by unfold upperCut at top; linarith
    exact_mod_cast hi
  have no : e≠ -1074 → 2^52≤f := by
    intro ne
    have low : lowerCut≤x/v := (le_div_iff₀ vp).mpr (hb.2.1.resolve_left ne)
    have hh : (2:ℚ)^52-1<f := by unfold lowerCut at low; linarith
    have hh' : (2^52-1:ℕ)<f := by exact_mod_cast (show (4503599627370495:ℚ)<f by linarith)
    omega
  have fp : 0<f := by
    by_cases mi : e= -1074
    · have left : 1/2<x/v := (lt_div_iff₀ vp).mpr (by change 1/2*(2:ℚ)^e<x; rw [mi]; linarith)
      exact_mod_cast (show (0:ℚ)<f by linarith)
    · have := no mi; omega
  by_cases finite : e≤971
  · right
    refine ⟨f,e,fp,small,hb.1,finite,fun low=>by by_contra ne; have := no ne; omega,h,?_,packed⟩
    intro mid
    have aa : x/v-(f:ℚ)≤1/2 := hu
    have bb : -(1/2)≤x/v-(f:ℚ) := hl
    rw [mid] at aa bb
    have le : x/v≤(2:ℚ)^52+1/2 := by push_cast at aa; linarith
    have upper := (div_le_iff₀ vp).mp le
    change (2^52:ℕ)*v-v/(if e= -1074 then 2 else 4)≤x ∧ x≤(2^52:ℕ)*v+v/2
    push_cast; constructor
    · by_cases emin : e= -1074
      · rw [ite_eq_left emin]
        have l : (2:ℚ)^52-1/2≤x/v := by push_cast at bb; linarith
        linarith [(le_div_iff₀ vp).mp l]
      · rw [ite_eq_right emin]
        have l := hb.2.1.resolve_left emin
        change lowerCut*v≤x at l
        unfold lowerCut at l; linarith
    · linarith
  · left
    have ex : 972≤e := by omega
    have ne : e≠ -1074 := by omega
    have norm:=no ne
    have bit : f &&& 2^52=2^52 := by
      rw [Nat.and_two_pow,Nat.testBit_eq_decide_div_mod_eq,show f/2^52=1 by omega]; rfl
    have ov:=mul_le_mul_of_nonneg_left (zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) ex)
      (by norm_num [lowerCut] : 0≤lowerCut)
    refine ⟨overflow_scales.1 ▸ (ov.trans (hb.2.1.resolve_left ne)),?_⟩
    rw [packed,pack,bit,ite_eq_right (by decide),ite_eq_left (by omega)]

#print axioms prefix_bounds
#print axioms prefix_exponents
#print axioms decimal_classes
end LoadCheck.GayReader
