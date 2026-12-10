import Std

namespace MarshalFloat.Gay

inductive Choice where | lower | upper | nextDigit
deriving DecidableEq

/-- The interval accepts its endpoints just when the binary significand is even. -/
def admissible (distance margin : Nat) (binaryEven : Bool) : Prop :=
  distance < margin ∨ (distance = margin ∧ binaryEven = true)

/-- The stopping branches in missing/dtoa.c, mode 0, IEEE round-to-nearest.
    At a digit, r is the remainder after quorem, s the common denominator,
    and lo and hi are the lower and upper error margins. Carrying a 9 rounds
    to the upper candidate, regardless of how the decimal prefix is stored. -/
def select (r s lo hi digit : Nat) (binaryEven : Bool) : Choice :=
  if s - r = hi ∧ binaryEven then
    if digit = 9 ∨ lo < r then .upper else .lower
  else if r < lo ∨ (r = lo ∧ binaryEven) then
    if r = 0 then .lower
    else if s-r < hi ∧ (s < 2*r ∨ (s = 2*r ∧ digit%2 = 1)) then .upper
    else .lower
  else if s-r < hi then .upper else .nextDigit

/-- Whenever the loop stops, the chosen candidate falls in the binary
    rounding interval. It continues exactly when neither candidate fits.
    This theorem takes the scaled remainder and error margins as input. -/
theorem stop_is_sound (r s lo hi digit : Nat) (binaryEven : Bool) :
    match select r s lo hi digit binaryEven with
    | .lower => admissible r lo binaryEven
    | .upper => admissible (s-r) hi binaryEven
    | .nextDigit => ¬admissible r lo binaryEven ∧ ¬admissible (s-r) hi binaryEven := by
  cases h : select r s lo hi digit binaryEven <;>
    unfold select at h <;> (repeat' split at h) <;>
    simp_all [admissible] <;> omega

/-- The C comparison against s-hi (with a signed big-integer difference)
    is equivalent to comparing the upward distance with hi. This also covers
    a negative s-hi, for which the C code sets j1 to 1 directly. -/
theorem upper_distance {r s hi : Nat} (hr : r ≤ s) :
    ((hi > s ∨ (s-hi) < r) ↔ s-r < hi) ∧
    ((hi ≤ s ∧ r = s-hi) ↔ s-r = hi) := by omega

#print axioms stop_is_sound
end MarshalFloat.Gay
