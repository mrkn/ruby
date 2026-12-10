import RecordRead

namespace LoadCheck.Legacy

/-- frexp left-normalizes the subnormal significand before old Ruby saves
    its low bits. A normal significand already has all 53 positions. -/
def leftShift (f : ℕ) := 52-f.log2
def normalized (f : ℕ) := f*2^(leftShift f)

theorem normalized_field (f : ℕ) (e : ℤ) (hp : 0<f) (hb : f<2^53) :
    2^52≤normalized f ∧ normalized f<2^53 ∧
    value (normalized f) (e-leftShift f) = value f e := by
  have l : f.log2≤52 := by have := (Nat.log2_lt hp.ne').mpr hb; omega
  have fl := (Nat.le_log2 hp.ne').mp (le_refl f.log2)
  have fu := (Nat.log2_lt hp.ne').mp (show f.log2<f.log2+1 by omega)
  have a := Nat.mul_le_mul_right (2^(leftShift f)) fl
  have b := Nat.mul_lt_mul_of_pos_right fu (by positivity : 0<2^(leftShift f))
  have lb : f.log2+leftShift f=52 := by dsimp [leftShift]; omega
  rw [←pow_add,lb] at a
  rw [←pow_add,show f.log2+1+leftShift f=53 by omega] at b
  refine ⟨a,b,?_⟩
  unfold normalized value
  push_cast
  rw [mul_assoc,←zpow_natCast (2:ℚ),←zpow_add₀ (by norm_num : (2:ℚ)≠0),
    show (leftShift f:ℤ)+(e-leftShift f)=e by omega]

def round17 (d : ℕ) (p : ℤ) (f : ℕ) (e : ℤ) : Prop :=
  d<10^17 ∧ |(d:ℚ)*10^p-value f e|≤value f e/(2*10^16)

private theorem strict_regular (d : ℕ) (p : ℤ) (f : ℕ) (e : ℤ)
    (reg : binary64.Regular f e) (good : round17 d p f e) : fastRead d p=pack f e := by
  have u : 0<ulp e := by unfold ulp; positivity
  have err := strict_in_cell f e _ reg.pos reg.sig_lt good.2
  have lt : |(d:ℚ)*10^p-value f e|<ulp e/2 := by
    split at err <;> linarith
  apply short_regular _ _ good.1 _ _ reg
  unfold Roundtrips; split <;> first | exact lt | exact lt.le

private theorem strict_power (d : ℕ) (p : ℤ) (e : ℤ)
    (el : -1074≤e) (eh : e≤971) (good : round17 d p (2^52) e) : fastRead d p=pack (2^52) e := by
  let r : ℚ := (d:ℚ)*10^p
  let u : ℚ := 2^e
  have u0 : 0<u := by dsimp [u]; positivity
  have err := strict_in_cell (2^52) e r (by decide) (by decide) good.2
  change |r-((2^52:ℕ):ℚ)*u|<u/(if (2^52:ℕ)=2^52 then 4 else 2) at err
  simp only [ite_true,Nat.cast_pow,Nat.cast_ofNat] at err
  obtain ⟨l,h⟩ := abs_lt.mp err
  have lc : (1/2:ℚ)*u≤r := by norm_num at l ⊢; linarith
  have hc : r<upperCut*u := by norm_num [upperCut] at h ⊢; linarith
  have low := mul_le_mul_of_nonneg_left (zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) el)
    (by norm_num : (0:ℚ)≤1/2)
  have high := mul_le_mul_of_nonneg_left (zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) eh)
    (by norm_num [upperCut] : 0≤upperCut)
  obtain ⟨pos,lo,hi⟩ := exp_range _ _ good.1 (low.trans lc)
    ((hc.trans_le high).trans_le (by decide +kernel))
  apply power_restored _ _ pos good.1 lo hi e el
  change ((2^52:ℕ):ℚ)*u-u/(if e= -1074 then 2 else 4)≤r ∧ r≤((2^52:ℕ):ℚ)*u+u/2
  push_cast; split <;> constructor <;> linarith

theorem restore_decimal17 (raw frac d : ℕ) (p : ℤ) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw ≠ 0 ∨ frac ≠ 0)
    (good : round17 d p (if raw=0 then frac else 2^52+frac)
      (if raw=0 then -1074 else (raw:ℤ)-1075)) :
    fastRead d p=raw*2^52+frac := by
  by_cases z : raw=0
  · subst raw; simp only [ite_true] at good
    have reg : binary64.Regular frac (-1074) :=
      {pos:=by omega,sig_lt:=by change frac<2^53; omega,range:=by decide,normal_or_min:=Or.inr rfl}
    exact (strict_regular d p _ _ reg good).trans (by simpa only [Nat.zero_mul,Nat.zero_add] using pack_sub frac hf)
  · simp only [z,ite_false] at good
    by_cases pow : frac=0
    · subst frac; simp only [Nat.add_zero] at good ⊢
      exact (strict_power d p _ (by omega) (by omega) good).trans (by simpa only [Nat.add_zero] using pack_parts raw 0 hr hf)
    · have reg : binary64.Regular (2^52+frac) ((raw:ℤ)-1075) :=
        {pos:=by positivity,sig_lt:=by change 2^52+frac<2^53; omega,
         range:=by change -1074≤(raw:ℤ)-1075 ∧ (raw:ℤ)-1075≤971; omega,
         normal_or_min:=Or.inl (by change 2^52<2^52+frac; omega)}
      exact (strict_regular d p _ _ reg good).trans (pack_parts _ _ hr hf)

theorem restore_binary_tail (f : ℕ) (e : ℤ) (hp : 0<f) (hb : f<2^53) :
    value (loadTail (normalized f) (saveTail (normalized f))) (e-leftShift f) = value f e := by
  rw [suffix_recovers]; exact (normalized_field _ _ hp hb).2.2

#print axioms restore_decimal17
#print axioms restore_binary_tail
end LoadCheck.Legacy
