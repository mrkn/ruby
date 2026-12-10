import FloatDump
namespace MarshalFloat.CQuorem
set_option maxHeartbeats 800000

/-- q is precisely the source estimate, using the top words at the same
    radix position p. The top divisor word is normalized with four zero
    bits; the weaker lower bound 10 suffices. -/
theorem quotient_window (v s p : ℕ) (hp : 0<p) (hv : v < 10*s) (htop : 10 ≤ s/p) :
    let q := (v/p)/(s/p+1)
    q*s ≤ v ∧ v < (q+2)*s := by
  let x:=v/p
  let y:=s/p
  let q:=x/(y+1)
  have h0 : x*p ≤ v := Nat.div_mul_le_self _ _
  have h1 : v < (x+1)*p := (Nat.div_lt_iff_lt_mul hp).mp (by dsimp [x]; omega)
  have h2 : y*p ≤ s := Nat.div_mul_le_self _ _
  have h3 : s < (y+1)*p := (Nat.div_lt_iff_lt_mul hp).mp (by dsimp [y]; omega)
  have qq : q*(y+1) ≤ x := Nat.div_mul_le_self _ _
  have qh : x < (q+1)*(y+1) := (Nat.div_lt_iff_lt_mul (Nat.succ_pos y)).mp (by dsimp [q]; omega)
  have low : q*s ≤ v := calc
    q*s ≤ q*((y+1)*p) := Nat.mul_le_mul_left _ h3.le
    _ = q*(y+1)*p := by ring
    _ ≤ x*p := Nat.mul_le_mul_right _ qq
    _ ≤ v := h0
  have hs : 0<s := by nlinarith [Nat.zero_le (v)]
  have q9 : q<10 := (Nat.mul_lt_mul_right hs).mp (low.trans_lt hv)
  have qy : q+1 ≤ y := by dsimp [y]; omega
  have bound : (q+1)*(y+1) ≤ (q+2)*y := by nlinarith
  change q*s ≤ v ∧ v < (q+2)*s
  refine ⟨low,h1.trans_le ?_⟩
  calc
    (x+1)*p ≤ ((q+2)*y)*p := Nat.mul_le_mul_right _ (by omega)
    _ = (q+2)*(y*p) := by ring
    _ ≤ (q+2)*s := Nat.mul_le_mul_left _ h2

/-- The compare and optional single subtraction after the q-fold
    subtraction in quorem establish the true quotient and remainder. -/
theorem corrected (v s p : ℕ) (hp : 0<p) (hv : v < 10*s) (hs : 10 ≤ s/p) :
    let q := (v/p)/(s/p+1)
    let r := v-q*s
    (if s≤r then (q+1,r-s) else (q,r)) = (v/s,v%s) := by
  let q := (v/p)/(s/p+1)
  obtain ⟨lo,hi⟩ := quotient_window v s p hp hv hs
  change q*s≤v at lo
  change v<(q+2)*s at hi
  have hs' : 0<s := by by_contra! h; simp_all
  have rem : q*s + (v-q*s) = v := Nat.add_sub_of_le lo
  change (if s≤v-q*s then _ else _) = _
  split
  next h =>
    have upper : v/s < q+2 := (Nat.div_lt_iff_lt_mul hs').mpr hi
    have lower : q+1 ≤ v/s := (Nat.le_div_iff_mul_le hs').mpr (by nlinarith [rem])
    have hq : q+1=v/s := by omega
    have decomp := Nat.mod_add_div v s
    rw [← hq] at decomp
    have subtract := Nat.sub_add_cancel h
    exact Prod.ext hq (by change v-q*s-s=v%s; nlinarith)
  next h =>
    have upper : v/s < q+1 := (Nat.div_lt_iff_lt_mul hs').mpr (by nlinarith [rem])
    have lower : q ≤ v/s := (Nat.le_div_iff_mul_le hs').mpr lo
    have hq : q=v/s := by omega
    have decomp := Nat.mod_add_div v s
    rw [← hq] at decomp
    exact Prod.ext hq (by change v-q*s=v%s; nlinarith)

/-- A fixed candidate may replace the native division on exactly this
    interval. This is the split used in the complete C control-flow checks. -/
theorem udiv_split (h d q : ℕ) (hd : 0<d) :
    h/d=q ↔ q*d≤h ∧ h<(q+1)*d := by
  constructor
  · rintro rfl
    exact ⟨Nat.div_mul_le_self _ _, (Nat.div_lt_iff_lt_mul hd).mp (by omega)⟩
  · rintro ⟨lo,hi⟩
    have l := (Nat.le_div_iff_mul_le hd).mpr lo
    have u := (Nat.div_lt_iff_lt_mul hd).mpr hi
    omega

abbrev radix : ℕ := 4294967296
def value : List ℕ → ℕ
  | [] => 0
  | w::ws => w+radix*value ws

/-- One source iteration consumes a numerator word and divisor word,
    and passes product carry plus subtraction borrow to the next word. -/
inductive Subtracts (q : ℕ) : List ℕ → List ℕ → ℕ → List ℕ → ℕ → Prop where
  | nil (debt) : Subtracts q [] [] debt [] debt
  | cons {a b o debt next final xs ys zs}
      (word : a+radix*next=o+q*b+debt)
      (tail : Subtracts q xs ys next zs final) :
      Subtracts q (a::xs) (b::ys) debt (o::zs) final

theorem subtracts_correct {q debt final : ℕ} {xs ys zs : List ℕ}
    (h : Subtracts q xs ys debt zs final) :
    value xs + radix^xs.length * final = value zs + q*value ys + debt := by
  induction h with
  | nil => simp [value]
  | @cons a b o debt next final xs ys zs word _ ih =>
    simp only [value,List.length_cons,pow_succ]
    calc
      _ = a + radix*(value xs+radix^xs.length*final) := by ring
      _ = (a+radix*next) + radix*(value zs+q*value ys) := by rw [ih]; ring
      _ = _ := by rw [word]; ring

#print axioms corrected
#print axioms subtracts_correct
end MarshalFloat.CQuorem
