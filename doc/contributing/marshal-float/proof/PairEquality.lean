import Returned
import PowerPair

namespace MarshalFloat.Gay
open Target Target.NumericJoin

private theorem small_pair (f n k : ℕ) (e : ℤ) (hr : binary64.Regular f e)
    (hv : value f e=n) (pos : 0<n) (dec : n<10^(k+1)) (small : k≤14) :
    let v:=integerDigits k n 0
    (v.1,(v.2:ℤ))=newDecimal f e := by
  have narrow := small_spacing hr hv (dec.trans_le (Nat.pow_le_pow_right (by decide) (by omega)))
  let s:=den e 0
  let m:=margin e 0
  have hs : 0<s := by dsimp [s,den]; positivity
  have hm : 0<m := by dsimp [m,margin]; positivity
  have scale : (2:ℚ)*m=ulp e*s := by simpa [s,m] using (initial f e 0).scale
  have lt : 2*m<s := by
    have z := mul_lt_mul_of_pos_right narrow (show (0:ℚ)<s by exact_mod_cast hs)
    rw [one_mul,←scale] at z; exact_mod_cast z
  have center : (n:ℚ)*s=2*(f:ℚ)*m := by
    change (f:ℚ)*ulp e=n at hv
    rw [←hv]; linear_combination -(f:ℚ)*scale
  have g : Grid f e 0 s n 0 m :=
    ⟨hs,hm,by rw [Nat.add_zero]; exact_mod_cast center,by simpa using scale⟩
  obtain ⟨sh,rd⟩ := new_canonical f e hr
  have eq:=normalized_result g (by simpa using narrow) sh rd
  have choose : select 0 s m m (n%10) (decide (f%2=0))=.lower := by
    simp [select,show s≠m by omega,hm]
  rw [result_of_run (Emits.lower choose) hs hm] at eq
  have reduced : reduceDecimal n 0 = newDecimal f e := by simpa using eq
  have trailing := integer_exact k n 0 pos dec
  rcases vals : integerDigits k n 0 with ⟨c,z⟩
  simp only [vals,zero_mul,zero_add] at trailing
  have keep:=reduced_times c z 0 trailing.1
  rw [trailing.2,zero_add] at keep
  exact keep.symm.trans reduced

private theorem ordinary_pair (f : ℕ) (e : ℤ) (h : binary64.Regular f e) :
    withInteger f e (oldRaw f e (leading f e))=newDecimal f e := by
  unfold withInteger
  dsimp only
  split
  · rename_i selected
    exact small_pair f _ _ e h selected.1 selected.2.1
      (Nat.lt_pow_succ_log_self (by decide) _) selected.2.2
  · by_cases enough : 10≤f
    · have limit : value f e < (10:ℚ)^(leading f e+1) :=
        Int.lt_zpow_succ_log_self (b:=10) (by decide) (value f e)
      obtain ⟨short,rounded⟩ := new_canonical f e h
      have g:=initial f e (leading f e)
      exact raw_digits g (leading_wider enough limit) (first_digit_bound g limit) short rounded
    · rcases h.normal_or_min with large | low
      · change 2^52<f at large; omega
      · change e= -1074 at low; subst e; exact tiny_digits f h.pos (by omega)

def oldPair (raw frac : ℕ) : ℕ×ℤ :=
  if raw=0 then withInteger frac (-1074) (oldRaw frac (-1074) (leading frac (-1074)))
  else if frac=0 then
    let e:ℤ:=(raw:ℤ)-1075
    withInteger (2^52) e (oldPower e)
  else
    let f:=2^52+frac
    let e:ℤ:=(raw:ℤ)-1075
    withInteger f e (oldRaw f e (leading f e))

/-- Equality before w_float: both models agree on the coefficient and its
    decimal exponent, not just on the two serialized strings. -/
theorem pair_equal (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    oldPair raw frac=targetDecimal raw frac := by
  by_cases zero : raw=0
  · subst raw
    simp only [oldPair,targetDecimal,ite_true]
    apply ordinary_pair
    exact {
      pos := by omega
      sig_lt := by change frac<2^53; omega
      range := by decide
      normal_or_min := Or.inr rfl }
  by_cases power : frac=0
  · simp only [oldPair,targetDecimal,zero,ite_false,power,ite_true]
    have exp : ((raw-1:ℕ):ℤ)-1074=(raw:ℤ)-1075 := by omega
    simpa only [exp] using power_pair (raw-1) (by omega)
  · simp only [oldPair,targetDecimal,zero,power,ite_false]
    apply ordinary_pair
    exact {
      pos := by positivity
      sig_lt := by change 2^52+frac<2^53; omega
      range := by change -1074≤(raw:ℤ)-1075 ∧ (raw:ℤ)-1075≤971; omega
      normal_or_min := Or.inl (by change 2^52<2^52+frac; omega) }

theorem same_public_fields (bits : BitVec 64)
    (finite : bits.toNat%2^63<2047*2^52) (nz : bits.toNat%2^63≠0) :
    let m:=bits.toNat%2^63
    publicRun bits=some (decimalOutput bits (oldPair (m/2^52) (m%2^52))) := by
  dsimp only
  have hr : bits.toNat%2^63/2^52<2047 := (Nat.div_lt_iff_lt_mul (by decide)).mpr finite
  have splitmag := Nat.mod_add_div (bits.toNat%2^63) (2^52)
  rw [pair_equal _ _ hr (Nat.mod_lt _ (by decide)) (by omega)]
  exact zmij_public_result bits finite nz

#print axioms pair_equal
#print axioms same_public_fields
end MarshalFloat.Gay
