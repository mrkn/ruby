import OldInstructions

namespace MarshalFloat.IEEEGrid
open CEstimate

private theorem product_a (d : ℤ) :
    (d*2^76)*c1 = (d*slope)*unit := by
  norm_num [c1,slope,unit]; ring

private theorem product_b (i : ℤ) :
    (i*unit)*c3 = (i*logTwo)*unit := by ring

private theorem sub_exact (i : ℤ) (m : ℕ) (lo : base≤m) (hi : m<top) :
    gridRound ((normalized i m:ℤ)*2^76+c0) = ((normalized i m:ℤ)-halfway)*2^76 := by
  let d := (normalized i m:ℤ)-halfway
  have lim := normalization_bounds i m
  have bound : d.natAbs < 2^53 := by
    have : -2^53 < d ∧ d < 2^53 := by
      dsimp [d,base,top,halfway] at *
      split at lim <;> omega
    omega
  have eq : (normalized i m:ℤ)*2^76+c0 = d*2^76 := by
    dsimp [d,c0,halfway]; ring
  rw [eq,grid_multiple _ _ bound]

private theorem last_cast (y : ℤ) :
    (if decide (y < c4) && decide (y ≠ y.tdiv unit * unit) then (-1:ℤ) else 0)+y.tdiv unit =
    castAndDecrement y := by
  simp only [c4,Bool.and_eq_true,decide_eq_true_eq,castAndDecrement]
  split <;> omega

/-- Every SSA result, including the floor adjustment, is at the exponent
    used by the error and table-correction proofs. Both legal contractions
    at each fmuladd are independent. -/
theorem estimate_ssa_eq (i : ℤ) (m : ℕ) (fa fb : Bool) (lo : base≤m) (hi : m<top) :
    evalSSA i (normalized i m) fa fb =
      (evaluation i m fa fb, castAndDecrement (evaluation i m fa fb)) := by
  dsimp only [evalSSA]
  rw [sub_exact i m lo hi]
  simp only [ma,product_a,product_b,Int.mul_ediv_cancel _ (show unit≠0 by decide),
    grid_eq,show c2=intercept by decide]
  exact Prod.ext rfl (last_cast _)

/-- All exact and rounded intermediates used to interpret the LLVM floating
    operations lie on the verified 2^-128 grid with at most 138 magnitude bits.
    In particular the argument to the signed 32-bit cast stays in range. -/
theorem operand_domain (i : ℤ) (m : ℕ) (fa fb : Bool) (il : -1074≤i) (ih : i≤1023)
    (ml : base≤m) (mh : m<top) :
    let d := (normalized i m:ℤ)-halfway
    let a := d*slope
    let b := i*logTwo
    let a' := if fa then a else rne a
    let b' := if fb then b else rne b
    let t := rne (a'+intercept)
    let v := rne (b'+t)
    (∀ x ∈ [d*2^76,a,a'+intercept,b,b'+t,v], x.natAbs < 2^138) ∧
    (-2147483647*unit < v ∧ v < 2147483647*unit) := by
  dsimp only
  let d := (normalized i m:ℤ)-halfway
  let a := d*slope
  let b := i*logTwo
  let aa := if fa then a else rne a
  let bb := if fb then b else rne b
  let t := rne (aa+intercept)
  have norm := normalization_bounds i m
  have md : -(2^52:ℤ) ≤ d ∧ d ≤ 2^52 := by
    dsimp [d,base,top,halfway] at *; split at norm <;> omega
  have ba : -unit ≤ a ∧ a ≤ unit := by dsimp [a,slope,unit]; omega
  have bc : -400*unit ≤ b ∧ b ≤ 400*unit := by dsimp [b,logTwo,unit]; omega
  have ea := round_error (x:=a) (by dsimp [unit] at *; omega) (by dsimp [unit] at *; omega)
  have eb := round_error (x:=b) (by dsimp [unit] at *; omega) (by dsimp [unit] at *; omega)
  have aa' : -oneUlp ≤ aa-a ∧ aa-a ≤ oneUlp := by dsimp [aa]; split <;> omega
  have bb' : -oneUlp ≤ bb-b ∧ bb-b ≤ oneUlp := by dsimp [bb]; split <;> omega
  have et := round_error (x:=aa+intercept) (by dsimp [unit,oneUlp,intercept] at *; omega)
    (by dsimp [unit,oneUlp,intercept] at *; omega)
  change -oneUlp ≤ t-(aa+intercept) ∧ t-(aa+intercept) ≤ oneUlp at et
  have ev := round_error (x:=bb+t) (by dsimp [unit,oneUlp,intercept] at *; omega)
    (by dsimp [unit,oneUlp,intercept] at *; omega)
  change (∀ x ∈ [d*2^76,a,aa+intercept,b,bb+t,rne (bb+t)], x.natAbs<2^138) ∧ _
  constructor
  · intro x hx
    simp only [List.mem_cons,List.not_mem_nil,or_false] at hx
    rcases hx with rfl|rfl|rfl|rfl|rfl|rfl <;> dsimp only [unit,oneUlp,intercept] at * <;> omega
  · change -2147483647*unit < rne (bb+t) ∧ rne (bb+t) < 2147483647*unit
    dsimp only [unit,oneUlp,intercept] at *; omega

/-- Decade dispatch directly from the extracted SSA, including asymmetric
    powers and subnormal inputs. The exact correction can be deferred to
    the bigint branch when the fast powers-of-ten table is out of range. -/
theorem old_entry_decade (f : ℕ) (e : ℤ) (fa fb : Bool) (hf : 0<f) (hu : f<2^53)
    (bounds : -1074≤e ∧ e≤971) :
    let i := normalizedI f e
    let m := normalizedM f
    let k := (evalSSA i (normalized i m) fa fb).2
    k=OldSmall.firstEstimate f e fa fb ∧ -324≤k ∧ k≤309 ∧
      (if value f e < (10:ℚ)^k then k-1 else k) = Gay.leading f e := by
  dsimp only
  obtain ⟨lo,hi,_⟩ := normalized_value f e hf hu
  have lg := (Nat.log2_lt hf.ne').mpr hu
  have il : -1074≤normalizedI f e := by unfold normalizedI; omega
  have ih : normalizedI f e≤1023 := by unfold normalizedI; omega
  rw [estimate_ssa_eq _ _ _ _ lo hi]
  have range := estimate_range _ _ il ih lo hi fa fb
  exact ⟨rfl,range.1,range.2,leading_equal f e hf hu bounds.1 bounds.2 fa fb⟩

/-- Translate the joint d2b/normalization post, indexed by the position w of
    the high bit, into precisely the two input registers of evalSSA. -/
theorem entry_registers (f w : ℕ) (e : ℤ) (lo : 2^w≤f) (hi : f<2^(w+1)) :
    normalizedI f e=e+(w:ℤ) ∧
    normalized (normalizedI f e) (normalizedM f) =
      (if e+(w:ℤ) < -1022 then (f*2^(52-w))/2^21*2^21 else f*2^(52-w)) := by
  have pos : f≠0 := by
    have : 0<(2:ℕ)^w := by positivity
    omega
  have small := (Nat.log2_lt pos).mpr hi
  have large : w≤f.log2 := by
    by_contra! h
    have := (Nat.log2_lt pos).mp h
    omega
  have eq : f.log2=w := by omega
  simp only [normalizedI,normalizedM,normalized,eq]
  exact ⟨trivial,rfl⟩

#print axioms estimate_ssa_eq
#print axioms operand_domain
#print axioms old_entry_decade
#print axioms entry_registers
end MarshalFloat.IEEEGrid
