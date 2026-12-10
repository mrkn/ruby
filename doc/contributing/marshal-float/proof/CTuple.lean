import CTable
namespace MarshalFloat.Target
open Zmij Gay
attribute [local irreducible] params
set_option maxHeartbeats 1200000
theorem raw_eq (i f : ℕ) (hi : i<2046) :
    (coeff (tuple (params i) f), (tuple (params i) f).exp) = toDecimal f ((i:ℤ)-1074) := by
  let e:ℤ:=(i:ℤ)-1074
  have h:=row_checked i hi
  simp only [cell,decide_eq_true_eq] at h
  have eq : (coeff (tuple (params i) f),(tuple (params i) f).exp) =
      regularC f (params i).pow (params i).shift (params i).k := by
    let v:=scaled (params i) f
    let h:=(params i).pow/W/2^(7-(params i).shift)+(1-f%2)
    let u : Bool:=decide ((v%W+h)%W<v%W)
    let l : Bool:=decide (h>v%W)
    let a := v/W + (if u then 1 else 0)
    let n := if v%W=2^62 then 2 else (v%W*10+(2^63+6))/W
    change (10*a+(if !(u||l) then n else 0),_) = (a*10 + (if u||l then 0 else n),_)
    cases ht : (u||l) <;> simp [Nat.mul_comm] <;> rfl
  rw [eq,h.1,h.2.1,h.2.2.1]
  exact regular_agrees _ _ ⟨by omega,by omega⟩

theorem raw_canonical (i f : ℕ) (hi : i<2046) :
    canonical (tuple (params i) f) = newDecimal f ((i:ℤ)-1074) := by
  have h:=raw_eq i f hi
  unfold canonical newDecimal
  rw [regular_agrees _ _ ⟨by omega,by omega⟩,←h]

/-- Retaining a last digit forces it into 1..9. A zero digit, or a ten
    that carries, would give a coarse round-tripping candidate. -/
private theorem reduce_value' (d : ℕ) (k : ℤ) :
    ((reduceDecimal d k).1:ℚ)*10^(reduceDecimal d k).2 = (d:ℚ)*10^k := by
  rw [reduceDecimal]
  split
  next h =>
    rw [reduce_value',zpow_add_one₀ (by norm_num : (10:ℚ)≠0)]
    have eq : d/10*10=d := Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero h.2)
    have rat : (d:ℚ)=((d/10:ℕ):ℚ)*10 := by exact_mod_cast eq.symm
    calc
      _ = (((d/10:ℕ):ℚ)*10)*10^k := by ring
      _ = _ := by rw [←rat]
  next => rfl
termination_by d

private theorem half_fits (pow sh f : ℕ) (hp : pow<2^128) (hs : sh≤6) :
    pow/W/2^(7-sh)+(1-f%2)<W := by
  have hs' : (2:ℕ)≤2^(7-sh) := Nat.pow_le_pow_right (by decide : 0<(2:ℕ)) (show 1≤7-sh by omega)
  have h : pow/W/2^(7-sh)≤pow/W/2 := Nat.div_le_div_left hs' (by decide : 0<2)
  dsimp only [W] at *; omega

