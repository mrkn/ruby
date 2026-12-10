import CWords

namespace MarshalFloat.Words
open CQuorem

def subtract (q : ℕ) (xs ys : List ℕ) := trim (sweep q xs ys 0 0).1

theorem subtract_exact (q : ℕ) {xs ys : List ℕ} (lh : xs.length=ys.length) (hx : Bounded xs)
    (hy : Bounded ys) (lo : q*value ys≤value xs) :
    let r:=subtract q xs ys
    value r=value xs-q*value ys ∧ Bounded r ∧ Header r ∧ r.length≤xs.length := by
  obtain ⟨l,w,e⟩:=sweep_exact q lh hx hy lo
  obtain ⟨v,w',l',h'⟩:=trim_ok w
  exact ⟨v.trans e,w',h',l'.trans l.le⟩

def quoremExec (xs ys : List ℕ) : ℕ × List ℕ :=
  if xs.length<ys.length then (0,xs) else
  let q:=xs.getLastD 0/(ys.getLastD 0+1)
  let r:=if q=0 then xs else subtract q xs ys
  if compareHeaders r ys = .lt then (q,r) else (q+1,subtract 1 r ys)

private theorem shorter {xs ys : List ℕ} (hx : Bounded xs) (cy : Header ys) (pos : 0<value ys)
    (h : xs.length<ys.length) : value xs<value ys :=
  (value_lt hx).trans_le ((Nat.pow_le_pow_right (by decide : 0<B)
    (show xs.length≤ys.length-1 by omega)).trans (cy.2 pos))

/-- Both conditional subtraction loops, their high-word trims and the optional
    one-unit correction. The number of little-endian words is arbitrary. -/
theorem quorem_exact {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (cx : Header xs) (cy : Header ys) (pos : 0<value ys) (lh : xs.length≤ys.length)
    (top : 10≤ys.getLastD 0) (single : value xs<10*value ys) :
    let z:=quoremExec xs ys
    z.1=value xs/value ys ∧ value z.2=value xs%value ys ∧ Bounded z.2 ∧ Header z.2 := by
  by_cases lt : xs.length<ys.length
  · have h:=shorter hx cy pos lt
    simp only [quoremExec,lt,ite_true]
    exact ⟨(Nat.div_eq_of_lt h).symm,(Nat.mod_eq_of_lt h).symm,hx,cx⟩
  have len : xs.length=ys.length := by omega
  have ny : ys≠[] := by rintro rfl; simp at top
  have nx : xs≠[] := by rintro rfl; have := List.length_eq_zero_iff.mp (show ys.length=0 by simpa using len.symm); contradiction
  let p:=B^(ys.length-1)
  have hp : 0<p := by dsimp only [p]; positivity
  have ty : value ys/p=ys.getLastD 0 := top_div hy ny
  have tx : value xs/p=xs.getLastD 0 := by dsimp only [p]; rw [←len]; exact top_div hx nx
  let q:=xs.getLastD 0/(ys.getLastD 0+1)
  let r:=if q=0 then xs else subtract q xs ys
  have ht : 10≤value ys/p := by rw [ty]; exact top
  have win:=quotient_window (value xs) (value ys) p hp single ht
  have cor:=corrected (value xs) (value ys) p hp single ht
  dsimp only at win cor
  rw [tx,ty] at win cor
  change q*value ys≤value xs ∧ _ at win
  have rr : value r=value xs-q*value ys ∧ Bounded r ∧ Header r ∧ r.length≤xs.length := by
    dsimp only [r]; split
    next h => exact ⟨by rw [h,Nat.zero_mul,Nat.sub_zero],hx,cx,le_rfl⟩
    next => exact subtract_exact q len hx hy win.1
  have comp:=cmp_eq rr.2.1 hy rr.2.2.1 cy pos
  change (if value ys≤value xs-q*value ys then (q+1,value xs-q*value ys-value ys) else
      (q,value xs-q*value ys))=(value xs/value ys,value xs%value ys) at cor
  rw [←rr.1] at cor
  simp only [quoremExec,lt,ite_false]
  let z : ℕ × List ℕ := if compareHeaders r ys = .lt then (q,r) else (q+1,subtract 1 r ys)
  change z.1=value xs/value ys ∧ value z.2=value xs%value ys ∧ Bounded z.2 ∧ Header z.2
  by_cases h : value r<value ys
  · rw [ite_eq_right (by omega : ¬value ys≤value r)] at cor
    have hl : compareHeaders r ys=.lt := by rw [comp]; simp [ord,h]
    simp only [z,hl,ite_true]
    exact ⟨congrArg Prod.fst cor,congrArg Prod.snd cor,rr.2.1,rr.2.2.1⟩
  · have le : value ys≤value r := by omega
    rw [ite_eq_left le] at cor
    have nl : compareHeaders r ys≠.lt := by rw [comp]; simp only [ord,h,ite_false]; split <;> decide
    have l : r.length=ys.length := by
      have bound:=rr.2.2.2
      by_contra ne
      exact h (shorter rr.2.1 cy pos (by omega))
    have sub:=subtract_exact 1 l rr.2.1 hy (by simpa only [Nat.one_mul] using le)
    simp only [Nat.one_mul] at sub
    simp only [z,nl,ite_false]
    exact ⟨congrArg Prod.fst cor,sub.1.trans (congrArg Prod.snd cor),sub.2.1,sub.2.2.1⟩

#print axioms quorem_exact
end MarshalFloat.Words
