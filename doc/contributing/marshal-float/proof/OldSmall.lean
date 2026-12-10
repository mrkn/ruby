import CWire
import CSmallLoop

namespace MarshalFloat.OldSmall
open Gay CEstimate

def firstEstimate (f : ℕ) (e : ℤ) (fa fb : Bool) :=
  castAndDecrement (evaluation (normalizedI f e) (normalizedM f) fa fb)

/-- Blocks 89, 105, 110 only use the table when the unsigned index is at most 22. -/
def tableDecade (x : ℚ) (k : ℤ) :=
  if 0≤k ∧ k≤22 ∧ x < (10:ℚ)^k then k-1 else k

private theorem odd_integer (u : ℕ) (be : ℤ) (unitBit : u%2=1) :
    0≤be ↔ ∃ n : ℕ, (u:ℚ)*2^be=n ∧ 0<n := by
  cases be with
  | ofNat b =>
    refine ⟨fun _ => ⟨u*2^b,?_,Nat.mul_pos (by omega) (by positivity)⟩,fun _ => Int.natCast_nonneg b⟩
    simp
  | negSucc b =>
    have impossible : ¬∃ n : ℕ, (u:ℚ)*2^(Int.negSucc b)=n ∧ 0<n := by
      rintro ⟨n,eq,_⟩
      have inv : (2:ℚ)^Int.negSucc b = ((2:ℚ)^(b+1))⁻¹ := by
        change (2:ℚ)^(-((b+1:ℕ):ℤ)) = _; rw [zpow_neg,zpow_natCast]
      rw [inv,←div_eq_mul_inv] at eq
      have q := (div_eq_iff (by positivity)).mp eq
      have zero : u = n*2^(b+1) := by exact_mod_cast q
      rw [zero,pow_succ,←Nat.mul_assoc] at unitBit
      omega
    exact iff_of_false (Int.not_le.mpr (Int.negSucc_lt_zero _)) impossible

private theorem stored (n : ℕ) (k : ℤ)
    (correct : (if (n:ℚ)<(10:ℚ)^k then k-1 else k) = Int.log 10 (n:ℚ)) :
    (tableDecade n k < 15 ↔ Nat.log 10 n ≤ 14) ∧
    (tableDecade n k < 15 → tableDecade n k = (Nat.log 10 n:ℤ)) := by
  rw [Int.log_natCast] at correct
  by_cases test : (n:ℚ)<(10:ℚ)^k <;> simp only [tableDecade,test,ite_true,ite_false,
    and_true,and_false] at * 
  · split <;> omega
  · omega

/-- The actual signed gate on d2b's returned exponent and the table-corrected
    decade accepts exactly the positive integers in the small-digit model. -/
theorem mode_zero_gate (f u t : ℕ) (e : ℤ) (fa fb : Bool) (hf : 0<f) (hu : f<2^53)
    (range : -1074≤e ∧ e≤971) (factor : f=u*2^t) (oddWord : u%2=1) :
    let x := value f e
    let k := tableDecade x (firstEstimate f e fa fb)
    (0≤e+t ∧ k<15) ↔ ∃ n : ℕ, x=n ∧ 0<n ∧ Nat.log 10 n≤14 ∧ k=(Nat.log 10 n:ℤ) := by
  dsimp only
  have valueEq : value f e = (u:ℚ)*2^(e+(t:ℤ)) := by
    rw [value,factor,zpow_add₀ (by decide : (2:ℚ)≠0),zpow_natCast]
    push_cast; ring
  have integer := odd_integer u (e+t) oddWord
  rw [←valueEq] at integer
  have corrected := leading_equal f e hf hu range.1 range.2 fa fb
  change (if value f e < (10:ℚ)^firstEstimate f e fa fb then _ else _) = Int.log 10 (value f e) at corrected
  constructor
  · rintro ⟨exp,sel⟩
    obtain ⟨n,eq,pos⟩ := integer.mp exp
    rw [eq] at sel corrected
    obtain ⟨iff,same⟩ := stored n _ corrected
    exact ⟨n,eq,pos,iff.mp sel,eq ▸ same sel⟩
  · rintro ⟨n,eq,pos,lg,atIndex⟩
    exact ⟨integer.mpr ⟨n,eq,pos⟩,by omega⟩

#print axioms mode_zero_gate

theorem selected_regular (f u t : ℕ) (e : ℤ) (fa fb neg : Bool) (h : binary64.Regular f e)
    (factor : f=u*2^t) (oddWord : u%2=1) (exp : 0≤e+t)
    (sel : tableDecade (value f e) (firstEstimate f e fa fb) < 15) :
    ∃ n k : ℕ, value f e=n ∧ (k:ℤ)=tableDecade (value f e) (firstEstimate f e fa fb) ∧
      (CSmall.fixedLoop (k+1) n (10^k) 0).map (fun a => floatWire neg (a.1,(a.2:ℤ))) =
        some (floatWire neg (newDecimal f e)) := by
  obtain ⟨n,eq,pos,small,atIndex⟩ :=
    (mode_zero_gate f u t e fa fb h.pos h.sig_lt h.range factor oddWord).mp ⟨exp,sel⟩
  exact ⟨n,Nat.log 10 n,eq,atIndex.symm,
    CSmall.small_bytes f n _ e neg h eq pos (Nat.lt_pow_succ_log_self (by decide) n) small⟩

#print axioms selected_regular
end MarshalFloat.OldSmall
