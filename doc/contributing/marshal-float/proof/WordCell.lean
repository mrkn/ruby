import JamSpec

namespace LoadCheck

def wordCode (a m b g : ℕ) : ℕ :=
  let correct := a%g=0
  let top := if correct ∧ m<b then (a+W-1)%W else a
  let sticky := !decide correct || decide ((m+W-b)%W>1)
  top/g ||| sticky.toNat

def cellCode (z : ℤ) (g code : ℕ) : Prop :=
  ∃ q : ℕ,
    (code=q ∧ (q:ℤ)*g*W≤z ∧ z≤(q:ℤ)*g*W+1) ∨
    (code=q|||1 ∧ (q:ℤ)*g*W+1<z ∧ z<((q:ℤ)+1)*g*W)

/-- Quotient/remainder proof of the skipped second product, borrow across
    64 bits, and sticky bit. It includes the residue equal to one. -/
theorem word_cell (a m b g : ℕ) (ga : 0<g) (ha : 0<a) (hw : a<W)
    (hm : m<W) (hb : b+1<W) :
    cellCode ((a:ℤ)*W+m-b) g (wordCode a m b g) := by
  let q := a/g
  let r := a%g
  have hr : r<g := Nat.mod_lt _ ga
  have dec : a=q*g+r := (Nat.div_add_mod' _ _).symm
  have hdec : (a:ℤ) = (q:ℤ)*g+r := by exact_mod_cast dec
  have hg : (0:ℤ)<g := by exact_mod_cast ga
  have hrg : (r:ℤ)<g := by exact_mod_cast hr
  have bound : (b:ℤ)+1<W := by exact_mod_cast hb
  have mbound : (m:ℤ)<W := by exact_mod_cast hm
  by_cases hz : r=0
  · have az : a%g=0 := hz
    have de : a=q*g := by omega
    have qpos : 0<q := Nat.pos_of_ne_zero (by
      intro h; rw [h,zero_mul] at de; exact ha.ne' de)
    by_cases borrow : m<b
    · have amod : (a+W-1)%W=a-1 := by unfold W at *; omega
      have low : 1<(m+W-b)%W := by unfold W at *; omega
      have div : (a-1)/g=q-1 := by
        apply Nat.div_eq_of_lt_le <;> first | omega | skip
        all_goals have hq : q = q-1+1 := by omega
        all_goals rw [hq,Nat.add_mul,one_mul] at de
        all_goals first | omega | (rw [Nat.add_mul,one_mul]; omega)
      refine ⟨q-1,Or.inr ⟨?_,?_,?_⟩⟩
      · simp only [wordCode,az,borrow,and_self,ite_true,decide_true,Bool.not_true,
          low,Bool.false_or,Bool.toNat_true,amod,div]
      · rw [Nat.cast_sub (by omega : 1≤q)]; push_cast
        unfold W at *
        rw [hdec]
        simp only [hz,Nat.cast_zero,add_zero]
        nlinarith
      · rw [Nat.cast_sub (by omega : 1≤q)]; push_cast
        rw [hdec]; simp only [hz,Nat.cast_zero,add_zero,sub_add_cancel]; omega
    · have diff : (m+W-b)%W=m-b := by unfold W at *; omega
      by_cases small : m-b≤1
      · refine ⟨q,Or.inl ⟨?_,?_,?_⟩⟩
        · simp [wordCode,az,borrow,diff,show ¬1<m-b by omega,q]
        · rw [hdec]; simp only [hz,Nat.cast_zero,add_zero]; omega
        · rw [hdec]; simp only [hz,Nat.cast_zero,add_zero]; omega
      · refine ⟨q,Or.inr ⟨?_,?_,?_⟩⟩
        · simp [wordCode,az,borrow,diff,show 1<m-b by omega,q]
        · rw [hdec]; simp only [hz,Nat.cast_zero,add_zero]; omega
        · rw [hdec]; simp only [hz,Nat.cast_zero,add_zero]; unfold W at *
          nlinarith [Nat.cast_nonneg (α:=ℤ) b]
  · have az : ¬a%g=0 := hz
    refine ⟨q,Or.inr ⟨?_,?_,?_⟩⟩
    · simp [wordCode,az,q]
    · have rp : (0:ℤ)<r := by exact_mod_cast (show 0<r by omega)
      rw [hdec]; unfold W at *
      nlinarith [Nat.cast_nonneg (α:=ℤ) m]
    · rw [hdec]; unfold W at *
      nlinarith [Nat.cast_nonneg (α:=ℤ) b]


#print axioms word_cell
end LoadCheck
