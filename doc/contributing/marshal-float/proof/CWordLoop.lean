import CSelector
import CSchoolbook

namespace MarshalFloat.Words
open CQuorem Gay

private theorem nonempty_of_positive {xs : List ℕ} (h : 0<CQuorem.value xs) : xs≠[] := by
  rintro rfl; exact Nat.not_lt_zero _ h

/-- The top divisor word is 28 bits after Gay's alignment. Consequently even
    ten times a remainder cannot need an extra numerator word. -/
theorem numerator_length {xs ys : List ℕ} (hx : Header xs) (hy : Bounded ys)
    (sp : 0<CQuorem.value ys) (top : ys.getLastD 0<2^28) (v : CQuorem.value xs<10*CQuorem.value ys) :
    xs.length≤ys.length := by
  have pos:=nonempty_of_positive sp
  have yl : 0<ys.length := List.length_pos_iff.mpr pos
  let p:=B^(ys.length-1)
  have hp : 0<p := by dsimp only [p]; positivity
  have d : CQuorem.value ys/p=ys.getLastD 0 := top_div hy pos
  have ub : CQuorem.value ys<2^28*p := (Nat.div_lt_iff_lt_mul hp).mp (d ▸ top)
  by_contra! long
  have xv : 0<CQuorem.value xs := by by_contra! z; have := hx.1 (by omega); omega
  have xlo:=hx.2 xv
  have pow:=Nat.pow_le_pow_right (by decide : 0<B) (show ys.length≤xs.length-1 by omega)
  have eq : B^ys.length=B*p := by dsimp only [p]; rw [←pow_succ']; congr 1; omega
  rw [eq] at pow
  have lo:=pow.trans xlo
  change 4294967296*p≤CQuorem.value xs at lo
  change CQuorem.value ys<268435456*p at ub
  omega

/-- multadd with positive multiplier never loses a significant top word; an
    appended carry is itself a positive new high word. -/
theorem times_ten_rep {xs : List ℕ} (hx : Bounded xs) (hd : Header xs) (pos : 0<CQuorem.value xs) :
    Bounded (mulAdd xs 10 0) ∧ Header (mulAdd xs 10 0) ∧ CQuorem.value (mulAdd xs 10 0)=10*CQuorem.value xs := by
  let r:=mac 10 xs (List.replicate xs.length 0) 0
  have zw : Bounded (List.replicate xs.length 0) := by
    intro a h; have e:=List.eq_of_mem_replicate h; subst a; decide
  obtain ⟨l,words,carry,_⟩:=mac_correct 10 (by decide : 10<B) (by decide : 0<B) hx zw (List.length_replicate ..).symm
  have v:=mulAdd_exact (m:=10) (c:=0) hx (by decide) (by decide)
  rw [Nat.add_zero] at v
  change CQuorem.value (finishCarry r.1 r.2)=10*CQuorem.value xs at v
  change Bounded (finishCarry r.1 r.2) ∧ Header (finishCarry r.1 r.2) ∧ _
  refine ⟨?_,⟨fun z => by omega,fun _ => ?_⟩,v⟩
  · unfold finishCarry; split
    next => exact words
    next =>
      intro a ha
      rcases List.mem_append.mp ha with h|h
      · exact words a h
      · have e : a=r.2 := by simpa using h
        rw [e]; exact carry
  · have len : r.1.length=xs.length := l
    change B^((finishCarry r.1 r.2).length-1)≤_
    by_cases zero : r.2=0
    · simp only [finishCarry,zero,ite_true,len] at ⊢ v
      have old:=hd.2 pos; omega
    · rw [finish_correct]
      simp only [finishCarry,zero,ite_false,List.length_append,List.length_singleton,Nat.add_sub_cancel]
      have low:=Nat.mul_le_mul_left (B^r.1.length) (show 1≤r.2 by omega)
      simp only [Nat.mul_one] at low; omega

/-- Execute one word-array digit iteration; the zero-empty flag comes from
    the actual remainder header. -/
def chooseWords (b s : List ℕ) (lo hi : ℕ) (even : Bool) :=
  let z:=quoremExec b s
  (z.1,z.2,sourceSelect (CQuorem.value z.2) (CQuorem.value s) lo hi z.1 even (decide z.2.isEmpty))

theorem iteration_exact (b s : List ℕ) (lo hi prev f : ℕ) (even : Bool)
    (bx : Bounded b) (sx : Bounded s) (bh : Header b) (sh : Header s)
    (sp : 0<CQuorem.value s) (st : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28)
    (hl : 0<lo) (less : CQuorem.value b<10*CQuorem.value s)
    (center : (10*prev)*CQuorem.value s+CQuorem.value b=2*f*hi) :
    let z:=chooseWords b s lo hi even
    let q:=CQuorem.value b/CQuorem.value s
    let r:=CQuorem.value b%CQuorem.value s
    z.1=q ∧ CQuorem.value z.2.1=r ∧ Bounded z.2.1 ∧ Header z.2.1 ∧
      z.2.2=select r (CQuorem.value s) lo hi ((10*prev+q)%10) even := by
  have h:=quorem_exact bx sx bh sh sp (numerator_length bh sx sp st.2 less) st.1 less
  let q:=CQuorem.value b/CQuorem.value s
  let r:=CQuorem.value b%CQuorem.value s
  have qr : q<10 := (Nat.div_lt_iff_lt_mul sp).mpr less
  have rem : q*CQuorem.value s+r=CQuorem.value b := Nat.div_add_mod' _ _
  have cc : (10*prev+q)*CQuorem.value s+r=2*f*hi := by rw [Nat.add_mul,Nat.add_assoc,rem,center]
  have digit : (10*prev+q)%10=q := by omega
  refine ⟨h.1,h.2.1,h.2.2.1,h.2.2.2,?_⟩
  change sourceSelect _ _ _ _ _ _ _ = _
  rw [h.1,h.2.1]
  have sel:=same_choice (p:=10*prev+q) (f:=f) even (decide (quoremExec b s).2.isEmpty) (Nat.mod_lt _ sp) hl cc
  change sourceSelect r (CQuorem.value s) lo hi q even _=select r (CQuorem.value s) lo hi ((10*prev+q)%10) even
  rw [digit]
  simpa only [digit] using sel

#print axioms iteration_exact
#print axioms times_ten_rep
end MarshalFloat.Words
