import FloatDump
import ReaderKernel

open MarshalFloat.Gay
namespace LoadCheck

/-- Finite nonzero magnitudes and their signs uniquely identify binary64 values.
    The sign of zero and infinity is observable. Marshal's one NaN is a class. -/
inductive Observation where
  | finite (negative : Bool) (significand : Nat) (exponent : Int)
  | zero (negative : Bool)
  | inf (negative : Bool)
  | nan
  deriving DecidableEq, Repr

def observed (raw frac : Nat) (neg : Bool) : Observation :=
  if raw = 2047 then if frac = 0 then .inf neg else .nan
  else if raw = 0 then if frac = 0 then .zero neg else .finite neg frac (-1074)
  else .finite neg (2^52+frac) ((raw:Int)-1075)

def specialRecord (s : String) : List UInt8 :=
  [4,8,102,(s.length+5).toUInt8] ++ s.toList.map (fun c => c.toNat.toUInt8)

def representedWire (raw frac : Nat) (neg : Bool) : List UInt8 :=
  if raw = 2047 then
    if frac = 0 then specialRecord (if neg then "-inf" else "inf") else specialRecord "nan"
  else if raw = 0 then
    if frac = 0 then specialRecord (if neg then "-0" else "0")
    else floatWire neg (newDecimal frac (-1074))
  else if frac = 0 then floatWire neg (newPower (((raw-1:Nat):Int)-1074))
  else floatWire neg (newDecimal (2^52+frac) ((raw:Int)-1075))

theorem master_record (bits : BitVec 64) :
    dumpBits .gay bits = representedWire (bits.toNat/2^52%2048) (bits.toNat%2^52)
      (decide (bits.toNat ≥ 2^63)) := by
  rw [bytes_equal]
  rfl

def powerInterval (e : Int) (r : ℚ) : Prop :=
  let x := value (2^52) e
  x - ulp e / (if e = -1074 then 2 else 4) ≤ r ∧ r ≤ x + ulp e / 2

instance (e : Int) (r : ℚ) : Decidable (powerInterval e r) := by
  unfold powerInterval
  infer_instance

def powerChecks (i : Nat) : Bool :=
  let e := (i:Int) - 1074
  let (d,p) := newPower e
  decide (powerInterval e ((d:ℚ)*10^p) ∧ d > 0 ∧ d < 10^17 ∧ -343 ≤ p ∧ p ≤ 308 ∧
    fastRead d p = (i+1)*2^52)

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private theorem blocks (b : Nat) (h : b < 64) :
    (List.range (min 32 (2046-32*b))).all (fun j => powerChecks (32*b+j)) = true := by
  interval_cases b <;> decide +kernel

/-- Also checks the independently coded PR numerical path for every normal
    binary power, including the smallest normal and the largest power. -/
theorem read_all_powers (i : Nat) (h : i < 2046) : powerChecks i = true := by
  have hb : i/32 < 64 := by omega
  have hj : i%32 < min 32 (2046-32*(i/32)) := by omega
  have h' := List.all_eq_true.mp (blocks (i/32) hb) (i%32) (List.mem_range.mpr hj)
  rwa [show 32*(i/32)+i%32 = i by omega] at h'

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
theorem read_subnormal_powers (i : Nat) (h : i < 52) :
    let (d,p) := newDecimal (2^i) (-1074)
    fastRead d p = 2^i := by
  interval_cases i <;> decide +kernel

