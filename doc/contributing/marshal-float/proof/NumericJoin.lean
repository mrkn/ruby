import RoundExport
import ExportedFraction
import InlinedProducts
import PadCut
import CFiniteWire
import IRRows

namespace MarshalFloat.Target.NumericJoin
open MarshalFloat.Target MarshalFloat.CProduct

private theorem fraction_eq (p m : ℕ) (hp : p < W) (hm : m < W) :
    p * 2^58 % W ||| (m / 64) = ((p*W+m)/64)%W := by
  let P := BitVec.ofNat 64 p
  let M := BitVec.ofNat 64 m
  let v := (P <<< (58 : Nat)) ||| (M >>> (6 : Nat))
  have e : FromRound.exported P M v := rfl
  have result := FromRound.natural_window P M v e
  simp only [v, P, M, BitVec.toNat_or, BitVec.toNat_shiftLeft, BitVec.toNat_ushiftRight,
    BitVec.toNat_ofNat, Nat.mod_eq_of_lt hp, Nat.mod_eq_of_lt hm, Nat.shiftLeft_eq,
    Nat.shiftRight_eq_div_pow] at result
  dsimp only [W] at *
  norm_num only [Nat.reducePow] at result ⊢
  exact result

private theorem word_bounds (h l y : ℕ) :
    (product h l y).1 < W ∧ (product h l y).2 < W := by
  constructor <;> exact Nat.mod_lt _ (by decide)

/-- The exact obligations for the two nuw products, the two nuw high-word
    truncations, and the nuw carry addition in all three inlined sequences. -/
theorem product_flags (f s h l c : ℕ) (hf : f<2^53) (hs : s≤6) (hh : h<W) (hl : l<W) (hc : c≤1) :
    let y := f*2^s
    y<W ∧ y*h<2^128 ∧ y*l<2^128 ∧ y*h/W<W ∧ y*l/W<W ∧ c+y*h/W<W := by
  have ys := Nat.mul_le_mul (show f≤2^53-1 by omega) (Nat.pow_le_pow_right (by decide : 0<(2:ℕ)) hs)
  have high := Nat.mul_le_mul ys (show h≤W-1 by omega)
  have low := Nat.mul_le_mul ys (show l≤W-1 by omega)
  dsimp only; norm_num [W] at *; omega

theorem regular_saw_inputs (i f : ℕ) (hi : i<2046) :
    3 ≤ (irParams i).shift ∧ (irParams i).shift ≤ 6 ∧ 1-f%2 ≤ 1 := by
  rw [irParams_eq]
  have row := row_checked i hi
  simp only [cell,decide_eq_true_eq] at row
  exact ⟨row.2.2.2.1,row.2.2.2.2.1,by omega⟩

/-- Recover all three outputs of the exported Cryptol rounding rule. The
    word pair is supplied by the multiplication at the actual call site. -/
theorem rounding_eq (a : Params) (f p m : ℕ) (hp : p < W) (hm : m < W)
    (hs : a.shift ≤ 6) (hh : a.pow < 2^128)
    (window : (p*W+m)/64 = scaled a f) :
    let out := roundWords p m (a.pow/W) a.shift (1-f%2)
    ⟨out.1, a.k, out.2.1, decide (out.2.2 ≠ 0)⟩ = tuple a f := by
  let x := scaled a f % W
  let h := a.pow / W / 2^(7-a.shift) + (1-f%2)
  have xlt : x < W := Nat.mod_lt _ (by decide)
  have frac : p * 2^58 % W ||| (m/64) = x :=
    (fraction_eq p m hp hm).trans (congrArg (· % W) window)
  have upper : p/64 = scaled a f/W := by
    rw [←window, Nat.div_div_eq_div_mul, Nat.mul_comm 64 W, ←Nat.div_div_eq_div_mul]
    congr 1
    rw [Nat.mul_comm p W, Nat.mul_add_div (by decide : 0<W), Nat.div_eq_of_lt hm, Nat.add_zero]
  have shift : (7+2^64-a.shift)%2^64 = 7-a.shift := by omega
  have short : ¬ 7-a.shift ≥ 64 := by omega
  have h0 : a.pow/W < W := by dsimp [W] at *; omega
  have powpos : 2 ≤ 2^(7-a.shift) :=
    Nat.le_self_pow (by omega : 7-a.shift≠0) 2
  have half : a.pow/W/2^(7-a.shift) ≤ a.pow/W/2 :=
    Nat.div_le_div_left powpos (by decide)
  have hlt : h < W := by dsimp [h,W] at *; omega
  have noHalf : ((1-f%2) + a.pow/W/2^(7-a.shift))%W = h := by
    rw [Nat.add_comm]; exact Nat.mod_eq_of_lt hlt
  have wideMul : x*10 < 2^128 := by dsimp [W] at *; omega
  have wideAdd : x*10+9223372036854775814 < 2^128 := by dsimp [W] at *; omega
  have digit : (x*10+9223372036854775814)/W < 2^32 := by dsimp [W] at *; omega
  have digit64 : (x*10+9223372036854775814)/W < W := by dsimp [W] at *; omega
  have integ (v : ℕ) (hv : v≤1) : (p/64+v)%W=p/64+v := by
    apply Nat.mod_eq_of_lt; dsimp [W] at *; omega
  have machine : roundWords p m (a.pow/W) a.shift (1-f%2) =
      (scaled a f/W + (if (x+h)%W < x then 1 else 0),
       (if x=2^62 then 2 else (x*10+(2^63+6))/W),
       (if (x+h)%W < x ∨ x<h then 0 else 1)) := by
    simp only [roundWords, show (2^6:ℕ)=64 by decide, show (2^64:ℕ)=W from rfl,
      frac, shift, ite_eq_right short, noHalf, Nat.zero_mul, Nat.zero_add, Nat.mod_eq_of_lt wideMul,
      Nat.mod_eq_of_lt wideAdd, Nat.mod_eq_of_lt digit64, Nat.pow_zero, Nat.div_one]
    have iv := integ (if (x+h)%W < x then 1 else 0) (by split <;> decide)
    have dv : (if x=4611686018427387904 then 2 else (x*10+9223372036854775814)/W) < 2^32 := by
      split <;> first | exact digit | decide
    rw [iv, Nat.mod_eq_of_lt dv, upper]
    norm_num only [Nat.reducePow, Nat.reduceAdd]
  simp only [machine, tuple]
  change (⟨_, a.k, _, decide ((if (x+h)%W < x ∨ x<h then 0 else 1 : Nat) ≠ 0)⟩ : Tuple) =
    ⟨scaled a f/W + (if decide ((x+h)%W < x) then 1 else 0), a.k,
     (if x=2^62 then 2 else (x*10+(2^63+6))/W), !(decide ((x+h)%W < x) || decide (h>x))⟩
  by_cases up : (x+h)%W < x <;> by_cases down : x<h <;> simp [up, down]

