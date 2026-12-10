import JamSpec

namespace LoadCheck

theorem forced_odd (n : ℕ) : n|||1 = 2*(n/2)+1 := by
  have h : (n|||1)%2=1 := Nat.or_mod_two_eq_one.mpr (Or.inr rfl)
  have d : (n|||1)/2=n/2 := by rw [Nat.or_div_two]; simp
  omega

private theorem low_or (n : ℕ) : n|||n%2 = n := by
  rcases Nat.mod_two_eq_zero_or_one n with h|h
  · simp [h]
  · rw [h,forced_odd]; omega

def narrowed (u : ℕ) (carry : Bool) : ℕ :=
  (u/2^carry.toNat) ||| (u%2)

private theorem no_shift (n : ℕ) : narrowed n false = n := by
  simpa [narrowed] using low_or n

private theorem shift_one (n : ℕ) : narrowed n true =
    if n%2=0 then n/2 else 2*(n/2/2)+1 := by
  rcases Nat.mod_two_eq_zero_or_one n with h|h <;> simp [narrowed,h,forced_odd]

def nearestCell (v : ℚ) (m : ℕ) : Prop :=
  |v-(m:ℚ)| ≤ 1/2 ∧ (|v-(m:ℚ)|=1/2 → m%2=0)

instance (v : ℚ) (m : ℕ) : Decidable (nearestCell v m) := by unfold nearestCell; infer_instance


def divisor (carry : Bool) : ℕ := if carry then 8 else 4
def offset (carry : Bool) : ℕ := if carry then 2 else 4
def lastResult (n : ℕ) (edge carry : Bool) : ℕ :=
  unRound (narrowed (if edge then n else n|||1) carry)

private theorem block (k r : ℕ) (edge carry : Bool) :
    lastResult (16*k+r) edge carry = offset carry*k+lastResult r edge carry := by
  cases edge <;> cases carry <;>
    simp only [lastResult,offset,Bool.false_eq_true,ite_false,ite_true,
      no_shift,shift_one,forced_odd,unRound] <;> (try split_ifs) <;> omega

private theorem small (r : ℕ) (hr : r<16) (edge carry : Bool) :
    let m : ℚ := lastResult r edge carry
    let d : ℚ := divisor carry
    if edge then nearestCell (r/d) (lastResult r edge carry)
    else m-1/2≤r/d ∧ ((r:ℚ)+1)/d≤m+1/2 := by
  interval_cases r <;> cases edge <;> cases carry <;> decide +kernel

private theorem plus_even (v : ℚ) (m h : ℕ) (even : h%2=0) (cell : nearestCell v m) :
    nearestCell ((h:ℚ)+v) (h+m) := by
  unfold nearestCell at cell ⊢
  rw [Nat.cast_add,show (h:ℚ)+v-(h+m)=v-m by ring]
  exact ⟨cell.1,fun e => by have hm:=cell.2 e; omega⟩

/-- Final two-bit rounding, including the carry path which shifts a jammed
    word and preserves the low sticky bit. -/
theorem final_rounding (v : ℚ) (hv : 0≤v) (carry : Bool) :
    nearestCell v (unRound (narrowed (exactJam ((divisor carry:ℚ)*v)) carry)) := by
  let d : ℚ := divisor carry
  let n := ⌊d*v⌋₊
  let k := n/16
  let r := n%16
  let h := offset carry*k
  have dp : 0<d := by cases carry <;> norm_num [d,divisor]
  have hp : h%2=0 := by cases carry <;> dsimp [h,offset] <;> omega
  have hlo : (n:ℚ)≤d*v := Nat.floor_le (mul_nonneg dp.le hv)
  have hup : d*v<(n:ℚ)+1 := Nat.lt_floor_add_one _
  have nq : n=16*k+r := by dsimp [k,r]; omega
  have nh : (n:ℚ)=16*(k:ℚ)+(r:ℚ) := by exact_mod_cast nq
  have hval : (h:ℚ)*d=16*k := by cases carry <;> simp [h,offset,d,divisor] <;> ring
  let u := v-(h:ℚ)
  have sum : v=(h:ℚ)+u := by dsimp [u]; ring
  have rel : d*v=16*(k:ℚ)+u*d := by dsimp [u]; linear_combination hval
  have low : (r:ℚ)/d≤u := (div_le_iff₀ dp).mpr (by linarith)
  have high : u<((r:ℚ)+1)/d := (lt_div_iff₀ dp).mpr (by linarith)
  by_cases atEdge : d*v=(n:ℚ)
  · have here : u=(r:ℚ)/d := (eq_div_iff dp.ne').mpr (by linarith)
    have hc := small r (Nat.mod_lt _ (by decide)) true carry
    change nearestCell ((r:ℚ)/d) (lastResult r true carry) at hc
    have eq : unRound (narrowed (exactJam (d*v)) carry) = h+lastResult r true carry := by
      convert block k r true carry using 1
      change unRound (narrowed (exactJam (d*v)) carry)=unRound (narrowed (16*k+r) carry)
      rw [←nq]; unfold exactJam; dsimp only; rw [ite_eq_left atEdge]
    change nearestCell v (unRound (narrowed (exactJam (d*v)) carry))
    rw [eq,sum,here]
    exact plus_even _ _ _ hp hc
  · have lo : (r:ℚ)/d<u := (div_lt_iff₀ dp).mpr (by linarith [lt_of_le_of_ne hlo (Ne.symm atEdge)])
    have hc := small r (Nat.mod_lt _ (by decide)) false carry
    let m := lastResult r false carry
    change (m:ℚ)-1/2≤(r:ℚ)/d ∧ ((r:ℚ)+1)/d≤(m:ℚ)+1/2 at hc
    have dist : |u-(m:ℚ)|<1/2 := abs_lt.mpr ⟨by linarith [hc.1],by linarith [hc.2]⟩
    have eq : unRound (narrowed (exactJam (d*v)) carry) = h+m := by
      convert block k r false carry using 1
      change unRound (narrowed (exactJam (d*v)) carry)=unRound (narrowed ((16*k+r)|||1) carry)
      rw [←nq]; unfold exactJam; dsimp only; rw [ite_eq_right atEdge]
    change nearestCell v (unRound (narrowed (exactJam (d*v)) carry))
    rw [eq,sum]
    exact plus_even _ _ _ hp ⟨dist.le,fun e => (dist.ne e).elim⟩

#print axioms final_rounding
end LoadCheck
