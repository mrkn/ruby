import GayInterior

namespace LoadCheck.GayReader

/-- The occupied words supply a left-normalized 53-bit integer. -/
def head53 (n : ℕ) := if 52≤n.log2 then n/2^(n.log2-52) else n*2^(52-n.log2)

theorem physical_head (n : ℕ) :
    (head53 n:ℚ)*2^((n.log2:ℤ)-52)=(truncated53 n:ℚ) := by
  by_cases large : 52≤n.log2
  · simp only [head53,large,ite_true,truncated53,Nat.cast_mul]
    rw [show (n.log2:ℤ)-52=((n.log2-52:ℕ):ℤ) by omega,zpow_natCast,Nat.cast_pow,Nat.cast_ofNat]
  · have a : n.log2-52=0 := by omega
    simp only [head53,large,ite_false,truncated53,a,pow_zero,Nat.div_one,Nat.mul_one,Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat]
    rw [mul_assoc,←zpow_natCast (2:ℚ) (52-n.log2),←zpow_add₀ (by norm_num : (2:ℚ)≠0),
      show ((52-n.log2:ℕ):ℤ)+((n.log2:ℤ)-52)=0 by omega,zpow_zero,mul_one]

/-- The optimized ratio builds a binary64 with the first operand's higher
    exponent, and a second one with exponent zero. Both includes normalized
    fractions. The hardware division receives this quotient exactly. -/
theorem hardware_quotient (a b : ℕ) :
    ((head53 a:ℚ)*2^((a.log2:ℤ)-b.log2))/(head53 b:ℚ)=(truncated53 a:ℚ)/(truncated53 b:ℚ) := by
  rw [←physical_head a,←physical_head b]
  let u:ℚ:=2^((b.log2:ℤ)-52)
  have up : u≠0 := by dsimp [u]; positivity
  have scale : (2:ℚ)^((a.log2:ℤ)-b.log2)*u=2^((a.log2:ℤ)-52) := by
    dsimp [u]; rw [←zpow_add₀ (by norm_num : (2:ℚ)≠0)]; congr 1; omega
  rw [←scale,←mul_assoc]
  exact (mul_div_mul_right _ _ up).symm

#print axioms hardware_quotient
end LoadCheck.GayReader
