import CBigOps
import CQuoremAll
import CArrayRun

namespace MarshalFloat.Heap

/-- Prefix states used at C loop cutpoints are uniquely determined at every
    natural index by the initializer and the actual one-step transition. -/
def trace (step : Nat → α → α) (init : α) : Nat → α
  | 0 => init
  | i+1 => step i (trace step init i)

theorem trace_unique (step : Nat → α → α) (init : α) (x : Nat → α)
    (atZero : x 0 = init) (atSucc : ∀ i, x (i+1) = step i (x i)) :
    ∀ i, x i = trace step init i := by
  intro i
  induction i with
  | zero => exact atZero
  | succ i ih => rw [atSucc, trace, ih]

theorem cutpoint (step : Nat → α → α) (init : α) (P : Nat → α → Prop)
    (n : Nat) (base : P 0 init)
    (advance : ∀ i v, i < n → P i v → P (i+1) (step i v)) :
    ∀ i, i ≤ n → P i (trace step init i) := by
  intro i
  induction i with
  | zero => exact fun _ => base
  | succ i ih =>
    intro h
    exact advance i _ (by omega) (ih (by omega))

/-- For every finite array and every predicate, an empty result or the last
    hitting index exists. Used for reverse compares and removal of high zeros. -/
theorem last_hit (n : Nat) (p : Nat → Prop) :
    (∀ j < n, ¬p j) ∨ ∃ d < n, p d ∧ ∀ j, d < j → j < n → ¬p j := by
  classical
  induction n with
  | zero => left; omega
  | succ n ih =>
    by_cases h : p n
    · exact Or.inr ⟨n, by omega, h, by intros; omega⟩
    · rcases ih with all | ⟨d,lt,hit,after⟩
      · left; intro j hj; rcases Nat.lt_or_eq_of_le (by omega : j≤n) with l | r
        · exact all j l
        · simpa [r] using h
      · right; refine ⟨d, by omega, hit, ?_⟩
        intro j lo hi
        rcases Nat.lt_or_eq_of_le (by omega : j≤n) with l | r
        · exact after j lo l
        · simpa [r] using h

open Words CQuorem

/-- A larger positive magnitude minus a shorter magnitude uses zero words
    for the missing upper subtrahend. Its raw subtraction array contains
    a nonzero word, so the unguarded final backwards trim in diff stops. -/
theorem padded_difference {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (len : ys.length ≤ xs.length) (gt : value ys < value xs) :
    let pad := ys ++ List.replicate (xs.length - ys.length) 0
    let raw := (sweep 1 xs pad 0 0).1
    value raw = value xs - value ys ∧ ∃ w ∈ raw, w ≠ 0 := by
  let zs := List.replicate (xs.length - ys.length) 0
  have w0 (n : ℕ) : value (List.replicate n 0)=0 := by
    induction n with
    | zero => rfl
    | succ n ih => simp [List.replicate_succ, CQuorem.value, ih]
  have zb : Bounded zs := by
    intro a ha
    have e : a=0 := List.eq_of_mem_replicate ha
    subst a; decide
  have pb : Bounded (ys++zs) := by
    intro a ha
    rcases List.mem_append.mp ha with l | r
    · exact hy a l
    · exact zb a r
  have pl : xs.length=(ys++zs).length := by simp [zs]; omega
  have pv : value (ys++zs)=value ys := by simp [append_value,zs,w0]
  obtain ⟨_,_,eq⟩ := sweep_exact 1 pl hx pb (by rw [pv,one_mul]; omega)
  rw [pv,one_mul] at eq
  refine ⟨eq, ?_⟩
  by_contra! no
  have zero_words (ws : List ℕ) (all : ∀ a ∈ ws, a=0) : value ws=0 := by
    induction ws with
    | nil => rfl
    | cons a as ih => simp [CQuorem.value,all a (by simp),ih (by intro x h; exact all x (by simp [h]))]
  have hz : CQuorem.value (sweep 1 xs (ys ++ zs) 0 0).1 = 0 := zero_words _ no
  omega

#print axioms trace_unique
#print axioms cutpoint
#print axioms last_hit
#print axioms padded_difference
end MarshalFloat.Heap

