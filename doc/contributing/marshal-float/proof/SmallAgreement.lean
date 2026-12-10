import SmallWitness
import PairEquality

namespace MarshalFloat.OldSmall
open Gay Target Target.NumericJoin IEEEGrid CEstimate

private def sig (raw frac : ℕ) := if raw=0 then frac else 2^52+frac
private def bexp (raw : ℕ) : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
private def fallback (raw frac : ℕ) :=
  let f:=sig raw frac
  let e:=bexp raw
  if raw≠0 ∧ frac=0 then oldPower e else oldRaw f e (leading f e)

private theorem from_fields (raw frac : ℕ) :
    oldPair raw frac = withInteger (sig raw frac) (bexp raw) (fallback raw frac) := by
  by_cases r : raw=0 <;> by_cases z : frac=0 <;> simp [oldPair,sig,bexp,fallback,r,z]

/-- Equality of the complete public outputs on every selected small path.
    u and t may be any decomposition reported by the joint d2b certificate. -/
theorem small_agreement (bits : BitVec 64) (u t : ℕ) (fa fb : Bool)
    (finite : bits.toNat%2^63<2047*2^52) (nz : bits.toNat%2^63≠0) :
    let m:=bits.toNat%2^63
    let raw:=m/2^52
    let f:=sig raw (m%2^52)
    let e:=bexp raw
    f=u*2^t → u%2=1 → 0≤e+t →
      tableDecade (value f e) (evalSSA (normalizedI f e)
        (normalized (normalizedI f e) (normalizedM f)) fa fb).2<15 →
      ∃ n k c : ℕ, value f e=n ∧ k=Nat.log 10 n ∧ publicRun bits=some (smallReturn bits k c) := by
  dsimp only
  intro factor odd eb selected
  let m:=bits.toNat%2^63
  let raw:=m/2^52
  let frac:=m%2^52
  have hr : raw<2047 := (Nat.div_lt_iff_lt_mul (by decide)).mpr finite
  have hf : frac<2^52 := Nat.mod_lt _ (by decide)
  have decomp := Nat.mod_add_div m (2^52)
  change frac+2^52*raw=m at decomp
  change m≠0 at nz
  have pos : 0<sig raw frac := by unfold sig; split <;> omega
  have siglt : sig raw frac<2^53 := by unfold sig; split <;> omega
  have rng : -1074≤bexp raw ∧ bexp raw≤971 := by unfold bexp; split <;> omega
  obtain ⟨n,k,c,val,dk,returned⟩ := small_public bits (sig raw frac) u t (bexp raw) fa fb
    pos siglt rng factor odd eb selected (fallback raw frac)
  refine ⟨n,k,c,val,dk,?_⟩
  rw [same_public_fields bits finite (show bits.toNat%2^63≠0 from nz)]
  change some (decimalOutput bits (oldPair raw frac))=some (smallReturn bits k c)
  rw [from_fields,returned]

#print axioms small_agreement
end MarshalFloat.OldSmall
