import CHeapEntry

namespace MarshalFloat.SAWDivisor
open CQuorem Words Gay
set_option maxRecDepth 6000
set_option maxHeartbeats 800000

/-- All factors involving the number of trailing binary zeroes cancel here. -/
theorem denominator_form (u t : ℕ) (e k : ℤ) (align : ℕ) :
    (work u t e k align).s = 5^k.toNat * 2^((k-e+1).toNat+align) := by
  dsimp only [work]
  apply congrArg (fun n : ℕ => 5^k.toNat * 2^(n+align))
  omega

def maxDec (e : ℤ) : ℤ := ((e+53)*315653)/1048576+1
def row (i : ℕ) : Bool :=
  let e:ℤ := (i:ℤ)-1074
  let k:=maxDec e
  decide ((2:ℚ)^53 * (2:ℚ)^e < (10:ℚ)^k ∧
    5^k.toNat * 2^((k-e+1).toNat+1) < (2:ℕ)^796)
private def block (b : ℕ) := (List.range (min 32 (2046-32*b))).all fun j => row (32*b+j)
set_option maxHeartbeats 0 in
private theorem checked (b : ℕ) (hb : b<64) : block b=true := by
  interval_cases b <;> decide +kernel

theorem row_checked (i : ℕ) (hi : i<2046) : row i=true := by
  let b:=i/32
  let j:=i%32
  have hb : b<64 := by dsimp [b];omega
  have hj : j<min 32 (2046-32*b) := by dsimp [b,j];omega
  have h:=List.all_eq_true.mp (checked b hb) j (List.mem_range.mpr hj)
  have he : 32*b+j=i := by dsimp [b,j];omega
  simpa only [he] using h

/-- Any normalized denominator in the exponent-estimate window of the mode-0
    model has at most 25 words, including the asymmetric power-of-two shift. -/
theorem divisor_limbs {u t f align : ℕ} {e k : ℤ} {ys : List ℕ}
    (ef : -1074≤e ∧ e≤971) (fp : 0<f) (bound : f<2^53)
    (near : k=leading f e ∨ k=leading f e+1) (shift : align≤32)
    (wy : Bounded ys) (yn : ys≠[]) (top : 2^27≤ys.getLastD 0)
    (den : CQuorem.value ys = (work u t e k align).s) : ys.length≤25 := by
  let i:ℕ := (e+1074).toNat
  have he : (i:ℤ)-1074=e := by dsimp [i];omega
  have rowok:=row_checked i (by dsimp [i];omega)
  simp only [row,he,decide_eq_true_eq] at rowok
  have pv : 0<_root_.value f e := by dsimp [_root_.value];positivity
  have leading_lo : (10:ℚ)^leading f e ≤ _root_.value f e :=
    Int.zpow_log_le_self (b:=10) (by decide) pv
  have vlt : _root_.value f e < (10:ℚ)^(maxDec e) := by
    refine lt_trans ?_ rowok.1
    unfold _root_.value
    apply mul_lt_mul_of_pos_right _ (by positivity)
    exact_mod_cast bound
  have ll : leading f e < maxDec e := by
    by_contra! ge
    have h := zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤10) ge
    exact (not_le_of_gt vlt) (h.trans leading_lo)
  have kk : k≤maxDec e := by rcases near with h|h <;> omega
  have s1 : 5^k.toNat ≤ (5:ℕ)^(maxDec e).toNat :=
    Nat.pow_le_pow_right (by decide) (by omega)
  have s2 : (2:ℕ)^((k-e+1).toNat+align) ≤ 2^(((maxDec e)-e+1).toNat+1+31) :=
    Nat.pow_le_pow_right (by decide) (by omega)
  have hh := Nat.mul_le_mul s1 s2
  rw [pow_add _ _ 31,←Nat.mul_assoc] at hh
  have main : CQuorem.value ys < 2^827 := by
    rw [den,denominator_form]
    calc
      _ ≤ _ := hh
      _ < 2^796 * 2^31 := Nat.mul_lt_mul_of_pos_right rowok.2 (by decide)
      _ = 2^827 := by decide +kernel
  by_contra! long
  have nPow : B^25≤B^(ys.length-1) := Nat.pow_le_pow_right (by decide) (by omega)
  have tv:=top_div wy yn
  have div := Nat.div_mul_le_self (CQuorem.value ys) (B^(ys.length-1))
  rw [tv] at div
  have low := Nat.mul_le_mul top nPow
  have ident : (2:ℕ)^27 * B^25=2^827 := by decide +kernel
  rw [ident] at low
  exact (not_le_of_gt main) (low.trans div)

#print axioms divisor_limbs
end MarshalFloat.SAWDivisor

