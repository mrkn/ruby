import SmallInteger
import CEstimate

namespace MarshalFloat.CSmall
open Gay
set_option maxHeartbeats 1200000
/-- Nearest, ties to even, expressed in units of one grid point. -/
def nearest (x : ℚ) : ℤ :=
  let b := ⌊x⌋
  if 2*(x-b)<1 ∨ (2*(x-b)=1 ∧ b%2=0) then b else b+1

/-- One binary64 binade with p binary places after the point. The small
    integer path only encounters nonnegative magnitudes below 10^15. -/
def rounded (x : ℚ) (p : ℕ) : ℚ := (nearest (x*2^p):ℚ)/2^p

private theorem nearest_bounds (x : ℚ) :
    x-1 ≤ (nearest x:ℚ) ∧ (nearest x:ℚ) ≤ x+1 := by
  have lo := Int.floor_le x
  have hi := Int.lt_floor_add_one x
  dsimp only [nearest]
  split <;> push_cast <;> constructor <;> linarith

private theorem nearest_int (n : ℕ) : nearest (n:ℚ) = n := by
  simp [nearest]

theorem exact_integer (n p : ℕ) : rounded n p = n := by
  unfold rounded
  rw [show (n:ℚ)*2^p = ((n*2^p:ℕ):ℚ) by push_cast; rfl, nearest_int]
  push_cast
  field_simp

private theorem bounds (x : ℚ) (p : ℕ) :
    x - 1/2^p ≤ rounded x p ∧ rounded x p ≤ x + 1/2^p := by
  obtain ⟨lo,hi⟩ := nearest_bounds (x*2^p)
  have t : (0:ℚ)<2^p := by positivity
  unfold rounded
  constructor
  · apply (le_div_iff₀ t).mpr; rwa [sub_mul, div_mul_cancel₀ _ t.ne']
  · apply (div_le_iff₀ t).mpr; rwa [add_mul, div_mul_cancel₀ _ t.ne']

/-- For each reachable integer state n, even a rounded division followed
    by fptosi selects the exact quotient digit. -/
theorem quotient (n d p : ℕ) (hd : 0<d) (hs : d ≤ 10^14) (hp : 49≤p) :
    ⌊rounded ((n:ℚ)/d) p⌋ = (n/d:ℕ) := by
  let q:=n/d
  let r:=n%d
  have dh : (0:ℚ)<d := by exact_mod_cast hd
  have hr : r<d := Nat.mod_lt n hd
  have he : r+d*q=n := Nat.mod_add_div n d
  have eq : (n:ℚ)/d = (q:ℚ)+(r:ℚ)/d := by
    apply (div_eq_iff dh.ne').mpr
    rw [add_mul,div_mul_cancel₀ _ dh.ne']
    have hq : (r:ℚ)+d*q=n := by exact_mod_cast he
    linarith [mul_comm (d:ℚ) q]
  by_cases hz : r=0
  · rw [eq,hz]; simp only [Nat.cast_zero,zero_div,add_zero,exact_integer,Int.floor_natCast]; rfl
  have grid : (1:ℚ)/2^p ≤ 1/2^49 :=
    one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by norm_num) hp)
  obtain ⟨lower,upper⟩ := division_gap d r hd hs (by omega) hr
  have complement : ((d-r:ℕ):ℚ)/d = 1-(r:ℚ)/d := by
    rw [Nat.cast_sub hr.le,sub_div,div_self dh.ne']
  rw [complement] at upper
  obtain ⟨lo,hi⟩ := bounds ((n:ℚ)/d) p
  rw [eq] at lo hi
  apply Int.floor_eq_iff.mpr
  push_cast
  change (q:ℚ) ≤ _ ∧ _ < (q:ℚ)+1
  rw [eq]
  exact ⟨by linarith, by linarith⟩

def places (x : ℚ) := (52 - Int.log 2 x).toNat

/-- On the quotient interval the actual normal binary64 grid uses at
    least 49 fractional places. Values of n/d are at least 1/10^14. -/
theorem actual_digit (n d : ℕ) (hd : 0<d) (hs : d≤10^14) (hn : n<10*d) :
    ⌊rounded ((n:ℚ)/d) (places ((n:ℚ)/d))⌋=(n/d:ℕ) := by
  by_cases hz : n=0
  · subst n; simp [rounded,nearest]
  apply quotient _ _ _ hd hs
  have hn' : 0<(n:ℚ)/d := by positivity
  have bound : (n:ℚ)/d < (2:ℚ)^((4:ℤ)) := by
    apply (div_lt_iff₀ (by exact_mod_cast hd : 0<(d:ℚ))).mpr
    norm_num
    exact_mod_cast (by omega : n<16*d)
  have h := (Int.lt_zpow_iff_log_lt (b:=2) (by decide) hn').mp bound
  unfold places
  omega

/-- Product for the subtract, fused or unfused remainder, and multiply
    by ten all fit exactly in binary64's integer precision. -/
theorem step_range (n d : ℕ) (hd : 0<d) (hs : d≤10^14) (hn : n<10*d) :
    n/d<10 ∧ n/d*d<2^53 ∧ n-(n/d*d)=n%d ∧ 10*(n%d)<10*d ∧ 10*(n%d)<2^53 := by
  have hq := (Nat.div_lt_iff_lt_mul hd).mpr hn
  have hp := Nat.div_mul_le_self n d
  have he := Nat.mod_add_div n d
  have hr := Nat.mod_lt n hd
  rw [Nat.mul_comm d (n/d)] at he
  norm_num at *; omega
#print axioms actual_digit
#print axioms step_range
end MarshalFloat.CSmall
