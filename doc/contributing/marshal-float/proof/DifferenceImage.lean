import CHeapInduction

namespace MarshalFloat.OldHeap
open Words CQuorem

theorem borrow_word {a b borrow : ℕ} (hb : b < B) :
    let t := step 1 a b 0 borrow
    t.word = (a+B-(b+borrow))%B ∧ t.carry = 0 ∧
      t.borrow = if a<b+borrow then 1 else 0 := by
  simp [step, Nat.div_eq_of_lt hb, Nat.mod_eq_of_lt hb]

private theorem zeros_value (n : ℕ) : CQuorem.value (List.replicate n 0)=0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [List.replicate_succ,CQuorem.value,ih]

private theorem only_zeros {ws : List ℕ} (h : CQuorem.value ws=0) :
    ws = List.replicate ws.length 0 := by
  induction ws with
  | nil => rfl
  | cons a as ih =>
    simp only [CQuorem.value,Nat.add_eq_zero_iff,Nat.mul_eq_zero] at h
    rcases h with ⟨a0,bt⟩
    have b0 : radix≠0 := by decide
    rw [List.length_cons,List.replicate_succ]
    exact congrArg₂ List.cons a0 (ih (bt.resolve_left b0))

/-- Every positive subtraction has a final nonzero word. The LLVM trim loop
    starts at the end of this particular array, with a decreasing cursor. -/
theorem last_nonzero {ws : List ℕ} (h : 0 < CQuorem.value ws) :
    ∃ left w k, ws = left ++ w :: List.replicate k 0 ∧ 0<w := by
  induction ws with
  | nil => exact (Nat.not_lt_zero _ h).elim
  | cons a as ih =>
    by_cases z : CQuorem.value as=0
    · have eq:=only_zeros z
      refine ⟨[],a,as.length,by simpa using congrArg (a::·) eq,?_⟩
      simpa [CQuorem.value,z] using h
    · obtain ⟨l,w,k,e,pos⟩ := ih (by omega)
      exact ⟨a::l,w,k,by simp [e],pos⟩

theorem trim_prefix {left : List ℕ} {w k : ℕ} (pos : 0<w)
    (bounds : Bounded (left ++ w :: List.replicate k 0)) :
    Bounded (left++[w]) ∧ Header (left++[w]) ∧
      CQuorem.value (left++[w]) = CQuorem.value (left++w::List.replicate k 0) := by
  have v : CQuorem.value (left++[w]) = CQuorem.value left+B^left.length*w := by
    simp [append_value,CQuorem.value]
  have lo := Nat.mul_le_mul_left (B^left.length) (show 1≤w by omega)
  rw [Nat.mul_one] at lo
  have p : 0 < B^left.length := by positivity
  refine ⟨?_,⟨fun z => by omega,fun _ => ?_⟩,?_⟩
  · intro a ha
    apply bounds a
    simp only [List.mem_append,List.mem_singleton] at ha
    rcases ha with l | r
    · exact List.mem_append_left _ l
    · subst a; simp
  · simp only [List.length_append,List.length_singleton,Nat.add_sub_cancel,v]
    omega
  · simp [append_value,CQuorem.value,zeros_value]

/-- A signed difference from any two positive magnitudes has a normalized
    output. Equal operands use the separately verified single zero word. -/
theorem positive_difference {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (len : ys.length≤xs.length) (lt : CQuorem.value ys<CQuorem.value xs) :
    let pad := ys ++ List.replicate (xs.length-ys.length) 0
    let raw := (sweep 1 xs pad 0 0).1
    ∃ left w k, raw=left++w::List.replicate k 0 ∧ 0<w ∧
      Bounded (left++[w]) ∧ Header (left++[w]) ∧
        CQuorem.value (left++[w])=CQuorem.value xs-CQuorem.value ys := by
  let pad:=ys ++ List.replicate (xs.length-ys.length) 0
  let raw := (sweep 1 xs pad 0 0).1
  have de : CQuorem.value raw=CQuorem.value xs-CQuorem.value ys := (Heap.padded_difference hx hy len lt).1
  have rp : 0<CQuorem.value raw := by omega
  obtain ⟨left,w,k,eq,pos⟩:=last_nonzero rp
  have pb : Bounded pad := by
    intro a ha
    rcases List.mem_append.mp ha with h|h
    · exact hy a h
    · have ea := List.eq_of_mem_replicate h
      rw [ea]; decide
  have ln : xs.length=pad.length := by simp [pad]; omega
  have good : Bounded raw := (sweep_eq 1 xs pad 0 0 (by decide) ln hx pb).2.1
  obtain ⟨bd,hd,val⟩:=trim_prefix pos (eq ▸ good)
  exact ⟨left,w,k,eq,pos,bd,hd,by rw [val,←eq,de]⟩

private theorem vs_zero {xs : List ℕ} (h : Header xs) :
    compareHeaders xs [0] =
      if CQuorem.value xs=0 ∧ xs.isEmpty then .lt else ord (CQuorem.value xs) 0 := by
  cases xs with
  | nil => rfl
  | cons a as =>
    cases as with
    | nil => simp [compareHeaders,lex,ord,CQuorem.value]
    | cons b bs =>
      have pos : 0<CQuorem.value (a::b::bs) := by
        by_contra! z
        have := h.1 (by omega)
        simp at this
      simp [compareHeaders,ord,Nat.ne_of_gt pos]

/-- Sign and words read at the upper-bound comparison, including unequal
    representations of numerical zero at this exact caller. -/
theorem upper_order {r delta : List ℕ} {s hi : ℕ}
    (hr : Bounded r) (rh : Header r) (dd : Bounded delta) (dh : Header delta)
    (mag : s>hi → CQuorem.value delta=s-hi) (zero : s=hi → delta=[0]) :
    (if s<hi then Ordering.gt else compareHeaders r delta) =
      (if s<hi then .gt else if CQuorem.value r=0 ∧ s=hi ∧ r.isEmpty then .lt
       else ord (CQuorem.value r) (s-hi)) := by
  by_cases neg : s<hi
  · simp [neg]
  by_cases tie : s=hi
  · rw [zero tie]
    simp [tie,vs_zero rh]
  · have gt : s>hi := by omega
    have dpos : 0<CQuorem.value delta := by rw [mag gt]; omega
    simp [neg,tie,cmp_eq hr dd rh dh dpos,mag gt]

#print axioms borrow_word
#print axioms positive_difference
#print axioms upper_order
end MarshalFloat.OldHeap

