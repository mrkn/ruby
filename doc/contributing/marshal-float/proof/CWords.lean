import CQuorem
namespace MarshalFloat.Words
open CQuorem
set_option maxHeartbeats 600000
abbrev B : ℕ := radix
def Bounded (xs : List ℕ) : Prop := ∀ a ∈ xs, a<B

theorem cons_words {a : ℕ} {xs : List ℕ} : Bounded (a::xs) ↔ a<B ∧ Bounded xs := by
  simp [Bounded]
theorem value_lt {xs : List ℕ} (h : Bounded xs) : CQuorem.value xs < B^xs.length := by
  induction xs with
  | nil => decide
  | cons a xs ih =>
    obtain ⟨ha,ht⟩:=cons_words.mp h
    have hh:=ih ht
    simp only [CQuorem.value,List.length_cons,pow_succ]; dsimp only [B,radix] at *; omega

/-- The active high word equals the high-place quotient, even in a padded array. -/
theorem top_div {xs : List ℕ} (hw : Bounded xs) (hn : xs≠[]) :
    CQuorem.value xs/B^(xs.length-1)=xs.getLastD 0 := by
  induction xs with
  | nil => contradiction
  | cons a xs ih =>
    obtain ⟨ha,ht⟩:=cons_words.mp hw
    cases xs with
    | nil => simp [CQuorem.value]
    | cons b bs =>
      have hh:=ih ht (by simp)
      have shift : CQuorem.value (a::b::bs)/B=CQuorem.value (b::bs) := by
        change (a+B*CQuorem.value (b::bs))/B=_
        rw [Nat.add_mul_div_left _ _ (by decide : 0<B),Nat.div_eq_of_lt ha,Nat.zero_add]
      change CQuorem.value (a::b::bs)/B^(bs.length+1)=(b::bs).getLastD 0
      rw [pow_succ,Nat.mul_comm,←Nat.div_div_eq_div_mul,shift]
      simpa using hh

structure Step where
  word : ℕ
  carry : ℕ
  borrow : ℕ

def step (q a b carry borrow : ℕ) : Step :=
  let t := q*b+carry
  let sub := t%B+borrow
  ⟨(a+B-sub)%B,t/B,if a<sub then 1 else 0⟩

theorem step_eq (q a b carry borrow : ℕ) (ha : a<B) (_hb : b<B) (hbor : borrow≤1) :
    let z:=step q a b carry borrow
    z.word<B ∧ z.borrow≤1 ∧ a+B*(z.carry+z.borrow)=z.word+q*b+carry+borrow := by
  have h:=Nat.mod_add_div (q*b+carry) B
  have r:=Nat.mod_lt (q*b+carry) (by decide : 0<B)
  simp only [step,Nat.mul_add]
  split <;> dsimp only [B,radix] at * <;> omega

def sweep (q : ℕ) : List ℕ → List ℕ → ℕ → ℕ → List ℕ × ℕ
  | a::as,b::bs,c,k =>
      let z:=step q a b c k
      let r:=sweep q as bs z.carry z.borrow
      (z.word::r.1,r.2)
  | _,_,c,k => ([],c+k)

theorem sweep_eq (q : ℕ) (xs ys : List ℕ) (c k : ℕ) (hk : k≤1)
    (lh : xs.length=ys.length) (hx : Bounded xs) (hy : Bounded ys) :
    let r:=sweep q xs ys c k
    r.1.length=xs.length ∧ Bounded r.1 ∧
    CQuorem.value xs + B^xs.length*r.2 = CQuorem.value r.1 + q*CQuorem.value ys + c+k := by
  induction xs generalizing ys c k with
  | nil => cases ys <;> simp_all [sweep,Bounded,CQuorem.value]
  | cons a as ih =>
    cases ys with
    | nil => simp at lh
    | cons b bs =>
      obtain ⟨ha,hx⟩:=cons_words.mp hx
      obtain ⟨hb,hy⟩:=cons_words.mp hy
      let z:=step q a b c k
      let r:=sweep q as bs z.carry z.borrow
      obtain ⟨zw,zb,eq⟩:=step_eq q a b c k ha hb hk
      obtain ⟨len,words,ind⟩:=ih bs z.carry z.borrow zb (by simpa using lh) hx hy
      change (z.word::r.1).length=(a::as).length ∧ Bounded (z.word::r.1) ∧ _
      refine ⟨by simpa only [List.length_cons] using congrArg Nat.succ len,cons_words.mpr ⟨zw,words⟩,?_⟩
      change CQuorem.value (a::as)+B^(as.length+1)*r.2=CQuorem.value (z.word::r.1)+q*CQuorem.value (b::bs)+c+k
      simp only [CQuorem.value,pow_succ]
      change CQuorem.value as+B^as.length*r.2=CQuorem.value r.1+q*CQuorem.value bs+z.carry+z.borrow at ind
      change a+B*(z.carry+z.borrow)=z.word+q*b+c+k at eq
      calc
        _ = a+B*(CQuorem.value as+B^as.length*r.2) := by ring
        _ = (a+B*(z.carry+z.borrow))+B*(CQuorem.value r.1+q*CQuorem.value bs) := by rw [ind]; ring
        _ = _ := by rw [eq]; ring

