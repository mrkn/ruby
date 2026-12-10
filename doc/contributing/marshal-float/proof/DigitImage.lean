import ShiftImage
import DifferenceImage

namespace MarshalFloat.OldHeap
open Words CQuorem Gay

def chooseOrders (lower upper twice : Ordering) (zero even : Bool) (q : ℕ) : Choice :=
  if upper=.eq ∧ even then
    if q=9 ∨ lower=.gt then .upper else .lower
  else if lower=.lt ∨ (lower=.eq ∧ even) then
    if zero then .lower
    else if upper=.gt ∧ (twice=.gt ∨ (twice=.eq ∧ q%2=1)) then .upper else .lower
  else if upper=.gt then .upper else .nextDigit

/-- A selector state reads the actual residual and both margins. For the
    signed difference it can observe the sign, length and all payload words. -/
def fromHeap (r s lo hi delta : List ℕ) (even : Bool) (q : ℕ) : Choice :=
  chooseOrders (compareHeaders r lo)
    (if num s < num hi then .gt else compareHeaders r delta)
    (compareHeaders (shifted r 1) s)
    (decide (r.headD 0 = 0 ∧ r.length ≤ 1)) even q

theorem decision {r s lo hi delta : List ℕ} (rr : Rep r) (sr : PosRep s)
    (lr : PosRep lo) (dr : Rep delta)
    (mag : num s > num hi → num delta = num s-num hi)
    (equal : num s=num hi → delta=[0])
    (p f : ℕ) (even : Bool) (rem : num r<num s)
    (center : p*num s+num r=2*f*num hi) :
    fromHeap r s lo hi delta even (p%10) =
      select (num r) (num s) (num lo) (num hi) (p%10) even := by
  have low:=cmp_eq rr.bounded lr.bounded rr.header lr.header lr.pos
  have up:=upper_order rr.bounded rr.header dr.bounded dr.header mag equal
  obtain ⟨bd,hd,tw⟩:=shift_return rr.bounded rr.header 1
  have dbl:=cmp_eq bd sr.bounded hd sr.header sr.pos
  rw [tw,pow_one] at dbl
  rw [←same_choice even r.isEmpty rem lr.pos center]
  unfold fromHeap
  have zz : decide (r.headD 0 = 0 ∧ r.length ≤ 1) = decide (num r=0) := by
    by_cases z : num r=0
    · rw [decide_eq_true ((zero_header rr.header).mpr z),decide_eq_true z]
    · rw [decide_eq_false (mt (zero_header rr.header).mp z),decide_eq_false z]
  rw [low,up,dbl,zz]
  unfold chooseOrders sourceSelect
  simp only [decide_eq_true_eq]
  rfl

#print axioms decision
end MarshalFloat.OldHeap

