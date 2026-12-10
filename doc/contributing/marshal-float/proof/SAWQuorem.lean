import CQuoremAll

namespace MarshalFloat.SAW
open Words CQuorem

/-- The 64-bit word update in the Cryptol contract for the production bitcode. -/
def step64 (x y q : BitVec 32) (carry borrow : BitVec 64) :=
  let t := y.setWidth 64 * q.setWidth 64 + carry
  let low := (t.setWidth 32).setWidth 64
  let raw := x.setWidth 64 - (borrow + low)
  (raw.setWidth 32, t >>> 32, (raw >>> 32) &&& 1)

private theorem sub_lanes (x lo : BitVec 32) (k : BitVec 64) (hk : k ≤ 1) :
    let d := x.setWidth 64 - (k + lo.setWidth 64)
    ((d >>> 32) &&& 1) = (if x.setWidth 64 < k + lo.setWidth 64 then 1 else 0) := by
  have hx := x.isLt
  have hl := lo.isLt
  change k.toNat ≤ 1 at hk
  have ext (v : BitVec 32) : (v.setWidth 64).toNat=v.toNat :=
    (BitVec.toNat_setWidth ..).trans (Nat.mod_eq_of_lt (BitVec.toNat_lt_twoPow_of_le (by decide : 32≤64)))
  have sm : (k+lo.setWidth 64).toNat=k.toNat+lo.toNat := by
    rw [BitVec.toNat_add,ext,Nat.mod_eq_of_lt];omega
  apply BitVec.eq_of_toNat_eq
  rw [BitVec.toNat_and,BitVec.toNat_ushiftRight,Nat.shiftRight_eq_div_pow,BitVec.toNat_sub,sm,ext]
  change (((2^64-(k.toNat+lo.toNat)+x.toNat)%2^64/2^32) &&& 1) = _
  rw [Nat.and_one_is_mod]
  split
  next h =>
    change (x.setWidth 64).toNat < (k+lo.setWidth 64).toNat at h
    rw [ext,sm] at h
    change _ = 1;omega
  next h =>
    change ¬(x.setWidth 64).toNat < (k+lo.setWidth 64).toNat at h
    rw [ext,sm] at h
    change _ = 0;omega

theorem step64_exact (x y q : BitVec 32) (carry borrow : BitVec 64)
    (hc : carry.toNat < B) (hk : borrow.toNat ≤ 1) :
    let z := step64 x y q carry borrow
    let s := step q.toNat x.toNat y.toNat carry.toNat borrow.toNat
    z.1.toNat=s.word ∧ z.2.1.toNat=s.carry ∧ z.2.2.toNat=s.borrow := by
  let t := y.setWidth 64 * q.setWidth 64 + carry
  let lo := t.setWidth 32
  have hx := x.isLt
  have hy := y.isLt
  have hq := q.isLt
  have hlo := lo.isLt
  dsimp [B,radix] at hc
  have hm := Nat.mul_le_mul (show y.toNat ≤ 4294967295 by omega) (show q.toNat ≤ 4294967295 by omega)
  have prod : y.toNat*q.toNat < 2^64 := by omega
  have acc : y.toNat*q.toNat+carry.toNat < 2^64 := by omega
  have extend (w : BitVec 32) : (w.setWidth 64).toNat=w.toNat :=
    (BitVec.toNat_setWidth ..).trans (Nat.mod_eq_of_lt (BitVec.toNat_lt_twoPow_of_le (by decide : 32≤64)))
  have te : t.toNat = q.toNat*y.toNat+carry.toNat := by
    dsimp only [t]; rw [BitVec.toNat_add,BitVec.toNat_mul,extend,extend,Nat.mod_eq_of_lt prod,Nat.mod_eq_of_lt acc,Nat.mul_comm]
  have leq : lo.toNat = (q.toNat*y.toNat+carry.toNat)%B := by
    dsimp only [lo]; rw [BitVec.toNat_setWidth,te]
  have sum : (borrow + lo.setWidth 64).toNat = borrow.toNat+lo.toNat := by
    rw [BitVec.toNat_add,extend,Nat.mod_eq_of_lt];omega
  have bit : borrow ≤ (1:BitVec 64) := hk
  have high := sub_lanes x lo borrow bit
  let d := x.setWidth 64 - (borrow + lo.setWidth 64)
  change (d.setWidth 32).toNat = _ ∧ (t >>> 32).toNat = _ ∧ ((d >>> 32) &&& 1).toNat = _
  simp only [step]
  refine ⟨?_,?_,?_⟩
  · dsimp only [d]; rw [BitVec.toNat_setWidth,BitVec.toNat_sub,extend,sum,←leq]
    dsimp only [B,radix] at *; omega
  · rw [BitVec.toNat_ushiftRight,Nat.shiftRight_eq_div_pow,te]
  · dsimp only [d];rw [high,←leq];split
    next h =>
      have lt : x.toNat < borrow.toNat+lo.toNat := by
        change (x.setWidth 64).toNat < (borrow+lo.setWidth 64).toNat at h
        simpa [extend,sum] using h
      rw [ite_eq_left (by omega : x.toNat < lo.toNat+borrow.toNat)];rfl
    next h =>
      have ge : ¬x.toNat < borrow.toNat+lo.toNat := by
        change ¬(x.setWidth 64).toNat < (borrow+lo.setWidth 64).toNat at h
        simpa [extend,sum] using h
      rw [ite_eq_right (by omega : ¬x.toNat < lo.toNat+borrow.toNat)];rfl