theorem sweep_exact (q : ℕ) {xs ys : List ℕ} (lh : xs.length=ys.length) (hx : Bounded xs)
    (hy : Bounded ys) (lo : q*CQuorem.value ys≤CQuorem.value xs) :
    let out:= (sweep q xs ys 0 0).1
    out.length=xs.length ∧ Bounded out ∧ CQuorem.value out=CQuorem.value xs-q*CQuorem.value ys := by
  obtain ⟨len,words,h⟩:=sweep_eq q xs ys 0 0 (by decide) lh hx hy
  have bound := value_lt words
  rw [len] at bound
  have no : (sweep q xs ys 0 0).2=0 := by
    by_contra! hn
    have hh:=Nat.mul_le_mul_left (B^xs.length) (show 1≤(sweep q xs ys 0 0).2 by omega)
    simp only [Nat.mul_one] at hh; omega
  rw [no,Nat.mul_zero] at h
  exact ⟨len,words,by omega⟩

/-- Drop zero high words. The source keeps one zero word on an all-zero
    multi-word array, and sets wds=0 on an all-zero one-word subtraction. -/
def compact : List ℕ → List ℕ
  | [] => []
  | a::as =>
    match compact as with
    | [] => if a=0 then [] else [a]
    | b::bs => a::b::bs

def trim (xs : List ℕ) : List ℕ :=
  match compact xs with
  | [] => if xs.length≤1 then [] else [0]
  | a::as => a::as

def Header (xs : List ℕ) : Prop :=
  (CQuorem.value xs=0 → xs.length≤1) ∧ (0<CQuorem.value xs → B^(xs.length-1)≤CQuorem.value xs)

private theorem compact_ok {xs : List ℕ} (hw : Bounded xs) :
    CQuorem.value (compact xs)=CQuorem.value xs ∧ Bounded (compact xs) ∧ (compact xs).length≤xs.length ∧
    (compact xs≠[] → B^((compact xs).length-1)≤CQuorem.value (compact xs)) := by
  induction xs with
  | nil => simp [compact,Bounded,CQuorem.value]
  | cons a as ih =>
    obtain ⟨ha,hw⟩:=cons_words.mp hw
    obtain ⟨v,w,l,h⟩:=ih hw
    cases he : compact as with
    | nil =>
      simp only [he,CQuorem.value] at v
      simp only [compact,he]; split
      next eq => subst a; simp [CQuorem.value,←v,Bounded]
      next eq => simp [CQuorem.value,←v,Bounded,ha]; omega
    | cons b bs =>
      rw [he] at v w l h
      have hl:=h (by simp)
      have hp : B^(bs.length+1)≤B*CQuorem.value (b::bs) := by
        rw [pow_succ,Nat.mul_comm]; exact Nat.mul_le_mul_left B (by simpa using hl)
      simp only [compact,he]
      refine ⟨by change a+B*CQuorem.value (b::bs)=a+B*CQuorem.value as; rw [v],cons_words.mpr ⟨ha,w⟩,
        by simp only [List.length_cons] at *; omega,?_⟩
      intro
      change B^(bs.length+1)≤a+B*CQuorem.value (b::bs); omega