def rawTuple (sub : Bool) (a : Params) (f : ℕ) : Tuple :=
  let applyProduct := if sub then FromWriter.subnormalProduct else FromWriter.regularProduct
  let z := applyProduct (a.pow/W) (a.pow%W) (f*2^a.shift)
  let out := roundWords z.1 z.2 (a.pow/W) a.shift (1-f%2)
  ⟨out.1, a.k, out.2.1, decide (out.2.2 ≠ 0)⟩

theorem rawTuple_eq (sub : Bool) (i f : ℕ) (hi : i<2046) (hf : f<2^53) :
    rawTuple sub (irParams i) f = tuple (params i) f := by
  rw [irParams_eq]
  have row := row_checked i hi
  simp only [cell,decide_eq_true_eq] at row
  have ws := machine_window (params i) f row.2.2.2.2.2.1 row.2.2.2.2.1 hf
  have bounds := word_bounds ((params i).pow/W) ((params i).pow%W) (f*2^(params i).shift)
  cases sub <;> simp only [rawTuple, Bool.false_eq_true, ite_false, ite_true,
    FromWriter.regular_agrees, FromWriter.subnormal_agrees] <;>
    exact rounding_eq _ _ _ _ bounds.1 bounds.2 row.2.2.2.2.1 row.2.2.2.2.2.1 ws

/-- Outputs at the four phi nodes entering the formatter. -/
def writerTuple (raw frac : ℕ) : Option Tuple :=
  if raw=0 then
    let t := rawTuple true (irParams 0) frac
    PadCut.run 15 (coeff t) t.exp
  else if frac=0 then some (irParams (raw-1)).asym
  else some (rawTuple false (irParams (raw-1)) (2^52+frac))

theorem writerTuple_eq (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    writerTuple raw frac = some (finiteTuple raw frac) := by
  by_cases z : raw=0
  · subst raw
    simp only [writerTuple, finiteTuple, ite_true, rawTuple_eq true 0 frac (by decide) (by omega)]
    exact PadCut.subnormal_run_eq frac (by omega) hf
  · by_cases eq : frac=0
    · simp only [writerTuple, finiteTuple, z, eq, ite_false, ite_true, irParams_eq]
    · simp only [writerTuple, finiteTuple, z, eq, ite_false]
      rw [rawTuple_eq false (raw-1) (2^52+frac) (by omega) (by omega)]

theorem writer_shape_and_decimal (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    ∃ t, writerTuple raw frac = some t ∧ Shape t ∧ canonical t = targetDecimal raw frac :=
  ⟨_, writerTuple_eq raw frac hr hf nz, finite raw frac hr hf nz⟩

#print axioms rounding_eq
#print axioms product_flags
#print axioms regular_saw_inputs
#print axioms writerTuple_eq
#print axioms writer_shape_and_decimal
end MarshalFloat.Target.NumericJoin
