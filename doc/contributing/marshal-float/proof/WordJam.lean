import WordBounds

namespace LoadCheck

private theorem exactJam_nat (q : ℕ) : exactJam (q:ℚ) = q := by simp [exactJam]
private theorem exactJam_between (v : ℚ) (q : ℕ) (f : ⌊v⌋₊=q) (neq : v≠q) :
    exactJam v = q|||1 := by unfold exactJam; rw [f,ite_eq_right neq]
attribute [local irreducible] uscale accumulated table factor

theorem uscale_jam (y s : ℕ) (p : ℤ) (hy : 2^56≤y) (hb : y<2^57)
    (hl : -343≤p) (hh : p≤308) (slo : 8≤s) (shi : s<64) :
    uscale (128*y) s p = exactJam (((y:ℚ)*factor p*2^72) / ((2:ℚ)^s*W)) := by
  let x := 128*y
  let g := 2^s
  have gpos : 0<g := by dsimp [g]; positivity
  have z : cellCode (accumulated x p) g (uscale x s p) := uscale_cell y s p hy hb hl hh slo shi
  let t : ℚ := (y:ℚ)*factor p*2^72
  let G : ℚ := (g:ℚ)*W
  have gp : (0:ℚ)<G := by dsimp [G]; positivity
  have cmp (q : ℕ) :
      let k : ℤ := (q:ℤ)*g*W
      (t<k ↔ accumulated x p<k) ∧
      (t=k ↔ k≤accumulated x p ∧ accumulated x p≤k+1) ∧
      ((k:ℚ)<t ↔ k+1<accumulated x p) := by
    have h := boundary_comparison p y (q*2^(s-8)) hl hh (by omega) hb
    have gid : g = 2^(s-8)*256 := by
      dsimp [g]; rw [←show (2:ℕ)^8=256 by decide,←pow_add]; congr 1; omega
    have unit : (((q*2^(s-8):ℕ):ℤ)*2^72) = (q:ℤ)*g*W := by
      rw [gid]; push_cast; ring
    simpa only [unit] using h
  have toRat (q:ℕ) : (((q:ℤ)*g*W:ℤ):ℚ) = q*G := by dsimp [G]; push_cast; ring
  suffices target : uscale x s p = exactJam (t/G) by
    simpa only [t,G,g,Nat.cast_pow,Nat.cast_ofNat] using target
  obtain ⟨q, h|h⟩ := z
  · have eq := (cmp q).2.1.mpr h.2
    rw [toRat] at eq
    have rat : t/G=q := (div_eq_iff gp.ne').mpr eq
    exact h.1.trans ((congrArg exactJam rat).trans (exactJam_nat q)).symm
  · have l := (cmp q).2.2.mpr h.2.1
    have u := (cmp (q+1)).1.mpr (by simpa only [Nat.cast_add,Nat.cast_one] using h.2.2)
    rw [toRat] at l u
    have l' := (lt_div_iff₀ gp).mpr l
    have u' := (div_lt_iff₀ gp).mpr u
    have nonneg : 0≤t/G := (Nat.cast_nonneg q).trans l'.le
    have floor : ⌊t/G⌋₊=q := (Nat.floor_eq_iff nonneg).mpr
      ⟨l'.le,by exact_mod_cast u'⟩
    exact h.1.trans (exactJam_between (t/G) q floor l'.ne').symm

#print axioms uscale_jam
end LoadCheck
