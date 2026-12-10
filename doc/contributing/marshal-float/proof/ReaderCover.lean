import OldClosure

namespace LoadCheck.GayReader

noncomputable def nativeStart (d : ℕ) (p e : ℤ) : ℚ :=
  calcFactors (significant 2 52 d) (factors p)/raised p/(2:ℚ)^e
noncomputable def firstProbe (d : ℕ) (p e : ℤ) : ℤ :=
  max 1 ⌊nativeStart d p e⌋

theorem ordinate (r : ℚ) (w : ℤ) (positive : 1≤w) (hw : cell r w) : 1/2<r := by
  obtain ⟨l,h⟩:=abs_le.mp hw.1
  have wp : (1:ℚ)≤w := by exact_mod_cast positive
  by_contra! small
  have eq : (w:ℚ)=1 := by linarith
  have wi : w=1 := by exact_mod_cast eq
  have tie : gap r w=1/2 := by unfold gap; rw [show r-(w:ℚ)= -(1/2) by linarith]; norm_num
  have even:=hw.2 tie
  omega

theorem initial_cell (d : ℕ) (p e : ℤ) (s : Bool) (w : ℤ) (dp : 0<d)
    (low : -343≤p) (high : p≤308) (target : interiorTarget s w)
    (hw : cell ((d:ℚ)*10^p/2^e) w) :
    1/2<(d:ℚ)*10^p/2^e ∧ 1≤firstProbe d p e ∧ gap ((d:ℚ)*10^p/2^e) (firstProbe d p e)<34 ∧
    (if s then nativeStart d p e<2^52 else 2^52<nativeStart d p e ∧ nativeStart d p e<2^53) := by
  let u:ℚ:=2^e
  let r:ℚ:=(d:ℚ)*10^p/u
  let x:=nativeStart d p e
  have up : 0<u := by dsimp [u]; positivity
  have wp : 1≤w := by cases s <;> simp [interiorTarget] at target <;> omega
  have wp' : (w:ℚ)≤2^53-128 := by exact_mod_cast (show w≤(2:ℤ)^53-128 by cases s <;> simp [interiorTarget] at target <;> omega)
  have rp:=ordinate r w wp hw
  obtain ⟨hl,hu⟩:=abs_le.mp hw.1
  change -(1/2)≤r-w at hl; change r-w≤1/2 at hu
  have lim : r≤2^53 := by linarith
  have ub := (div_le_iff₀ up).mp lim
  have acc:=starting_bound d p u dp low high up ub
  have close : |x-r|<33 := by
    change |calcFactors (significant 2 52 d) (factors p)/raised p/u-(d:ℚ)*10^p/u|<33
    rw [←sub_div,abs_div,abs_of_pos up]
    exact (div_lt_iff₀ up).mpr acc
  obtain ⟨xl,xu⟩:=abs_lt.mp close
  have floorLo:=Int.floor_le x
  have floorHi:=Int.lt_floor_add_one x
  refine ⟨rp,le_max_left ..,?_,?_⟩
  · change |r-((max 1 ⌊x⌋:ℤ):ℚ)|<34
    by_cases lowfloor : ⌊x⌋≤1
    · rw [max_eq_left lowfloor,Int.cast_one]
      have l : (⌊x⌋:ℚ)≤1 := by exact_mod_cast lowfloor
      apply abs_lt.mpr; constructor <;> linarith
    · rw [max_eq_right (by omega)]; apply abs_lt.mpr; constructor <;> linarith
  · change (if s then x<2^52 else 2^52<x ∧ x<2^53)
    cases s <;> simp [interiorTarget] at target ⊢
    · have l : (2:ℚ)^52+128<w := by exact_mod_cast target.1
      constructor <;> linarith
    · have u : (w:ℚ)<2^52-128 := by exact_mod_cast target.2
      linarith

theorem covered_interior (d : ℕ) (p e sc : ℤ) (s : Bool) (w : ℤ) (z : ℤ → ℕ)
    (allow : ℤ → ℤ → Bool) (dp : 0<d) (low : -343≤p) (high : p≤308)
    (el : -1074≤e) (es : s=true → e= -1074) (sn : 0≤sc)
    (rep : ∀ n, inside s n → n.toNat/2^(z n)*2^(z n)=n.toNat ∧ z n≤n.toNat.log2)
    (target : interiorTarget s w) (hw : cell ((d:ℚ)*10^p/2^e) w) :
    runProbes (physicalStep d p e sc s z allow) 3 (firstProbe d p e)=some w := by
  obtain ⟨rp,cp,near,_⟩:=initial_cell d p e s w dp low high target hw
  exact interior_result d p e sc s w _ z allow el es sn rep target rp cp near.le hw

theorem scaled_tie_impossible (d : ℕ) (p : ℤ) (pl : -343≤p) (n : ℤ) (pos : 1≤n) :
    gap ((d:ℚ)*10^p/2^(-1074:ℤ)) n ≠ 1/2 := by
  intro half
  have base : (2:ℚ)^(-1074:ℤ)=2*(2:ℚ)^(-1075:ℤ) := by
    rw [show (-1074:ℤ)=1+(-1075) by decide,zpow_add₀ (by norm_num : (2:ℚ)≠0),zpow_one]
  have nonzero : (2:ℚ)^(-1074:ℤ)≠0 := by positivity
  have factor (m : ℕ) (eq : (d:ℚ)*10^p/2^(-1074:ℤ)=(m:ℚ)+1/2) : False := by
    apply no_subnormal_midpoint d m p pl
    have h: (d:ℚ)*10^p=((m:ℚ)+1/2)*2^(-1074:ℤ) := (div_eq_iff nonzero).mp eq
    rw [h,base]; ring
  unfold gap at half
  by_cases up : (n:ℚ)≤(d:ℚ)*10^p/2^(-1074:ℤ)
  · rw [abs_of_nonneg (sub_nonneg.mpr up)] at half
    apply factor n.toNat
    have h : (n.toNat:ℚ)=(n:ℚ) := by exact_mod_cast (Int.toNat_of_nonneg (by omega : 0≤n))
    rw [h]; linarith
  · rw [abs_of_nonpos (by linarith)] at half
    apply factor (n-1).toNat
    have h : ((n-1).toNat:ℚ)=(n:ℚ)-1 := by exact_mod_cast (Int.toNat_of_nonneg (by omega : 0≤n-1))
    rw [h]; linarith

#print axioms covered_interior
#print axioms scaled_tie_impossible
end LoadCheck.GayReader
