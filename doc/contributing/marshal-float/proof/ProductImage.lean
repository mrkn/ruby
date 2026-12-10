import DifferenceImage
import CHeapRows

namespace MarshalFloat.OldHeap
open Words CQuorem Heap

private theorem rows_bounded {xs ys ds : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (hd : Bounded ds) (len : xs.length=ds.length) : Bounded (rows xs ys ds) := by
  induction ys generalizing ds with
  | nil => exact hd
  | cons a as ih =>
    obtain ⟨ha,ht⟩:=cons_words.mp hy
    obtain ⟨ln,bd,_⟩:=row_exact hx hd len ha
    cases eq : row xs ds a with
    | nil => simp [eq] at ln
    | cons b bs =>
      rw [eq] at bd ln
      have next := ih ht (cons_words.mp bd).2 (by simpa using ln.symm)
      simpa [rows,eq] using cons_words.mpr ⟨(cons_words.mp bd).1,next⟩

/-- Each nonzero LLVM row is a bounded MAC window plus a fresh carry slot.
    Empty multiplier rows preserve the whole window. After the last row
    keep through the highest nonzero word, as the binary does. -/
theorem product_return {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (px : 0<CQuorem.value xs) (py : 0<CQuorem.value ys) :
    let raw := heapRows xs ys (List.replicate (xs.length+ys.length) 0)
    ∃ left w k, raw=left++w::List.replicate k 0 ∧ 0<w ∧
      Bounded (left++[w]) ∧ Header (left++[w]) ∧
        CQuorem.value (left++[w])=CQuorem.value xs*CQuorem.value ys := by
  let raw:=heapRows xs ys (List.replicate (xs.length+ys.length) 0)
  have v : CQuorem.value raw=CQuorem.value xs*CQuorem.value ys := heap_product hx hy
  have pos : 0<CQuorem.value raw := v ▸ Nat.mul_pos px py
  have w0 : Bounded (List.replicate xs.length 0) := by
    intro a h
    rw [List.eq_of_mem_replicate h]
    decide
  have bd : Bounded raw := by
    dsimp [raw]
    rw [List.replicate_add,rows_window hx hy w0 (List.length_replicate ..).symm]
    exact rows_bounded hx hy w0 (List.length_replicate ..).symm
  obtain ⟨l,w,k,e,z⟩:=last_nonzero pos
  obtain ⟨bw,hd,out⟩:=trim_prefix z (e ▸ bd)
  exact ⟨l,w,k,e,z,bw,hd,by rw [out,←e,v]⟩

#print axioms product_return
end MarshalFloat.OldHeap

