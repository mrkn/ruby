import CFinite
import CWire
namespace MarshalFloat.Target
open Zmij Gay
set_option maxHeartbeats 400000

/-- Recover the factor stripped off the right of a nonzero decimal. -/
private theorem factor (d : ℕ) (k : ℤ) (h : 0<d) :
    let v:=reduceDecimal d k
    ∃ z : ℕ, d=v.1*10^z ∧ v.2=k+z ∧ 0<v.1 ∧ v.1%10≠0 := by
  rw [reduceDecimal]; split
  next b =>
    have p : 0<d/10 := by omega
    have a : d/10*10=d := Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero b.2)
    obtain ⟨z,r,e,h,n⟩:=factor (d/10) (k+1) p
    refine ⟨z+1,?_,by push_cast; omega,h,n⟩
    calc
      d = (d/10)*10 := a.symm
      _ = ((reduceDecimal (d/10) (k+1)).1*10^z)*10 := congrArg (fun a : ℕ => a*10) r
      _ = (reduceDecimal (d/10) (k+1)).1*10^(z+1) := by rw [pow_succ]; ring
  next b => exact ⟨0,by simp,by simp,h,by simpa [h] using b⟩
termination_by d

/-- If the last digit is present it is already the canonical units digit.
    Otherwise the numeric prefix is the canonical printed coefficient with
    exactly z zeroes appended. Both cases supply the layout harness inputs. -/
theorem layout_digits (t : Tuple) (shape : Shape t) :
    let v:=canonical t
    0<v.1 ∧ v.1%10≠0 ∧ Nat.log 10 v.1<17 ∧
    (t.keep=true → v.1=10*t.sig+t.last ∧ v.2=t.exp ∧ 0<t.last ∧ t.last<10) ∧
    (t.keep=false → ∃ z : ℕ, t.sig=v.1*10^z ∧ v.2=t.exp+1+z) := by
  obtain ⟨lo,hi,last,_,_⟩:=shape
  have base : 0<t.sig := by omega
  have term : coeff t<10^17 := by
    unfold coeff; split
    next h => have :=(last h).2; omega
    next => omega
  have pos : 0<coeff t := lt_of_lt_of_le (Nat.mul_pos (by decide) base) (Nat.le_add_right _ _)
  obtain ⟨s,factorized,_,nz,units⟩:=factor (coeff t) t.exp pos
  change coeff t=(canonical t).1*10^s at factorized
  have le : (canonical t).1≤coeff t := by
    rw [factorized]; exact Nat.le_mul_of_pos_right _ (by positivity)
  have short:=Nat.log_lt_of_lt_pow nz.ne' (le.trans_lt term)
  refine ⟨nz,units,short,?_,?_⟩
  · intro k
    have range:=last k
    have eq : coeff t=10*t.sig+t.last := by simp [coeff,k]
    have h : (10*t.sig+t.last)%10≠0 := by omega
    simp only [canonical,eq]; rw [reduceDecimal]
    have unit : t.last%10≠0 := by omega
    simp [unit,range]
  · intro k
    have eq : coeff t=t.sig*10 := by simp [coeff,k,Nat.mul_comm]
    have ex : canonical t=reduceDecimal t.sig (t.exp+1) := by
      change reduceDecimal (coeff t) t.exp=_
      rw [eq,reduceDecimal]; simp [base]
    obtain ⟨i,d,e,_,_⟩:=factor t.sig (t.exp+1) base
    rw [ex]; exact ⟨i,d,e⟩

/-- Dividing the zero-padded prefix by powers of ten reads the same digits
    as its canonical coefficient. This identifies every retained NEON lane. -/
theorem padded_digit (x z j : ℕ) :
    (x*10^z)/10^(z+j)%10=x/10^j%10 := by
  rw [pow_add,←Nat.div_div_eq_div_mul,Nat.mul_div_cancel _ (by positivity)]

attribute [local irreducible] canonical Shape newDecimal newPower

def oldFinite (raw frac : ℕ) (neg : Bool) :=
  if raw=0 then floatWire neg (withInteger frac (-1074) (oldRaw frac (-1074) (leading frac (-1074))))
  else if frac=0 then
    let e:ℤ:=(raw:ℤ)-1075
    floatWire neg (withInteger (2^52) e (oldPower e))
  else
    let f:=2^52+frac
    let e:ℤ:=(raw:ℤ)-1075
    floatWire neg (withInteger f e (oldRaw f e (leading f e)))

theorem finite_wire (raw frac : ℕ) (neg : Bool) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    oldFinite raw frac neg = floatWire neg (canonical (finiteTuple raw frac)) := by
  rw [(finite raw frac hr hf nz).2]
  by_cases r : raw=0
  · subst raw
    simp only [oldFinite,targetDecimal,ite_true]
    apply withInteger_regular
    exact { pos:=by omega, sig_lt:=by change frac<2^53; omega, range:=by decide, normal_or_min:=Or.inr rfl }
  by_cases h : frac=0
  · have i : raw-1<2046 := by omega
    have e : ((raw-1:ℕ):ℤ)-1074=(raw:ℤ)-1075 := by omega
    simp only [oldFinite,targetDecimal,r,ite_false,h,ite_true]
    rw [←e]
    exact all_power_wire (raw-1) neg i
  · simp only [oldFinite,targetDecimal,r,ite_false,h]
    apply withInteger_regular
    exact { pos:=by positivity, sig_lt:=by change 2^52+frac<2^53; omega,
            range:=by change -1074≤(raw:ℤ)-1075 ∧ (raw:ℤ)-1075≤971; omega,
            normal_or_min:=Or.inl (by change 2^52<2^52+frac; omega) }

#print axioms layout_digits
#print axioms padded_digit
#print axioms finite_wire
end MarshalFloat.Target
