import ReaderScale
import WordJam

namespace LoadCheck

def chosenCarry (u : ℕ) : Bool := decide (u≥2^55-2)
def resultMant (u : ℕ) := unRound (narrowed u (chosenCarry u))
def mantScale (u : ℕ) (e : ℤ) : ℤ := e-(chosenCarry u).toNat

theorem div_scale (e : ℤ) (c : Bool) (r : ℚ) :
    (divisor c:ℚ) * (r*2^(e-(c.toNat:ℤ))) = r*2^(e+2) := by
  cases c <;> simp [divisor,zpow_add₀ (by norm_num : (2:ℚ)≠0),
    zpow_sub₀ (by norm_num : (2:ℚ)≠0)] <;> ring

theorem intermediate (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17)
    (lo : -343≤p) (hi : p≤308) (shift : productShift d p<64) :
    uscale (d*2^(64-bitCount d)) (productShift d p) p =
        exactJam ((d:ℚ)*10^p*2^(binaryShift d p+2)) := by
  obtain ⟨_,yp,yb,eq⟩ := normalize17 d hd hs
  obtain ⟨slo,scale⟩ := product_scale d p hd hs
  rw [eq,uscale_jam _ _ p yp yb lo hi slo shift,scale]

/-- A shift of at least 64 discards the entire high product. Either value
    of the sticky bit rounds to zero. -/
theorem wide_word (x s : ℕ) (p : ℤ) (large : 64≤s) :
    uscale x s p ≤ 1 := by
  unfold uscale
  dsimp only
  rw [ite_eq_right (show ¬s<64 by omega),Nat.zero_or]
  exact Bool.toNat_le _

theorem tiny (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17) (lo : -343≤p) (hi : p≤308)
    (sh : 64≤productShift d p) :
    (d:ℚ)*10^p*2^(binaryShift d p+2)<1 := by
  obtain ⟨_,_,yb,_⟩ := normalize17 d hd hs
  have yf : (normalizedY d:ℚ) < 2^57 := by exact_mod_cast yb
  obtain ⟨_,_,_,_,_,_,fh⟩ := table_window p lo hi
  have pos : (0:ℚ)<(2:ℚ)^(productShift d p)*W := by positivity
  have sp : (2:ℚ)^64 ≤ 2^(productShift d p) := pow_le_pow_right₀ (by norm_num) sh
  rw [←(product_scale d p hd hs).2]
  apply (div_lt_iff₀ pos).mpr
  have y0 : (0:ℚ)≤normalizedY d := Nat.cast_nonneg _
  have prod := mul_le_mul_of_nonneg_left fh.le y0
  norm_num [W] at sp ⊢
  linarith only [yf,sp,prod]

/-- Numerical fast path for every positive coefficient under 10^17 and
    every exponent admitted by the decimal scanner. Its actual returned
    word packs a mantissa which rounds to nearest-even on its selected
    grid. This includes shifts that eliminate every product bit. -/
theorem fast_numeric (d : ℕ) (p : ℤ) (hd : 0<d) (hs : d<10^17)
    (lo : -343≤p) (hi : p≤308) :
    let u := uscale (d*2^(64-bitCount d)) (productShift d p) p
    let e := mantScale u (binaryShift d p)
    fastRead d p = pack (resultMant u) (-e) ∧
      nearestCell ((d:ℚ)*10^p*2^e) (resultMant u) := by
  let e := binaryShift d p
  let u := uscale (d*2^(64-bitCount d)) (productShift d p) p
  let v : ℚ := (d:ℚ)*10^p*2^(mantScale u e)
  constructor
  · have eq : -(mantScale u e)=(chosenCarry u).toNat-e := by dsimp [mantScale]; omega
    change pack (resultMant u) ((chosenCarry u).toNat-e) = pack (resultMant u) (-(mantScale u e))
    rw [eq]
  · change nearestCell v (resultMant u)
    have vp : 0≤v := by dsimp [v]; positivity
    by_cases bounded : productShift d p<64
    · have raw := intermediate d p hd hs lo hi bounded
      have dv := div_scale e (chosenCarry u) ((d:ℚ)*10^p)
      have hh : exactJam ((divisor (chosenCarry u):ℚ)*v) = u :=
        (congrArg exactJam dv).trans raw.symm
      have h := final_rounding v vp (chosenCarry u)
      rwa [hh] at h
    · have high : 64≤productShift d p := by omega
      have less := tiny d p hd hs lo hi high
      have uw : u≤1 := wide_word _ _ _ high
      have no : chosenCarry u=false := by
        apply decide_eq_false; omega
      have mz : resultMant u=0 := by
        change unRound (narrowed u (chosenCarry u))=0
        rw [no]; interval_cases u <;> decide +kernel
      have ex : mantScale u e=e := by simp [mantScale,no]
      have eq : v*4=(d:ℚ)*10^p*2^(binaryShift d p+2) := by
        dsimp only [v]; rw [ex,zpow_add₀ (by norm_num : (2:ℚ)≠0)]; ring
      have lt : v<1/2 := by linarith
      rw [mz]; unfold nearestCell
      simp only [Nat.cast_zero,sub_zero,abs_of_nonneg vp]
      exact ⟨lt.le,fun _=>True.intro⟩

#print axioms fast_numeric
end LoadCheck
