import CBigOps

namespace MarshalFloat.Words
open CQuorem

/-- At each parent iteration the destination window has exactly as many words
    as the multiplicand. The next word was initialized to zero and has not
    been touched by a preceding row. A zero multiplier skips the row. -/
def row (xs ds : List ℕ) (m : ℕ) :=
  if m=0 then ds++[0] else
  let r:=mac m xs ds 0
  r.1++[r.2]

theorem row_exact {xs ds : List ℕ} (hx : Bounded xs) (hd : Bounded ds) (len : xs.length=ds.length)
    {m : ℕ} (hm : m<B) : let out:=row xs ds m
    out.length=xs.length+1 ∧ Bounded out ∧ CQuorem.value out=m*CQuorem.value xs+CQuorem.value ds := by
  unfold row
  by_cases zero : m=0
  · subst m; simp only [ite_true,List.length_append,List.length_singleton,append_value,CQuorem.value,
      Nat.mul_zero,Nat.add_zero,Nat.zero_mul,Nat.zero_add]
    refine ⟨by omega,?_,True.intro⟩
    intro a h; rcases List.mem_append.mp h with left|right
    · exact hd a left
    · have e : a=0 := by simpa using right
      rw [e]; decide
  · simp only [zero,ite_false]
    obtain ⟨l,w,c,h⟩:=mac_correct m hm (by decide : 0<B) hx hd len
    refine ⟨by simp [l],?_,?_⟩
    · intro a ha; rcases List.mem_append.mp ha with left|right
      · exact w a left
      · have e : a=(mac m xs ds 0).2 := by simpa using right
        exact e ▸ c
    · simpa only [append_value,CQuorem.value,Nat.mul_zero,Nat.add_zero,l] using h

def rows (xs : List ℕ) : List ℕ → List ℕ → List ℕ
  | [],ds => ds
  | b::bs,ds =>
    let out:=row xs ds b
    out.headD 0 :: rows xs bs out.tail

theorem rows_exact {xs ys ds : List ℕ} (hx : Bounded xs) (hy : Bounded ys) (hd : Bounded ds)
    (len : xs.length=ds.length) :
    CQuorem.value (rows xs ys ds)=CQuorem.value ys*CQuorem.value xs+CQuorem.value ds := by
  induction ys generalizing ds with
  | nil => simp [rows,CQuorem.value]
  | cons a as ih =>
    obtain ⟨aw,hy⟩:=cons_words.mp hy
    have h:=row_exact hx hd len aw
    cases eq : row xs ds a with
    | nil => simp [eq] at h
    | cons b bs =>
      rw [eq] at h
      obtain ⟨l,w,v⟩:=h
      have t:=ih hy (cons_words.mp w).2 (by simpa only [List.length_cons,Nat.add_right_cancel_iff] using l.symm)
      rw [rows,eq]
      change b+B*CQuorem.value (rows xs as bs)=(a+B*CQuorem.value as)*CQuorem.value xs+CQuorem.value ds
      change b+B*CQuorem.value bs=a*CQuorem.value xs+CQuorem.value ds at v
      rw [t]
      calc
        _ = (b+B*CQuorem.value bs)+B*CQuorem.value as*CQuorem.value xs := by ring
        _ = _ := by rw [v]; ring

def schoolbook (xs ys : List ℕ) := rows xs ys (List.replicate xs.length 0)

theorem product_exact {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys) :
    CQuorem.value (schoolbook xs ys)=CQuorem.value xs*CQuorem.value ys := by
  have zero (n : ℕ) : CQuorem.value (List.replicate n 0)=0 := by
    induction n with | zero => rfl | succ n ih => simp [List.replicate_succ,CQuorem.value,ih]
  have b : Bounded (List.replicate xs.length 0) := by
    intro x h; have e:=List.eq_of_mem_replicate h; subst x; decide
  rw [schoolbook,rows_exact hx hy b (List.length_replicate ..).symm,zero,Nat.add_zero,Nat.mul_comm]

#print axioms product_exact
end MarshalFloat.Words
