import Std

/- Integer model of the regular binary64 path in the vendored zmij.c.
   The C routine keeps six extra bits; upstream Zmij.lean keeps nine.
   The numerator here is the product of the binary significand and the
   normalized 128-bit power of ten. -/
namespace MarshalFloat

def window (product shift extra : Nat) : Nat :=
  product * 2 ^ shift / 2 ^ 64 / 2 ^ extra

/-- The extra three bits cancel even when the high-product operation truncates. -/
theorem extraThree (p s b : Nat) : window p (s + 3) (b + 3) = window p s b := by
  simp only [window, Nat.div_div_eq_div_mul, Nat.pow_add, ← Nat.mul_assoc]
  exact Nat.mul_div_mul_right _ _ (by decide : 0 < 2 ^ 3)

theorem sameParts (p s : Nat) :
    window p (s+3) 9 / 2^64 = window p s 6 / 2^64 ∧
    window p (s+3) 9 % 2^64 = window p s 6 % 2^64 := by
  rw [show 9 = 6+3 by decide, extraThree]
  exact ⟨rfl, rfl⟩

theorem sameHalfShift (s : Nat) : 10 - (s + 3) = 7 - s := by omega

/-- A 64-bit carry in the C comparison is the mathematical upper-edge test. -/
theorem carry {x y n : Nat} (hx : x < n) (hy : y < n) :
    (x+y) % n < x ↔ n ≤ x+y := by
  by_cases h : n ≤ x+y
  · rw [Nat.mod_eq_sub_mod h, Nat.mod_eq_of_lt (by omega : x+y-n < n)]
    omega
  · rw [Nat.mod_eq_of_lt (by omega : x+y < n)]
    omega

end MarshalFloat
