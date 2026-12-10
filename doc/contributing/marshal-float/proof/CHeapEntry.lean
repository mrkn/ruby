import CScale
import CHeapInduction
import CWire
import CStorageBound
namespace MarshalFloat.Heap
open Gay Words
set_option exponentiation.threshold 4096

open CEstimate in
theorem initial_estimate_near (f : ℕ) (e : ℤ) (hf : 0<f) (hu : f<2^53)
    (hl : -1074≤e) (hr : e≤971) (fa fb : Bool) :
    let k:=castAndDecrement (evaluation (normalizedI f e) (normalizedM f) fa fb)
    k=leading f e ∨ k=leading f e+1 := by
  have eq:=leading_equal f e hf hu hl hr fa fb
  unfold correctedLeading at eq
  dsimp only at eq ⊢
  split at eq <;> omega

#print axioms initial_estimate_near

theorem scaled_ratio {f s b m : ℕ} {e k : ℤ}
    (g : Grid f e k s (b/s) (b%s) m) :
    value f e / (10:ℚ)^k = (b:ℚ)/s := by
  have hs : 0 < s := by have := g.rem_lt; omega
  have hz : (s:ℚ)≠0 := by exact_mod_cast hs.ne'
  have h := scaled_center g
  rw [zpow_neg] at h
  rw [div_eq_mul_inv, h]
  apply (eq_div_iff hz).mpr
  have eq : ((b/s:ℕ):ℚ)*s + (b%s:ℕ) = b := by exact_mod_cast Nat.div_add_mod' b s
  rw [add_mul, div_mul_cancel₀ _ hz, eq]

theorem compare_decade {f s b m : ℕ} {e k : ℤ} (g : Grid f e k s (b/s) (b%s) m) :
    b<s ↔ value f e < (10:ℚ)^k := by
  have hs : (0:ℚ)<s := by exact_mod_cast (show 0<s by have := g.rem_lt; omega)
  have hp : (0:ℚ)<10^k := by positivity
  rw [← div_lt_one hp,scaled_ratio g,div_lt_one hs]
  exact_mod_cast Iff.rfl

structure Aligned where
  b : ℕ
  s : ℕ
  m : ℕ
  decade : ℤ

/-- The special power-of-two arm adds one to the alignment of numerator,
    denominator and upper margin. The C exponent correction scales b and m. -/
def aligned (u t : ℕ) (e k : ℤ) (align : ℕ) : Aligned :=
  let w := work u t e k align
  if w.b < w.s then ⟨10*w.b,w.s,10*w.m,k-1⟩ else ⟨w.b,w.s,w.m,k⟩

