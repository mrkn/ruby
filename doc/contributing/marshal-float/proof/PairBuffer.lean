import CurrentInteger
import Mathlib.Data.Nat.Digits.Lemmas

namespace MarshalFloat.Gay

/-- In order of stores going backwards from buffer + 17. -/
def pairStores (n : ℕ) : List ℕ :=
  if n ≥ 100 then n%100%10 :: n%100/10 :: pairStores (n/100)
  else if n ≥ 10 then [n%10, n/10] else [n]
termination_by n
decreasing_by omega

theorem pair_stores_decimal (n : ℕ) (hn : 0<n) :
    pairStores n = Nat.digits 10 n := by
  induction n using Nat.strong_induction_on with
  | ind n ih =>
    rw [pairStores, Nat.digits_eq_cons_digits_div (by decide) hn.ne']
    by_cases h : 100 ≤ n
    · rw [ite_eq_left h, Nat.digits_eq_cons_digits_div (by decide) (show n/10 ≠ 0 by omega),
          ih _ (by omega) (by omega)]
      rw [show n%100%10=n%10 by omega, show n%100/10=n/10%10 by omega,
          show n/100=n/10/10 by omega]
    · rw [ite_eq_right h]
      by_cases h1 : 10 ≤ n
      · rw [ite_eq_left h1, Nat.digits_of_lt _ _ (by omega) (by omega)]
      · simp [h1, Nat.mod_eq_of_lt (show n < 10 by omega),
              Nat.div_eq_of_lt (show n < 10 by omega)]

/-- Walking last backwards over '0' in the C buffer. The point remains
    the length computed before those stores are dropped. -/
theorem trimmed_digits (n : ℕ) (hn : 0 < n) (j : ℤ) :
    let (c, k) := reduceDecimal n j
    (Nat.digits 10 n).dropWhile (· == 0) = Nat.digits 10 c ∧
      (Nat.digits 10 n).length + j = (Nat.digits 10 c).length + k := by
  induction n using Nat.strong_induction_on generalizing j with
  | ind n ih =>
    rw [reduceDecimal]
    by_cases hz : n%10 = 0
    · rw [ite_eq_left ⟨hn,hz⟩]
      have h := ih (n/10) (by omega) (by omega) (j+1)
      rw [Nat.digits_eq_cons_digits_div (by decide) hn.ne',hz]
      obtain ⟨c,k,he⟩ : ∃ c k, reduceDecimal (n/10) (j+1) = (c,k) := ⟨_,_,rfl⟩
      rw [he] at h ⊢
      simp only [List.dropWhile_cons, beq_self_eq_true, ↓reduceIte, List.length_cons,
        Nat.cast_add, Nat.cast_one] at *
      exact ⟨h.1,by linarith [h.2]⟩
    · rw [ite_eq_right (by simp [hz])]
      change (Nat.digits 10 n).dropWhile (· == 0) = Nat.digits 10 n ∧ _
      refine ⟨?_,rfl⟩
      rw [Nat.digits_eq_cons_digits_div (by decide) hn.ne']
      simp [hz]

theorem integer_span (n : ℕ) (hn : 0<n) (hr : n<2^53) :
    (pairStores n).length ≤ 16 ∧
    ((pairStores n).dropWhile (· == 0)) = Nat.digits 10 (reduceDecimal n 0).1 ∧
    ((pairStores n).length:ℤ) = (Nat.digits 10 (reduceDecimal n 0).1).length +
      (reduceDecimal n 0).2 := by
  rw [pair_stores_decimal n hn]
  have h := trimmed_digits n hn 0
  obtain ⟨c,k,he⟩ : ∃ c k, reduceDecimal n 0 = (c,k) := ⟨_,_,rfl⟩
  rw [he] at h ⊢
  refine ⟨(Nat.digits_length_le_iff (by decide) n).mpr (by omega),h.1,?_⟩
  simpa using h.2

#print axioms integer_span
end MarshalFloat.Gay
