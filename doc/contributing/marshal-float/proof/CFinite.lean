import CTuple
import CPad
import CDigits
namespace MarshalFloat.Target
open Zmij Gay
set_option maxHeartbeats 500000

/-- This is the exact shift of the pair of words returned by the generated
    arm64 multiply. The input to the multiplication fits the C 64-bit word. -/
theorem machine_window (p : Params) (f : ℕ) (hp : p.pow<2^128) (hs : p.shift≤6) (hf : f<2^53) :
    let z:=CProduct.product (p.pow/W) (p.pow%W) (f*2^p.shift)
    (z.1*W+z.2)/64=scaled p f := by
  have wh : p.pow/W<W := by dsimp only [W] at *; omega
  have wl : p.pow%W<W := Nat.mod_lt _ (by decide)
  have h:=CProduct.window_exact f _ _ p.shift hf wh wl hs
  have split : p.pow/W*W+p.pow%W=p.pow := Nat.div_add_mod' _ _
  rw [split] at h; exact h

private theorem sub_regular {f : ℕ} (h0 : 0<f) (hf : f<2^52) : binary64.Regular f (-1074) :=
  { pos:=h0, sig_lt:=by change f<2^53; omega, range:=by decide, normal_or_min:=Or.inr rfl }

private theorem zero_exp : (params 0).k= -324 := by decide +kernel
private theorem tiny (n : ℕ) (lo : 0<n) (hi : n<10) : 0<coeff (tuple (params 0) n) := by
  interval_cases n <;> decide +kernel
private theorem head_at_ten : 0<head (params 0) 10 := by decide +kernel

attribute [local irreducible] params

private theorem pad_shape {v : Tuple} {n : ℕ} {k : ℤ} (h : PadResult v 15 n k) (e : k= -324) : Shape v := by
  have lo:=h.lowerExp
  have hi:=h.upperExp
  refine ⟨h.lower,h.upper,h.digit,?_,?_⟩ <;> unfold pointExp <;> split <;> omega


private theorem coeff_bounds (t : Tuple) (h : t.sig<10^16)
    (hd : t.keep=true → t.last<10) : coeff t<10^17 := by
  cases k:t.keep <;> simp only [coeff,k,Bool.false_eq_true,ite_false,ite_true]
  · omega
  · have :=hd k; omega

theorem subnormal (f : ℕ) (h0 : 0<f) (hf : f<2^52) :
    let t:=tuple (params 0) f
    let v:=pad 15 (coeff t) t.exp
    Shape v ∧ canonical v=newDecimal f (-1074) := by
  let p:=params 0
  let t:=tuple p f
  have hr:=sub_regular h0 hf
  have base:=row_checked 0 (by decide)
  simp only [cell,decide_eq_true_eq] at base
  have pref:=prefix_bounds p f
  have up:=head_mono p (show f≤2^53-1 by omega)
  have hi : t.sig<10^16 := by have ub:=base.2.2.2.2.2.2.2.2.2.1; change head p (2^53-1)+1<10^16 at ub; exact lt_of_le_of_lt (pref.2.trans (Nat.add_le_add_right up 1)) ub
  have nine : t.keep=true → t.last<10 := fun k => (kept_digit 0 f (by decide) hr k).2
  have upper:=coeff_bounds t hi nine
  have positive : 0<coeff t := by
    by_cases h : f<10
    · exact tiny f h0 h
    have lower:=head_mono p (show 10≤f by omega)
    have nonzero : 0<t.sig := lt_of_lt_of_le (head_at_ten.trans_le lower) pref.1
    dsimp only [coeff]; omega
  have z:=pad_sound 15 (coeff t) t.exp positive upper (by omega)
  have e : t.exp= -324 := zero_exp
  have raw : canonical t=newDecimal f (-1074) := raw_canonical 0 f (by decide)
  exact ⟨pad_shape z e,z.same.trans raw⟩

def finiteTuple (raw frac : ℕ) : Tuple :=
  if raw=0 then
    let t:=tuple (params 0) frac
    pad 15 (coeff t) t.exp
  else if frac=0 then (params (raw-1)).asym else tuple (params (raw-1)) (2^52+frac)

