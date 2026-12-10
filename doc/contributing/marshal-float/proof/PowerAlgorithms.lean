import AllRegular
import SmallInteger

namespace MarshalFloat.Gay

/-- The early integer exit is enabled exactly when d2b's exponent is
    nonnegative and the leading decimal decade is at most Int_max (14).
    An input with a nonnegative exponent after removal of binary trailing
    zeros is an integer. -/
def withInteger (f : ℕ) (e : ℤ) (other : ℕ × ℤ) : ℕ × ℤ :=
  let x := value f e
  let n := x.num.toNat / x.den
  let k := Nat.log 10 n
  if x = (n:ℚ) ∧ 0 < n ∧ k ≤ 14 then
    let (c,j) := integerDigits k n 0
    (c,(j:ℤ))
  else other

theorem withInteger_regular (f : ℕ) (e : ℤ) (neg : Bool) (h : binary64.Regular f e) :
    floatWire neg (withInteger f e (oldRaw f e (leading f e))) = floatWire neg (newDecimal f e) := by
  unfold withInteger
  dsimp only
  split
  next hi =>
    have hw := integer_float_wire f _ _ e neg h hi.1 hi.2.1
      (Nat.lt_pow_succ_log_self (by decide : 1 < 10) _) hi.2.2
    exact hw
  next => exact all_regular_wire f e neg h

/-- Same old digit recurrence, returning none if the supplied fuel runs out.
    Used for efficient finite evaluation. A check succeeds only on some. -/
def bounded : ℕ → ℕ → ℕ → ℕ → ℕ → ℕ → Bool → Option (ℕ × ℕ)
  | 0, _, _, _, _, _, _ => none
  | fuel+1, s, p, r, lo, hi, even =>
    match select r s lo hi (p%10) even with
    | .lower => some (p,0)
    | .upper => some (p+1,0)
    | .nextDigit => do
      let (c,n) ← bounded fuel s (10*p+10*r/s) (10*r%s) (10*lo) (10*hi) even
      return (c,n+1)

theorem bounded_emits (fuel s p r lo hi c n : ℕ) (even : Bool)
    (h : bounded fuel s p r lo hi even = some (c,n)) :
    Emits s even p r lo hi c n := by
  induction fuel generalizing p r lo hi c n with
  | zero => simp [bounded] at h
  | succ fuel ih =>
    cases hs : select r s lo hi (p%10) even with
    | lower => simp [bounded,hs] at h; obtain ⟨rfl,rfl⟩ := h; exact .lower hs
    | upper => simp [bounded,hs] at h; obtain ⟨rfl,rfl⟩ := h; exact .upper hs
    | nextDigit =>
      cases hc : bounded fuel s (10*p+10*r/s) (10*r%s) (10*lo) (10*hi) even with
      | none => simp [bounded,hs,hc] at h
      | some pair =>
        obtain ⟨a,b⟩ := pair
        simp [bounded,hs,hc] at h
        obtain ⟨rfl,rfl⟩ := h
        exact .next hs (ih _ _ _ _ _ _ hc)

/-- The asymmetric branch of to_decimal_double, using the exact table
    significand as the C code does. All additions and subtractions of C
    uint64_t are explicitly reduced modulo 2^64 where a wrap is possible. -/
def newPower (e : ℤ) : ℕ × ℤ :=
  let k := (e*315653-131072)/2^20
  let powExp := -(k+1)*217707/2^16
  let shift := (e+powExp+1+6).toNat
  let p10 := binary64.power10Num (-(k+1)) / binary64.power10Den (-(k+1))
  let word := 2^64
  let w := window (2^52*p10) shift 6
  let frac := w%word
  let half := p10 / word / 2^(7-shift)
  let up := half > word-1-frac
  let down := half/2 > frac
  let digit := (frac*10+(2^63-1))/word
  let lower := (((frac+word-half/2)%word)*10+(word-1))/word
  let c := (w/word+(if up then 1 else 0))*10 + (if up ∨ down then 0 else max digit lower)
  reduceDecimal c k

/-- For the minimum normal the two half-ULPs still agree. For each larger
    normal power the lower half-ULP is half the upper one. The significand
    is even everywhere on this path. -/
def powerState (e : ℤ) : ℤ × ℕ × ℕ × ℕ × ℕ × ℕ :=
  let k := leading (2^52) e
  let s := 2 * den e k
  let hi := 2 * margin e k
  let a := 2*2^52*hi
  (k,s,a/s,a%s,if e = -1074 then hi else hi/2,hi)

def oldPower (e : ℤ) : ℕ × ℤ :=
  let (k,s,p,r,lo,hi) := powerState e
  finish k (digits s p r lo hi true)

def powerCheck (i : ℕ) : Bool :=
  let e : ℤ := (i:ℤ)-1074
  let (k,s,p,r,lo,hi) := powerState e
  match bounded 20 s p r lo hi true with
  | none => false
  | some raw => decide (withInteger (2^52) e (finish k raw) = newPower e)

theorem powerCheck_sound (i : ℕ) (h : powerCheck i = true) :
    withInteger (2^52) ((i:ℤ)-1074) (oldPower ((i:ℤ)-1074)) = newPower ((i:ℤ)-1074) := by
  let e : ℤ := (i:ℤ)-1074
  let state := powerState e
  have hs : state.2.2.2.1 < state.2.1 := by
    simp only [state,powerState]
    apply Nat.mod_lt
    dsimp [den]; positivity
  have hl : 0 < state.2.2.2.2.1 := by
    simp only [state,powerState]
    split <;> dsimp [margin] <;> first | positivity | simp <;> positivity
  rcases hw : powerState e with ⟨k,s,p,r,lo,hi⟩
  change state.2.2.2.1 < state.2.1 at hs
  simp only [state,hw] at hs hl
  change (match bounded 20 state.2.1 state.2.2.1 state.2.2.2.1 state.2.2.2.2.1
      state.2.2.2.2.2 true with
    | none => false
    | some raw => decide (withInteger (2^52) e (finish state.1 raw) = newPower e)) = true at h
  simp only [state,hw] at h
  change withInteger (2^52) e (oldPower e) = newPower e
  unfold oldPower
  rw [hw]
  cases hb : bounded 20 s p r lo hi true with
  | none => simp [hb] at h
  | some raw =>
    obtain ⟨c,n⟩ := raw
    have he := bounded_emits _ _ _ _ _ _ _ _ _ hb
    change withInteger (2^52) e (finish k (digits s p r lo hi true)) = newPower e
    rw [result_of_run he hs hl]
    simpa [hb] using h

def blockPowers (start size : ℕ) : Bool :=
  (List.range size).all (fun j => powerCheck (start+j))

example : blockPowers 0 2 = true := by decide +kernel
example : blockPowers 1070 2 = true := by decide +kernel
example : blockPowers 2044 2 = true := by decide +kernel

end MarshalFloat.Gay
