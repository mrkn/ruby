import EstimateJoin
import CHeapEntry
import ShiftImage

namespace MarshalFloat.Compiled
open Words CQuorem Gay

def width32 (n : ℕ) := n.log2 % 32 + 1
def alignment (h initial : ℕ) := (60 - (h+initial)%32)%32

theorem alignment_residue (h initial : ℕ) :
    alignment h initial≤31 ∧ (h+initial+alignment h initial)%32=28 := by
  unfold alignment; omega

theorem word_interval {a : List ℕ} (r : PosRep a) :
    a.length = (num a).log2/32 + 1 := by
  have pos := r.pos
  have nz : a≠[] := by intro z; rw [z] at pos; exact Nat.not_lt_zero 0 pos
  have llen := List.length_pos_iff.mpr nz
  have upper := value_lt r.bounded
  have lower := r.header.2 pos
  change num a < (2^32)^a.length at upper
  change (2^32)^(a.length-1) ≤ num a at lower
  rw [←pow_mul] at lower upper
  have hi := (Nat.log2_lt pos.ne').mpr upper
  have lo : 32*(a.length-1)≤(num a).log2 := by
    by_contra! small
    exact (Nat.not_lt_of_ge lower) ((Nat.log2_lt pos.ne').mp small)
  omega

theorem top_width {a : List ℕ} (r : PosRep a) :
    let w:=a.getLastD 0
    0<w ∧ w.log2+1=width32 (num a) := by
  have pos := r.pos
  have nz : a≠[] := by intro z; rw [z] at pos; exact Nat.not_lt_zero 0 pos
  have coef:=top_div r.bounded nz
  change num a / (2^32)^(a.length-1) = a.getLastD 0 at coef
  rw [←pow_mul,word_interval r,Nat.add_sub_cancel] at coef
  let x:=num a
  let j:=x.log2/32
  let h:=x.log2%32
  have split : 32*j+h=x.log2 := by dsimp [j,h]; omega
  have low : 2^(32*j+h)≤x := by rw [split]; exact Nat.log2_self_le pos.ne'
  have upper : x<2^(32*j+h+1) := (Nat.log2_lt (show x≠0 from pos.ne')).mp (by rw [split]; omega)
  have p : 0<2^(32*j) := by positivity
  change x/2^(32*j)=a.getLastD 0 at coef
  have ll : 2^h ≤ a.getLastD 0 := by
    rw [←coef,Nat.le_div_iff_mul_le p,Nat.mul_comm,←pow_add]
    exact low
  have uu : a.getLastD 0 < 2^(h+1) := by
    rw [←coef,Nat.div_lt_iff_lt_mul p,Nat.mul_comm,←pow_add]
    simpa only [Nat.add_assoc] using upper
  have wp : 0<a.getLastD 0 := lt_of_lt_of_le (by positivity) ll
  have logu := (Nat.log2_lt wp.ne').mpr uu
  have logl : h ≤ (a.getLastD 0).log2 := by
    by_contra! small
    exact (Nat.not_lt_of_ge ll) ((Nat.log2_lt wp.ne').mp small)
  exact ⟨wp,by change (a.getLastD 0).log2+1=h+1; omega⟩

theorem shifted_log (v b : ℕ) (pos : 0<v) : (v*2^b).log2=v.log2+b := by
  have u := (Nat.log2_lt pos.ne').mp (show v.log2<v.log2+1 by omega)
  have l := Nat.log2_self_le pos.ne'
  have low := Nat.mul_le_mul_right (2^b) l
  have high := Nat.mul_lt_mul_of_pos_right u (show 0<2^b by positivity)
  rw [←pow_add] at low high
  have vp : v*2^b≠0 := Nat.mul_ne_zero pos.ne' (by positivity)
  have lg := (Nat.log2_lt vp).mpr high
  by_contra! no
  exact (Nat.not_lt_of_ge low) ((Nat.log2_lt vp).mp (by omega))

/-- The source chooses the shift using the bit count of the actual top word
    of 5^sf. The shifted denominator must meet the narrow LLVM quorem contract. -/
theorem divisor_top {src dst : List ℕ} (a : PosRep src) (b : PosRep dst) (s : ℕ)
    (eq : num dst = num src * 2^(s+alignment ((src.getLastD 0).log2+1) s)) :
    2^27≤dst.getLastD 0 ∧ dst.getLastD 0<2^28 := by
  have top := top_width a
  have out := top_width b
  obtain ⟨wp,log⟩:=out
  rw [eq, width32, shifted_log _ _ a.pos] at log
  have res := (alignment_residue ((src.getLastD 0).log2+1) s).2
  rw [top.2] at res log
  unfold width32 at res log
  have hl : (dst.getLastD 0).log2=27 := by omega
  have lower := Nat.log2_self_le wp.ne'
  exact ⟨by rwa [hl] at lower, (Nat.log2_lt wp.ne').mp (by omega)⟩

structure First where
  numerator : ℕ
  denominator : ℕ
  low : ℕ
  high : ℕ
  decade : ℤ
  deriving DecidableEq

/-- Expressions for the caller's four distinct values after the malloc,
    pow5mult/mult, conditional shifts, delayed correction and optional clone. -/
def initial (u t : ℕ) (e k : ℤ) (a asymmetric : ℕ) (delayed : Bool) : First :=
  let w := work u t e k (a+asymmetric)
  let lo := (work u t e k a).m
  let fix := delayed && decide (w.b<w.s)
  let low := if fix then 10*lo else lo
  ⟨if fix then 10*w.b else w.b,w.s,low,low*2^asymmetric,if fix then k-1 else k⟩

def tableDelay (k : ℤ) := decide (k<0 ∨ 22<k)

theorem table_state {f : ℕ} {e k0 : ℤ}
    (corr : (if _root_.value f e < (10:ℚ)^k0 then k0-1 else k0)=leading f e) :
    let k:=OldSmall.tableDecade (_root_.value f e) k0
    (k=leading f e ∨ k=leading f e+1) ∧ (tableDelay k0=false → k=leading f e) := by
  dsimp only
  unfold OldSmall.tableDecade tableDelay
  by_cases below : _root_.value f e < (10:ℚ)^k0 <;>
    by_cases inrange : 0≤k0 ∧ k0≤22 <;> simp_all <;> omega

theorem physical_grid (u t : ℕ) (e k : ℤ) (a sym : ℕ) (late : Bool) (pos : 0<u)
    (near : k=leading (u*2^t) e ∨ k=leading (u*2^t) e+1)
    (table : late=false → k=leading (u*2^t) e) :
    let first:=initial u t e k a sym late
    let wanted:=Heap.aligned u t e k (a+sym)
    first.decade=wanted.decade ∧ first.numerator=wanted.b ∧ first.denominator=wanted.s ∧
      first.high=wanted.m ∧ first.high=first.low*2^sym ∧
      first.decade=leading (u*2^t) e ∧
      Grid (u*2^t) e first.decade first.denominator
        (first.numerator/first.denominator) (first.numerator%first.denominator) first.high ∧
      first.denominator≤first.numerator ∧ first.numerator<10*first.denominator := by
  let w:=work u t e k (a+sym)
  let g:=setup u t e k (a+sym)
  have positive : 0<_root_.value (u*2^t) e := by unfold _root_.value; positivity
  have lateNeeded : w.b<w.s → late=true := by
    intro small
    cases hl:late with
    | true => rfl
    | false =>
      have lead := table hl
      have lt := (Heap.compare_decade g).mp small
      rw [lead] at lt
      exact (not_lt_of_ge (Int.zpow_log_le_self (b:=10) (by decide) positive) lt).elim
  have msplit : (work u t e k a).m * 2^sym=w.m := by
    dsimp only [w,work]; rw [Nat.mul_assoc,←pow_add,Nat.add_assoc]
  have init := Heap.entry_grid u t e k (a+sym) pos near
  dsimp only at init ⊢
  have nums : let z:=initial u t e k a sym late
      let target:=Heap.aligned u t e k (a+sym)
      z.decade=target.decade ∧ z.numerator=target.b ∧ z.denominator=target.s ∧
      z.high=target.m ∧ z.high=z.low*2^sym := by
    simp only [initial,Heap.aligned,←show w = work u t e k (a+sym) from rfl]
    by_cases less : w.b<w.s
    · simp [less,lateNeeded less,Nat.mul_assoc,msplit]
    · simp [less,msplit]
  obtain ⟨kEq,bEq,sEq,mEq,loEq⟩:=nums
  exact ⟨kEq,bEq,sEq,mEq,loEq,kEq.trans init.1,by
    rw [kEq,bEq,sEq,mEq]; exact init.2.1,by rw [bEq,sEq]; exact init.2.2.1,
    by rw [bEq,sEq]; exact init.2.2.2⟩

#print axioms top_width
#print axioms divisor_top
#print axioms table_state
#print axioms physical_grid
end MarshalFloat.Compiled

