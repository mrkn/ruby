import MasterLoad

namespace LoadCheck.GayReader

/-- Finite, exact binary64 operand for the unscaled significand or a power of ten. -/
def exactNat (n : ℕ) : Prop := ∃ m k : ℕ, m < 2^53 ∧ n = m*2^k

theorem exact_powers_used_in_fast_path (k : ℕ) (hk : k≤22) : exactNat (10^k) := by
  refine ⟨5^k,k,lt_of_le_of_lt (Nat.pow_le_pow_right (by decide) hk) (by decide),?_⟩
  rw [←mul_pow]; rfl

theorem exact_left_operand (n : ℕ) (hn : n<10^15) : exactNat n := by
  exact ⟨n,0,by omega,by simp⟩

/-- The multiply which precedes the last multiplication on the expanded
    fast path is exact: nd + i = DBL_DIG. -/
theorem exact_expansion (n nd i : ℕ) (hn : n<10^nd) (hi : nd+i=15) :
    n*10^i < 10^15 ∧ exactNat (n*10^i) := by
  have h : n*10^i < 10^15 := by
    calc
      _ < 10^nd*10^i := Nat.mul_lt_mul_of_pos_right hn (by positivity)
      _ = _ := by rw [←pow_add,hi]
  exact ⟨h,exact_left_operand _ h⟩

/-- The Bigint comparisons at i < 0 and i = 0, on a uniform grid, have
    exactly the endpoints (and parity) of the mathematical rounding cell. -/
theorem delta_cell (candidate exactValue half : ℕ) (u : ℚ) (f : ℕ) (e : ℤ)
    (hu : 0<u) (hhalf : (half:ℚ)*u = ulp e/2)
    (hcenter : (candidate:ℚ)*u = value f e) :
    Roundtrips f e ((exactValue:ℚ)*u) ↔
    (Int.natAbs ((exactValue:ℤ)-candidate)<half ∨
     Int.natAbs ((exactValue:ℤ)-candidate)=half ∧ f%2=0) := by
  have hdist : |(exactValue:ℚ)*u - value f e| =
      (Int.natAbs ((exactValue:ℤ)-candidate):ℚ)*u := by
    rw [←hcenter,←sub_mul,abs_mul,abs_of_pos hu]
    congr 1
    have cast : (((((exactValue:ℤ)-candidate).natAbs:ℕ):ℤ):ℚ) =
        ((Int.natAbs ((exactValue:ℤ)-candidate):ℕ):ℚ) := Int.cast_natCast _
    rw [←cast,Int.natCast_natAbs,Int.cast_abs,Int.cast_sub]
    push_cast; rfl
  unfold Roundtrips
  rw [hdist,←hhalf]
  split
  · rename_i even
    rw [mul_le_mul_iff_of_pos_right hu]
    simp only [Nat.cast_le,even,and_true]
    omega
  · rename_i odd
    rw [mul_lt_mul_iff_of_pos_right hu]
    simp only [Nat.cast_lt,odd,and_false,or_false]

/-- The quarter-ULP check when the candidate is an exact normal power of
    two and the decimal lies below it. This includes equality at the
    midpoint with the (odd) predecessor. -/
theorem boundary_delta (e : ℤ) (r : ℚ) (notMin : e ≠ -1074)
    (smaller : r ≤ value (2^52) e) :
    powerInterval e r ↔ 4*(value (2^52) e-r) ≤ ulp e := by
  have pos : 0<ulp e := by unfold ulp; positivity
  simp only [powerInterval, notMin, ↓reduceIte]
  generalize value (2^52) e = v at *
  generalize ulp e = u at *
  constructor <;> intro h
  · linarith only [h.1]
  · constructor <;> linarith only [h,smaller,pos]

/-- Gay's early-stop tolerance, on an interval with unchanged spacing.
    If the approximate adjustment is outside either endpoint tolerance,
    the exact adjustment lies strictly on the same side of the midpoint.
    q is the integral part of the nonnegative adjustment in ULPs. -/
theorem early_same_round (actual approx : ℚ) (q : ℤ)
    (acc : |actual-approx| < 1/10000000)
    (cell : (q:ℚ)≤approx ∧ approx<(q:ℚ)+1) :
    (approx-(q:ℚ)<4999999/10000000 →
       |actual-q|<1/2) ∧
    (5000001/10000000<approx-(q:ℚ) →
       |actual-((q:ℚ)+1)|<1/2) := by
  obtain ⟨left,right⟩ := abs_lt.mp acc
  constructor <;> intro h <;> apply abs_lt.mpr <;> constructor <;> linarith [cell.1,cell.2]

#print axioms exact_expansion
#print axioms delta_cell
#print axioms boundary_delta
#print axioms early_same_round
end LoadCheck.GayReader
