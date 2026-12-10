import PairBuffer
import CFiniteWire

namespace MarshalFloat.Target.Current
open Gay

/-- Least significant slot first. Zeroes in unused high slots are explicit. -/
def lanes : ℕ → ℕ → List ℕ
  | 0,_ => []
  | k+1,n => n%10 :: lanes k (n/10)

theorem lanes_zero (k : ℕ) : lanes k 0 = List.replicate k 0 := by
  induction k with
  | zero => rfl
  | succ k ih => simp [lanes,ih,List.replicate_succ]

theorem lanes_padded (k n : ℕ) (h : n<10^k) :
    lanes k n = Nat.digits 10 n ++ List.replicate (k-(Nat.digits 10 n).length) 0 := by
  induction k generalizing n with
  | zero =>
    have nh : n=0 := by simpa using h
    subst n; rfl
  | succ k ih =>
    by_cases zero : n=0
    · subst n; simp [lanes_zero]
    have hq : n/10<10^k := (Nat.div_lt_iff_lt_mul (by decide)).mpr (by rwa [pow_succ] at h)
    rw [lanes,ih _ hq,Nat.digits_eq_cons_digits_div (by decide) zero]
    simp

theorem lane_at (k n i : ℕ) (h : i<k) :
    (lanes k n)[i]? = some (n/10^i%10) := by
  induction k generalizing n i with
  | zero => omega
  | succ k ih =>
    cases i with
    | zero => simp [lanes]
    | succ i =>
      simp only [lanes,List.getElem?_cons_succ]
      rw [ih _ _ (by omega), Nat.div_div_eq_div_mul,pow_succ,Nat.mul_comm 10]

/-- The 16 actual NEON byte lanes appear in reverse buffer order here. -/
theorem actual_lane (n j : ℕ) (hn : n<10^16) (hj : j<16) :
    (lanes 16 n)[15-j]? = some (CDigits.rawByte n j) := by
  rw [lane_at _ _ _ (by omega), CDigits.byte_eq _ _ hn hj]

theorem packed17 (sig last : ℕ) (hd : last<10) :
    lanes 17 (10*sig+last) = last :: lanes 16 sig := by
  rw [lanes,show (10*sig+last)%10=last by omega,
      show (10*sig+last)/10=sig by omega]

private theorem trim_leading (n k : ℕ) (hfit : n<10^k) (hn : n≠0) :
    (lanes k n).reverse.dropWhile (· == 0) = (Nat.digits 10 n).reverse := by
  rw [lanes_padded k n hfit,List.reverse_append,List.reverse_replicate]
  have head := Nat.getLast_digit_ne_zero 10 hn
  have notNil := Nat.digits_ne_nil_iff_ne_zero (b:=10) |>.mpr hn
  let ds := (Nat.digits 10 n).reverse
  have nn : ds≠[] := by simpa [ds] using notNil
  have first : ds.head nn ≠ 0 := by simpa [ds] using head
  change (List.replicate _ 0 ++ ds).dropWhile (· == 0) = ds
  generalize k-(Nat.digits 10 n).length = pad
  induction pad with
  | zero =>
    cases he : ds with
    | nil => rfl
    | cons d t =>
      have nz : d≠0 := by simpa [he] using first
      simp [nz]
  | succ pad ih => simp [List.replicate_succ,ih]

/-- The returned span is the coefficient printed by reducing the exact
    17-slot integer. Its point uses the offset of the first nonzero byte,
    before any low zeros are removed. This applies even when sig=0 and
    the sole nonzero byte is the optional seventeenth digit. -/
