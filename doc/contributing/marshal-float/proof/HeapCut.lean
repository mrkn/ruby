import InitialImage
import SAWDivisor
import DigitImage

namespace MarshalFloat.Compiled
open Words CQuorem Gay

/-- A positive header and its value determine every active limb. The zero
    case is kept separate: quorem can return either [] or [0]. -/
def pack (n : ℕ) : List ℕ :=
  if n=0 then [] else n%B :: pack (n/B)
termination_by n
decreasing_by exact Nat.div_lt_self (by omega) (by decide)

theorem packed (n : ℕ) : Rep (pack n) ∧ num (pack n)=n := by
  induction n using Nat.strong_induction_on with
  | ind n ih =>
    rw [pack]
    split
    next hn =>
      subst n
      exact ⟨⟨by simp [Bounded],by simp [Header,CQuorem.value]⟩,rfl⟩
    next hn =>
      let q:=n/B
      have lt : q<n := Nat.div_lt_self (by omega) (by decide)
      obtain ⟨rep,val⟩ := ih q lt
      have eq : num (n%B :: pack q)=n := by
        change n%B+B*num (pack q)=n
        rw [val,Nat.mod_add_div]
      refine ⟨⟨cons_words.mpr ⟨Nat.mod_lt _ (by decide),rep.bounded⟩,?_⟩,eq⟩
      constructor
      · intro zero; exact (hn (eq.symm.trans zero)).elim
      · change 0<num (n%B::pack q) → B^(pack q).length≤num (n%B::pack q)
        rw [eq]
        intro _
        by_cases z:q=0
        · simp [z,pack]; omega
        · have len : 0<(pack q).length := by
            apply List.length_pos_iff.mpr
            rintro empty
            rw [empty] at val
            exact z val.symm
          have lower := rep.header.2 (show 0<num (pack q) by rw [val]; omega)
          change B^((pack q).length-1)≤num (pack q) at lower
          rw [val] at lower
          have pow : B^(pack q).length=B*B^((pack q).length-1) := by
            rw [←pow_succ']; congr 1; omega
          rw [pow]
          exact (Nat.mul_le_mul_left B lower).trans (Nat.mul_div_le n B)

theorem positive_pack {n : ℕ} (h : 0<n) : PosRep (pack n) :=
  ⟨(packed n).1,by rw [(packed n).2]; exact h⟩

theorem positive_unique {a : List ℕ} (r : PosRep a) : a=pack (num a) := by
  induction a with
  | nil => exact (Nat.not_lt_zero _ r.pos).elim
  | cons x xs ih =>
    obtain ⟨xlt,bds⟩:=cons_words.mp r.bounded
    have id : num (x::xs) = x+B*num xs := rfl
    have q : num (x::xs)/B=num xs := by
      rw [id,Nat.add_mul_div_left _ _ (by decide : 0<B),Nat.div_eq_of_lt xlt,Nat.zero_add]
    have rem : num (x::xs)%B=x := by simp [id,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt xlt]
    rw [pack,ite_eq_right r.pos.ne',q,rem]
    congr 1
    cases xs with
    | nil => simp [num,CQuorem.value,pack]
    | cons y ys =>
      have norm:=r.header.2 r.pos
      change B^(ys.length+1)≤num (x::y::ys) at norm
      rw [id,pow_succ'] at norm
      have top : B^ys.length≤num (y::ys) := by
        by_contra! small
        have z:=Nat.mul_le_mul_left B (show num (y::ys)+1≤B^ys.length by omega)
        rw [Nat.mul_add,Nat.mul_one] at z
        omega
      have pos : 0<num (y::ys) := lt_of_lt_of_le (by positivity) top
      exact ih ⟨⟨bds,⟨fun zero => (pos.ne' zero).elim,fun _ => by simpa using top⟩⟩,pos⟩

def preShift (t : ℕ) (e k : ℤ) : ℕ :=
  let bp := (e+t).toNat+(-k).toNat
  let sp := (-(e+t)).toNat+k.toNat+(t+1)
  sp-min bp sp

def chosenAlign (t : ℕ) (e k : ℤ) (sym : ℕ) :=
  alignment (width32 (5^k.toNat)) (preShift t e k+sym)

/-- The width bound and top word refer to exactly the denominator that the
    initialized heap carries across the first and subsequent digit headers. -/
theorem physical_divisor {u t sym : ℕ} {e k : ℤ} {dst src : List ℕ} (late : Bool)
    (ef : -1074≤e ∧ e≤971) (pos : 0<u) (bound : u*2^t<2^53)
    (near : k=leading (u*2^t) e ∨ k=leading (u*2^t) e+1) (sy : sym≤1)
    (sr : PosRep src) (sv : num src=5^k.toNat) (dr : PosRep dst)
    (dv : num dst=(initial u t e k (chosenAlign t e k sym) sym late).denominator) :
    2^27≤dst.getLastD 0 ∧ dst.getLastD 0<2^28 ∧
      dst.length≤25 ∧ num dst<2^800 := by
  let a:=chosenAlign t e k sym
  have eq : num dst=(work u t e k (a+sym)).s := dv
  have top := top_width sr
  rw [sv] at top
  have shape : num dst = num src * 2^((preShift t e k+sym)+
        alignment ((src.getLastD 0).log2+1) (preShift t e k+sym)) := by
    rw [eq,sv,top.2]
    change _*2^(preShift t e k+(a+sym))=_*2^((preShift t e k+sym)+a)
    congr 2 <;> omega
  obtain ⟨low,high⟩ := divisor_top sr dr _ shape
  have alignle : a≤31 := (alignment_residue _ _).1
  have nonempty : dst≠[] := by
    rintro rfl
    exact Nat.not_lt_zero _ dr.pos
  have len:=SAWDivisor.divisor_limbs ef (Nat.mul_pos pos (by positivity)) bound near
    (show a+sym≤32 by omega) dr.bounded nonempty low eq
  have lim:=value_lt dr.bounded
  have ub:=Nat.pow_le_pow_right (by decide : 0<B) len
  exact ⟨low,high,len,(lim.trans_le ub).trans_eq (by decide +kernel)⟩

#print axioms positive_unique
#print axioms physical_divisor
end MarshalFloat.Compiled
