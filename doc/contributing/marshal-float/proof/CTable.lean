import CParamRows
import CProduct
import AllPowers

namespace MarshalFloat.Target
open Zmij Gay
set_option maxRecDepth 16000
set_option maxHeartbeats 1600000

abbrev W : ℕ := 2^64
def coeff (t : Tuple) := 10*t.sig + (if t.keep then t.last else 0)
def canonical (t : Tuple) := reduceDecimal (coeff t) t.exp
def pointExp (t : Tuple) : ℤ := t.exp + 15 + (if 10^15 ≤ t.sig then 1 else 0)
def Shape (t : Tuple) : Prop :=
  10^14 ≤ t.sig ∧ t.sig < 10^16 ∧ (t.keep = true → 0 < t.last ∧ t.last < 10) ∧
  -324 ≤ pointExp t ∧ pointExp t ≤ 308
instance (t : Tuple) : Decidable (Shape t) := by unfold Shape; infer_instance

def scaled (p : Params) (f : ℕ) := window (f*p.pow) p.shift 6
def head (p : Params) (f : ℕ) := scaled p f / W
def tuple (p : Params) (f : ℕ) : Tuple :=
  let v:=scaled p f
  let frac:=v%W
  let half:=p.pow/W/2^(7-p.shift)+(1-f%2)
  let up:Bool:=decide ((frac+half)%W < frac)
  let down:Bool:=decide (half>frac)
  ⟨v/W+(if up then 1 else 0),p.k,if frac=2^62 then 2 else (frac*10+(2^63+6))/W,!(up||down)⟩

def cell (i : ℕ) : Bool :=
  let p:=params i
  let e:ℤ:=(i:ℤ)-1074
  decide (p.k = binary64.decimalExponent e ∧ p.shift=exponentShift e-3 ∧ p.pow=p10 e ∧
          3≤p.shift ∧ p.shift≤6 ∧ p.pow<2^128 ∧ -324≤p.k ∧ p.k≤292 ∧
          10^14≤head p (2^52) ∧ head p (2^53-1)+1<10^16 ∧
          canonical p.asym = newPower e ∧ Shape p.asym)

private def block (i : ℕ) := (List.range (min 32 (2046-32*i))).all fun j => cell (32*i+j)
set_option maxHeartbeats 0 in
private theorem checked (i : ℕ) (hi : i<64) : block i=true := by
  interval_cases i <;> decide +kernel

theorem row_checked (i : ℕ) (hi : i<2046) : cell i=true := by
  let b:=i/32
  let j:=i%32
  have hb : b<64 := by dsimp [b]; omega
  have hj : j<min 32 (2046-32*b) := by dsimp [b,j]; omega
  have hh:=List.all_eq_true.mp (checked _ hb) j (List.mem_range.mpr hj)
  have he : 32*b+j=i := by dsimp [b,j]; omega
  simpa only [he] using hh

theorem head_mono (p : Params) {a b : ℕ} (h : a≤b) : head p a≤head p b := by
  unfold head scaled window
  exact Nat.div_le_div_right (Nat.div_le_div_right (Nat.div_le_div_right
    (Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ h))))

theorem prefix_bounds (p : Params) (f : ℕ) : head p f ≤ (tuple p f).sig ∧ (tuple p f).sig ≤ head p f+1 := by
  simp only [tuple,head]; split <;> omega

#print axioms row_checked
end MarshalFloat.Target
