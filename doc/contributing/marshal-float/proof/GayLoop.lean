import GayStep

namespace MarshalFloat.Gay

/-- A mode-0 run after quorem has produced the current decimal prefix.
    The represented input is (prefix*s + r)/s, in the current decimal units.
    The final coefficient c is expressed in units of 10^-places. -/
inductive Emits (s : Nat) (even : Bool) : Nat → Nat → Nat → Nat → Nat → Nat → Prop where
  | lower {p r lo hi} : select r s lo hi (p%10) even = .lower →
      Emits s even p r lo hi p 0
  | upper {p r lo hi} : select r s lo hi (p%10) even = .upper →
      Emits s even p r lo hi (p+1) 0
  | next {p r lo hi c places} : select r s lo hi (p%10) even = .nextDigit →
      Emits s even (10*p + 10*r/s) (10*r%s) (10*lo) (10*hi) c places →
      Emits s even p r lo hi c (places+1)

def edge (a b : Nat) (even : Bool) : Prop := a < b ∨ (a = b ∧ even = true)

/-- Both rounding boundaries, cross-multiplied into the final decimal units. -/
def inside (s p r lo hi c places : Nat) (even : Bool) : Prop :=
  let z := 10^places * (p*s+r)
  edge z (c*s + 10^places*lo) even ∧ edge (c*s) (z + 10^places*hi) even

theorem emits_inside {s p r lo hi c places : Nat} {even : Bool}
    (em : Emits s even p r lo hi c places) :
    r < s → 0 < lo → 0 < hi → inside s p r lo hi c places even := by
  induction em with
  | @lower p r lo hi h =>
    intro hr hl hh
    have ha := stop_is_sound r s lo hi (p%10) even
    rw [h] at ha
    simp only [inside, Nat.pow_zero, Nat.one_mul, edge]
    change r < lo ∨ (r = lo ∧ even = true) at ha
    constructor
    · rcases ha with hlt | ⟨heq, hv⟩
      · exact Or.inl (by omega)
      · exact Or.inr ⟨by omega, hv⟩
    · exact Or.inl (by omega)
  | @upper p r lo hi h =>
    intro hr hl hh
    have ha := stop_is_sound r s lo hi (p%10) even
    rw [h] at ha
    simp only [inside, Nat.pow_zero, Nat.one_mul, Nat.add_mul, edge]
    change s-r < hi ∨ (s-r = hi ∧ even = true) at ha
    constructor
    · exact Or.inl (by omega)
    · rcases ha with hlt | ⟨heq, hv⟩
      · exact Or.inl (by omega)
      · exact Or.inr ⟨by omega, hv⟩
  | @next p r lo hi c places _ _ ih =>
    intro hr hl hh
    have hr' : 10*r%s < s := Nat.mod_lt _ (by omega)
    have hin := ih hr' (by omega) (by omega)
    have step : (10*p + 10*r/s)*s + 10*r%s = 10*(p*s+r) := by
      have q := Nat.mod_add_div (10*r) s
      rw [Nat.add_mul, Nat.mul_assoc, Nat.mul_comm (10*r/s) s]
      omega
    simpa only [inside, step, Nat.pow_succ, ← Nat.mul_assoc] using hin

private theorem reaches (fuel : Nat) {s p r lo hi : Nat} {even : Bool}
    (hr : r < s) (hf : s ≤ 10^fuel*lo) :
    ∃ c n, Emits s even p r lo hi c n := by
  induction fuel generalizing p r lo hi with
  | zero =>
    cases h : select r s lo hi (p%10) even with
    | lower => exact ⟨_, _, .lower h⟩
    | upper => exact ⟨_, _, .upper h⟩
    | nextDigit =>
      have ha := stop_is_sound r s lo hi (p%10) even
      rw [h] at ha
      have hn : ¬admissible r lo even := ha.1
      simp only [Nat.pow_zero, Nat.one_mul] at hf
      exact (hn (Or.inl (by omega))).elim
  | succ fuel ih =>
    cases h : select r s lo hi (p%10) even with
    | lower => exact ⟨_, _, .lower h⟩
    | upper => exact ⟨_, _, .upper h⟩
    | nextDigit =>
      have hf' : s ≤ 10^fuel*(10*lo) := by simpa only [Nat.pow_succ, Nat.mul_assoc] using hf
      obtain ⟨c,n,em⟩ := ih (p := 10*p+10*r/s) (hi := 10*hi) (Nat.mod_lt _ (by omega)) hf'
      exact ⟨c,n+1,.next h em⟩

/-- All valid scaled inputs to the idealized multiple-precision loop admit
    a terminating run, and every emitted coefficient is in the original
    interval. The construction of the input margins is a separate obligation. -/
theorem loop_roundtrips (s p r lo hi : Nat) (even : Bool)
    (hr : r < s) (hl : 0 < lo) (hh : 0 < hi) :
    ∃ c n, Emits s even p r lo hi c n ∧ inside s p r lo hi c n even := by
  have growth : ∀ n : Nat, n ≤ 10^n := by
    intro n
    induction n with
    | zero => decide
    | succ n ih =>
      rw [Nat.pow_succ]
      have hp : 0 < 10^n := Nat.pow_pos (by decide : 0 < 10)
      omega
  have bound : s ≤ 10^s*lo := Nat.le_trans (growth s) (Nat.le_mul_of_pos_right _ hl)
  obtain ⟨c,n,em⟩ := reaches s (p := p) (hi := hi) (even := even) hr bound
  exact ⟨c,n,em,emits_inside em hr hl hh⟩

#print axioms loop_roundtrips
end MarshalFloat.Gay
