import CBigOps
import GayGrid
namespace MarshalFloat.Words
open Gay
/-- A zero remainder may have an empty active-word array. The signed
    difference S-mhi represents zero by a single zero word. cmp can then
    report less-than in a numerical tie. The center identity excludes 9. -/
theorem zero_upper_tie {f s p r hi : ℕ} (hs : 0<s) (eq : p*s+r=2*f*hi)
    (rz : r=0) (tie : s=hi) : p%10≠9 := by
  subst r; subst hi
  rw [Nat.add_zero] at eq
  have pe := Nat.eq_of_mul_eq_mul_right hs eq
  omega

private def upperCmp (r s hi : ℕ) (empty : Bool) : Ordering :=
  if s<hi then .gt else
  if r=0 ∧ s=hi ∧ empty then .lt else ord r (s-hi)

def sourceSelect (r s lo hi digit : ℕ) (even empty : Bool) : Choice :=
  let j:=ord r lo
  let j1:=upperCmp r s hi empty
  if j1=.eq ∧ even then
    if digit=9 ∨ j=.gt then .upper else .lower
  else if j=.lt ∨ (j=.eq ∧ even) then
    if r=0 then .lower
    else if j1=.gt ∧ (ord (2*r) s=.gt ∨ (ord (2*r) s=.eq ∧ digit%2=1)) then .upper else .lower
  else if j1=.gt then .upper else .nextDigit

private theorem ord_lt (a b : ℕ) : ord a b=.lt ↔ a<b  := by
  by_cases l:a<b <;> by_cases e:a=b <;> simp [ord,l,e] <;> omega
private theorem ord_eq (a b : ℕ) : ord a b=.eq ↔ a=b := by
  by_cases l:a<b <;> by_cases e:a=b <;> simp [ord,l,e] <;> omega
private theorem ord_gt (a b : ℕ) : ord a b=.gt ↔ b<a := by
  by_cases l:a<b <;> by_cases e:a=b <;> simp [ord,l,e] <;> omega

theorem same_choice {r s lo hi p f : ℕ} (even empty : Bool) (hr : r<s) (hl : 0<lo)
    (center : p*s+r=2*f*hi) :
    sourceSelect r s lo hi (p%10) even empty=select r s lo hi (p%10) even := by
  by_cases exceptional : r=0 ∧ s=hi ∧ empty=true
  · obtain ⟨rz,tie,em⟩:=exceptional
    have nd:=zero_upper_tie (by omega) center rz tie
    subst r; subst hi; subst empty
    cases even <;> simp [sourceSelect,upperCmp,ord_lt,ord_eq,ord_gt,select,hl,nd,Nat.ne_of_gt hl]
  · have up : upperCmp r s hi empty=.gt ↔ s-r<hi := by
      unfold upperCmp; split
      next h => simp; omega
      next h => simp only [exceptional,ite_false,ord_gt]; omega
    have tie : upperCmp r s hi empty=.eq ↔ s-r=hi := by
      unfold upperCmp; split
      next h => simp; omega
      next h => simp only [exceptional,ite_false,ord_eq]; omega
    simp only [sourceSelect,select,up,tie,ord_lt,ord_eq,ord_gt,show (2*r=s)=(s=2*r) by exact propext eq_comm]

#print axioms same_choice
end MarshalFloat.Words