/-- Padded words persist beyond the active length after an in-place subtraction.
    The comparison below interprets all physical words as a little-endian integer. -/
def physical (xs ys : List ℕ) : ℕ × ℕ × List ℕ :=
  let n := xs.length
  let q := xs.getLastD 0 / (ys.getLastD 0+1)
  let skip := xs.getLastD 0 < ys.getLastD 0+1
  let a := if skip then xs else (sweep q xs ys 0 0).1
  if value a < value ys then
    (q,if skip then n else (trim a).length,a)
  else
    let r := (sweep 1 a ys 0 0).1
    (q+1,(trim r).length,r)

theorem physical_divmod {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (len : xs.length=ys.length) (yn : ys≠[]) (top : 10≤ys.getLastD 0)
    (single : value xs < 10*value ys) :
    let z:=physical xs ys
    z.1=value xs/value ys ∧ value z.2.2=value xs%value ys ∧
      Bounded z.2.2 ∧ z.2.2.length=xs.length := by
  have xn : xs≠[] := by intro h;rw [h] at len; exact yn (List.length_eq_zero_iff.mp len.symm)
  let p:=B^(ys.length-1)
  have hp : 0<p := by dsimp only [p];positivity
  have ty : value ys/p=ys.getLastD 0 := top_div hy yn
  have tx : value xs/p=xs.getLastD 0 := by dsimp only [p];rw [←len];exact top_div hx xn
  have ht : 10≤value ys/p := ty ▸ top
  have win:=quotient_window (value xs) (value ys) p hp single ht
  have cor:=corrected (value xs) (value ys) p hp single ht
  dsimp only at win cor;rw [tx,ty] at win cor
  let q:=xs.getLastD 0/(ys.getLastD 0+1)
  let a:=if xs.getLastD 0<ys.getLastD 0+1 then xs else (sweep q xs ys 0 0).1
  have ha : a.length=xs.length ∧ Bounded a ∧ value a=value xs-q*value ys := by
    dsimp only [a];split
    next h => have hq : q=0:=Nat.div_eq_of_lt h;exact ⟨rfl,hx,by simp [hq]⟩
    next => exact sweep_exact q len hx hy win.1
  change (if value ys ≤ value xs-q*value ys then (q+1,value xs-q*value ys-value ys) else (q,value xs-q*value ys)) = _ at cor
  rw [←ha.2.2] at cor
  let r := (sweep 1 a ys 0 0).1
  let z : ℕ × ℕ × List ℕ := if value a<value ys then (q,(if xs.getLastD 0<ys.getLastD 0+1 then xs.length else (trim a).length),a) else (q+1,(trim r).length,r)
  change z.1=_ ∧ value z.2.2=_ ∧ Bounded z.2.2 ∧ z.2.2.length=_
  dsimp only [z]
  by_cases lt : value a<value ys
  · rw [ite_eq_left lt];rw [ite_eq_right (by omega : ¬value ys≤value a)] at cor
    exact ⟨congrArg Prod.fst cor,congrArg Prod.snd cor,ha.2.1,ha.1⟩
  · have le : value ys≤value a := by omega
    rw [ite_eq_right lt];rw [ite_eq_left le] at cor
    obtain ⟨l,h,v⟩:=sweep_exact 1 (ha.1.trans len) ha.2.1 hy (by simpa using le)
    have eq : value r=value a-value ys := by simpa [r] using v
    exact ⟨congrArg Prod.fst cor,eq.trans (congrArg Prod.snd cor), h,l.trans ha.1⟩

def sweep64 (q : BitVec 32) : List (BitVec 32) → List (BitVec 32) → BitVec 64 → BitVec 64 → List (BitVec 32)
  | x::xs,y::ys,c,b =>
    let z:=step64 x y q c b
    z.1 :: sweep64 q xs ys z.2.1 z.2.2
  | _,_,_,_ => []

theorem sweep64_exact (q : BitVec 32) (xs ys : List (BitVec 32)) (c b : BitVec 64)
    (hc : c.toNat<B) (hb : b.toNat≤1) :
    (sweep64 q xs ys c b).map BitVec.toNat =
      (sweep q.toNat (xs.map BitVec.toNat) (ys.map BitVec.toNat) c.toNat b.toNat).1 := by
  induction xs generalizing ys c b with
  | nil => cases ys <;> rfl
  | cons x xs ih =>
    cases ys with
    | nil => rfl
    | cons y ys =>
      let z:=step64 x y q c b
      obtain ⟨word,carry,borrow⟩:=step64_exact x y q c b hc hb
      have cb : z.2.1.toNat<B := by
        dsimp only [z,step64]
        rw [BitVec.toNat_ushiftRight,Nat.shiftRight_eq_div_pow]
        apply (Nat.div_lt_iff_lt_mul (by decide)).mpr;exact BitVec.isLt _
      have bb : z.2.2.toNat≤1 := by
        change (step64 x y q c b).2.2.toNat≤1
        rw [borrow]; exact (step_eq _ _ _ _ _ x.isLt y.isLt hb).2.1
      change z.1.toNat :: _ = _ :: _
      refine congrArg₂ List.cons word ?_
      rw [ih ys z.2.1 z.2.2 cb bb];unfold z;rw [carry,borrow]

/-- The high-word shortcut in the concretely instantiated Cryptol comparison
    is equivalent to ordering the two little-endian arrays as natural numbers. -/
theorem high_gate {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (len : xs.length=ys.length) (yn : ys≠[]) (top : 0<ys.getLastD 0) (skip : Bool) :
    ((skip=true ∨ xs.getLastD 0≠0) ∧ lex xs ys≠.lt) ↔ value ys≤value xs := by
  rw [lex_eq hx hy len]
  have xn : xs≠[] := by intro h;rw [h] at len;exact yn (List.length_eq_zero_iff.mp len.symm)
  constructor
  · rintro ⟨_,h⟩; by_contra! lt;simp [ord,lt] at h
  · intro le
    have hh : value ys / B^(ys.length-1) ≤ value xs / B^(ys.length-1) := Nat.div_le_div_right le
    rw [top_div hy yn,←len,top_div hx xn] at hh
    refine ⟨Or.inr (by omega),?_⟩
    unfold ord;rw [ite_eq_right (by omega : ¬value xs<value ys)];split <;> decide

def highCount : List ℕ → ℕ
  | [] => 0
  | x::xs => let n:=highCount xs
             if n=0 then (if x=0 then 0 else 1) else n+1

theorem compact_count (xs : List ℕ) : (compact xs).length=highCount xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases hh:compact xs with
    | nil =>
      have z : highCount xs=0 := by simpa [hh] using ih.symm
      simp [compact,hh,highCount,z];split <;> rfl
    | cons a bs =>
      have z : highCount xs=bs.length+1 := by simpa [hh] using ih.symm
      simp [compact,hh,highCount,z]

theorem header_count (xs : List ℕ) :
    (trim xs).length=if highCount xs=0 then (if xs.length≤1 then 0 else 1) else highCount xs := by
  have c:=compact_count xs
  cases hh : compact xs with
  | nil =>
    have z : highCount xs=0 := by simpa [hh] using c.symm
    simp [trim,hh,z];split <;> rfl
  | cons a bs =>
    have z : highCount xs=bs.length+1 := by simpa [hh] using c.symm
    simp [trim,hh,z]

/-- The oracle emitted to SAW keeps the discarded physical zero words,
    and computes the active length separately from the data array. -/
def registers (xs ys : List ℕ) : ℕ × ℕ × List ℕ :=
  let skip := xs.getLastD 0 < ys.getLastD 0 + 1
  let q := xs.getLastD 0 / (ys.getLastD 0 + 1)
  let a := if skip then xs else (sweep q xs ys 0 0).1
  let correct := (skip ∨ a.getLastD 0 ≠ 0) ∧ lex a ys ≠ .lt
  let r := if correct then (sweep 1 a ys 0 0).1 else a
  let used := if highCount r=0 then (if r.length≤1 then 0 else 1) else highCount r
  (q + (if correct then 1 else 0), if skip ∧ ¬correct then xs.length else used,r)

theorem registers_physical {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (len : xs.length=ys.length) (yn : ys≠[]) (top : 10≤ys.getLastD 0)
    (single : value xs < 10*value ys) : registers xs ys = physical xs ys := by
  let q:= xs.getLastD 0 / (ys.getLastD 0+1)
  let sk := xs.getLastD 0 < ys.getLastD 0+1
  let a := if sk then xs else (sweep q xs ys 0 0).1
  have xn : xs≠[] := by intro h;rw [h] at len;exact yn (List.length_eq_zero_iff.mp len.symm)
  let p:=B^(ys.length-1)
  have ty : value ys/p=ys.getLastD 0 := top_div hy yn
  have tx : value xs/p=xs.getLastD 0 := by dsimp only [p];rw [←len];exact top_div hx xn
  have ht : 10≤value ys/p := ty ▸ top
  have win:=quotient_window (value xs) (value ys) p (by dsimp only [p]; positivity) single ht
  dsimp only at win;rw [tx,ty] at win
  have bounds : a.length=ys.length ∧ Bounded a := by
    dsimp only [a];split
    next => exact ⟨len,hx⟩
    next => obtain ⟨l,h,_⟩:=sweep_exact q len hx hy win.1;exact ⟨l.trans len,h⟩
  let cor := (sk ∨ a.getLastD 0≠0) ∧ lex a ys≠.lt
  have gate : cor ↔ value ys≤value a := by
    simpa only [decide_eq_true_eq,cor] using high_gate bounds.2 hy bounds.1 yn (by omega) (decide sk)
  let r := if cor then (sweep 1 a ys 0 0).1 else a
  change (q+(if cor then 1 else 0),if sk ∧ ¬cor then xs.length else (if highCount r=0 then (if r.length≤1 then 0 else 1) else highCount r),r) =
    (if value a<value ys then (q,if sk then xs.length else (trim a).length,a) else (q+1,(trim (sweep 1 a ys 0 0).1).length,(sweep 1 a ys 0 0).1))
  rw [←header_count r]
  by_cases h : cor
  · have ge := gate.mp h
    simp [r,h,not_lt.mpr ge]
  · have lt : value a < value ys := lt_of_not_ge (mt gate.mpr h)
    simp [r,h,lt]

theorem registers_divmod {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys)
    (len : xs.length=ys.length) (yn : ys≠[]) (top : 10≤ys.getLastD 0)
    (single : value xs < 10*value ys) :
    (registers xs ys).1=value xs/value ys ∧ value (registers xs ys).2.2=value xs%value ys := by
  rw [registers_physical hx hy len yn top single]
  obtain ⟨hq,hr,_⟩:=physical_divmod hx hy len yn top single
  exact ⟨hq,hr⟩

theorem estimate_and_carry (hi den c y : ℕ) (hhi : hi<B) (hd : 2^27≤den)
    (hc : c≤hi/(den+1)) (hy : y<B) :
    hi/(den+1) < 32 ∧ ((hi/(den+1))*y+c)/B ≤ hi/(den+1) := by
  let q:=hi/(den+1)
  have hq : q<32 := by
    apply (Nat.div_lt_iff_lt_mul (by omega)).mpr
    dsimp only [B,radix] at hhi;omega
  refine ⟨hq,?_⟩
  apply Nat.le_of_lt_succ
  apply (Nat.div_lt_iff_lt_mul (by decide : 0<B)).mpr
  have H:=Nat.mul_le_mul_left q (show y≤B-1 by omega)
  change q*y+c<(q+1)*B
  change c≤q at hc
  dsimp only [B,radix] at *;omega

#print axioms registers_divmod
#print axioms estimate_and_carry

#print axioms sweep64_exact
#print axioms high_gate
#print axioms header_count

#print axioms step64_exact
#print axioms physical_divmod
end MarshalFloat.SAW
