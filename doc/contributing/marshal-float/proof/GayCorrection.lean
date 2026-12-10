import GayDelta
import Restore

namespace LoadCheck.GayReader

/-- After a floating update, if the tentative value is on the wrong
    side of a midpoint, one single-ULP update is enough. Both directions
    and an exact tie are explicit; c>0 avoids saturating subtraction. -/
def oneStep (r : ℚ) (c : ℕ) : ℕ :=
  if |r-c| < 1/2 ∨ (|r-c|=1/2 ∧ c%2=0) then c
  else if (c:ℚ)<r then c+1 else c-1

theorem last_step (r : ℚ) (c : ℕ) (pos : 0<c) (dist : |r-c|<3/2) :
    nearestCell r (oneStep r c) := by
  obtain ⟨apart,bpart⟩ := abs_lt.mp dist
  unfold oneStep
  split
  · rename_i h
    rcases h with strict|⟨equal,parity⟩
    · exact ⟨strict.le,fun e=>(strict.ne e).elim⟩
    · exact ⟨equal.le,fun _=>parity⟩
  · rename_i h
    have far : (1/2:ℚ)≤|r-c| := le_of_not_gt (fun lt=>h (Or.inl lt))
    have odd : |r-c|=1/2 → c%2≠0 := fun eq par=>h (Or.inr ⟨eq,par⟩)
    split
    · rename_i plus
      simp only [abs_of_pos (sub_pos.mpr plus)] at far odd
      unfold nearestCell; push_cast
      refine ⟨abs_le.mpr ⟨by linarith,by linarith⟩,?_⟩
      intro tie
      rcases abs_eq (by norm_num : (0:ℚ)≤1/2) |>.mp tie with hp|hn
      · exfalso; linarith
      · have := odd (by linarith); omega
    · rename_i minus
      have nonpos : r-(c:ℚ)≤0 := by linarith
      simp only [abs_of_nonpos nonpos] at far odd
      unfold nearestCell; rw [Nat.cast_sub (by omega),Nat.cast_one]
      refine ⟨abs_le.mpr ⟨by linarith,by linarith⟩,?_⟩
      intro tie
      rcases abs_eq (by norm_num : (0:ℚ)≤1/2) |>.mp tie with hp|hn
      · have := odd (by linarith); omega
      · exfalso; linarith

theorem after_estimate (r approximate : ℚ) (c : ℕ) (cpos : 0<c)
    (near : |r-approximate| < 1/10000000)
    (applied : |approximate-c| ≤ 1) : nearestCell r (oneStep r c) := by
  have e := abs_lt.mp near; have a := abs_le.mp applied
  exact last_step _ _ cpos (abs_lt.mpr ⟨by linarith [e.1,a.1],by linarith [e.2,a.2]⟩)

/-- On a uniform interior grid an integral adjustment towards the
    decimal by at most one ULP is correct if ratio(delta,bs)<=2. -/
theorem forced_unit (r : ℚ) (c : ℕ) (cpos : 0<c) (outside : 1/2 < |r-c|)
    (ratio : ℚ) (h : |ratio-2*abs (r-c)| < 1/10000000) (small : ratio≤2) :
    nearestCell r (if (c:ℚ)<r then c+1 else c-1) := by
  obtain ⟨el,er⟩ := abs_lt.mp h
  have dist : |r-c|<3/2 := by linarith
  have candidate := last_step _ _ cpos dist
  simpa only [oneStep,ite_eq_right (show ¬(|r-c|<1/2 ∨ |r-c|=1/2 ∧ c%2=0) by
    rintro (h|⟨h,_⟩) <;> linarith)] using candidate

#print axioms last_step
#print axioms after_estimate
#print axioms forced_unit
end LoadCheck.GayReader