private theorem trim_flag (p : Params) (f : ℕ) (e : ℤ) (hr : -1074≤e ∧ e≤971)
    (ps : p.shift=exponentShift e-3) (pp : p.pow=p10 e) (hs : p.shift≤6) (hp : p.pow<2^128) :
    (tuple p f).keep= !((toDecimalCandidates f e).roundUp || (toDecimalCandidates f e).roundDown) := by
  have bound:=exponent_shift_range e hr
  have hs' : p.shift+3=exponentShift e := by omega
  have hw : scaled p f=scaledSignificand f e/2^9 := by
    change window (f*p.pow) p.shift 6 = _
    rw [←extraThree (f*p.pow) p.shift 6,hs',pp]
    simp only [window,scaledSignificand,p10,Nat.mul_right_comm]
  have frac : scaled p f%W=fractionalPart f e := by rw [hw]; rfl
  have hh : p.pow/W/2^(7-p.shift)+(1-f%2)=halfUlp f e := by
    simp only [halfUlp,←hs',sameHalfShift,pp,p10]
  have hf : fractionalPart f e<W := by rw [←frac]; exact Nat.mod_lt _ (by decide)
  have hhalf : halfUlp f e<W := hh ▸ half_fits _ _ _ hp hs
  simp only [tuple,frac,hh,carry hf hhalf,toDecimalCandidates,gt_iff_lt]

theorem last_le_ten (p : Params) (f : ℕ) : (tuple p f).last≤10 := by
  let x:=scaled p f%W
  have h : x<W := Nat.mod_lt _ (by decide)
  change (if x=2^62 then 2 else (x*10+(2^63+6))/W)≤10
  split <;> dsimp only [W] at * <;> omega

private theorem coefficient_not_multiple (f : ℕ) (e : ℤ) (hr : binary64.Regular f e)
    (t : Tuple) (ck : canonical t=newDecimal f e) (ek : t.exp=binary64.decimalExponent e)
    (nt : ((toDecimalCandidates f e).roundUp || (toDecimalCandidates f e).roundDown)=false) :
    coeff t%10≠0 := by
  let decValue (x : ℕ×ℤ) : ℚ:=(x.1:ℚ)*10^x.2
  have eq : decValue (newDecimal f e)=(coeff t:ℚ)*10^(binary64.decimalExponent e) := calc
    _ = decValue (canonical t) := congrArg decValue ck.symm
    _ = (coeff t:ℚ)*10^t.exp := reduce_value' _ _
    _ = _ := congrArg (fun k : ℤ => (coeff t:ℚ)*10^k) ek
  have rt : Roundtrips f e (decValue (newDecimal f e)) := (new_canonical f e hr).1.1
  intro hd
  have bad := trim_of_coarse_roundtrip f e hr (coeff t) hd (eq ▸ rt)
  exact Bool.noConfusion (nt.symm.trans bad)

private theorem digit_range (t : Tuple) (k : t.keep=true) (nd : coeff t%10≠0) (le : t.last≤10) :
    0<t.last ∧ t.last<10 := by
  simp only [coeff,k,ite_true] at nd
  omega

theorem kept_digit (i f : ℕ) (hi : i<2046) (hr : binary64.Regular f ((i:ℤ)-1074))
    (keep : (tuple (params i) f).keep=true) :
    0<(tuple (params i) f).last ∧ (tuple (params i) f).last<10 := by
  have r0:=row_checked i hi
  simp only [cell,decide_eq_true_eq] at r0
  have flag:=trim_flag (params i) f ((i:ℤ)-1074) hr.range r0.2.1 r0.2.2.1 r0.2.2.2.2.1 r0.2.2.2.2.2.1
  have nt : ((toDecimalCandidates f ((i:ℤ)-1074)).roundUp || (toDecimalCandidates f ((i:ℤ)-1074)).roundDown)=false :=
    by simpa only [Bool.not_eq_true'] using (flag.symm.trans keep)
  exact digit_range _ keep (coefficient_not_multiple f _ hr _ (raw_canonical i f hi) r0.1 nt) (last_le_ten _ _)

theorem normal_shape (i f : ℕ) (hi : i<2046) (hr : binary64.Regular f ((i:ℤ)-1074))
    (hl : 2^52≤f) : Shape (tuple (params i) f) := by
  have h:=row_checked i hi
  simp only [cell,decide_eq_true_eq] at h
  have mf:=prefix_bounds (params i) f
  have h0:=head_mono (params i) hl
  have h1:=head_mono (params i) (show f≤2^53-1 by have := hr.sig_lt; change f<2^53 at this; omega)
  have e : (tuple (params i) f).exp=(params i).k := rfl
  refine ⟨by omega,by omega,kept_digit i f hi hr,?_,?_⟩ <;> unfold pointExp <;> rw [e] <;> split <;> omega

#print axioms normal_shape
end MarshalFloat.Target
