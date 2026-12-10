import Core
import ReaderKernel
import Mathlib.Tactic.IntervalCases

namespace LoadCheck

/-! For the positive, at-most-17-digit decimal fast path,
    x = d << (64 - bitLength d) is a multiple of 128.
    At the smallest right shift (s=8), the unrounded quantity is
    y * 10^p / 2^(floor(log2(10^p))+2), where y=x/128 < 2^57.
    This file bounds how closely this can approach an integer unless
    it is that integer. The certificates are checked by the kernel. -/

abbrev bound : Int := 2^57 - 1
abbrev precision : Int := 2^71

def factor (p : Int) : ℚ := (10:ℚ)^p / (2:ℚ)^(log2pow10 p + 2)

/-- Return the first continued-fraction convergent with large enough
    denominator, or the exact fraction. The proof verifies its properties. -/
def convergent : Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat × Nat
  | 0, _, _, _, _, a, b => (a,b)
  | fuel+1, n, m, a0, b0, a, b =>
    if m = 0 ∨ b > 2^57-1 then (a,b)
    else
      let k := n / m
      convergent fuel m (n%m) a b (k*a+a0) (k*b+b0)

def certOK (p : Int) : Bool :=
  let t := factor p
  let n := t.num
  let m : Int := t.den
  let (a,q) := convergent 128 n.toNat t.den 0 1 1 0
  decide (m ≤ precision ∨
    (bound < (q:Int) ∧ Int.gcd (q:Int) (a:Int) = 1 ∧
     precision * bound * |n*q - m*a| + (q:Int)*m < precision*m))

set_option maxHeartbeats 0 in
set_option maxRecDepth 8192 in
private theorem blocks (b : Nat) (h : b < 21) :
    (List.range (min 32 (652-32*b))).all (fun j => certOK ((32*b+j:Nat)-343:Int)) = true := by
  interval_cases b <;> decide +kernel

private theorem certs (p : Int) (hl : -343 ≤ p) (hh : p ≤ 308) : certOK p = true := by
  let i := (p+343).toNat
  have hi : i < 652 := by dsimp [i]; omega
  have hb : i/32 < 21 := by omega
  have hj : i%32 < min 32 (652-32*(i/32)) := by omega
  have h := List.all_eq_true.mp (blocks (i/32) hb) (i%32) (List.mem_range.mpr hj)
  have hx : (((32*(i/32)+i%32:Nat):Int)-343) = p := by dsimp [i]; omega
  simpa only [hx] using h

private theorem gap (n m y j a q : Int) (hm : 0 < m) (hy : 0 < y) (hy' : y ≤ bound)
    (h : m ≤ precision ∨ (bound < q ∧ Int.gcd q a = 1 ∧
      precision*bound*|n*q-m*a|+q*m < precision*m))
    (hne : n*y ≠ m*j) : m ≤ precision*|n*y-m*j| := by
  have hp : 0 < precision := by decide
  have hd : 1 ≤ |n*y-m*j| := by
    have := (abs_pos.mpr (sub_ne_zero.mpr hne))
    omega
  rcases h with h|⟨hq, hg, hsmall⟩
  · nlinarith
  by_contra! hc
  have hq0 : 0 < q := by omega
  have hleft := mul_le_mul_of_nonneg_right hy' (abs_nonneg (n*q-m*a))
  have hright := mul_lt_mul_of_pos_left hc hq0
  have hid : m*(a*y-q*j) = q*(n*y-m*j) - y*(n*q-m*a) := by ring
  have htri : m*|a*y-q*j| ≤ q*|n*y-m*j| + y*|n*q-m*a| := by
    calc
      _ = |m*(a*y-q*j)| := by rw [abs_mul, abs_of_pos hm]
      _ = |q*(n*y-m*j) - y*(n*q-m*a)| := congrArg abs hid
      _ ≤ _ := by
        simpa [abs_mul, abs_of_pos hq0, abs_of_pos hy] using
          (abs_sub_le (q*(n*y-m*j)) 0 (y*(n*q-m*a)))
  have hzero : a*y-q*j = 0 := by
    by_contra hn
    have hz := abs_pos.mpr hn
    have h1 : 1 ≤ |a*y-q*j| := by omega
    have h2 := mul_le_mul_of_nonneg_left h1 hm.le
    have h3 := mul_le_mul_of_nonneg_left htri hp.le
    have h4 := mul_le_mul_of_nonneg_left hleft hp.le
    nlinarith
  have hdvd : q ∣ a*y := ⟨j, by linarith⟩
  have := Int.le_of_dvd hy (Int.dvd_of_dvd_mul_right_of_gcd_one hdvd hg)
  omega

/-- Uniform exact-rational gap, quantified over all normalized significands
    and all integer boundaries. No enumeration of significands is needed. -/
theorem decimal_grid_separation (p y j : Int) (hl : -343 ≤ p) (hh : p ≤ 308)
    (hy : 0 < y) (hy' : y ≤ bound) :
    let n := (factor p).num
    let m : Int := (factor p).den
    n*y = m*j ∨ m ≤ precision*|n*y - m*j| := by
  dsimp only
  by_cases he : (factor p).num*y = ((factor p).den:Int)*j
  · exact Or.inl he
  apply Or.inr
  have hc := certs p hl hh
  simp only [certOK, decide_eq_true_eq] at hc
  exact gap _ _ _ _ _ _ (by exact_mod_cast (factor p).den_pos) hy hy' hc he

#print axioms decimal_grid_separation
end LoadCheck