def targetDecimal (raw frac : ℕ) : ℕ×ℤ :=
  if raw=0 then newDecimal frac (-1074)
  else if frac=0 then newPower ((raw:ℤ)-1075) else newDecimal (2^52+frac) ((raw:ℤ)-1075)

attribute [local irreducible] newDecimal newPower tuple canonical Shape

/-- Includes every nonzero finite binary64 magnitude, using raw IEEE fields
    and the same dispatch as the target do_write. -/
theorem finite (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    Shape (finiteTuple raw frac) ∧ canonical (finiteTuple raw frac)=targetDecimal raw frac := by
  by_cases z : raw=0
  · subst raw; simp only [finiteTuple,targetDecimal,ite_true]; exact subnormal frac (by omega) hf
  have i : raw-1<2046 := by omega
  have ex : ((raw-1:ℕ):ℤ)-1074=(raw:ℤ)-1075 := by omega
  by_cases eq : frac=0
  · have h:=row_checked (raw-1) i
    simp only [cell,decide_eq_true_eq] at h
    simp only [finiteTuple,targetDecimal,z,ite_false,eq,ite_true]
    obtain ⟨_,_,_,_,_,_,_,_,_,_,a,shape⟩:=h
    exact ⟨shape,a.trans (congrArg newPower ex)⟩
  · have reg : binary64.Regular (2^52+frac) (((raw-1:ℕ):ℤ)-1074) :=
      { pos:=by positivity, sig_lt:=by change 2^52+frac<2^53; omega, range:=by change -1074≤((raw-1:ℕ):ℤ)-1074 ∧ ((raw-1:ℕ):ℤ)-1074≤971; omega, normal_or_min:=Or.inl (by change 2^52<2^52+frac; omega) }
    simp only [finiteTuple,targetDecimal,z,ite_false,eq]
    constructor
    · exact normal_shape (raw-1) (2^52+frac) i reg (Nat.le_add_right _ _)
    · calc
        canonical (tuple (params (raw-1)) (2^52+frac)) = newDecimal (2^52+frac) (((raw-1:ℕ):ℤ)-1074) := raw_canonical (raw-1) (2^52+frac) i
        _ = newDecimal (2^52+frac) ((raw:ℤ)-1075) := congrArg (fun e : ℤ => newDecimal (2^52+frac) e) ex


/-- Removing zeroes on the right never changes the position of the most
    significant digit, including after subnormal padding. -/
theorem reduced_point (n : ℕ) (k : ℤ) (pos : 0<n) :
    (Nat.log 10 (reduceDecimal n k).1:ℤ)+(reduceDecimal n k).2=(Nat.log 10 n:ℤ)+k := by
  rw [reduceDecimal]; split
  next h =>
    have d : n/10*10=n := Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero h.2)
    have p : 0<n/10 := by omega
    rw [reduced_point _ _ p]
    have e : Nat.log 10 n=Nat.log 10 (n/10)+1  := (congrArg (Nat.log 10) d.symm).trans (Nat.log_mul_base (by decide : 1<10) p.ne')
    omega
  next => rfl
termination_by n

theorem printer_point (t : Tuple) (h : Shape t) :
    pointExp t=(Nat.log 10 (canonical t).1:ℤ)+(canonical t).2 := by
  unfold Shape at h
  obtain ⟨lo,hi,hd,_,_⟩:=h
  have low : 10*t.sig≤coeff t := Nat.le_add_right _ _
  have high : coeff t<10*t.sig+10 := by
    unfold coeff; split
    next h => have he:=(hd h).2; omega
    next => omega
  have pos : 0<coeff t := by omega
  rw [canonical,reduced_point _ _ pos]
  unfold pointExp
  split
  next more =>
    have l : Nat.log 10 (coeff t)=16 := Nat.log_eq_of_pow_le_of_lt_pow (by omega) (by omega)
    rw [l]; omega
  next fewer =>
    have l : Nat.log 10 (coeff t)=15 := Nat.log_eq_of_pow_le_of_lt_pow (by omega) (by omega)
    rw [l]; omega

#print axioms machine_window
#print axioms finite
#print axioms printer_point
end MarshalFloat.Target
