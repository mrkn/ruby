import PairedReader

namespace LoadCheck
open GayReader

/-- A long, zero-padded integer gives an even integer in the common
    product units. The error interval of width two determines its jam
    result even when the scanner kept 18 or 19 decimal digits. -/
theorem even_integer_jam (x s : ℕ) (p : ℤ) (n : ℕ) (xl : 2^63≤x) (xh : x+1<W)
    (pl : -343≤p) (ph : p≤308) (sh : s<64)
    (even : (x:ℚ)*factor p*2^65=2*(n:ℚ)) :
    uscale x s p=exactJam ((2*(n:ℚ))/((2:ℚ)^s*W)) := by
  let g:ℕ:=2^s
  let G:ℚ:=(g:ℚ)*W
  have pos : 0<G := by dsimp [G,g,W]; positivity
  let a:=accumulated x p
  have ⟨low,high⟩:=accumulated_bounds p x pl ph (by omega)
  rw [even] at low high
  have l : (2:ℤ)*(n:ℤ)≤a := by exact_mod_cast low
  have h : a<2*(n:ℤ)+2 := by exact_mod_cast high
  have evenG (j:ℤ) : j*(g:ℤ)*W=2*(j*(g:ℤ)*2^63) := by unfold W; push_cast; ring
  have asQ (j:ℕ) : (((j:ℤ)*(g:ℤ)*W:ℤ):ℚ)=j*G := by dsimp [G]; push_cast; ring
  have cast : (2:ℚ)^s*W=G := by dsimp [G,g]; push_cast; rfl
  rw [cast]
  obtain ⟨q,ins|ins⟩:=normalized_cell x s p xl xh pl ph sh
  · obtain ⟨r,lo,hi⟩:=ins
    change (q:ℤ)*g*W≤a at lo
    change a≤(q:ℤ)*g*W+1 at hi
    have eq : 2*(n:ℤ)=(q:ℤ)*g*W := by rw [evenG] at lo hi ⊢; omega
    have eq' : 2*(n:ℚ)=(q:ℚ)*G := by rw [←asQ]; exact_mod_cast eq
    rw [r,(div_eq_iff pos.ne').mpr eq']; simp [exactJam]
  · obtain ⟨r,lo,hi⟩:=ins
    change (q:ℤ)*g*W+1<a at lo
    change a<((q:ℤ)+1)*g*W at hi
    have aa : (q:ℤ)*g*W<2*(n:ℤ) := by omega
    have bb : 2*(n:ℤ)<((q+1:ℕ):ℤ)*g*W := by rw [Nat.cast_add,Nat.cast_one]; exact l.trans_lt hi
    have u : (q:ℚ)*G<2*(n:ℚ) := by rw [←asQ]; exact_mod_cast aa
    have v : ((q+1:ℕ):ℚ)*G>2*(n:ℚ) := by rw [←asQ]; exact_mod_cast bb
    have ql := (lt_div_iff₀ pos).mpr u
    have qh := (div_lt_iff₀ pos).mpr v
    have floor : ⌊2*(n:ℚ)/G⌋₊=q := (Nat.floor_eq_iff (by positivity)).mpr ⟨ql.le,by simpa using qh⟩
    rw [r,exactJam,floor,ite_eq_right ql.ne']

/-- The range certificate supplies equal final grid exponents after
    testing both actual carry thresholds. Numerical equality then follows
    from nearest-even uniqueness on a single grid. -/
theorem same_integer_grid (d k a : ℕ) (p : ℤ) (pos : 0<d) (sz : d<10^17) (kh : k≤15)
    (x : ℚ) (original : x=(d:ℚ)*10^(k:ℤ))
    (j : rawWord a p=exactJam (x*2^(binaryShift a p+2)))
    (grid : mantScale (rawWord a p) (binaryShift a p)=mantScale (rawWord d k) (binaryShift d k)) :
    fastRead a p=fastRead d k := by
  let u:=rawWord a p
  let e:=binaryShift a p
  let b:=mantScale u e
  have xp : 0≤x := by rw [original]; positivity
  have dv:=div_scale e (chosenCarry u) x
  have jj : exactJam ((divisor (chosenCarry u):ℚ)*(x*2^b))=u := (congrArg exactJam dv).trans j.symm
  have near:=final_rounding (x*2^b) (by positivity) (chosenCarry u)
  rw [jj] at near
  change nearestCell (x*2^b) (resultMant u) at near
  obtain ⟨packed,base⟩:=fast_numeric d k pos sz (by omega) (by omega)
  rw [←original] at base
  change nearestCell (x*2^(mantScale (rawWord d k) (binaryShift d k))) _ at base
  rw [←grid] at base
  have same:=nearest_unique _ _ _ near base
  have neg : (chosenCarry u).toNat-e= -b := by dsimp [b,mantScale]; omega
  change pack (resultMant u) ((chosenCarry u).toNat-e)=_
  rw [neg,same,packed]
  change pack _ (-(mantScale u e))=pack _ (-(mantScale (rawWord d k) (binaryShift d k)))
  rw [show mantScale u e=_ from grid]

/-- In a long fixed integer the old scanner uses 17 digits for its start
    and the whole integer for the Bigint. These denote the same ordinate. -/
theorem wide_old_interior (d k f : ℕ) (e : ℤ) (z : ℤ → ℕ) (allow : ℤ → ℤ → Bool)
    (dp : 0<d) (kh : k≤15) (el : -1074≤e)
    (rep : ∀ n, inside false n → n.toNat/2^(z n)*2^(z n)=n.toNat ∧ z n≤n.toNat.log2)
    (target : interiorTarget false f) (hw : cell ((d:ℚ)*10^(k:ℤ)/2^e) f) :
    runProbes (physicalStep (d*10^k) 0 e 0 false z allow) 3 (firstProbe d k e)=some f := by
  obtain ⟨rp,cp,near,_⟩:=initial_cell d k e false f dp (by omega) (by omega) target hw
  apply interior_result _ _ _ _ _ _ _ _ _ el (by simp) (by decide) rep target _ cp
  all_goals simp only [zpow_zero,mul_one,Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat] <;> first
    | simpa only [zpow_natCast] using rp
    | simpa only [zpow_natCast] using near.le
    | simpa only [zpow_natCast] using hw

#print axioms even_integer_jam
#print axioms same_integer_grid
#print axioms wide_old_interior
end LoadCheck
