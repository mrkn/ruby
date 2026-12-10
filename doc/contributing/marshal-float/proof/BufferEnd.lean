import WriterFrame
import Mathlib.Data.List.DropRight

namespace MarshalFloat.Target.Current

def digitMask : List ℕ → ℕ
  | [] => 0
  | d::ds => 2 * digitMask ds + if d=0 then 0 else 1

private theorem mask_bits (ds : List ℕ) :
    digitMask ds < 2^ds.length ∧ ∀ i, (hi : i<ds.length) →
      (digitMask ds).testBit i = decide (ds[i]≠0) := by
  induction ds with
  | nil => simp [digitMask]
  | cons d ds ih =>
    constructor
    · simp only [digitMask,List.length_cons,pow_succ]; have := ih.1; split <;> omega
    · intro i h; cases i with
      | zero => by_cases z : d=0 <;> simp [digitMask,z,Nat.add_mod,Nat.testBit_zero]
      | succ i =>
        simp only [digitMask,Nat.testBit_succ,List.getElem_cons_succ]
        have half : (2*digitMask ds+(if d=0 then 0 else 1))/2 = digitMask ds := by split <;> omega
        rw [half]; exact ih.2 _ (by simpa using h)

private def upto (mask k : ℕ) := ((List.range k).filter (fun i => mask.testBit i)).foldl (fun _ i=>i+1) 0

private theorem upto_succ (m k : ℕ) :
    upto m (k+1) = if m.testBit k then k+1 else upto m k := by
  simp only [upto,List.range_succ,List.filter_append,List.foldl_append]
  cases h : m.testBit k <;> simp [h]

private theorem by_mask (ds : List ℕ) (m : ℕ)
    (hm : ∀ i, (h : i<ds.length) → m.testBit i = decide (ds[i]≠0)) :
    upto m ds.length = (ds.rdropWhile (· == 0)).length := by
  induction ds using List.reverseRecOn with
  | nil => rfl
  | append_singleton xs x ih =>
    have last := hm xs.length (by simp)
    rw [List.getElem_append_right (by omega)] at last
    simp only [Nat.sub_self,List.getElem_cons_zero] at last
    have base := ih (fun i h => by
      have val := hm i (by simp; omega)
      rw [List.getElem_append_left h] at val
      exact val)
    simp only [List.length_append,List.length_singleton,upto_succ,last,List.rdropWhile_concat]
    by_cases z : x=0 <;> simp [z,base]

private theorem lanes_len (k n : ℕ) : (lanes k n).length=k := by
  induction k generalizing n with
  | zero => rfl
  | succ k ih => simp [lanes,ih]

/-- The real 16-lane bitmask and count-of-leading-zeros calculation give
    the exact end pointer, including the all-zero packed vector. -/
theorem actual_end (sig : ℕ) :
    let ds := (lanes 16 sig).reverse
    CDigits.lengthIR (digitMask ds) = (ds.rdropWhile (· == 0)).length := by
  let ds := (lanes 16 sig).reverse
  have len : ds.length=16 := by simp [ds,lanes_len]
  obtain ⟨fit,bits⟩ := mask_bits ds
  change CDigits.lengthIR (digitMask ds) = _
  rw [CDigits.length_eq _ (by simpa only [len] using fit)]
  change upto (digitMask ds) 16 = _
  exact len ▸ by_mask ds _ bits

private theorem trims_commute (ds : List ℕ) :
    (ds.rdropWhile (· == 0)).dropWhile (· == 0) = (ds.dropWhile (· == 0)).rdropWhile (· == 0) := by
  induction ds using List.reverseRecOn with
  | nil => rfl
  | append_singleton xs x ih =>
    rw [List.rdropWhile_concat,List.dropWhile_append]
    by_cases empty : (xs.dropWhile (· == 0)).isEmpty=true
    · simp only [empty,ite_true]
      by_cases z : x=0
      · simp [z,ih,List.isEmpty_iff.mp empty]
      · simp [z,List.dropWhile_append,empty,List.rdropWhile_singleton]
    · simp only [empty]
      by_cases z : x=0 <;> simp [z,ih,List.dropWhile_append,empty]

def returnedDigits (t : Tuple) : List ℕ :=
  let ds := (lanes 16 t.sig).reverse
  let stored := if t.keep then ds++[t.last] else ds.take (CDigits.lengthIR (digitMask ds))
  stored.dropWhile (· == 0)

private theorem prefix_take (a b : List ℕ) (h : a <+: b) : b.take a.length = a := by
  obtain ⟨c,rfl⟩ := h
  simp

theorem returned_eq (t : Tuple) (hd : t.keep=true → 0<t.last ∧ t.last<10) :
    returnedDigits t = (((lanes 17 (coeff t)).reverse.dropWhile (· == 0)).reverse.dropWhile (· == 0)).reverse := by
  let ds := (lanes 16 t.sig).reverse
  change _ = ((lanes 17 (coeff t)).reverse.dropWhile (· == 0)).rdropWhile (· == 0)
  rw [←trims_commute]
  cases flag : t.keep with
  | true =>
    have bound := hd flag
    simp only [returnedDigits,flag,ite_true,coeff,packed17 _ _ bound.2,List.reverse_cons]
    rw [List.rdropWhile_concat,ite_eq_right (by simpa using bound.1.ne')]
  | false =>
    simp only [returnedDigits,flag,Bool.false_eq_true,ite_false,coeff]
    rw [packed17 _ 0 (by decide),List.reverse_cons,List.rdropWhile_concat,ite_eq_left (by decide)]
    have pref := List.rdropWhile_prefix (· == 0) ds
    rw [actual_end]; congr 1
    exact prefix_take _ _ pref

#print axioms actual_end
#print axioms returned_eq
end MarshalFloat.Target.Current
