import DumpAgreement

namespace MarshalFloat.Gay

/-- Mode 0 emits the coefficient as stored, except for a carry past the first
    digit. In the latter case Gay writes '1' and increments the decade. -/
def finish (k : ℤ) (result : ℕ × ℕ) : ℕ × ℤ :=
  let (c,places) := result
  if places = 0 ∧ c = 10 then (1,k+1) else (c,k-(places:ℤ))

private theorem first_choice {s p r m c : ℕ} {even : Bool}
    (h : Emits s even p r m m c 0) : c ≤ p+1 := by
  cases h <;> omega

private theorem short_prefix {d n : ℕ} (hd : d%10 ≠ 0) (hn : 0 < n)
    (hc : d*10^n ≤ 10) : d=1 ∧ n=1 := by
  have hdpos : 0 < d := by omega
  have hpow := Nat.le_mul_of_pos_left (10^n) hdpos
  have hone : n=1 := by
    by_contra! he
    have h100 := Nat.pow_le_pow_right (by decide : 0 < 10) (show 2 ≤ n by omega)
    norm_num at h100
    omega
  subst n
  simp only [pow_one] at hc
  omega

theorem raw_digits {f s p r m d : ℕ} {e k j : ℤ} (g : Grid f e k s p r m)
    (hc : ulp e < (10:ℚ)^k) (hp : p ≤ 9)
    (sh : Shortest f e d j) (rd : CorrectlyRounded f e d j) :
    finish k (digits s p r m m (decide (f%2=0))) = (d,j) := by
  have hr := already_reduced sh
  by_cases hj : j ≤ k
  · let n := (k-j).toNat
    have hk : j+(n:ℤ) = k := by dsimp [n]; omega
    have gg : Grid f e (j+(n:ℤ)) s p r m := hk ▸ g
    rw [result_of_run (scan_above n gg sh rd) g.rem_lt g.margin_pos]
    have hd : d ≠ 10 := by omega
    simp only [finish, hd, and_false, ↓reduceIte, Prod.mk.injEq, true_and]
    omega
  · let n := (j-k).toNat
    have hk : k+(n:ℤ) = j := by dsimp [n]; omega
    have hv : Roundtrips f e ((d:ℚ)*10^(k+n)) := hk ▸ sh.1
    have hem := scan_below g n hc hv
    have hbound := first_choice hem
    obtain ⟨hd,hn⟩ := short_prefix hr (by omega : 0 < n) (by omega : d*10^n ≤ 10)
    have he : k+1=j := by omega
    rw [result_of_run hem g.rem_lt g.margin_pos, hd, hn]
    simp [finish,he]

def oldRaw (f : ℕ) (e k : ℤ) : ℕ × ℤ :=
  let s := den e k
  let m := margin e k
  let a := 2*f*m
  finish k (digits s (a/s) (a%s) m m (decide (f%2=0)))

theorem first_digit_bound {f s p r m : ℕ} {e k : ℤ} (g : Grid f e k s p r m)
    (hs : value f e < (10:ℚ)^(k+1)) : p ≤ 9 := by
  have ht : (10:ℚ)^(k+1)*10^(-k) = 10 := by
    rw [← zpow_add₀ (by norm_num : (10:ℚ) ≠ 0), show k+1+-k=1 by omega, zpow_one]
  have hx := mul_lt_mul_of_pos_right hs (by positivity : 0 < (10:ℚ)^(-k))
  rw [scaled_center g, ht] at hx
  have hp : (p:ℚ) < 10 := by linarith [show (0:ℚ) ≤ (r:ℚ)/s by positivity]
  have h : p < 10 := by exact_mod_cast hp
  omega

/-- Arithmetic model of w_float. The length field of an ASCII binary64
    payload is a positive one-byte Marshal long. Include it and the tag. -/
def floatWire (negative : Bool) (dec : ℕ × ℤ) : List UInt8 :=
  let digits := (toString dec.1).toList
  let point : ℤ := (digits.length:ℤ) + dec.2
  let fraction := fun (cs : List Char) => if cs.isEmpty then [] else '.' :: cs
  let body :=
    if point < -3 ∨ (digits.length:ℤ) < point then
      digits.take 1 ++ fraction (digits.drop 1) ++ ['e'] ++ (toString (point-1)).toList
    else if 0 < point then
      digits.take point.toNat ++ fraction (digits.drop point.toNat)
    else
      ['0','.'] ++ List.replicate (-point).toNat '0' ++ digits
  let payload := (if negative then ['-'] else []) ++ body
  [4,8,102,(payload.length+5).toUInt8] ++ payload.map (fun c => c.toNat.toUInt8)

/-- Byte-for-byte equality, for either sign, at every legal starting decade
    of the ordinary multiprecision path with significand at least ten. -/
theorem regular_float_wire (f : ℕ) (e k : ℤ) (sign : Bool) (hr : binary64.Regular f e)
    (hf : 10 ≤ f) (hs : value f e < (10:ℚ)^(k+1)) :
    floatWire sign (oldRaw f e k) = floatWire sign (newDecimal f e) := by
  obtain ⟨sh,rd⟩ := new_canonical f e hr
  have g := initial f e k
  exact congrArg (floatWire sign) (raw_digits g (leading_wider hf hs) (first_digit_bound g hs) sh rd)

/-- All regular inputs also admit a common normalized output if leading zero
    digits are permitted (the auxiliary fixed grid includes tiny subnormals). -/
theorem normalized_float_wire (f : ℕ) (e : ℤ) (sign : Bool) (hr : binary64.Regular f e) :
    floatWire sign (oldDecimal f e 310) = floatWire sign (newDecimal f e) :=
  congrArg (floatWire sign) (regular_digits_equal f e 310 hr (coarse310 hr.range.2))

example : floatWire false (1, -4) = [4,8,102,11,48,46,48,48,48,49] := by decide +kernel
example : floatWire true (1, -5) = [4,8,102,10,45,49,101,45,53] := by decide +kernel
example : floatWire false (1, 23) = [4,8,102,9,49,101,50,51] := by decide +kernel
example : floatWire false (10000000000000002, -1) ≠ floatWire false (10000000000000003, -1) := by decide +kernel

#print axioms regular_float_wire
end MarshalFloat.Gay
