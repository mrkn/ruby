import CWordResult
namespace MarshalFloat.Words
/-- The configured source initializer has at most these powers of two and
    five. Seventeen subsequent multiplications by ten fit in 128 words. -/
theorem active_bits (u a b n : ℕ) (hu : u<2^53) (two : a≤2048) (five : b≤325) (steps : n≤17) :
    u*2^a*5^b*10^n<2^4096 := by
  have q : (5:ℕ)^b≤(2^3)^325 :=
    (Nat.pow_le_pow_left (by decide : 5≤2^3) b).trans (Nat.pow_le_pow_right (by decide : 0<2^3) five)
  have t : (10:ℕ)^n≤(2^4)^17 :=
    (Nat.pow_le_pow_left (by decide : 10≤2^4) n).trans (Nat.pow_le_pow_right (by decide : 0<2^4) steps)
  have v:=Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul hu.le (Nat.pow_le_pow_right (by decide : 0<2) two)) q) t
  exact lt_of_le_of_lt v (by decide +kernel)

theorem limbs_128 {xs : List ℕ} (h : Header xs) (bound : CQuorem.value xs<2^4096) :
    xs.length≤128 := by
  by_contra! long
  have p : 0<CQuorem.value xs := by by_contra! z; have := h.1 (by omega); omega
  have le:=Nat.pow_le_pow_right (by decide : 0<B) (show 128≤xs.length-1 by omega)
  have eq : B^128=(2:ℕ)^4096 := by decide +kernel
  rw [eq] at le
  exact (not_le.mpr bound) (le.trans (h.2 p))

#print axioms active_bits
#print axioms limbs_128
end MarshalFloat.Words
