import GayReadLoop
import GayStart

namespace LoadCheck.GayReader

noncomputable def oldDivision (a b : ℕ) : ℚ :=
  significant 2 52 ((truncated53 a : ℚ) / (truncated53 b : ℚ))

theorem rounded_ratio (a b : ℕ) (ap : 0<a) (bp : 0<b) (bound : (a:ℚ)/b≤2^20) :
    |oldDivision a b-(a:ℚ)/b|<1/10000000 := by
  have hp := (truncation _ ap).1
  have hq := (truncation _ bp).1
  let t : ℚ := (truncated53 a:ℚ)/(truncated53 b:ℚ)
  have pos : 0<t := div_pos (by exact_mod_cast hp) (by exact_mod_cast hq)
  apply ratio_error a b ap bp _ bound
  change |significant 2 52 t-t|≤t*eps
  have err:=significant_error 2 52 (by decide) t pos
  norm_num [eps] at err ⊢
  linarith

/-- On a uniform grid the routine either starts at the representable estimate,
    or removes the bits below the subnormal grid, with a minimum of one unit.
    This bound also holds if the initial estimate is clamped to the upper end. -/
theorem start_on_grid (d : ℕ) (p : ℤ) (u : ℚ) (dp : 0<d) (lo : -343≤p) (hi : p≤308)
    (up : 0<u) (size : (d:ℚ)*10^p≤2^53*u) (top : ℤ)
    (lower : 1≤(d:ℚ)*10^p/u) (upper : (d:ℚ)*10^p/u≤top) :
    let r := (d:ℚ)*10^p/u
    let x := calcFactors (significant 2 52 d) (factors p)/raised p/u
    gap r (max 1 (min top ⌊x⌋))<34 := by
  let r := (d:ℚ)*10^p/u
  let x := calcFactors (significant 2 52 d) (factors p)/raised p/u
  change gap r (max 1 (min top ⌊x⌋))<34
  change 1≤r at lower
  change r≤top at upper
  have h : |x-r|<33 := by
    dsimp only [r,x]; rw [←sub_div,abs_div,abs_of_pos up]
    exact (div_lt_iff₀ up).mpr (starting_bound d p u dp lo hi up size)
  obtain ⟨left,right⟩:=abs_lt.mp h
  have fl:=Int.floor_le x
  have fr:=Int.lt_floor_add_one x
  unfold gap; apply abs_lt.mpr
  by_cases ht : top≤⌊x⌋
  · rw [min_eq_left ht,max_eq_right (by exact_mod_cast (lower.trans upper))]
    have htop : (top:ℚ)≤(⌊x⌋:ℤ) := by exact_mod_cast ht
    push_cast at *; constructor <;> linarith
  · rw [min_eq_right (by omega)]
    by_cases hl : ⌊x⌋≤1
    · have hone : ((⌊x⌋:ℤ):ℚ)≤1 := by exact_mod_cast hl
      rw [max_eq_left hl]; push_cast at *; constructor <;> linarith
    · rw [max_eq_right (by omega)]; constructor <;> linarith

/-- Any positive Bigint representation of the exact half-ULP ratio works,
    including unreduced operands and common powers of five and two. -/
theorem uniform_driver (d : ℕ) (p : ℤ) (u : ℚ) (scaled : Bool) (dp : 0<d)
    (lo : -343≤p) (hi : p≤308) (up : 0<u) (size : (d:ℚ)*10^p≤2^53*u) (top : ℤ)
    (lower : 1≤(d:ℚ)*10^p/u) (upper : (d:ℚ)*10^p/u≤top)
    (a b : ℤ → ℕ)
    (heap : ∀ n, 1/2<gap ((d:ℚ)*10^p/u) n →
      0<a n ∧ 0<b n ∧ (a n:ℚ)/b n=2*gap ((d:ℚ)*10^p/u) n) :
    let r := (d:ℚ)*10^p/u
    let x := calcFactors (significant 2 52 d) (factors p)/raised p/u
    let c := max 1 (min top ⌊x⌋)
    ∃ n, uniformLoop r scaled (fun k=>oldDivision (a k) (b k)) 3 c=some n ∧ cell r n := by
  dsimp only
  apply finishes_uniform
  · intro n distant bound
    obtain ⟨ap,bp,eq⟩:=heap n distant
    rw [←eq]
    apply rounded_ratio _ _ ap bp
    rw [eq]
    norm_num at bound ⊢
    linarith
  · have h:=start_on_grid d p u dp lo hi up size top lower upper
    dsimp only at h
    exact h.le.trans (by norm_num)

#print axioms rounded_ratio
#print axioms start_on_grid
#print axioms uniform_driver
end LoadCheck.GayReader
