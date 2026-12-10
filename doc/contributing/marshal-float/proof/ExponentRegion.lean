import FastNumeric

namespace LoadCheck

def lowerCut : ℚ := 2^52-1/4
def upperCut : ℚ := 2^53-1/2
def exponentBand (r : ℚ) (e : ℤ) : Prop :=
  -1074≤e ∧ (e = -1074 ∨ lowerCut * 2^e ≤ r) ∧ r < upperCut * 2^e

theorem unique_band (r : ℚ) (a b : ℤ) (ha : exponentBand r a) (hb : exponentBand r b) : a=b := by
  have no : ∀{e f : ℤ}, exponentBand r e → exponentBand r f → e<f → False := by
    intro e f he hf ef
    have lb := hf.2.1.resolve_left (by have := he.1; omega)
    have step : (2:ℚ)^(e+1)≤2^f := zpow_le_zpow_right₀ (by norm_num) (by omega)
    have pos : 0≤lowerCut := by norm_num [lowerCut]
    have p := mul_le_mul_of_nonneg_left step pos
    rw [zpow_add_one₀ (by norm_num : (2:ℚ)≠0)] at p
    have gap : upperCut=2*lowerCut := by norm_num [upperCut,lowerCut]
    have h := he.2.2
    rw [gap] at h
    linarith
  exact le_antisymm (le_of_not_gt (no hb ha)) (le_of_not_gt (no ha hb))

theorem jam_cut (v : ℚ) (vp : 0≤v) (m : ℕ) (even : m%2=0) :
    m≤exactJam v ↔ (m:ℚ)≤v := by
  let n := ⌊v⌋₊
  have h : (n:ℚ)≤v := Nat.floor_le vp
  have u : v<(n:ℚ)+1 := Nat.lt_floor_add_one _
  have base : m≤n ↔ (m:ℚ)≤v := by
    constructor
    · intro hm; exact le_trans (by exact_mod_cast hm) h
    · intro hm
      by_contra! hn
      have big : (n:ℚ)+1≤m := by exact_mod_cast (show n+1≤m by omega)
      linarith
  unfold exactJam
  change (m≤if v=(n:ℚ) then n else n|||1) ↔ _
  split
  · exact base
  · rw [forced_odd,←base]; omega

def scaledValue (d : ℕ) (p : ℤ) : ℚ := (d:ℚ)*10^p*2^(binaryShift d p)
def rawWord (d : ℕ) (p : ℤ) := uscale (d*2^(64-bitCount d)) (productShift d p) p

private theorem times_four (d : ℕ) (p : ℤ) :
    (d:ℚ)*10^p*2^(binaryShift d p+2)=4*scaledValue d p := by
  unfold scaledValue; rw [zpow_add₀ (by norm_num : (2:ℚ)≠0)]; ring

theorem carry_cut (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17) (lo : -343≤p) (hi : p≤308) :
    chosenCarry (rawWord d p)=true ↔ upperCut≤scaledValue d p := by
  by_cases small : productShift d p<64
  · have eq := intermediate d p hd hs lo hi small
    rw [times_four] at eq
    have n : 0≤4*scaledValue d p := by unfold scaledValue; positivity
    simp only [chosenCarry,rawWord,eq,decide_eq_true_eq]
    change (2^55-2:ℕ) ≤ exactJam (4*scaledValue d p) ↔ _
    rw [jam_cut _ n (2^55-2) (by decide)]
    norm_num [upperCut]; constructor <;> intro h <;> linarith
  · have w := wide_word (d*2^(64-bitCount d)) _ p (by omega : 64≤productShift d p)
    have s := tiny d p hd hs lo hi (by omega)
    rw [times_four] at s
    have no : ¬upperCut≤scaledValue d p := by norm_num [upperCut]; linarith
    have hsmall : ¬(2^55-2:ℕ)≤rawWord d p := by change ¬_≤uscale _ _ _; omega
    have hn : chosenCarry (rawWord d p)=false := decide_eq_false hsmall
    simp [hn,no]

