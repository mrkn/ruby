import CTable
namespace MarshalFloat.Target
open Zmij Gay
set_option maxHeartbeats 500000

def splitDecimal (n : ℕ) (k : ℤ) : Tuple := ⟨n/10,k,n%10,decide (n%10≠0)⟩

def pad : ℕ → ℕ → ℤ → Tuple
  | 0,n,k => splitDecimal n k
  | fuel+1,n,k => if n<10^15 then pad fuel (10*n) (k-1) else splitDecimal n k

theorem split_coeff (n : ℕ) (k : ℤ) : coeff (splitDecimal n k)=n := by
  unfold coeff splitDecimal
  split <;> simp_all <;> omega

theorem times10 (n : ℕ) (k : ℤ) (h : 0<n) :
    reduceDecimal (10*n) (k-1)=reduceDecimal n k := by
  rw [reduceDecimal]
  simp only [Nat.mul_pos_iff_of_pos_left (by decide : 0<10),h,Nat.mul_mod_right,
    and_self,ite_true,Nat.mul_div_cancel_left _ (by decide : 0<10),sub_add_cancel]

structure PadResult (t : Tuple) (fuel n : ℕ) (k : ℤ) : Prop where
  lower : 10^14≤t.sig
  upper : t.sig<10^16
  digit : t.keep=true → 0<t.last ∧ t.last<10
  lowerExp : k-(fuel:ℤ)≤t.exp
  upperExp : t.exp≤k
  same : canonical t=reduceDecimal n k

private theorem stopped (fuel n : ℕ) (k : ℤ) (lo : 10^15≤n) (hi : n<10^17) :
    PadResult (splitDecimal n k) fuel n k := by
  refine ⟨?_,?_,?_,?_,le_rfl,?_⟩
  · change 10^14≤n/10; omega
  · change n/10<10^16; omega
  · change decide (n%10≠0)=true → 0<n%10 ∧ n%10<10; simp only [decide_eq_true_eq]; omega
  · change k-(fuel:ℤ)≤k; omega
  · unfold canonical; rw [split_coeff]; rfl

/-- At each source iteration multiplying the coefficient by ten and reducing
    the exponent by one preserves the canonical decimal. The fuel bound
    ensures the actual guard is false when the fuel is exhausted. -/
theorem pad_sound (fuel n : ℕ) (k : ℤ) (pos : 0<n) (hi : n<10^17) (reach : 10^15≤n*10^fuel) :
    PadResult (pad fuel n k) fuel n k := by
  induction fuel generalizing n k with
  | zero => exact stopped 0 n k (by simpa using reach) hi
  | succ j ih =>
    rw [pad]; split
    next small =>
      have reach' : 10^15≤(10*n)*10^j := by
        rw [pow_succ] at reach; convert reach using 1 <;> ring
      have h:=ih (10*n) (k-1) (by omega) (by omega) reach'
      exact ⟨h.lower,h.upper,h.digit,by push_cast; have hh:=h.lowerExp; omega,
        by have hh:=h.upperExp; omega,h.same.trans (times10 n k pos)⟩
    next large => exact stopped (j+1) n k (by omega) hi

#print axioms pad_sound
end MarshalFloat.Target
