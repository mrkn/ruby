import PairedReader

namespace LoadCheck
open MarshalFloat Gay Target ASCII GayReader

def loadUsing (read : ℕ → ℤ → ℕ) (wire : List UInt8) : FloatResult :=
  let body := (wire.drop 4).map UInt8.toNat
  if body=[110,97,110] then .nan
  else if body=[105,110,102] then .number (2047*2^52)
  else if body=[45,105,110,102] then .number (2^63+2047*2^52)
  else
    let (neg,rest):=sign (body++[0])
    let (d,p,_) := scan rest
    .number (signWord neg (if d=0 then 0 else read d p))

attribute [local irreducible] newDecimal newPower fastRead pack

private theorem wire_agrees (read : ℕ → ℤ → ℕ) (neg : Bool) (d : ℕ) (p : ℤ)
    (agree : read d p=fastRead d p) :
    loadUsing read (floatWire neg (d,p))=loadBytes (floatWire neg (d,p)) := by
  obtain ⟨ok,nn,_,_⟩:=decimal_digits d
  obtain ⟨a,_,nz⟩ := layout_digits _ p ok nn
  obtain ⟨n,i,mi⟩ := number_not_special neg _ a nz
  unfold loadUsing loadBytes
  simp only [emitted,n,i,mi,ite_false]
  simp only [signedBody,List.append_assoc,sign_layout (decDigits d) p neg [0] ok nn,inverse_layout,agree]

private theorem from_cell (read : ℕ → ℤ → ℕ) (sites : OldSites read) (d f : ℕ) (p e : ℤ)
    (hs : d<10^17) (fp : 0<f) (small : f<2^53) (el : -1074≤e) (eh : e≤971)
    (h : cell ((d:ℚ)*10^p/2^e) f) : read d p=fastRead d p := by
  let x:ℚ:=d*10^p
  have u : (0:ℚ)<2^e := by positivity
  have low:=ordinate (x/2^e) f (by omega) h
  have l: (2:ℚ)^(-1074:ℤ)/2<x := by
    have h0:= (lt_div_iff₀ u).mp low
    have ex:=zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) el
    linarith
  have up: x/2^e<2^53 := by
    have hi: x/2^e-(f:ℚ)≤1/2 := (abs_le.mp h.1).2
    have fmax: (f:ℚ)≤9007199254740991 := by exact_mod_cast (show f≤9007199254740991 by omega)
    linarith
  have maxp := mul_le_mul_of_nonneg_left (zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) eh)
    (by norm_num : 0≤(2:ℚ)^53)
  have last: (2:ℚ)^53*(2:ℚ)^(971:ℤ)≤historicalMax := by decide +kernel
  exact paired_decimal read sites d p hs l (((div_lt_iff₀ u).mp up).le.trans (maxp.trans last))

private theorem regular (read : ℕ → ℤ → ℕ) (sites : OldSites read) (neg : Bool) (f : ℕ) (e : ℤ)
    (reg : binary64.Regular f e) (sz : (newDecimal f e).1<10^17) :
    loadUsing read (floatWire neg (newDecimal f e))=loadBytes (floatWire neg (newDecimal f e)) := by
  let d:=(newDecimal f e).1
  let p:=(newDecimal f e).2
  refine wire_agrees read neg d p (from_cell read sites d f p e sz reg.pos reg.sig_lt reg.range.1 reg.range.2 ?_)
  have near : nearestCell ((d:ℚ)*10^p*2^(-e)) f := scale_cell _ _ _ (new_canonical f e reg).1.1
  have eq : (d:ℚ)*10^p/2^e=(d:ℚ)*10^p*2^(-e) := by rw [zpow_neg,div_eq_mul_inv]
  rw [eq]
  change |(d:ℚ)*10^p*2^(-e)-((f:ℤ):ℚ)|≤1/2 ∧ _
  exact ⟨near.1,fun t=>by exact_mod_cast near.2 t⟩