private theorem scale_bounds (y a t Y : ℚ) (yp : (2:ℚ)^56≤y) (yb : y<(2:ℚ)^57)
    (al : 1/4≤a) (au : a≤1/2-1/(2:ℚ)^20)
    (tb : (2:ℚ)^8≤t) (eq : y*a*(2:ℚ)^72=4*Y*(t*(2:ℚ)^64)) :
    Y<2*upperCut ∧ (t=2^8 → (2:ℚ)^52≤Y) := by
  have yn : 0≤y := le_trans (by norm_num) yp
  have aHi := mul_le_mul_of_nonneg_left au yn
  have aLo := mul_le_mul_of_nonneg_left al yn
  constructor
  · apply lt_of_not_ge
    intro yu
    have ynn : 0≤Y := le_trans (by norm_num [upperCut]) yu
    have bound := mul_le_mul_of_nonneg_right tb ynn
    norm_num [upperCut] at yu aHi yb tb bound eq
    nlinarith
  · intro te; subst t; norm_num at aLo yp eq ⊢; linarith

theorem scaled_bounds (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17) (lo : -343≤p) (hi : p≤308) :
    scaledValue d p<2*upperCut ∧ (binaryShift d p<1074 → (2:ℚ)^52≤scaledValue d p) := by
  obtain ⟨_,yl,yh,_⟩ := normalize17 d hd hs
  obtain ⟨sl,sc⟩ := product_scale d p hd hs
  rw [times_four] at sc
  have pos : (0:ℚ)<(2:ℚ)^(productShift d p)*W := by positivity
  have bounds := scale_bounds (normalizedY d) (factor p) ((2:ℚ)^(productShift d p))
    (scaledValue d p) (by exact_mod_cast yl) (by exact_mod_cast yh)
    (table_window p lo hi).2.2.2.2.2.1 (upper_factor p lo hi)
    (pow_le_pow_right₀ (by norm_num) sl) ((div_eq_iff pos.ne').mp sc)
  refine ⟨bounds.1,fun h => bounds.2 ?_⟩
  have ex : binaryShift d p=53-(bitCount d:ℤ)-log2pow10 p := by unfold binaryShift at h ⊢; omega
  have se : productShift d p=8 := by unfold productShift; rw [ex]; omega
  rw [se]

theorem selected_band (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17) (lo : -343≤p) (hi : p≤308) :
    exponentBand ((d:ℚ)*10^p) (-(mantScale (rawWord d p) (binaryShift d p))) := by
  let Y := scaledValue d p
  let b := binaryShift d p
  let r : ℚ := (d:ℚ)*10^p
  have cap : b≤1074 := min_le_left ..
  have cut := carry_cut d p hd hs lo hi
  obtain ⟨ub,lb⟩ := scaled_bounds d p hd hs lo hi
  have rel : Y*2^(-b)=r := by
    dsimp [Y,scaledValue,b,r]; rw [mul_assoc,←zpow_add₀ (by norm_num : (2:ℚ)≠0)]
    simp
  have pos : (0:ℚ)<2^(-b) := by positivity
  have gap : 2*lowerCut=upperCut := by norm_num [upperCut,lowerCut]
  unfold mantScale
  change exponentBand r (-(b-(chosenCarry (rawWord d p)).toNat))
  cases eq : chosenCarry (rawWord d p) with
  | false =>
    simp only [Bool.toNat_false,Nat.cast_zero,sub_zero]
    have lt : Y<upperCut := lt_of_not_ge (fun h=>by have bad:=cut.mpr h; simp [eq] at bad)
    refine ⟨by omega,?_,?_⟩
    · by_cases lim : b=1074
      · left; omega
      · right
        have bound : (2:ℚ)^52≤Y := lb (by omega)
        rw [←rel]; apply mul_le_mul_of_nonneg_right _ pos.le; norm_num [lowerCut] at *; linarith
    · rw [←rel]; exact mul_lt_mul_of_pos_right lt pos
  | true =>
    have hge : upperCut≤Y := cut.mp eq
    have pow : (2:ℚ)^(-(b-1))=2*2^(-b) := by
      rw [show -(b-1)=1+(-b) by omega,zpow_add₀ (by norm_num : (2:ℚ)≠0)]; simp
    change exponentBand r (-(b-1))
    refine ⟨by omega,Or.inr ?_,?_⟩
    · rw [pow,←rel,←mul_assoc,mul_comm lowerCut 2,gap]; exact mul_le_mul_of_nonneg_right hge pos.le
    · rw [pow,←rel,←mul_assoc,mul_comm upperCut 2]; exact mul_lt_mul_of_pos_right ub pos

#print axioms selected_band
end LoadCheck
