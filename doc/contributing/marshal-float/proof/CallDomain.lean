import PinnedDump
import CStorageBound

namespace MarshalFloat.Compiled
open Words CQuorem Gay IEEEGrid OldSmall CEstimate

/-- The fields obtained from a finite binary64 satisfy the exact domain of
    the symbolic LLVM initializer, including the true d2b width and the
    parity tested by the digit loop. -/
theorem entry_domain {raw frac : ℕ} (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0)
    (fa fb : Bool) :
    let f:=sig raw frac
    let e:=exp2 raw
    let w:=f.log2+1
    let k0:=estimate f e fa fb
    let k:=tableDecade (_root_.value f e) k0
    let u:=(splitOdd f).1
    let t:=(splitOdd f).2
    0<u ∧ u<2^53 ∧ u%2=1 ∧ f=u*2^t ∧ 1≤w ∧ w≤53 ∧ t<w ∧
      (if raw=0 then w≤52 else w=53) ∧ -324≤k ∧ k≤309 ∧ f%2=frac%2 := by
  let f:=sig raw frac
  let e:=exp2 raw
  let u:=(splitOdd f).1
  let t:=(splitOdd f).2
  have fp : 0<f := by dsimp [f,sig]; split <;> omega
  have fbnd : f<2^53 := by dsimp [f,sig]; split <;> omega
  have ef : -1074≤e ∧ e≤971 := by dsimp [e,exp2]; split <;> omega
  obtain ⟨decomp,odd⟩:=split_spec f fp
  change f=u*2^t at decomp
  change u%2=1 at odd
  have up : 0<u := by omega
  have powpos : 1≤2^t := show 0<(2:ℕ)^t by positivity
  have ul:=Nat.mul_le_mul_left u powpos
  rw [Nat.mul_one,←decomp] at ul
  have lower:=Nat.mul_le_mul_right (2^t) (show 1≤u by omega)
  rw [Nat.one_mul,←decomp] at lower
  have logLower : t≤f.log2 := by
    by_contra! tooSmall
    exact (Nat.not_lt_of_ge lower) ((Nat.log2_lt fp.ne').mp tooSmall)
  have lim := (Nat.log2_lt fp.ne').mpr fbnd
  have fieldWidth : if raw=0 then f.log2+1≤52 else f.log2+1=53 := by
    by_cases r:raw=0
    · rw [ite_eq_left r]
      have h : f<2^52 := by simpa [f,sig,r] using hf
      have := (Nat.log2_lt fp.ne').mpr h
      omega
    · rw [ite_eq_right r]
      have h : 2^52≤f := by simp [f,sig,r]
      have l : 52≤f.log2 := by
        by_contra! small
        exact (Nat.not_lt_of_ge h) ((Nat.log2_lt fp.ne').mp small)
      omega
  let k0:=estimate f e fa fb
  obtain ⟨_,kl,kh,_⟩:=old_entry_decade f e fa fb fp fbnd ef
  change -324≤k0 at kl
  change k0≤309 at kh
  have kd : -324≤tableDecade (_root_.value f e) k0 ∧ tableDecade (_root_.value f e) k0≤309 := by
    unfold tableDecade; split <;> omega
  have parity : f%2=frac%2 := by unfold f sig; split <;> omega
  exact ⟨up,lt_of_le_of_lt ul fbnd,odd,decomp,show 1≤f.log2+1 by omega,
    show f.log2+1≤53 by omega,show t<f.log2+1 by omega,fieldWidth,kd.1,kd.2,parity⟩

/-- All intermediate initializer operands have the checked factor shape.
    The extra factor of ten covers the delayed decade correction, and one
    extra binary place covers the asymmetric margin. -/
theorem factor_width {u a b : ℕ} (small : u<2^53) (two : a≤2048) (five : b≤325)
    {ws : List ℕ} (head : Header ws) (same : num ws=u*2^a*5^b) : ws.length≤128 := by
  apply limbs_128 head
  change num ws<2^4096
  rw [same]
  simpa only [pow_zero,Nat.mul_one] using active_bits u a b 0 small two five (by decide)

theorem normalized_entry {u t f : ℕ} {e : ℤ} (fp : 0<f) (decomp : f=u*2^t)
    (odd : u%2=1) :
    splitOdd f=(u,t) ∧ CEstimate.normalizedI f e=e+(f.log2:ℤ) ∧
      normalized (CEstimate.normalizedI f e) (CEstimate.normalizedM f) =
      (if e+(f.log2:ℤ)< -1022 then (f*2^(52-f.log2))/2^21*2^21 else f*2^(52-f.log2)) := by
  have low:=Nat.log2_self_le fp.ne'
  have high := (Nat.log2_lt fp.ne').mp (show f.log2<f.log2+1 by omega)
  exact ⟨by rw [decomp,split_unique u t odd],entry_registers f f.log2 e low high⟩

#print axioms entry_domain
#print axioms factor_width
#print axioms normalized_entry
end MarshalFloat.Compiled
