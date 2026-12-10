import Wire

namespace MarshalFloat.Gay

/-- Integer contents of Gay's working Bigints just before division. -/
structure Work where
  b : ℕ
  s : ℕ
  m : ℕ

/-- Construction in the regular, equal-margins case. d2b has removed t
    trailing binary zeros from the significand. bbits-i-1 = -(e+t).
    The shifts for the lower margin, numerator and divisor incorporate
    the same cancellation and machine-word alignment as the C source. -/
def work (u t : ℕ) (e k : ℤ) (align : ℕ) : Work :=
  let be := e+(t:ℤ)
  let b5 := (-k).toNat
  let s5 := k.toNat
  let b2 := be.toNat+b5
  let s2 := (-be).toNat+s5
  let extra := t+1
  let common := min b2 (s2+extra)
  let bs := b2+extra-common+align
  let ms := b2-common+align
  let ss := s2+extra-common+align
  ⟨u*5^b5*2^bs, 5^s5*2^ss, 5^b5*2^ms⟩

theorem setup (u t : ℕ) (e k : ℤ) (align : ℕ) :
    let w := work u t e k align
    Grid (u*2^t) e k w.s (w.b/w.s) (w.b%w.s) w.m := by
  let be := e+(t:ℤ)
  let b5 := (-k).toNat
  let s5 := k.toNat
  let b2 := be.toNat+b5
  let s2 := (-be).toNat+s5
  let common := min b2 (s2+(t+1))
  let ms := b2-common+align
  let ss := s2+(t+1)-common+align
  let bs := b2+(t+1)-common+align
  have hc : common ≤ b2 := Nat.min_le_left _ _
  have hc' : common ≤ s2+(t+1) := Nat.min_le_right _ _
  have hbs : bs = ms+(t+1) := by dsimp only [bs,ms]; omega
  have hbase : (b2:ℤ)-s2 = be-k := by dsimp [b2,s2,b5,s5]; omega
  have hx : e + -k + (ss:ℤ) = 1+(ms:ℤ) := by dsimp only [ms,ss]; dsimp only [be] at hbase; omega
  have hq : -k+(s5:ℤ) = (b5:ℤ) := by dsimp [b5,s5]; omega
  have p2 : (2:ℚ)^e * 2^(-k) * 2^ss = 2*2^ms := by
    rw [← zpow_natCast (2:ℚ) ss, ← zpow_add₀ (by norm_num : (2:ℚ) ≠ 0),
        ← zpow_add₀ (by norm_num : (2:ℚ) ≠ 0), hx,
        zpow_add₀ (by norm_num : (2:ℚ) ≠ 0), zpow_one, zpow_natCast]
  have p5 : (5:ℚ)^(-k)*5^s5 = 5^b5 := by
    rw [← zpow_natCast (5:ℚ) s5, ← zpow_add₀ (by norm_num : (5:ℚ) ≠ 0), hq, zpow_natCast]
  let b := u*5^b5*2^bs
  let s := 5^s5*2^ss
  let m := 5^b5*2^ms
  change Grid (u*2^t) e k s (b/s) (b%s) m
  refine ⟨Nat.mod_lt _ (by dsimp [s]; positivity), by dsimp [m]; positivity, ?_, ?_⟩
  · have hb : b = 2*(u*2^t)*m := by
      dsimp only [b,m]; rw [hbs, pow_add, pow_succ]; ring
    rw [Nat.mul_comm, Nat.add_comm, Nat.mod_add_div]; exact hb
  · dsimp only [m,s,ulp]; push_cast
    rw [show (10:ℚ)=2*5 by norm_num, mul_zpow]
    calc
      _ = (2*2^ms)*(5:ℚ)^b5 := by ring
      _ = _ := by rw [← p2, ← p5]; ring

/-- If the decade estimate was one too high, C decrements it and multiplies
    both the numerator and the margin by ten before producing the first digit. -/
theorem adjust_decade {f s b m : ℕ} {e k : ℤ}
    (g : Grid f e k s (b/s) (b%s) m) :
    Grid f e (k-1) s (10*b/s) (10*b%s) (10*m) := by
  have gr := g.rem_lt
  have q : (b/s)*s+b%s = b := by rw [Nat.mul_comm, Nat.add_comm, Nat.mod_add_div]
  have q' : (10*b/s)*s+10*b%s = 10*b := by rw [Nat.mul_comm, Nat.add_comm, Nat.mod_add_div]
  refine ⟨Nat.mod_lt _ (by omega), by have := g.margin_pos; omega, ?_, (advance g).scale⟩
  rw [q',← q, g.center]; ring

/-- These working integers, at either end of the exponent correction, can be
    substituted for an abstract Grid in the byte-equality result. -/
theorem work_float_wire (f s b m : ℕ) (e k : ℤ) (negative : Bool)
    (hr : binary64.Regular f e) (g : Grid f e k s (b/s) (b%s) m)
    (hf : 10 ≤ f) (hval : value f e < (10:ℚ)^(k+1)) :
    floatWire negative (finish k (digits s (b/s) (b%s) m m (decide (f%2=0)))) =
      floatWire negative (newDecimal f e) := by
  obtain ⟨sh, rd⟩ := new_canonical f e hr
  exact congrArg (floatWire negative) (raw_digits g (leading_wider hf hval) (first_digit_bound g hval) sh rd)

#print axioms setup
#print axioms work_float_wire
end MarshalFloat.Gay
