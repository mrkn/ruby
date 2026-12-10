import CHeapInduction

namespace MarshalFloat.OldHeap
open CQuorem Words

/-- The two-word intermediate in the shift body was checked at the LLVM
    cutpoint. Its stored low word and outgoing high word drive this fold. -/
def shiftLoop (m : ℕ) : List ℕ → ℕ → List ℕ × ℕ
  | [], incoming => ([], incoming)
  | w::ws, incoming =>
    let total := w*m+incoming
    let rest := shiftLoop m ws (total/B)
    (total%B :: rest.1, rest.2)

theorem shift_loop_mac (xs : List ℕ) (m carry : ℕ) :
    shiftLoop m xs carry = mac m xs (List.replicate xs.length 0) carry := by
  induction xs generalizing carry with
  | nil => rfl
  | cons a as ih => simp [shiftLoop, List.replicate_succ, mac, ih]

private theorem copy_words {xs : List ℕ} (h : Bounded xs) :
    shiftLoop 1 xs 0 = (xs,0) := by
  induction xs with
  | nil => rfl
  | cons a as ih =>
    obtain ⟨ha,hs⟩ := cons_words.mp h
    simp [shiftLoop, Nat.div_eq_of_lt ha, Nat.mod_eq_of_lt ha, ih hs]

theorem zero_header {xs : List ℕ} (h : Header xs) :
    (xs.headD 0 = 0 ∧ xs.length ≤ 1) ↔ CQuorem.value xs = 0 := by
  cases xs with
  | nil => simp [CQuorem.value]
  | cons a xs =>
    cases xs with
    | nil => simp [CQuorem.value]
    | cons b ys =>
      have nz : CQuorem.value (a::b::ys) ≠ 0 := by
        intro z
        have := h.1 z
        simp at this
      simp [nz]

def shifted (xs : List ℕ) (bits : ℕ) : List ℕ :=
  if xs.headD 0 = 0 ∧ xs.length ≤ 1 then xs else
  let r := bits % 32
  List.replicate (bits/32) 0 ++
    if r = 0 then xs else
    let loop := shiftLoop (2^r) xs 0
    finishCarry loop.1 loop.2

private theorem mul_header {xs : List ℕ} {m : ℕ}
    (hx : Bounded xs) (hd : Header xs) (pos : 0<CQuorem.value xs) (hm : 0<m) (hmB : m<B) :
    Bounded (mulAdd xs m 0) ∧ Header (mulAdd xs m 0) := by
  let acc := mac m xs (List.replicate xs.length 0) 0
  have zw : Bounded (List.replicate xs.length 0) := by
    intro a ha
    have eq : a=0 := List.eq_of_mem_replicate ha
    simp [eq]
  obtain ⟨len,words,carry,_⟩ := mac_correct m hmB (by decide : 0<B) hx zw (List.length_replicate ..).symm
  have eq : CQuorem.value (finishCarry acc.1 acc.2) = m*CQuorem.value xs := by
    simpa [mulAdd,acc] using mulAdd_exact (c:=0) hx hmB (by decide)
  have prodpos := Nat.mul_pos hm pos
  change Bounded (finishCarry acc.1 acc.2) ∧ Header (finishCarry acc.1 acc.2)
  refine ⟨?_,⟨fun h => by omega, fun _ => ?_⟩⟩
  · unfold finishCarry
    split
    · exact words
    · intro a ha
      rcases List.mem_append.mp ha with h|h
      · exact words a h
      · have ea : a=acc.2 := by simpa using h
        rw [ea]; exact carry
  · have ln : acc.1.length=xs.length := len
    by_cases z : acc.2=0
    · simp only [finishCarry,z,ite_true,ln] at ⊢ eq
      have old:=hd.2 pos
      have bigger := Nat.le_mul_of_pos_left (CQuorem.value xs) hm
      omega
    · rw [finish_correct]
      simp only [finishCarry,z,ite_false,List.length_append,List.length_singleton,Nat.add_sub_cancel]
      have low := Nat.mul_le_mul_left (B^acc.1.length) (show 1≤acc.2 by omega)
      rw [Nat.mul_one] at low
      omega

private theorem zero_prefix {xs : List ℕ} (h : Header xs) (pos : 0 < CQuorem.value xs) (k : ℕ) :
    Header (List.replicate k 0 ++ xs) := by
  induction k with
  | zero => simpa
  | succ k ih =>
    let ys := List.replicate k 0 ++ xs
    have yspos : 0 < CQuorem.value ys := by
      have zp (n : ℕ) : CQuorem.value (List.replicate n 0) = 0 := by
        induction n with
        | zero => rfl
        | succ n hn => simp [List.replicate_succ,CQuorem.value,hn]
      simp [ys, append_value, zp, pos]
    have nz : ys ≠ [] := by
      intro e
      rw [e] at yspos
      exact (Nat.not_lt_zero 0) yspos
    have nonempty := List.length_pos_iff.mpr nz
    have high := ih.2 yspos
    rw [List.replicate_succ,List.cons_append]
    change Header (0::ys)
    refine ⟨fun z => by simp [CQuorem.value] at z; omega, fun _ => ?_⟩
    change B^(ys.length+1-1) ≤ 0+B*CQuorem.value ys
    rw [Nat.add_sub_cancel,Nat.zero_add,show ys.length=ys.length-1+1 by omega,pow_succ']
    simpa only [Nat.sub_add_cancel nonempty] using Nat.mul_le_mul_left B high

theorem shift_return {xs : List ℕ} (hx : Bounded xs) (hd : Header xs) (bits : ℕ) :
    Bounded (shifted xs bits) ∧ Header (shifted xs bits) ∧
      CQuorem.value (shifted xs bits) = 2^bits*CQuorem.value xs := by
  by_cases z : CQuorem.value xs=0
  · rw [shifted,ite_eq_left ((zero_header hd).mpr z)]
    exact ⟨hx,hd,by rw [z,Nat.mul_zero]⟩
  have pos : 0<CQuorem.value xs := Nat.pos_of_ne_zero z
  let m:=2^(bits%32)
  have hm : 0<m := by dsimp [m]; positivity
  have hmB : m<B := Nat.pow_lt_pow_right (by decide : 1<2) (Nat.mod_lt _ (by decide : 0<32))
  have identical : shifted xs bits=shiftWords xs bits := by
    simp only [shifted,zero_header hd,z,ite_false,shiftWords]
    by_cases h : bits%32=0
    · have unit := shift_loop_mac xs 1 0
      rw [copy_words hx] at unit
      simp [h,mulAdd,←unit,finishCarry]
    · simp [h,shift_loop_mac,mulAdd]
  rw [identical]
  obtain ⟨b,h⟩ := mul_header hx hd pos hm hmB
  have mv : 0 < CQuorem.value (mulAdd xs m 0) := by
    rw [mulAdd_exact hx hmB (by decide),Nat.add_zero]
    exact Nat.mul_pos hm pos
  refine ⟨?_,zero_prefix h mv _,shift_exact hx bits⟩
  intro a ha
  rcases List.mem_append.mp ha with l|r
  · have e : a=0 := List.eq_of_mem_replicate l
    rw [e]; decide
  · exact b a r

#print axioms shift_loop_mac
#print axioms zero_header
#print axioms shift_return
end MarshalFloat.OldHeap

