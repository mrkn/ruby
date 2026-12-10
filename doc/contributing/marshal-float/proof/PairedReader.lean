import WireClasses

namespace LoadCheck.GayReader

/-- The actual finite list of checked words is the complement of
    interiorTarget, with the sign and decimal coefficient still free. -/
def onEdge (f : ℕ) : Prop :=
  if f<2^52 then 2^52-128≤f else f≤2^52+128 ∨ 2^53-128≤f

def wireCell (f : ℕ) (e : ℤ) (x : ℚ) : Prop :=
  let u:ℚ:=2^e
  let below := (f:ℚ)*u - (if f=2^52 ∧ e≠ -1074 then u/4 else u/2)
  let above := (f:ℚ)*u+u/2
  if f%2=0 then below≤x ∧ x≤above else below<x ∧ x<above

theorem edge_cell (f : ℕ) (e : ℤ) (x : ℚ) (h : cell (x/2^e) f)
    (hp : f=2^52 → powerInterval e x) : wireCell f e x := by
  let u:ℚ:=2^e
  have pos : 0<u := by dsimp [u]; positivity
  have key : |x-(f:ℚ)*u|/u=gap (x/u) f := by
    unfold gap
    rw [←abs_of_pos pos,←abs_div,abs_of_pos pos]
    push_cast
    congr 1
    field_simp
  have win: |x-(f:ℚ)*u|≤u/2 := by
    have bound:=h.1
    change gap (x/u) f≤1/2 at bound
    rw [←key] at bound
    linarith [(div_le_iff₀ pos).mp bound]
  by_cases special : f=2^52 ∧ e≠ -1074
  · obtain ⟨eq,ne⟩:=special
    have power:=hp eq
    subst f
    simpa [wireCell,ne,powerInterval,value,ulp] using power
  · simp only [wireCell,special,ite_false]
    by_cases even : f%2=0
    · rw [ite_eq_left even]
      obtain ⟨l,t⟩:=abs_le.mp win; dsimp [u] at *; constructor <;> linarith
    · rw [ite_eq_right even]
      have strict : |x-(f:ℚ)*u|<u/2 := by
        refine lt_of_le_of_ne win (fun eq=>even ?_)
        have tie : gap (x/u) f=1/2 := by rw [←key,eq]; field_simp
        exact_mod_cast h.2 tie
      obtain ⟨l,t⟩:=abs_lt.mp strict
      dsimp [u] at *; constructor <;> linarith

def slowSite (read : ℕ → ℤ → ℕ) (d : ℕ) (p e : ℤ) (s : Bool) : Prop :=
  ∃ (sc : ℤ) (z : ℤ → ℕ) (allow : ℤ → ℤ → Bool),
    0≤sc ∧ (∀ n, inside s n → n.toNat/2^(z n)*2^(z n)=n.toNat ∧ z n≤n.toNat.log2) ∧
    ∀ n, runProbes (physicalStep d p e sc s z allow) 3 (firstProbe d p e)=some n →
      read d p=pack n.toNat e

/-- Narrow machine and finite-enumeration interfaces. The infinite
    interior clause describes which code executed, without specifying
    its result word. The two finite clauses are executed on both builds. -/
structure OldSites (read : ℕ → ℤ → ℕ) : Prop where
  overflow (d : ℕ) (p : ℤ) : 0<d → d<10^17 → -343≤p → p≤308 →
    overflowMid≤(d:ℚ)*10^p → (d:ℚ)*10^p≤historicalMax → read d p=2047*2^52
  boundary (d f : ℕ) (p e : ℤ) : 0<d → d<10^17 → -343≤p → p≤308 →
    0<f → f<2^53 → -1074≤e → e≤971 → (f<2^52 → e= -1074) →
    onEdge f → wireCell f e ((d:ℚ)*10^p) → read d p=pack f e
  interior (d f : ℕ) (p e : ℤ) (s : Bool) : 0<d → d<10^17 → -343≤p → p≤308 →
    -1074≤e → e≤971 → (s=true → e= -1074) → interiorTarget s f →
    cell ((d:ℚ)*10^p/2^e) f →
      (∃ nd, d<10^nd ∧ nd≤15 ∧ (-22≤p ∧ p≤22+(15-nd:ℕ)) ∧ quickWord d nd p=some (read d p)) ∨
      slowSite read d p e s

theorem paired_decimal (read : ℕ → ℤ → ℕ) (sites : OldSites read)
    (d : ℕ) (p : ℤ) (hs : d<10^17) (rl : (2:ℚ)^(-1074:ℤ)/2<(d:ℚ)*10^p)
    (rh : (d:ℚ)*10^p≤historicalMax) : read d p=fastRead d p := by
  obtain ⟨dp,pl,ph⟩:=prefix_exponents d p hs rl rh
  rcases decimal_classes d p hs rl rh with ⟨ov,bits⟩|⟨f,e,fp,small,el,eh,sub,cell',power,packed⟩
  · exact (sites.overflow d p dp hs pl ph ov rh).trans bits.symm
  by_cases edge : onEdge f
  · exact (sites.boundary d f p e dp hs pl ph fp small el eh sub edge (edge_cell f e _ cell' power)).trans packed.symm
  let s:=decide (f<2^52)
  have smin : s=true → e= -1074 := fun h=>sub (of_decide_eq_true h)
  have inter : interiorTarget s f := by
    by_cases sf : f<2^52
    · have ed : ¬(2^52-128:ℕ)≤f := by simpa only [onEdge,ite_eq_left sf] using edge
      rw [show s=true from decide_eq_true sf]
      change 1≤(f:ℤ) ∧ (f:ℤ)<2^52-128
      omega
    · have ed : ¬(f≤2^52+128 ∨ 2^53-128≤f) := by simpa only [onEdge,ite_eq_right sf] using edge
      rw [show s=false from decide_eq_false sf]
      change 2^52+128<(f:ℤ) ∧ (f:ℤ)<2^53-128
      omega
  rcases sites.interior d f p e s dp hs pl ph el eh smin inter cell' with
    ⟨nd,digits,ndb,dom,ret⟩|⟨sc,z,allow,sn,split,run⟩
  · rw [returned_quick d nd p dp digits ndb dom] at ret
    exact (Option.some.inj ret).symm
  · have ret:=covered_interior d p e sc s f z allow dp pl ph el smin sn split inter cell'
    simpa only [Int.toNat_natCast] using (run f ret).trans packed.symm

#print axioms edge_cell
#print axioms paired_decimal
end LoadCheck.GayReader