private theorem power_bounds (r : ℚ) (e : ℤ) (el : -1074≤e) (eh : e≤971)
    (h : powerInterval e r) : (2:ℚ)^(-1074:ℤ)/2<r ∧ r≤historicalMax := by
  let u : ℚ:=2^e
  have up : 0<u := by dsimp [u]; positivity
  have l : (2:ℚ)^(-1074:ℤ)≤u := zpow_le_zpow_right₀ (by norm_num) el
  have t : u≤(2:ℚ)^(971:ℤ) := zpow_le_zpow_right₀ (by norm_num) eh
  change (2^52:ℕ)*u-u/(if e= -1074 then 2 else 4)≤r ∧ r≤(2^52:ℕ)*u+u/2 at h
  push_cast at h
  have top : (2:ℚ)^53*(2:ℚ)^(971:ℤ)≤historicalMax := by decide +kernel
  have t':=(mul_le_mul_of_nonneg_left t (by norm_num : 0≤(2:ℚ)^53)).trans top
  constructor
  · by_cases eq : e= -1074
    · rw [ite_eq_left eq] at h; linarith only [h.1,l,up]
    · rw [ite_eq_right eq] at h; linarith only [h.1,l,up]
  · linarith only [h.2,t',up]

private theorem power (read : ℕ → ℤ → ℕ) (sites : OldSites read) (neg : Bool) (i : ℕ) (hi : i<2046) :
    let e:ℤ:=(i:ℤ)-1074
    loadUsing read (floatWire neg (newPower e))=loadBytes (floatWire neg (newPower e)) := by
  let e:ℤ:=(i:ℤ)-1074
  have el : -1074≤e := by dsimp [e]; omega
  have eh : e≤971 := by dsimp [e]; omega
  let d:=(newPower e).1
  let p:=(newPower e).2
  have check:=read_all_powers i hi
  simp only [powerChecks,decide_eq_true_eq] at check
  have interval : powerInterval e ((d:ℚ)*10^p) := check.1
  have size : d<10^17 := check.2.2.1
  obtain ⟨l,h⟩:=power_bounds _ _ el eh interval
  exact wire_agrees read neg d p (paired_decimal read sites d p size l h)

private theorem fields_agree (read : ℕ → ℤ → ℕ) (sites : OldSites read) (raw frac : ℕ)
    (neg : Bool) (hr : raw<2048) (hf : frac<2^52) :
    loadUsing read (representedWire raw frac neg)=loadBytes (representedWire raw frac neg) := by
  by_cases top : raw=2047
  · subst raw
    by_cases z : frac=0
    · subst frac; cases neg <;> rfl
    · simp only [representedWire,ite_true,z,ite_false]; rfl
  by_cases rz : raw=0
  · subst raw
    by_cases fz : frac=0
    · subst frac; cases neg <;> rfl
    · have reg : binary64.Regular frac (-1074) :=
        {pos:=by omega, sig_lt:=by change frac<2^53; omega, range:=by decide, normal_or_min:=Or.inr rfl}
      have sz:=short_representation 0 frac (by decide) hf (Or.inr fz)
      simp only [targetDecimal,ite_true] at sz
      simp only [representedWire,top,ite_false,ite_true,fz]
      exact regular read sites neg frac (-1074) reg sz
  · by_cases fz : frac=0
    · subst frac
      simp only [representedWire,top,rz,ite_true,ite_false]
      exact power read sites neg (raw-1) (by omega)
    · have reg : binary64.Regular (2^52+frac) ((raw:ℤ)-1075) :=
        {pos:=by positivity, sig_lt:=by change 2^52+frac<2^53; omega,
         range:=by change -1074≤(raw:ℤ)-1075 ∧ (raw:ℤ)-1075≤971; omega,
         normal_or_min:=Or.inl (by change 2^52<2^52+frac; omega)}
      have sz:=short_representation raw frac (by omega) hf (Or.inl rz)
      simp only [targetDecimal,rz,fz,ite_false] at sz
      simp only [representedWire,top,rz,fz,ite_false]
      exact regular read sites neg _ _ reg sz

/-- Equality of both read results on the full record emitted for every
    input bit pattern by the pinned master writer. -/
theorem both_master_words (read : ℕ → ℤ → ℕ) (sites : OldSites read) (bits : BitVec 64) :
    loadUsing read (dumpBits .gay bits)=loadBytes (dumpBits .gay bits) := by
  rw [master_record]
  exact fields_agree read sites _ _ _ (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide))

theorem original_word (read : ℕ → ℤ → ℕ) (sites : OldSites read) (bits : BitVec 64) :
    loadUsing read (dumpBits .gay bits)=
      if bits.toNat/2^52%2048=2047 ∧ bits.toNat%2^52≠0 then .nan else .number bits.toNat :=
  (both_master_words read sites bits).trans (all_words bits)

#print axioms both_master_words
#print axioms original_word
end LoadCheck
