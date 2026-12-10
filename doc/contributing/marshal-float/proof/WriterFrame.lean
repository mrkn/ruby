import FrameCore
import PaddedSpan

namespace MarshalFloat.Target.Current
open Gay

def generalWire (neg : Bool) (raw frac : ℕ) : List UInt8 :=
  let t := sourceTuple raw frac
  let leading := (lanes 17 (coeff t)).reverse.dropWhile (· == 0)
  let retained := (leading.reverse.dropWhile (· == 0)).reverse
  writeSpan neg (retained.map Nat.digitChar) (t.exp+17-(17-leading.length:ℕ))

theorem general_record (neg : Bool) (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw≠0 ∨ frac≠0) :
    generalWire neg raw frac = floatWire neg (targetDecimal raw frac) := by
  obtain ⟨span,point⟩ := general_span raw frac hr hf nz
  obtain ⟨eq,hp,_⟩ := source_tuple raw frac hr hf nz
  have pos := reduced_pos _ (sourceTuple raw frac).exp hp
  change 0<(canonical (sourceTuple raw frac)).1 at pos
  rw [eq] at pos
  dsimp only [generalWire]
  rw [span,point]
  exact frame _ _ _ pos

#print axioms general_record
end MarshalFloat.Target.Current