theorem entry_grid (u t : ℕ) (e k : ℤ) (align : ℕ) (pos : 0<u)
    (near : k=leading (u*2^t) e ∨ k=leading (u*2^t) e+1) :
    let f:=u*2^t
    let w:=aligned u t e k align
    w.decade=leading f e ∧ Grid f e w.decade w.s (w.b/w.s) (w.b%w.s) w.m ∧
    w.s ≤ w.b ∧ w.b < 10*w.s := by
  let f:=u*2^t
  have pv : 0<value f e := by dsimp [value,f]; positivity
  have lower : (10:ℚ)^leading f e ≤ value f e :=
    Int.zpow_log_le_self (b:=10) (by decide) pv
  have upper : value f e < (10:ℚ)^(leading f e+1) :=
    Int.lt_zpow_succ_log_self (b:=10) (by decide) _
  let z:=aligned u t e k align
  have g0:=setup u t e k align
  have d : z.decade=leading f e := by
    dsimp only [z,aligned]; split
    next lt =>
      have raw: value f e < (10:ℚ)^k := (compare_decade g0).mp lt
      rcases near with h | h
      · change k = leading f e at h; rw [h] at raw; linarith
      · change k = leading f e+1 at h; change k-1=leading f e; omega
    next ge =>
      have raw:=mt (compare_decade g0).mpr ge
      rcases near with h | h
      · exact h
      · change k = leading f e+1 at h
        rw [h] at raw
        exact (raw upper).elim
  have g : Grid f e z.decade z.s (z.b/z.s) (z.b%z.s) z.m := by
    dsimp only [z,aligned];split
    · exact adjust_decade g0
    · exact g0
  refine ⟨d,g,?_,?_⟩
  · by_contra! h
    have l: value f e < (10:ℚ)^z.decade := (compare_decade g).mp h
    rw [d] at l; linarith
  · have h := scaled_ratio g
    have hp : (0:ℚ)<10^z.decade := by positivity
    have hz : (0:ℚ)<z.s := by exact_mod_cast (show 0<z.s by have := g.rem_lt; omega)
    have upper' : value f e < 10*(10:ℚ)^z.decade := by
      rw [d,zpow_add_one₀ (by norm_num : (10:ℚ)≠0)] at *
      linarith
    have hh : (z.b:ℚ)/z.s < 10 := h ▸ ((div_lt_iff₀ hp).mpr upper')
    exact_mod_cast (div_lt_iff₀ hz).mp hh

theorem regular_from_entry (u t align : ℕ) (e k : ℤ) (s b m : List ℕ) (negative : Bool)
    (pos : 0<u) (near : k=leading (u*2^t) e ∨ k=leading (u*2^t) e+1)
    (fr : binary64.Regular (u*2^t) e) (ds : PosRep s) (br : Rep b) (mr : PosRep m)
    (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28)
    (hs : num s=(aligned u t e k align).s) (hb : num b=(aligned u t e k align).b)
    (hm : num m=(aligned u t e k align).m) :
    (runArrays 17 b s m m 0 (decide ((u*2^t)%2=0))).map
      (fun z => floatWire negative (finish (leading (u*2^t) e) z)) =
      some (floatWire negative (newDecimal (u*2^t) e)) := by
  obtain ⟨dk,g,lead⟩ := entry_grid u t e k align pos near
  apply all_regular_payload s b m _ _ negative ds top br mr _ _ fr
  · rw [hs,hb,hm,←dk];exact g
  · rwa [hs,hb]

/-- One additional factor of two covers the comparison of twice the
    remainder. This preserves the 128-word domain after any of 17 digits. -/
theorem spare_limb_bits (u a b n : ℕ) (hu : u<2^53) (ha : a≤2048)
    (hb : b≤325) (hn : n≤17) : 2*(u*2^a*5^b*10^n)<2^4096 := by
  have q : (5:ℕ)^b≤(2^3)^325 :=
    (Nat.pow_le_pow_left (by decide : 5≤2^3) b).trans (Nat.pow_le_pow_right (by decide : 0<2^3) hb)
  have t : (10:ℕ)^n≤(2^4)^17 :=
    (Nat.pow_le_pow_left (by decide : 10≤2^4) n).trans (Nat.pow_le_pow_right (by decide : 0<2^4) hn)
  have v:=Nat.mul_le_mul_left 2 (Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul hu.le
    (Nat.pow_le_pow_right (by decide : 0<2) ha)) q) t)
  exact lt_of_le_of_lt v (by decide +kernel)

theorem power_from_entry (i align : ℕ) (hi : i<2046) (k : ℤ) (s b low high : List ℕ)
    (negative : Bool) (near : k=leading (2^52) ((i:ℤ)-1074) ∨ k=leading (2^52) ((i:ℤ)-1074)+1)
    (ds : PosRep s) (br : Rep b) (lr : PosRep low) (hr : PosRep high)
    (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28)
    (hs : num s=(aligned 1 52 ((i:ℤ)-1074) k align).s)
    (hb : num b=(aligned 1 52 ((i:ℤ)-1074) k align).b)
    (hm : num high=(aligned 1 52 ((i:ℤ)-1074) k align).m)
    (margins : if ((i:ℤ)-1074) = -1074 then num low=num high else num high=2*num low) :
    let e:ℤ:=(i:ℤ)-1074
    (runArrays 17 b s low high 0 true).map
      (fun z => floatWire negative (withInteger (2^52) e (finish (leading (2^52) e) z))) =
      some (floatWire negative (newPower e)) := by
  have en:=entry_grid 1 52 ((i:ℤ)-1074) k align (by decide) (by simpa using near)
  simp only [one_mul] at en
  obtain ⟨dk,g,lead⟩ := en
  apply power_payload i hi s b low high negative ds top br lr hr _ _ margins
  · rw [hs,hb,hm,←dk];exact g
  · rwa [hs,hb]

#print axioms power_from_entry

#print axioms scaled_ratio
#print axioms compare_decade
#print axioms entry_grid
#print axioms regular_from_entry
#print axioms spare_limb_bits
end MarshalFloat.Heap

