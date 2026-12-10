import Restore
import PaddedSpan
import Mathlib.Data.Nat.Bitwise

namespace LoadCheck
open MarshalFloat Gay Target

theorem exp_range (d : ℕ) (p : ℤ) (ds : d<10^17)
    (lower : (1/2:ℚ)*2^(-1074:ℤ)≤(d:ℚ)*10^p)
    (upper : (d:ℚ)*10^p<2^(1024:ℤ)) : 0<d ∧ -343≤p ∧ p≤308 := by
  have dp : 0<d := by
    by_contra! h
    have z : d=0 := by omega
    simp only [z,Nat.cast_zero,zero_mul] at lower
    exact (not_lt.mpr lower) (by positivity)
  refine ⟨dp,?_,?_⟩
  · apply le_of_not_gt; intro neg
    have q := zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤10) (show p≤ -344 by omega)
    have hi : (d:ℚ)≤10^17 := by exact_mod_cast ds.le
    have mul := mul_le_mul hi q (by positivity) (by positivity)
    exact (not_le.mpr (by decide +kernel : (10:ℚ)^17*10^(-344:ℤ)<1/2*2^(-1074:ℤ))) (lower.trans mul)
  · apply le_of_not_gt; intro big
    have q := zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤10) (show (309:ℤ)≤p by omega)
    have dn : (1:ℚ)≤d := by exact_mod_cast dp
    have mul := mul_le_mul dn q (by positivity) (by positivity)
    have h : (2:ℚ)^(1024:ℤ)≤1*10^(309:ℤ) := by decide +kernel
    exact (not_le.mpr upper) (h.trans mul)

private theorem bounds_from_cell (r : ℚ) (f : ℕ) (e : ℤ) (hd : 0<f)
    (lo : -1074≤e) (hi : e≤971) (cell : nearestCell (r*2^(-e)) f)
    (b : exponentBand r e) : (1/2:ℚ)*2^(-1074:ℤ)≤r ∧ r<2^(1024:ℤ) := by
  have a := (abs_le.mp cell.1).1
  have f1 : (1:ℚ)≤f := by exact_mod_cast hd
  have h : (1/2:ℚ)≤r*2^(-e) := by linarith
  have val : r*2^(-e)*2^e = r := by rw [mul_assoc,←zpow_add₀ (by norm_num : (2:ℚ)≠0)]; simp
  have lower := mul_le_mul_of_nonneg_right h (by positivity : (0:ℚ)≤2^e)
  rw [val] at lower
  have upper := mul_le_mul_of_nonneg_left (zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) hi)
    (by norm_num [upperCut] : 0≤upperCut)
  exact ⟨le_trans (mul_le_mul_of_nonneg_left (zpow_le_zpow_right₀ (by norm_num) lo) (by norm_num)) lower,
    (b.2.2.trans_le upper).trans_le (by decide +kernel)⟩

theorem short_regular (d : ℕ) (p : ℤ) (ds : d<10^17) (f : ℕ) (e : ℤ) (reg : binary64.Regular f e)
    (round : Roundtrips f e ((d:ℚ)*10^p)) : fastRead d p = pack f e := by
  have hc := scale_cell _ _ _ round
  have b := band_from_cell _ _ _ reg hc
  obtain ⟨l,h⟩ := bounds_from_cell _ _ _ reg.pos reg.range.1 reg.range.2 hc b
  obtain ⟨dp,pl,ph⟩ := exp_range d p ds l h
  exact regular_restored _ _ dp ds pl ph f e reg round

private theorem reduced_small (n : ℕ) (p : ℤ) : (reduceDecimal n p).1≤n := by
  rw [reduceDecimal]
  split
  · exact (reduced_small (n/10) (p+1)).trans (by omega)
  · rfl
termination_by n
decreasing_by omega

theorem short_representation (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw≠0 ∨ frac≠0) : (targetDecimal raw frac).1<10^17 := by
  obtain ⟨eq,_,hi,_⟩ := Current.source_tuple raw frac hr hf nz
  rw [←eq]
  exact lt_of_le_of_lt (reduced_small _ _) hi

def readMagnitude (raw frac : ℕ) : ℕ :=
  fastRead (targetDecimal raw frac).1 (targetDecimal raw frac).2

theorem pack_parts (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) :
    pack (2^52+frac) ((raw:ℤ)-1075) = raw*2^52+frac := by
  have bit : (2^52+frac) &&& 2^52=2^52 := by
    rw [Nat.and_two_pow,Nat.testBit_eq_decide_div_mod_eq,show (2^52+frac)/2^52=1 by omega]
    rfl
  unfold pack
  rw [bit,ite_eq_right (by decide),ite_eq_right (by omega)]
  omega

theorem pack_sub (frac : ℕ) (hf : frac<2^52) : pack frac (-1074)=frac := by
  unfold pack
  rw [Nat.and_two_pow,Nat.testBit_eq_decide_div_mod_eq,Nat.div_eq_of_lt hf]
  rfl

attribute [local irreducible] newDecimal newPower fastRead pack

/-- The numerical operation actually used by the new reader on digits and
    exponent of a base dump recovers every finite nonzero magnitude. -/
theorem read_master_finite (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw≠0 ∨ frac≠0) : readMagnitude raw frac=raw*2^52+frac := by
  have size := short_representation _ _ hr hf nz
  by_cases z : raw=0
  · subst raw
    simp only [targetDecimal,ite_true] at size
    have reg : binary64.Regular frac (-1074) :=
      {pos := by omega, sig_lt := by change frac<2^53; omega, range := by decide, normal_or_min := Or.inr rfl}
    simp only [readMagnitude,targetDecimal,ite_true,Nat.zero_mul,Nat.zero_add]
    exact (short_regular _ _ size _ _ reg (new_canonical frac (-1074) reg).1.1).trans (pack_sub _ hf)
  · by_cases pow : frac=0
    · subst frac
      have header := read_all_powers (raw-1) (by omega)
      simp only [powerChecks,decide_eq_true_eq] at header
      have h := header.2.2.2.2.2
      rw [show ((raw-1:ℕ):ℤ)-1074=(raw:ℤ)-1075 by omega,show raw-1+1=raw by omega] at h
      simp only [readMagnitude,targetDecimal,z,ite_false,ite_true,Nat.add_zero]
      exact h
    · have reg : binary64.Regular (2^52+frac) ((raw:ℤ)-1075) :=
        {pos:=by positivity, sig_lt:=by change 2^52+frac<2^53; omega,
         range:=by change -1074≤(raw:ℤ)-1075 ∧ (raw:ℤ)-1075≤971; omega,
         normal_or_min:=Or.inl (by change 2^52<2^52+frac; omega)}
      simp only [targetDecimal,z,pow,ite_false] at size
      simp only [readMagnitude,targetDecimal,z,pow,ite_false]
      exact (short_regular _ _ size _ _ reg (new_canonical _ _ reg).1.1).trans (pack_parts _ _ hr hf)

#print axioms short_regular
#print axioms read_master_finite
end LoadCheck