private theorem short_digits {f d : Nat} {e k : Int} (hr : binary64.Regular f e)
    (hs : Shortest f e d k) : d < 10^17 := by
  by_contra! hd
  let t : ℚ := 10^k
  let u : ℚ := 2^e
  have ht : 0 < t := by dsimp [t]; positivity
  have hu : 0 < u := by dsimp [u]; positivity
  have hf : (f:ℚ) < 2^53 := by exact_mod_cast hr.sig_lt
  have hd' : (10:ℚ)^17 ≤ d := by exact_mod_cast hd
  have hdist : |(d:ℚ)*t - (f:ℚ)*u| ≤ u/2 := by
    have h := hs.1
    unfold Roundtrips at h
    split at h <;> first | exact h | exact le_of_lt h
  have hclose := (abs_le.mp hdist).2
  have hstep : 10*t < u := by
    by_contra! h
    nlinarith [mul_nonneg (sub_nonneg.mpr hd') ht.le,
      mul_nonneg (sub_nonneg.mpr hf.le) hu.le]
  let y := (f:ℚ)*u/(10*t)
  have hy : 0 ≤ y := by dsimp [y]; positivity
  let a := ⌊y + 1/2⌋₊
  have hlo : (a:ℚ) ≤ y + 1/2 := Nat.floor_le (by positivity)
  have hhi : y + 1/2 < (a:ℚ) + 1 := Nat.lt_floor_add_one _
  have hv : y * (10*t) = (f:ℚ)*u := div_mul_cancel₀ _ (by positivity)
  have hmiddle : |(a:ℚ)*(10*t) - (f:ℚ)*u| < u/2 := by
    apply abs_lt.mpr
    constructor
    · nlinarith [mul_nonneg (sub_nonneg.mpr hhi.le) (show 0 ≤ 10*t by positivity)]
    · nlinarith [mul_nonneg (sub_nonneg.mpr hlo) (show 0 ≤ 10*t by positivity)]
  apply hs.2 a
  rw [zpow_add_one₀ (by norm_num : (10:ℚ) ≠ 0)]
  change Roundtrips f e ((a:ℚ)*(t*10))
  rw [mul_comm t 10]
  unfold Roundtrips
  split <;> first | exact hmiddle.le | exact hmiddle

/-- The exact contracts needed from each implementation. The two finite
    clauses specify the mathematical rounding cells, independent of either
    algorithm, and quantify over decimal encodings in those cells. -/
structure ReaderContract (read : List UInt8 → Observation) : Prop where
  zero (neg) : read (specialRecord (if neg then "-0" else "0")) = .zero neg
  inf (neg) : read (specialRecord (if neg then "-inf" else "inf")) = .inf neg
  nan : read (specialRecord "nan") = .nan
  regular (f : Nat) (e : Int) (neg : Bool) (d : Nat) (p : Int) :
    d < 10^17 → binary64.Regular f e → Roundtrips f e ((d:ℚ)*10^p) →
    read (floatWire neg (d,p)) = .finite neg f e
  power (e : Int) (neg : Bool) (d : Nat) (p : Int) :
    d < 10^17 → -1074 ≤ e → e ≤ 971 → powerInterval e ((d:ℚ)*10^p) →
    read (floatWire neg (d,p)) = .finite neg (2^52) e

private theorem regularRead (read) (hc : ReaderContract read) (f e neg)
    (hr : binary64.Regular f e) :
    read (floatWire neg (newDecimal f e)) = .finite neg f e :=
  hc.regular f e neg _ _ (short_digits hr (new_canonical f e hr).1) hr (new_canonical f e hr).1.1

theorem read_fields (read) (hc : ReaderContract read) (raw frac : Nat) (neg : Bool)
    (hr : raw < 2048) (hf : frac < 2^52) :
    read (representedWire raw frac neg) = observed raw frac neg := by
  by_cases h : raw = 2047
  · by_cases h0 : frac = 0 <;> simp [representedWire, observed, h, h0, hc.inf, hc.nan]
  · by_cases hz : raw = 0
    · by_cases h0 : frac = 0
      · simp [representedWire, observed, hz, h0, hc.zero]
      · simp only [representedWire, observed, hz, h0, ↓reduceIte]
        apply regularRead _ hc
        refine { pos := by omega, sig_lt := ?_, range := by decide, normal_or_min := Or.inr rfl }
        change frac < 2^53
        omega
    · by_cases h0 : frac = 0
      · simp only [representedWire, observed, h, hz, h0, ↓reduceIte]
        simp only [Nat.add_zero]
        have hi : raw - 1 < 2046 := by omega
        have hp := read_all_powers (raw-1) hi
        simp only [powerChecks, decide_eq_true_eq] at hp
        have he : ((raw-1:Nat):Int)-1074 = (raw:Int)-1075 := by omega
        rw [he] at hp ⊢
        exact hc.power _ _ _ _ hp.2.2.1 (by omega) (by omega) hp.1
      · simp only [representedWire, observed, h, hz, h0, ↓reduceIte]
        apply regularRead _ hc
        refine { pos := by omega, sig_lt := ?_, range := ?_, normal_or_min := Or.inl ?_ }
        · change 2^52+frac < 2^53
          omega
        · change -1074 ≤ (raw:Int)-1075 ∧ (raw:Int)-1075 ≤ 971
          omega
        · change 2^52 < 2^52+frac
          omega

theorem restores_master (read) (h : ReaderContract read) (bits : BitVec 64) :
    read (dumpBits .gay bits) = observed (bits.toNat/2^52%2048) (bits.toNat%2^52)
      (decide (bits.toNat ≥ 2^63)) := by
  rw [master_record]
  exact read_fields _ h _ _ _ (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide))

theorem two_readers_on_master (old new : List UInt8 → Observation)
    (ho : ReaderContract old) (hn : ReaderContract new) (bits : BitVec 64) :
    old (dumpBits .gay bits) = new (dumpBits .gay bits) :=
  (restores_master old ho bits).trans (restores_master new hn bits).symm

/-- The shortest master payload is "1e-25". Its ULP is 2^-136.
    Downward rounding and nearest-even therefore choose adjacent words.
    The separate native witness measures which choice each C build makes. -/
theorem canonical_mode_witness :
    dumpBits .gay 0x3abef2d0f5da7dd9 = [4,8,102,10,49,101,45,50,53] ∧
    pack (2^136 / 10^25) (-136) = 0x3abef2d0f5da7dd8 ∧
    pack (roundEven (2^136) (10^25)) (-136) = 0x3abef2d0f5da7dd9 ∧
    fastRead 1 (-25) = 0x3abef2d0f5da7dd9 := by decide +kernel

#print axioms read_all_powers
#print axioms read_subnormal_powers
#print axioms two_readers_on_master
#print axioms canonical_mode_witness
end LoadCheck
