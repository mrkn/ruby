import CHeapInduction
import CSchoolbook

namespace MarshalFloat.Heap
open Words CQuorem

/-- A heap row starts at the current column. The C code leaves a zero
    multiplier's entire suffix alone. Other rows replace the window and its
    carry word, preserving all more significant words. -/
def heapRow (xs : List ℕ) (m : ℕ) (mem : List ℕ) : List ℕ :=
  if m = 0 then mem else
  let z := mac m xs (mem.take xs.length) 0
  z.1 ++ [z.2] ++ mem.drop (xs.length+1)

def heapRows (xs : List ℕ) : List ℕ → List ℕ → List ℕ
  | [], mem => mem
  | y::ys, mem =>
    let updated := heapRow xs y mem
    updated.headD 0 :: heapRows xs ys updated.tail

theorem row_window {xs ds : List ℕ} (len : xs.length = ds.length)
    (m : ℕ) (suffix : List ℕ) :
    heapRow xs m (ds ++ 0 :: suffix) = row xs ds m ++ suffix := by
  have take : (ds ++ 0 :: suffix).take xs.length = ds := by simp [len]
  have drop : (ds ++ 0 :: suffix).drop (xs.length+1) = suffix := by simp [len]
  by_cases h : m=0
  · simp [heapRow,row,h]
  · simp [heapRow,row,h,take,drop]

/-- The initially cleared destination has |xs| + |ys| cells. At each row,
    the preceding row has left the next carry slot and all higher cells zero. -/
theorem rows_window {xs ys ds : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (hd : Bounded ds) (len : xs.length = ds.length) :
    heapRows xs ys (ds ++ List.replicate ys.length 0) = rows xs ys ds := by
  induction ys generalizing ds with
  | nil => simp [heapRows,rows]
  | cons y ys ih =>
    obtain ⟨by0,bys⟩ := cons_words.mp hy
    obtain ⟨l,bound,_⟩ := row_exact hx hd len by0
    cases er : row xs ds y with
    | nil => simp [er] at l
    | cons z zs =>
      rw [er] at l bound
      have same : xs.length = zs.length := by simpa using l.symm
      have next := ih bys (cons_words.mp bound).2 same
      simpa [heapRows,rows,List.replicate_succ,row_window len,er] using congrArg (z :: ·) next

theorem heap_product {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys) :
    CQuorem.value (heapRows xs ys (List.replicate (xs.length + ys.length) 0)) =
      CQuorem.value xs * CQuorem.value ys := by
  have h0 : Bounded (List.replicate xs.length 0) := by
    intro a ha
    have : a = 0 := List.eq_of_mem_replicate ha
    subst a; decide
  rw [List.replicate_add, rows_window hx hy h0 (List.length_replicate ..).symm]
  exact product_exact hx hy

#print axioms row_window
#print axioms rows_window
#print axioms heap_product
end MarshalFloat.Heap