theorem span_image (n : ℕ) (e : ℤ) (hn : 0<n) (fit : n<10^17) :
    let afterFirst := (lanes 17 n).reverse.dropWhile (· == 0)
    let kept := (afterFirst.reverse.dropWhile (· == 0)).reverse
    kept = (Nat.digits 10 (reduceDecimal n e).1).reverse ∧
    e+17-(17-afterFirst.length:ℕ) =
      ((Nat.digits 10 (reduceDecimal n e).1).length:ℤ)+(reduceDecimal n e).2 := by
  dsimp only
  rw [trim_leading _ _ fit hn.ne',List.reverse_reverse]
  have h := trimmed_digits n hn e
  have length := (Nat.digits_length_le_iff (by decide) n).mpr fit
  obtain ⟨c,k,he⟩ : ∃ c k, reduceDecimal n e = (c,k) := ⟨_,_,rfl⟩
  rw [he] at h ⊢
  refine ⟨congrArg List.reverse h.1,?_⟩
  rw [List.length_reverse]
  change e+17-((17-(Nat.digits 10 n).length:ℕ):ℤ) = ((Nat.digits 10 c).length:ℤ)+k
  have point : ((Nat.digits 10 n).length:ℤ)+e = ((Nat.digits 10 c).length:ℤ)+k := h.2
  omega

#print axioms actual_lane
#print axioms span_image

/-- The new adapter directly consumes the tuple for a subnormal (the old
    formatted writer additionally padded it before applying its layouts). -/
def sourceTuple (raw frac : ℕ) : Tuple :=
  if raw=0 then tuple (params 0) frac else finiteTuple raw frac

private theorem split_fit (n : ℕ) (e : ℤ) (h : Shape (splitDecimal n e)) :
    0<n ∧ n<10^17 := by
  obtain ⟨lo,hi,_⟩:=h
  change 10^14 ≤ n/10 at lo
  change n/10 < 10^16 at hi
  omega

private theorem pad_fit (fuel n : ℕ) (e : ℤ) (shape : Shape (pad fuel n e)) :
    0<n ∧ n<10^17 := by
  induction fuel generalizing n e with
  | zero => exact split_fit _ _ shape
  | succ fuel ih =>
    unfold pad at shape
    split at shape
    · have h:=ih _ _ shape; omega
    · exact split_fit _ _ shape

private theorem tuple_size (t : Tuple) (h : Shape t) :
    0<coeff t ∧ coeff t<10^17 ∧ t.sig<10^16 ∧ (t.keep=true → 0<t.last ∧ t.last<10) := by
  obtain ⟨lo,hi,hd,_,_⟩ := h
  refine ⟨?_,?_,hi,hd⟩
  · unfold coeff; omega
  · unfold coeff; cases flag:t.keep <;> simp only [Bool.false_eq_true,ite_false,ite_true]
    · omega
    · have := (hd flag).2; omega

private theorem sig_bound (t : Tuple) (h : coeff t<10^17) : t.sig<10^16 := by
  unfold coeff at h; omega

attribute [local irreducible] params tuple Shape newDecimal newPower finiteTuple

private theorem sub_coeff_size (frac : ℕ) (hp : 0<frac) (hf : frac<2^52) :
    let t := tuple (params 0) frac
    0<coeff t ∧ coeff t<10^17 := by
  let t := tuple (params 0) frac
  exact pad_fit 15 (coeff t) t.exp (subnormal frac hp hf).1

private theorem sub_kept (frac : ℕ) (hp : 0<frac) (hf : frac<2^52) :
    let t := tuple (params 0) frac
    t.keep=true → 0<t.last ∧ t.last<10 := by
  have reg : binary64.Regular frac (((0:ℕ):ℤ)-1074) :=
    {pos := hp, sig_lt := by change frac<2^53; omega,
     range := by decide, normal_or_min := Or.inr rfl}
  exact kept_digit 0 frac (by decide) reg

private theorem sub_decimal (frac : ℕ) :
    canonical (tuple (params 0) frac) = newDecimal frac (-1074) := raw_canonical 0 frac (by decide)

theorem source_tuple (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw≠0 ∨ frac≠0) :
    let t := sourceTuple raw frac
    canonical t = targetDecimal raw frac ∧ 0<coeff t ∧ coeff t<10^17 ∧
      t.sig<10^16 ∧ (t.keep=true → 0<t.last ∧ t.last<10) := by
  by_cases zero : raw=0
  · subst raw
    have fp : 0<frac := by omega
    simp only [sourceTuple,targetDecimal,ite_true]
    have fit := sub_coeff_size frac fp hf
    exact ⟨sub_decimal frac,fit.1,fit.2,sig_bound _ fit.2,sub_kept frac fp hf⟩
  · have f := finite raw frac hr hf nz
    simpa only [sourceTuple,zero,ite_false] using And.intro f.2 (tuple_size _ f.1)

theorem general_span (raw frac : ℕ) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw≠0 ∨ frac≠0) :
    let t := sourceTuple raw frac
    let afterFirst := (lanes 17 (coeff t)).reverse.dropWhile (· == 0)
    let retained := (afterFirst.reverse.dropWhile (· == 0)).reverse
    retained = (Nat.digits 10 (targetDecimal raw frac).1).reverse ∧
    t.exp+17-(17-afterFirst.length:ℕ) =
      ((Nat.digits 10 (targetDecimal raw frac).1).length:ℤ)+(targetDecimal raw frac).2 := by
  obtain ⟨eq,hp,ub,_⟩ := source_tuple raw frac hr hf nz
  rw [←eq]
  exact span_image _ (sourceTuple raw frac).exp hp ub

#print axioms general_span
end MarshalFloat.Target.Current