theorem trim_ok {xs : List ℕ} (hw : Bounded xs) : CQuorem.value (trim xs)=CQuorem.value xs ∧ Bounded (trim xs) ∧
    (trim xs).length≤xs.length ∧ Header (trim xs) := by
  obtain ⟨v,w,l,h⟩:=compact_ok hw
  cases he:compact xs with
  | nil =>
    simp only [he,CQuorem.value] at v
    have vx : CQuorem.value xs=0:=v.symm
    simp only [trim,he]; split <;> simp [CQuorem.value,Bounded,Header,vx] <;> omega
  | cons a as =>
    rw [he] at v w l h
    have hl:=h (by simp)
    have hv : 0<CQuorem.value (a::as) := lt_of_lt_of_le (by positivity) hl
    simp only [trim,he]; exact ⟨v,w,l,functorial hv hl⟩
where
  functorial {ys : List ℕ} (pos : 0<CQuorem.value ys) (h : B^(ys.length-1)≤CQuorem.value ys) : Header ys :=
    ⟨fun z => by omega,fun _ => h⟩

/-- Equal-length higher words take priority over the low word in cmp. -/
def ord (x y : ℕ) : Ordering := if x<y then .lt else if x=y then .eq else .gt

def lex : List ℕ → List ℕ → Ordering
  | a::as,b::bs =>
    match lex as bs with
    | .eq => ord a b
    | x => x
  | _,_ => .eq

theorem lex_eq {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys) (lh : xs.length=ys.length) :
    lex xs ys=ord (CQuorem.value xs) (CQuorem.value ys) := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp_all [lex,CQuorem.value,ord]
  | cons a as ih =>
    cases ys with
    | nil => simp at lh
    | cons b bs =>
      obtain ⟨ha,hx⟩:=cons_words.mp hx
      obtain ⟨hb,hy⟩:=cons_words.mp hy
      rw [lex,ih hx hy (by simpa using lh)]
      change (match ord (CQuorem.value as) (CQuorem.value bs) with
        | .eq => ord a b | x => x) = ord (a+B*CQuorem.value as) (b+B*CQuorem.value bs)
      by_cases lt : CQuorem.value as<CQuorem.value bs
      · have lt' : a+B*CQuorem.value as < b+B*CQuorem.value bs := by dsimp only [B,radix] at *; omega
        simp [ord,lt,lt']
      by_cases eq : CQuorem.value as=CQuorem.value bs
      · simp [ord,eq,Nat.add_right_cancel_iff]
      · have gt : b+B*CQuorem.value bs < a+B*CQuorem.value as := by dsimp only [B,radix] at *; omega
        simp [ord,lt,eq,not_lt.mpr gt.le,ne_of_gt gt]

def compareHeaders (xs ys : List ℕ) :=
  if xs.length=ys.length then lex xs ys else ord xs.length ys.length

theorem cmp_eq {xs ys : List ℕ} (hx : Bounded xs) (hy : Bounded ys) (cx : Header xs) (cy : Header ys)
    (pos : 0<CQuorem.value ys) : compareHeaders xs ys = ord (CQuorem.value xs) (CQuorem.value ys) := by
  unfold compareHeaders
  split
  next e => exact lex_eq hx hy e
  next ne =>
    have mono {a b : List ℕ} (h : a.length<b.length) (wa : Bounded a)
        (bc : B^(b.length-1)≤CQuorem.value b) : CQuorem.value a<CQuorem.value b := by
      have le:=Nat.pow_le_pow_right (by decide : 0<B) (show a.length≤b.length-1 by omega)
      exact (value_lt wa).trans_le (le.trans bc)
    by_cases h : xs.length<ys.length
    · have lt:=mono h hx (cy.2 pos)
      simp [ord,h,lt]
    · have ly : 0<ys.length := by cases ys <;> simp_all [CQuorem.value]
      have px : 0<CQuorem.value xs := by by_contra! z; have := cx.1 (by omega); omega
      have gt:=mono (by omega : ys.length<xs.length) hy (cx.2 px)
      simp [ord,not_lt.mpr gt.le,not_lt.mpr (by omega : ys.length≤xs.length),ne,ne_of_gt gt]

end MarshalFloat.Words
