import GayReader

namespace LoadCheck.GayReader

/-- b2d keeps the leading 53 bits. The omitted exact power of two is
    carried by the exponent arithmetic in ratio. -/
def truncated53 (n : ℕ) := n/2^(n.log2-52)*2^(n.log2-52)

theorem truncation (n : ℕ) (pos : 0<n) :
    0<truncated53 n ∧ truncated53 n≤n ∧
      (n:ℚ)≤(truncated53 n:ℚ)*(1+1/2^52) := by
  let k := n.log2-52
  let w := 2^k
  have wp : 0<w := by dsimp [w]; positivity
  have mod' : n%w+w*(n/w)=n := Nat.mod_add_div _ _
  have rem := Nat.mod_lt n wp
  have tr : truncated53 n=n/w*w := rfl
  rw [tr]
  by_cases small : n.log2≤52
  · have one : w=1 := by dsimp [w,k]; rw [Nat.sub_eq_zero_of_le small]; rfl
    rw [one]; simp only [Nat.div_one,Nat.mul_one]
    exact ⟨pos,le_refl _,by nlinarith [Nat.cast_nonneg (α:=ℚ) n]⟩
  · have bits : 52+k=n.log2 := by dsimp [k]; omega
    have low := (Nat.le_log2 pos.ne').mp (le_refl n.log2)
    rw [←bits,pow_add] at low
    have scaled : 2^52≤n/w := (Nat.le_div_iff_mul_le wp).mpr low
    have top := Nat.mul_le_mul_right w scaled
    have t : 2^52*w ≤ n/w*w := top
    rw [Nat.mul_comm w] at mod'
    have c : (n:ℚ) = ((n/w*w:ℕ):ℚ)+((n%w:ℕ):ℚ) := by exact_mod_cast (by omega : n=n/w*w+n%w)
    have m : ((n%w:ℕ):ℚ)<(w:ℚ) := by exact_mod_cast rem
    have b : (2:ℚ)^52*(w:ℚ)≤((n/w*w:ℕ):ℚ) := by exact_mod_cast t
    refine ⟨by nlinarith,by omega,?_⟩
    linarith only [c,m,b]

def eps : ℚ := 1/2^52

/- This division abstracts one hardware nearest binary64 operation in
   the normal range. It includes a factor of two more tolerance than the
   usual 2^-53 relative-error bound. -/
private theorem ratio_enclosure (a b ta tb q : ℚ)
    (ap : 0<a) (bp : 0<b) (tap : 0<ta) (tbp : 0<tb)
    (al : ta≤a) (ah : a≤ta*(1+eps)) (bl : tb≤b) (bh : b≤tb*(1+eps))
    (small : a/b≤2^20) (rnd : |q-ta/tb|≤(ta/tb)*eps) :
    |q-a/b| < 1/10000000 := by
  let x := a/b
  let t := ta/tb
  have xn : 0<x := div_pos ap bp
  have tn : 0<t := div_pos tap tbp
  have one : 0<1+eps := by norm_num [eps]
  have xl : x≤t*(1+eps) := by
    calc
      _ ≤ ta*(1+eps)/b := (div_le_div_iff_of_pos_right bp).mpr ah
      _ ≤ ta*(1+eps)/tb := div_le_div_of_nonneg_left (mul_pos tap one).le tbp bl
      _ = _ := by dsimp [t]; ring
  have tl : t≤x*(1+eps) := by
    calc
      _ ≤ a/tb := (div_le_div_iff_of_pos_right tbp).mpr al
      _ ≤ a/(b/(1+eps)) := div_le_div_of_nonneg_left ap.le (div_pos bp one)
        ((div_le_iff₀ one).mpr bh)
      _ = _ := by dsimp [x]; rw [div_div_eq_mul_div]; ring
  change x≤2^20 at small
  change |q-t|≤t*eps at rnd
  obtain ⟨qr,qu⟩ := abs_le.mp rnd
  change |q-x| < 1/10000000
  norm_num [eps] at qr qu tl xl small ⊢
  apply abs_lt.mpr; constructor <;> linarith only [qr,qu,tl,xl,small]

theorem ratio_error (a b : ℕ) (ap : 0<a) (bp : 0<b) (q : ℚ)
    (small : (a:ℚ)/b ≤ 2^20)
    (roundDivision : |q-(truncated53 a:ℚ)/(truncated53 b:ℚ)|≤
      (truncated53 a:ℚ)/(truncated53 b:ℚ)*eps) :
    |q-(a:ℚ)/b|<1/10000000 := by
  obtain ⟨atp,al,ah⟩ := truncation _ ap
  obtain ⟨btp,bl,bh⟩ := truncation _ bp
  exact ratio_enclosure _ _ _ _ q (by exact_mod_cast ap) (by exact_mod_cast bp)
    (by exact_mod_cast atp) (by exact_mod_cast btp) (by exact_mod_cast al) ah
    (by exact_mod_cast bl) bh small roundDivision

/-- With a bounded initial correction, errors of the bigint truncations
    and floating division are small enough for the nonboundary early exit. -/
theorem ratio_early_stop (a b : ℕ) (ap : 0<a) (bp : 0<b) (q : ℚ) (k : ℤ)
    (small : (a:ℚ)/b ≤ 2^20)
    (rnd : |q-(truncated53 a:ℚ)/(truncated53 b:ℚ)|≤
      (truncated53 a:ℚ)/(truncated53 b:ℚ)*eps)
    (cell : (k:ℚ)≤q/2 ∧ q/2<(k:ℚ)+1) :
    (q/2-(k:ℚ)<4999999/10000000 → |(a:ℚ)/b/2-k|<1/2) ∧
    (5000001/10000000<q/2-(k:ℚ) → |(a:ℚ)/b/2-((k:ℚ)+1)|<1/2) := by
  have er := abs_lt.mp (ratio_error _ _ ap bp _ small rnd)
  apply early_same_round _ _ _ _ cell
  apply abs_lt.mpr; constructor <;> linarith [er.1,er.2]

/-- Accumulating at most 16 rounded factors (decimal table entries and
    operations) stays within 32 binary64 units on a normalized grid. -/
theorem product_enclosure (factors : List ℚ)
    (valid : ∀ x∈factors, 1-eps≤x ∧ x≤1+eps) :
    (1-eps)^factors.length≤factors.prod ∧ factors.prod≤(1+eps)^factors.length := by
  induction factors with
  | nil => simp
  | cons a t ih =>
    obtain ⟨al,au⟩ := valid a (by simp)
    obtain ⟨lo,hi⟩ := ih (fun x hx => valid x (by simp [hx]))
    have h : 0≤1-eps := by norm_num [eps]
    have ht : 0≤t.prod := (pow_nonneg h _).trans lo
    simp only [List.length_cons,List.prod_cons,pow_succ']
    exact ⟨mul_le_mul al lo (pow_nonneg h _) (h.trans al),mul_le_mul au hi ht (by norm_num [eps])⟩

theorem estimate_error (r u : ℚ) (g : List ℚ) (up : 0<u) (rp : 0≤r)
    (size : r≤2^53*u) (steps : g.length≤16) (valid : ∀ x∈g, 1-eps≤x ∧ x≤1+eps) :
    |r*g.prod-r|<33*u := by
  obtain ⟨lo,hi⟩ := product_enclosure g valid
  have c : (0:ℚ)≤1-eps := by norm_num [eps]
  have low := pow_le_pow_of_le_one c (by norm_num [eps]) steps
  have high := pow_le_pow_right₀ (by norm_num [eps] : (1:ℚ)≤1+eps) steps
  have exactLow : (1-eps)^16>1-33/(2:ℚ)^53 := by decide +kernel
  have exactHigh : (1+eps)^16<1+33/(2:ℚ)^53 := by decide +kernel
  by_cases zero : r=0
  · subst r; simp; linarith
  have pos : 0<r := lt_of_le_of_ne rp (Ne.symm zero)
  have a := mul_lt_mul_of_pos_left (exactLow.trans_le (low.trans lo)) pos
  have b := mul_lt_mul_of_pos_left ((hi.trans high).trans_lt exactHigh) pos
  apply abs_lt.mpr; constructor <;> linarith only [a,b,size]

#print axioms ratio_early_stop
#print axioms estimate_error
end LoadCheck.GayReader
