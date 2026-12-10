import Core

namespace MarshalFloat

theorem coarserGrid (d : ℕ) (k j : ℤ) (h : k ≤ j) :
    ∃ n : ℕ, (n : ℚ)*10^k = (d : ℚ)*10^j := by
  refine ⟨d * 10^(j-k).toNat, ?_⟩
  push_cast
  rw [mul_assoc, ← zpow_natCast (10 : ℚ), ← zpow_add₀ (by norm_num : (10:ℚ) ≠ 0),
      Int.toNat_of_nonneg (by omega)]
  congr 2
  omega

private theorem exponent_le {f a b : ℕ} {e k j : ℤ}
    (ha : Shortest f e a k) (hb : Shortest f e b j) : j ≤ k := by
  by_contra! h
  obtain ⟨n,hn⟩ := coarserGrid b (k+1) j (by omega)
  exact ha.2 n (hn ▸ hb.1)

private theorem noLarger {f a b : ℕ} {e k : ℤ}
    (ha : CorrectlyRounded f e a k) (hb : CorrectlyRounded f e b k)
    (hab : a < b) : False := by
  let t : ℚ := 10^k
  let v := value f e
  have ht : 0 < t := by dsimp [t]; positivity
  have hdist : |(a:ℚ)*t-v| = |(b:ℚ)*t-v| := le_antisymm (ha.1 b) (hb.1 a)
  have haeven : a%2=0 := (ha.2 b hdist).resolve_left (by omega)
  have hbeven : b%2=0 := (hb.2 a hdist.symm).resolve_left (by omega)
  have ha1b : a+1 < b := by omega
  have hleft : (a:ℚ)*t < ((a+1:ℕ):ℚ)*t := by
    apply mul_lt_mul_of_pos_right _ ht
    exact_mod_cast (show a < a+1 by omega)
  have hright : ((a+1:ℕ):ℚ)*t < (b:ℚ)*t := by
    apply mul_lt_mul_of_pos_right _ ht
    exact_mod_cast ha1b
  have mid := (abs_eq_abs.mp hdist).resolve_left (by linarith)
  have hneg : (a:ℚ)*t-v < 0 := by linarith
  have hcloser : |((a+1:ℕ):ℚ)*t-v| < |(a:ℚ)*t-v| := by
    rw [abs_of_neg hneg, abs_lt]
    constructor <;> linarith
  exact (not_lt_of_ge (ha.1 (a+1))) hcloser

/-- Two nearest, ties-to-even coefficients on a fixed grid coincide. -/
theorem coefficient_unique {f a b : ℕ} {e k : ℤ}
    (ra : CorrectlyRounded f e a k) (rb : CorrectlyRounded f e b k) : a = b := by
  rcases Nat.lt_trichotomy a b with h | h | h
  · exact (noLarger ra rb h).elim
  · exact h
  · exact (noLarger rb ra h).elim

/-- Matching both outputs to the same shortest / closest / ties-to-even
    specification suffices to establish equality of the normalized decimals. -/
theorem canonical_unique {f a b : ℕ} {e k j : ℤ}
    (sa : Shortest f e a k) (ra : CorrectlyRounded f e a k)
    (sb : Shortest f e b j) (rb : CorrectlyRounded f e b j) :
    a = b ∧ k = j := by
  have hj : k = j := le_antisymm (exponent_le sb sa) (exponent_le sa sb)
  subst j
  exact ⟨coefficient_unique ra rb, rfl⟩

#print axioms canonical_unique
end MarshalFloat
