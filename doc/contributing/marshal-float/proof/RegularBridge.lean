import Zmij
import Headroom

namespace MarshalFloat
open Zmij

/-- Integer model of the return value of zmij.c's regular double path before
    normalization and decimal printing. p, s, and k come from the compiled
    power table, shift table, and decimal exponent calculation respectively. -/
def regularC (f p s : ℕ) (k : ℤ) : ℕ × ℤ :=
  let w := window (f*p) s 6
  let frac := w % 2^64
  let half := p / 2^64 / 2^(7-s) + (1 - f%2)
  let up : Bool := (frac + half) % 2^64 < frac
  let down : Bool := half > frac
  let dig := if frac = 2^62 then 2 else (frac*10 + (2^63+6)) / 2^64
  ((w / 2^64 + (if up then 1 else 0)) * 10 + (if up || down then 0 else dig), k)

private theorem halfFits {p s f : ℕ} (hp : p < 2^128) (hs : s ≤ 6) :
    p / 2^64 / 2^(7-s) + (1 - f%2) < 2^64 := by
  have hx : (2:ℕ) ≤ 2^(7-s) :=
    Nat.pow_le_pow_right (by decide : 0 < 2) (show 1 ≤ 7-s by omega)
  have hd : p / 2^64 / 2^(7-s) ≤ p / 2^64 / 2 := Nat.div_le_div_left hx (by decide)
  omega

theorem regular_agrees (f : ℕ) (e : ℤ) (he : -1074 ≤ e ∧ e ≤ 971) :
    regularC f (p10 e) (exponentShift e - 3) (binary64.decimalExponent e) = toDecimal f e := by
  let s := exponentShift e - 3
  obtain ⟨hlo, hhi⟩ := exponent_shift_range e he
  have hs : s+3 = exponentShift e := by dsimp [s]; omega
  have hsmall : s ≤ 6 := by dsimp [s]; omega
  have hw : window (f*p10 e) s 6 = scaledSignificand f e / 2^9 := by
    calc
      _ = window (f*p10 e) (s+3) (6+3) := (extraThree _ _ _).symm
      _ = _ := by rw [hs]; simp only [window, scaledSignificand, p10, Nat.mul_right_comm]
  have hi : window (f*p10 e) s 6 / 2^64 = integralPart f e := by
    rw [hw, Nat.div_div_eq_div_mul]; rfl
  have hf : window (f*p10 e) s 6 % 2^64 = fractionalPart f e := by rw [hw]; rfl
  have hh : p10 e / 2^64 / 2^(7-s) + (1-f%2) = halfUlp f e := by
    simp only [halfUlp, ← hs, sameHalfShift, p10]
  obtain ⟨hn, hn'⟩ := num_bounds e he
  have hp : p10 e < 2^128 := (binary64.power10_significand_bounds hn hn').2
  have hhalf : halfUlp f e < 2^64 := hh ▸ halfFits (f := f) hp hsmall
  have hfrac : fractionalPart f e < 2^64 := Nat.mod_lt _ (by decide)
  unfold regularC toDecimal toDecimalCandidates
  change _ = ((integralPart f e + _) * 10 + _, _)
  simp only [← show s = exponentShift e - 3 from rfl, hi, hf, hh, carry hfrac hhalf,
             biasedHalf, gt_iff_lt]

theorem regular_correct (f : ℕ) (e : ℤ) (hr : binary64.Regular f e) :
    let (d,k) := regularC f (p10 e) (exponentShift e - 3) (binary64.decimalExponent e)
    let (n,j) := reduceDecimal d k
    Shortest f e n j ∧ CorrectlyRounded f e n j := by
  rw [regular_agrees f e hr.range]
  exact Zmij.correct f e hr

#print axioms regular_correct
end MarshalFloat
