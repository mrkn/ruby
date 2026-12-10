import CDigitBound
import CFiniteWire
namespace MarshalFloat.Words
open Gay

theorem result_digits (s b lo hi : List ℕ) (f : ℕ) (even : Bool)
    (ds : PosRep s) (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28) (br : Rep b) (lr : PosRep lo) (hr : PosRep hi)
    (leading : num s≤num b ∧ num b<10*num s) (center : num b=2*f*num hi) (hf : f<2^53)
    (margins : num lo=num hi ∨ (num hi=2*num lo ∧ f=2^52)) :
    runArrays 17 b s lo hi 0 even = some (digits (num s) (num b/num s) (num b%num s) (num lo) (num hi) even) := by
  have valid:=within17 _ _ _ _ f even leading.1 ds.pos lr.pos center hf margins
  rw [loop_exact 17 s ds top b lo hi 0 f even br lr hr leading.2 (by simpa using center)]
  simp only [Nat.mul_zero,Nat.zero_add]
  cases h:bounded 17 (num s) (num b/num s) (num b%num s) (num lo) (num hi) even with
  | none => contradiction
  | some a =>
    obtain ⟨v,n⟩:=a
    have emit:=bounded_emits _ _ _ _ _ _ _ _ _ h
    rw [result_of_run emit (Nat.mod_lt _ ds.pos) lr.pos]

/-- Starting from the source's scaled numerator and margins, run the
    complete word loop and compare the resulting Marshal frame. -/
theorem regular_payload (s b m : List ℕ) (f : ℕ) (e k : ℤ) (neg : Bool)
    (ds : PosRep s) (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28) (br : Rep b) (mr : PosRep m)
    (grid : Grid f e k (num s) (num b/num s) (num b%num s) (num m))
    (lead : num s≤num b ∧ num b<10*num s) (fr : binary64.Regular f e) (ten : 10≤f)
    (dec : value f e<(10:ℚ)^(k+1)) :
    (runArrays 17 b s m m 0 (decide (f%2=0))).map (fun z => floatWire neg (finish k z)) =
      some (floatWire neg (newDecimal f e)) := by
  have center : num b=2*f*num m := (Nat.div_add_mod' (num b) (num s)).symm.trans grid.center
  rw [result_digits s b m m f _ ds top br mr mr lead center fr.sig_lt (Or.inl rfl)]
  exact congrArg some (work_float_wire f (num s) (num b) (num m) e k neg fr grid ten dec)

#print axioms result_digits
#print axioms regular_payload
end MarshalFloat.Words
