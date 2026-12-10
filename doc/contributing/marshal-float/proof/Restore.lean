import ExponentRegion
import LegacyTail

namespace LoadCheck

private theorem neighbors (v : ℚ) (m n : ℕ) (hm : nearestCell v m) (hn : nearestCell v n) :
    ¬m<n := by
  intro strict
  have mlo := (abs_le.mp hm.1).1
  have mhi := (abs_le.mp hm.1).2
  have nlo := (abs_le.mp hn.1).1
  have nhi := (abs_le.mp hn.1).2
  have step : (m:ℚ)+1≤n := by exact_mod_cast strict
  have mMid : v-m=1/2 := by linarith
  have nMid : v-n= -(1/2) := by linarith
  have gap : n=m+1 := by exact_mod_cast (show (n:ℚ)=(m:ℚ)+1 by linarith)
  have pm := hm.2 (by rw [mMid]; norm_num)
  have pn := hn.2 (by rw [nMid]; norm_num)
  omega

theorem nearest_unique (v : ℚ) (m n : ℕ) (hm : nearestCell v m) (hn : nearestCell v n) : m=n :=
  le_antisymm (le_of_not_gt (neighbors v n m hn hm)) (le_of_not_gt (neighbors v m n hm hn))

theorem scale_cell (r : ℚ) (f : ℕ) (e : ℤ) (h : Roundtrips f e r) :
    nearestCell (r*2^(-e)) f := by
  let u : ℚ := 2^e
  have hu : 0<u := by dsimp [u]; positivity
  have inv : r*2^(-e)*u = r := by dsimp [u]; rw [mul_assoc,←zpow_add₀ (by norm_num : (2:ℚ)≠0)]; simp
  have eq : |r*2^(-e)-(f:ℚ)| * u=|r-value f e| := by
    calc
      _ = |(r*2^(-e)-(f:ℚ))*u| := by rw [abs_mul,abs_of_pos hu]
      _ = _ := by rw [sub_mul,inv]; rfl
  change (if f%2=0 then |r-value f e|≤u/2 else |r-value f e|<u/2) at h
  by_cases even : f%2=0
  · rw [ite_eq_left even,←eq] at h
    exact ⟨(le_of_mul_le_mul_right (by linarith : |r*2^(-e)-(f:ℚ)| * u≤1/2*u) hu),fun _=>even⟩
  · rw [ite_eq_right even,←eq] at h
    have lt : |r*2^(-e)-(f:ℚ)|<1/2 :=
      (mul_lt_mul_iff_left₀ hu).mp (by linarith)
    exact ⟨lt.le,fun equal=>(lt.ne equal).elim⟩

theorem band_from_cell (r : ℚ) (f : ℕ) (e : ℤ) (hr : binary64.Regular f e)
    (hc : nearestCell (r*2^(-e)) f) : exponentBand r e := by
  let y := r*2^(-e)
  have val : y*2^e=r := by dsimp [y]; rw [mul_assoc,←zpow_add₀ (by norm_num : (2:ℚ)≠0)]; simp
  have hu : (0:ℚ)<2^e := by positivity
  have lo : -(1/2:ℚ)≤y-f := (abs_le.mp hc.1).1
  have hi : y-f≤(1/2:ℚ) := (abs_le.mp hc.1).2
  have hf : f<2^53 := hr.sig_lt
  refine ⟨hr.range.1,?_,?_⟩
  · rcases hr.normal_or_min with norm|mi
    · right
      have lb : (4503599627370497:ℚ)≤(f:ℚ) := by exact_mod_cast (show 2^52+1≤f by exact norm)
      have yl : lowerCut≤y := by norm_num [lowerCut]; linarith only [lo,lb]
      rw [←val]; exact mul_le_mul_of_nonneg_right yl hu.le
    · exact Or.inl mi
  · have yl : y<upperCut := by
      by_cases maxval : f=2^53-1
      · subst f
        have odd : (2^53-1)%2≠(0:ℕ) := by decide
        have strict := lt_of_le_of_ne hc.1 (fun q => odd (hc.2 q))
        have le := (abs_lt.mp strict).2
        change y-((2^53-1:ℕ):ℚ)<1/2 at le
        norm_num [upperCut] at le ⊢; linarith
      · have ub : (f:ℚ)≤9007199254740990 := by exact_mod_cast (show f≤9007199254740990 by omega)
        norm_num [upperCut]; linarith only [hi,ub]
    rw [←val]; exact mul_lt_mul_of_pos_right yl hu

private theorem restore_in_band (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17)
    (lo : -343≤p) (hi : p≤308) (f : ℕ) (e : ℤ)
    (band : exponentBand ((d:ℚ)*10^p) e) (cell : nearestCell ((d:ℚ)*10^p*2^(-e)) f) :
    fastRead d p=pack f e := by
  let u := rawWord d p
  let b := mantScale u (binaryShift d p)
  obtain ⟨packed,rnd⟩ := fast_numeric d p hd hs lo hi
  change fastRead d p=pack (resultMant u) (-b) at packed
  change nearestCell ((d:ℚ)*10^p*2^b) (resultMant u) at rnd
  have exponent : -b=e := unique_band _ _ _ (selected_band d p hd hs lo hi) band
  have be : b = -e := by omega
  rw [be] at rnd
  rw [packed,exponent,nearest_unique _ _ _ rnd cell]

theorem regular_restored (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17)
    (lo : -343≤p) (hi : p≤308) (f : ℕ) (e : ℤ) (reg : binary64.Regular f e)
    (round : Roundtrips f e ((d:ℚ)*10^p)) : fastRead d p = pack f e := by
  have hc := scale_cell _ _ _ round
  exact restore_in_band _ _ hd hs lo hi f e (band_from_cell _ _ _ reg hc) hc

theorem power_restored (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17)
    (lo : -343≤p) (hi : p≤308) (e : ℤ) (elim : -1074≤e)
    (round : powerInterval e ((d:ℚ)*10^p)) : fastRead d p = pack (2^52) e := by
  let r : ℚ := (d:ℚ)*10^p
  let u : ℚ := 2^e
  have hu : 0<u := by dsimp [u]; positivity
  change ((2^52:ℕ):ℚ)*u-u/(if e= -1074 then 2 else 4)≤r ∧ r≤((2^52:ℕ):ℚ)*u+u/2 at round
  push_cast at round
  have b : exponentBand r e := by
    refine ⟨elim,?_,?_⟩
    · by_cases m : e= -1074
      · exact Or.inl m
      · right; change lowerCut*u≤r
        have l := round.1; rw [ite_eq_right m] at l; unfold lowerCut; linarith
    · change r<upperCut*u
      have h:= round.2; norm_num [upperCut] at h ⊢; linarith
  have reg : Roundtrips (2^52) e r := by
    change (if (2^52:ℕ)%2=0 then |r-((2^52:ℕ):ℚ)*u|≤u/2 else _)
    rw [ite_eq_left (by decide)]; apply abs_le.mpr
    have l := round.1; have h := round.2
    push_cast
    split at l <;> constructor <;> linarith
  exact restore_in_band _ _ hd hs lo hi _ _ b (scale_cell _ _ _ reg)

#print axioms regular_restored
#print axioms power_restored
end LoadCheck
