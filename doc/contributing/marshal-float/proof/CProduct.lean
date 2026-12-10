import CProductIR
import RegularBridge
import FloatDump

namespace MarshalFloat.CProduct
abbrev word : ℕ := 2^64

private theorem bound {a b : ℕ} (ha : a<word) (hb : b<word) :
    a*b ≤ (word-1)*(word-1) :=
  Nat.mul_le_mul (by omega) (by omega)

/-- The two actual returned/stored words represent floor(x*y / 2^64).
    This also bounds the high carry and all unsigned operations flagged nuw. -/
theorem product_exact (h l y : ℕ) (hh : h<word) (hl : l<word) (hy : y<word) :
    (product h l y).1*word+(product h l y).2 = (h*word+l)*y/word := by
  have bh := bound hy hh
  have bl := bound hy hl
  have split : (h*word+l)*y/word = y*l/word + y*h := by
    rw [show (h*word+l)*y=y*l+word*(y*h) by ring]
    exact Nat.add_mul_div_left _ _ (by decide)
  rw [split]
  dsimp only [product]
  change _ * word + _ = _
  by_cases hc : ((y*l%2^128/word%word + y*h%2^128%word)%word) < y*h%2^128%word
  · rw [ite_eq_left hc]; norm_num [word] at *; omega
  · rw [ite_eq_right hc]; norm_num [word] at *; omega

theorem tail_exact (x y c : ℕ) (hx : x<word) (hy : y<word) (hc : c<word) :
    tail x y c = (y*x+c)/word := by
  have bh := bound hy hx
  dsimp only [tail]
  norm_num [word] at *
  omega

theorem tenth_exact (x : ℕ) (hx : x≤2^62) : tenth x = x/10 := by
  by_cases hmax : x=2^62
  · subst x; decide +kernel
  let q := x/10
  let r := x%10
  have he : r+10*q=x := Nat.mod_add_div _ _
  have hr : r≤9 := by dsimp [r]; omega
  have hp : 4*q + r*1844674407370955162 < word := by
    have hlin : 10*(4*q + r*1844674407370955162) = 4*x+r*word := by
      rw [← he]; norm_num [word]; ring
    norm_num [word] at *; omega
  have ex : x*1844674407370955162 = (4*q + r*1844674407370955162)+word*q := by
    rw [← he]; norm_num [word]; ring
  have noWrap : x*1844674407370955162 < 2^128 := by norm_num at *; omega
  dsimp only [tenth]
  rw [Nat.mod_eq_of_lt noWrap,ex,Nat.add_mul_div_left _ _ (by decide : 0<word),
    Nat.div_eq_of_lt hp, Nat.zero_add, Nat.mod_eq_of_lt (by dsimp [q]; norm_num at *; omega)]

/-- The two-word source product, including the input shift, yields exactly
    the high-product window used by the shortest-decimal proof. -/
theorem window_exact (f h l s : ℕ) (hf : f<2^53) (hh : h<word) (hl : l<word) (hs : s≤6) :
    let z := product h l (f*2^s)
    (z.1*word+z.2)/2^6=window (f*(h*word+l)) s 6 := by
  have hpow : 2^s ≤ (2:ℕ)^6 := Nat.pow_le_pow_right (by decide) hs
  have hy : f*2^s<word := lt_of_le_of_lt (Nat.mul_le_mul (show f≤2^53-1 by omega) hpow) (by decide)
  dsimp only
  rw [product_exact h l _ hh hl hy]
  unfold window
  rw [show (h*word+l)*(f*2^s) = f*(h*word+l)*2^s by ring]
#print axioms product_exact
#print axioms tail_exact
#print axioms tenth_exact
#print axioms window_exact
end MarshalFloat.CProduct
