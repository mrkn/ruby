import PairedReader
import Significant

namespace LoadCheck.Legacy
open GayReader ASCII

/-- The two readers receive the same input bytes after the decimal point
    has been found. This covers losing as well as lossless old formats:
    after this equality the same compiled load_mantissa is called. -/
theorem paired_prefix (read : ℕ → ℤ → ℕ) (sites : OldSites read)
    (s : Printed) (neg : Bool) (tail : List ℕ) (ok : appropriate s)
    (digits : textDigits s<10^17) (lo : (2:ℚ)^(-1074:ℤ)/2<(textDigits s:ℚ)*10^(textScale s))
    (hi : (textDigits s:ℚ)*10^(textScale s)≤historicalMax) :
    decodeUsing read (prefixText s neg++0::tail)=decodeFinite (prefixText s neg++0::tail) := by
  rw [decimal_end_with _ _ _ _ ok,decimal_end _ _ _ ok]
  change (neg,read (textDigits s) (textScale s),0::tail)=(neg,fastRead (textDigits s) (textScale s),0::tail)
  rw [paired_decimal read sites _ _ digits lo hi]

private theorem positive_range (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    let f := if raw=0 then frac else 2^52+frac
    let e : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
    (2:ℚ)^(-1074:ℤ) ≤ value f e ∧ value f e ≤ 2^(1024:ℤ) := by
  let f := if raw=0 then frac else 2^52+frac
  let e : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
  have fl : 1≤f := by dsimp [f]; split <;> omega
  have fh : f≤2^53 := by dsimp [f]; split <;> omega
  have el : -1074≤e := by dsimp [e]; split <;> omega
  have eh : e≤971 := by dsimp [e]; split <;> omega
  change (2:ℚ)^(-1074:ℤ)≤(f:ℚ)*2^e ∧ (f:ℚ)*2^e≤2^(1024:ℤ)
  have fl' : (1:ℚ)≤f := by exact_mod_cast fl
  have fh' : (f:ℚ)≤2^53 := by exact_mod_cast fh
  have l:=mul_le_mul fl' (zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) el) (by positivity) (by positivity)
  have h:=mul_le_mul fh' (zpow_le_zpow_right₀ (by norm_num : (1:ℚ)≤2) eh) (by positivity) (by positivity)
  exact ⟨by simpa only [one_mul] using l,h.trans (by decide +kernel)⟩

/-- Standard decimal printf at 12, 16, or 17 significant digits. At each
    precision both readers return the same *bits and pointer*, including
    prefixes that round to infinity. The binary suffix can be arbitrary. -/
theorem standard_prefix (read : ℕ → ℤ → ℕ) (sites : OldSites read)
    (s : Printed) (raw frac prec : ℕ) (neg : Bool) (tail : List ℕ) (ok : appropriate s)
    (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0)
    (precise : 11≤prec) (digits : textDigits s<10^17)
    (printed : (textDigits s:ℚ)*10^(textScale s)=significant 10 prec
      (value (if raw=0 then frac else 2^52+frac) (if raw=0 then -1074 else (raw:ℤ)-1075))) :
    decodeUsing read (prefixText s neg++0::tail)=decodeFinite (prefixText s neg++0::tail) := by
  let v:=value (if raw=0 then frac else 2^52+frac) (if raw=0 then -1074 else (raw:ℤ)-1075)
  have ⟨lo,hi⟩:=positive_range raw frac hr hf nz
  change (2:ℚ)^(-1074:ℤ)≤v at lo
  have pos : 0<v := lt_of_lt_of_le (by positivity) lo
  have err:=significant_error 10 prec (by decide) v pos
  have denom : (2*(10:ℚ)^11)≤2*10^prec := by
    exact mul_le_mul_of_nonneg_left (pow_le_pow_right₀ (by norm_num) precise) (by norm_num)
  have acc := err.trans (div_le_div_of_nonneg_left pos.le (by norm_num) denom)
  rw [←printed] at acc
  obtain ⟨a,b⟩:=prefix_bounds v _ lo hi acc
  exact paired_prefix read sites _ _ _ ok digits a b

def loadWith (read : ℕ → ℤ → ℕ) (bytes : List ℕ) : Bool × ℚ :=
  let (neg,m,rest):=decodeUsing read (bytes++[0])
  (neg,restoredTail m rest.dropLast)

/-- Same inputs into the common suffix arithmetic. The use of a common
    observation K also handles old records whose decimal part overflows. -/
theorem same_suffix {α : Type} (K : Bool × ℕ × List ℕ → α) (read : ℕ → ℤ → ℕ)
    (s : Printed) (neg : Bool) (suffix : List ℕ) (shape : suffix=[] ∨ ∃ t,suffix=0::t)
    (same : ∀ t, decodeUsing read (prefixText s neg++0::t)=decodeFinite (prefixText s neg++0::t)) :
    K (decodeUsing read ((prefixText s neg++suffix)++[0]))=
      K (decodeFinite ((prefixText s neg++suffix)++[0])) := by
  rw [List.append_assoc]
  rcases shape with rfl|⟨t,rfl⟩
  · exact congrArg K (same [])
  · simpa only [List.cons_append] using congrArg K (same (t++[0]))

theorem both_187 (read : ℕ → ℤ → ℕ) (sites : OldSites read)
    (s : Printed) (raw frac : ℕ) (neg : Bool) (ok : appropriate s) (hr : raw<2047)
    (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) (digits : textDigits s<10^17)
    (printed : (textDigits s:ℚ)*10^(textScale s)=significant 10 16
      (value (if raw=0 then frac else 2^52+frac) (if raw=0 then -1074 else (raw:ℤ)-1075))) :
    let f := if raw=0 then frac else 2^52+frac
    let e : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
    loadWith read (prefixText s neg++saveTail (normalized f))=(neg,value f e) := by
  let f := if raw=0 then frac else 2^52+frac
  have shape : saveTail (normalized f)=[] ∨ ∃ t,saveTail (normalized f)=0::t := by
    by_cases z : normalized f%65536=0
    · exact Or.inl (by simp [saveTail,z])
    · by_cases byte : normalized f%65536%256=0 <;> simp only [saveTail,z,byte,ite_true,ite_false] <;> exact Or.inr ⟨_,rfl⟩
  have seq:=same_suffix (fun v=>(v.1,restoredTail v.2.1 v.2.2.dropLast)) read s neg _ shape
    (fun t=>standard_prefix read sites s raw frac 16 neg t ok hr hf nz (by decide) digits printed)
  exact seq.trans (standard_print s raw frac neg ok hr hf nz digits printed)

#print axioms paired_prefix
#print axioms standard_prefix
#print axioms same_suffix
#print axioms both_187
end LoadCheck.Legacy
