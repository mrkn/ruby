import CSmall
namespace MarshalFloat.CSmall
open Gay
set_option maxHeartbeats 1000000

/-- In the C loop the divisor stays fixed. The next state is ten times
    the remainder. Return none only if the loop fails to exit in time. -/
def fixedLoop : ℕ → ℕ → ℕ → ℕ → Option (ℕ × ℕ)
  | 0, _, _, _ => none
  | j+1, n, d, p =>
    let y := (n:ℚ)/d
    let q := ⌊rounded y (places y)⌋.toNat
    let r := n-q*d
    let acc := 10*p+q
    if r=0 then some (acc,j) else fixedLoop j (10*r) d acc

private theorem align (j v t p : ℕ) (ht : 0<t) (hv : v < 10^(j+1))
    (hsmall : 10^j*t ≤ 10^14) :
    fixedLoop (j+1) (v*t) (10^j*t) p = some (integerDigits j v p) := by
  induction j generalizing v t p with
  | zero =>
    simp only [pow_zero,one_mul] at *
    have h := actual_digit (v*t) t ht hsmall (Nat.mul_lt_mul_of_pos_right hv ht)
    rw [fixedLoop, h, Int.toNat_natCast, Nat.mul_div_cancel _ ht, Nat.sub_self]
    rfl
  | succ j ih =>
    let d := 10^(j+1)
    have hd : 0<d := by dsimp [d]; positivity
    have bound : v*t < 10*(d*t) := by
      rw [pow_succ] at hv
      simpa only [d,Nat.mul_assoc,Nat.mul_left_comm,Nat.mul_comm] using
        (Nat.mul_lt_mul_of_pos_right hv ht)
    have digit := actual_digit (v*t) (d*t) (Nat.mul_pos hd ht) hsmall bound
    have qeq : v*t/(d*t)=v/d := Nat.mul_div_mul_right _ _ ht
    have eq : v*t-(v/d)*(d*t) = (v%d)*t := by
      rw [← Nat.mul_assoc, ← Nat.sub_mul]
      have rem := Nat.mod_add_div v d
      rw [Nat.mul_comm d (v/d)] at rem
      congr 1; omega
    change fixedLoop ((j+1)+1) (v*t) (d*t) p = some (integerDigits (j+1) v p)
    rw [fixedLoop]
    rw [digit,Int.toNat_natCast,qeq,eq]
    rw [integerDigits]
    change (if v%d*t=0 then _ else _) = some (if v%d=0 then _ else _)
    by_cases hz : v%d=0
    · simp only [hz,Nat.zero_mul,ite_true]; rfl
    · have nz := Nat.mul_ne_zero hz ht.ne'
      simp only [nz,hz,ite_false]
      have scaled : 10^j*(10*t)=d*t := by dsimp [d]; rw [pow_succ]; ring
      have next : 10*(v%d*t) = (v%d)*(10*t) := by ring
      rw [next,← scaled]
      exact ih (v%d) (10*t) _ (by omega) (Nat.mod_lt _ hd) (by rwa [scaled])

theorem fixed_terminates (k n p : ℕ) (h : n<10^(k+1)) (hk : k≤14) :
    fixedLoop (k+1) n (10^k) p = some (integerDigits k n p) := by
  simpa using align k n 1 p (by decide) h (by simp [Nat.pow_le_pow_right (by decide : 0<10) hk])

/-- The same fixed-divisor recurrence, with actual rounded quotient digits,
    produces the exact wire bytes of the new decimal model on its regular
    integer fast path. -/
theorem small_bytes (f n k : ℕ) (e : ℤ) (neg : Bool) (hr : binary64.Regular f e)
    (hv : value f e = n) (hn : 0<n) (h : n<10^(k+1)) (hk : k≤14) :
    (fixedLoop (k+1) n (10^k) 0).map (fun a => floatWire neg (a.1,(a.2:ℤ))) =
    some (floatWire neg (newDecimal f e)) := by
  rw [fixed_terminates _ _ _ h hk]
  have he := integer_float_wire _ _ _ _ neg hr hv hn h hk
  cases hpair : integerDigits k n 0 with
  | mk c j => simpa [hpair] using congrArg some (show floatWire neg (c,(j:ℤ)) = _ by simpa [hpair] using he)
#print axioms fixed_terminates
#print axioms small_bytes
end MarshalFloat.CSmall
