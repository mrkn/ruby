import CQuoremAll
namespace MarshalFloat.Words
open CQuorem

/-- A schoolbook row of mult. multadd and the residual bit part of lshift
    are the same recurrence with an all-zero destination. -/
def mac (m : ℕ) : List ℕ → List ℕ → ℕ → List ℕ × ℕ
  | a::as,d::ds,c =>
    let t:=a*m+d+c
    let rest:=mac m as ds (t/B)
    (t%B::rest.1,rest.2)
  | _,_,c => ([],c)

/-- Two arbitrary 32-bit words multiplied, plus an existing word and a carry,
    fit the unsigned 64-bit accumulator of mult. -/
theorem mac_fits {a b c d : ℕ} (ha : a<B) (hb : b<B) (hc : c<B) (hd : d<B) :
    a*b+d+c<B*B := by
  have l:=Nat.mul_le_mul (show a≤B-1 by omega) (show b≤B-1 by omega)
  dsimp only [B,radix] at *; omega

theorem mac_correct (m : ℕ) {xs ds : List ℕ} {c : ℕ} (hm : m<B) (hc : c<B)
    (hx : Bounded xs) (hd : Bounded ds) (lh : xs.length=ds.length) :
    let r:=mac m xs ds c
    r.1.length=xs.length ∧ Bounded r.1 ∧ r.2<B ∧ CQuorem.value r.1+B^xs.length*r.2=m*CQuorem.value xs+CQuorem.value ds+c := by
  induction xs generalizing ds c with
  | nil => cases ds <;> simp_all [mac,Bounded,CQuorem.value]
  | cons a as ih =>
    cases ds with
    | nil => simp at lh
    | cons d ds =>
      obtain ⟨ha,hx⟩:=cons_words.mp hx
      obtain ⟨dd,hd⟩:=cons_words.mp hd
      let t:=a*m+d+c
      let r:=mac m as ds (t/B)
      have fit:=mac_fits ha hm hc dd
      have cb : t/B<B := (Nat.div_lt_iff_lt_mul (by decide)).mpr fit
      obtain ⟨len,words,carr,ind⟩:=ih cb hx hd (by simpa only [List.length_cons,Nat.add_right_cancel_iff] using lh)
      have h:=Nat.mod_add_div t B
      refine ⟨by simpa only [mac,List.length_cons,Nat.add_right_cancel_iff] using len,
        cons_words.mpr ⟨Nat.mod_lt _ (by decide),words⟩,carr,?_⟩
      change CQuorem.value (t%B::r.1)+B^(as.length+1)*r.2 = m*CQuorem.value (a::as)+CQuorem.value (d::ds)+c
      change CQuorem.value r.1+B^as.length*r.2=m*CQuorem.value as+CQuorem.value ds+t/B at ind
      simp only [CQuorem.value,pow_succ]
      calc
        _ = t%B+B*(CQuorem.value r.1+B^as.length*r.2) := by ring
        _ = (t%B+B*(t/B))+B*(m*CQuorem.value as+CQuorem.value ds) := by rw [ind]; ring
        _ = _ := by rw [h]; dsimp only [t]; ring

theorem append_value (xs ys : List ℕ) : CQuorem.value (xs++ys)=CQuorem.value xs+B^xs.length*CQuorem.value ys := by
  induction xs with
  | nil => simp [CQuorem.value]
  | cons a xs ih => simp only [List.cons_append,List.length_cons,CQuorem.value,pow_succ,ih]; ring

private theorem zeros (n : ℕ) : CQuorem.value (List.replicate n 0)=0 ∧ Bounded (List.replicate n 0) := by
  induction n with
  | zero => simp [CQuorem.value,Bounded]
  | succ n ih => rw [List.replicate_succ]; exact ⟨by simp [CQuorem.value,ih.1],cons_words.mpr ⟨by decide,ih.2⟩⟩

def finishCarry (xs : List ℕ) (c : ℕ) := if c=0 then xs else xs++[c]

theorem finish_correct (xs : List ℕ) (c : ℕ) :
    CQuorem.value (finishCarry xs c)=CQuorem.value xs+B^xs.length*c := by
  unfold finishCarry; split <;> simp_all [append_value,CQuorem.value]

def mulAdd (xs : List ℕ) (m c : ℕ) :=
  let r:=mac m xs (List.replicate xs.length 0) c
  finishCarry r.1 r.2

theorem mulAdd_exact {xs : List ℕ} {m c : ℕ} (hx : Bounded xs) (hm : m<B) (hc : c<B) :
    CQuorem.value (mulAdd xs m c)=m*CQuorem.value xs+c := by
  have z:=zeros xs.length
  obtain ⟨l,_,_,v⟩:=mac_correct m hm hc hx z.2 (List.length_replicate ..).symm
  change CQuorem.value (finishCarry _ _)=_
  rw [finish_correct,l,v,z.1,Nat.add_zero]

def shiftWords (xs : List ℕ) (k : ℕ) := List.replicate (k/32) 0 ++ mulAdd xs (2^(k%32)) 0

theorem shift_exact {xs : List ℕ} (hx : Bounded xs) (k : ℕ) :
    CQuorem.value (shiftWords xs k)=2^k*CQuorem.value xs := by
  have lt : (2:ℕ)^(k%32)<B := Nat.pow_lt_pow_right (by decide : 1<2) (Nat.mod_lt _ (by decide : 0<32))
  rw [shiftWords,append_value,(zeros _).1,List.length_replicate,mulAdd_exact hx lt (by decide)]
  simp only [Nat.zero_add,Nat.add_zero,←Nat.mul_assoc]
  change (2^32)^(k/32)*2^(k%32)*CQuorem.value xs=_
  rw [←pow_mul,←pow_add, Nat.add_comm (32*(k/32)),Nat.mod_add_div]

/-- A diff row after the subtrahend's last active word uses zero in the
    radix equation. Padding by high zeroes captures both loops of diff. -/
theorem diff_exact {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (l : ys.length≤xs.length) (le : CQuorem.value ys≤CQuorem.value xs) :
    let ds:=ys++List.replicate (xs.length-ys.length) 0
    CQuorem.value (subtract 1 xs ds)=CQuorem.value xs-CQuorem.value ys := by
  let pad:=List.replicate (xs.length-ys.length) 0
  have pv:=zeros (xs.length-ys.length)
  have dh : Bounded (ys++pad) := by
    intro x h; rcases List.mem_append.mp h with h|h; exact hy x h; exact pv.2 x h
  have dv : CQuorem.value (ys++pad)=CQuorem.value ys := by rw [append_value,pv.1]; simp
  have lh : xs.length=(ys++pad).length := by simp only [List.length_append,pad,List.length_replicate]; omega
  have hh:=subtract_exact 1 lh hx dh (by rwa [Nat.one_mul,dv])
  simpa only [Nat.one_mul,dv] using hh.1

#print axioms mac_correct
#print axioms shift_exact
#print axioms diff_exact
end MarshalFloat.Words
