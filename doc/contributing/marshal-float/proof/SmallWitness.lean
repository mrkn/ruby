import EstimateJoin
import DigitString
import Returned

namespace MarshalFloat.OldSmall
open Gay Target.NumericJoin CEstimate IEEEGrid

private def inputAt (c k h : ℕ) := c % 10^(h+1) * 10^(k-h)
private def remainderAt (c k h : ℕ) := c % 10^h * 10^(k-h)
private def column (c h : ℕ) := c / 10^h % 10

private theorem shifted_log (c z : ℕ) (pos : c≠0) :
    Nat.log 10 (c*10^z) = Nat.log 10 c + z := by
  induction z with
  | zero => simp
  | succ z ih =>
    rw [pow_succ,←Nat.mul_assoc,Nat.log_mul_base (by decide) (Nat.mul_ne_zero pos (by positivity)),ih]
    omega

/-- Witnesses for the arithmetic and memory contracts of every real iteration.
    h=0 is the last retained decimal column. The divisor remains constant. -/
theorem column_step (c k h : ℕ) (hk : h≤k) (finalDigit : c%10≠0) :
    inputAt c k h = column c h * 10^k + remainderAt c k h ∧
    remainderAt c k h < 10^k ∧ column c h < 10 ∧ inputAt c k h < 10*10^k ∧
    (remainderAt c k h = 0 ↔ h=0) ∧
    (0<h → inputAt c k (h-1) = 10*remainderAt c k h) := by
  have power : 10^h * 10^(k-h) = 10^k := by rw [←pow_add,show h+(k-h)=k by omega]
  have eq : inputAt c k h = column c h * 10^k + remainderAt c k h := by
    dsimp [inputAt,remainderAt,column]
    rw [pow_succ,Nat.mod_mul,←power]; ring
  have rem : remainderAt c k h < 10^k := by
    rw [←power]
    exact Nat.mul_lt_mul_of_pos_right (Nat.mod_lt _ (by positivity)) (by positivity)
  have digit : column c h < 10 := Nat.mod_lt _ (by decide)
  have bounded : inputAt c k h < 10*10^k := by
    calc
      inputAt c k h = column c h * 10^k + remainderAt c k h := eq
      _ < (column c h + 1)*10^k := by rw [Nat.add_mul,Nat.one_mul]; omega
      _ ≤ 10*10^k := Nat.mul_le_mul_right _ digit
  refine ⟨eq,rem,digit,bounded,?_,?_⟩
  · cases h with
    | zero => simp [remainderAt,Nat.mod_one]
    | succ h =>
      have tail := Nat.mod_mul_right_mod c 10 (10^h)
      rw [←pow_succ'] at tail
      have nonzero : c%10^(h+1)≠0 := by intro hz; rw [hz,Nat.zero_mod] at tail; omega
      simp [remainderAt,nonzero]
  · intro pos
    cases h with
    | zero => omega
    | succ h =>
      have diff : k-h = (k-(h+1))+1 := by omega
      simp only [inputAt,remainderAt,Nat.add_sub_cancel,diff,pow_succ (10:ℕ) (k-(h+1))]
      ring

/-- The same integer selected by the compiled gate supplies all digits and
    all remainder guards of its concrete output loop, for either kind of input
    (including asymmetric powers). It supplies the decimal pair in withInteger. -/
theorem small_witness (f u t : ℕ) (e : ℤ) (fa fb : Bool) (hf : 0<f) (hu : f<2^53)
    (bounds : -1074≤e ∧ e≤971) (factor : f=u*2^t) (odd : u%2=1) (be : 0≤e+t)
    (selected : tableDecade (value f e) (evalSSA (normalizedI f e)
      (normalized (normalizedI f e) (normalizedM f)) fa fb).2 < 15) (other : ℕ×ℤ) :
    ∃ n k c z : ℕ, value f e=n ∧ 0<n ∧ k≤14 ∧
      (k:ℤ)=tableDecade (value f e) (evalSSA (normalizedI f e)
        (normalized (normalizedI f e) (normalizedM f)) fa fb).2 ∧
      withInteger f e other = (c,(z:ℤ)) ∧ c%10≠0 ∧ k=Nat.log 10 c+z ∧
      inputAt c k (Nat.log 10 c)=n ∧
      (toString c).toList.length=countDigits c ∧ 1≤countDigits c ∧ countDigits c≤15 ∧
      (∀ j, (hj : j<(toString c).toList.length) →
        (toString c).toList[j].toNat=48+column c (Nat.log 10 c-j)) ∧
      (∀ h, h≤Nat.log 10 c →
        inputAt c k h=column c h*10^k+remainderAt c k h ∧
        remainderAt c k h<10^k ∧ column c h<10 ∧ inputAt c k h<10*10^k ∧
        (remainderAt c k h=0 ↔ h=0) ∧
        (0<h → inputAt c k (h-1)=10*remainderAt c k h)) := by
  have decade := (old_entry_decade f e fa fb hf hu bounds).1
  rw [decade] at selected ⊢
  obtain ⟨n,nval,npos,small,dek⟩ :=
    (mode_zero_gate f u t e fa fb hf hu bounds factor odd).mp ⟨be,selected⟩
  let k:=Nat.log 10 n
  obtain ⟨c,z,pair⟩ : ∃ c z, integerDigits k n 0=(c,z) := ⟨_,_,rfl⟩
  have exactv := integer_exact k n 0 npos (Nat.lt_pow_succ_log_self (by decide) n)
  rw [pair] at exactv
  obtain ⟨last,eq⟩ : c%10≠0 ∧ c*10^z=n := by simpa using exactv
  have cpos : 0<c := by by_contra! hz; simp [show c=0 by omega] at last
  have lg : k=Nat.log 10 c+z := by change Nat.log 10 n=_; rw [←eq,shifted_log _ _ (by omega)]
  have digits := decimal_string c cpos
  refine ⟨n,k,c,z,nval,npos,small,dek.symm,?_,last,lg,?_,digits.1,?_,?_,?_,?_⟩
  · have digitsEq : integerDigits (Nat.log 10 n) n 0=(c,z) := pair
    simp [withInteger,nval,small,npos,digitsEq]
  · simp only [inputAt,Nat.mod_eq_of_lt (Nat.lt_pow_succ_log_self (by decide : 1<10) c),
      show k-Nat.log 10 c=z by omega,eq]
  · unfold countDigits; omega
  · unfold countDigits; omega
  · intro j hj
    rw [digits.2 j hj]
    exact digit_ascii _ (Nat.mod_lt _ (by decide))
  · intro h hh; exact column_step c k h (by omega) last

def smallReturn (bits : BitVec 64) (k c : ℕ) : Observation :=
  let n:=countDigits c
  ⟨decide (2^63≤bits.toNat),(k:ℤ)+1,n,
    (List.range n).map (fun j => 48+column c (Nat.log 10 c-j)) ++ [0]⟩

/-- Instantiate the actual small-loop return contract: allocation-relative
    end, sign, point, all digit bytes and the terminating NUL. -/
theorem small_public (bits : BitVec 64) (f u t : ℕ) (e : ℤ) (fa fb : Bool)
    (hf : 0<f) (hu : f<2^53) (bounds : -1074≤e ∧ e≤971)
    (factor : f=u*2^t) (odd : u%2=1) (be : 0≤e+t)
    (selected : tableDecade (value f e) (evalSSA (normalizedI f e)
      (normalized (normalizedI f e) (normalizedM f)) fa fb).2 < 15) (other : ℕ×ℤ) :
    ∃ n k c : ℕ, value f e=n ∧ k=Nat.log 10 n ∧
      smallReturn bits k c=decimalOutput bits (withInteger f e other) := by
  obtain ⟨n,k,c,z,nval,npos,ks,dec,pair,last,lg,first,len,_,_,letters,_⟩ :=
    small_witness f u t e fa fb hf hu bounds factor odd be selected other
  have initial := (old_entry_decade f e fa fb hf hu bounds).1
  rw [initial] at dec selected
  obtain ⟨m,eq,_,_,index⟩ := (mode_zero_gate f u t e fa fb hf hu bounds factor odd).mp ⟨be,selected⟩
  have same : m=n := by exact_mod_cast eq.symm.trans nval
  subst m
  have ks : k=Nat.log 10 n := by omega
  have bytes : (List.range (countDigits c)).map (fun j=>48+column c (Nat.log 10 c-j)) =
      (toString c).toList.map Char.toNat := by
    apply List.ext_getElem
    · rw [List.length_map,List.length_map,List.length_range,len]
    · intro j a b
      simp only [List.getElem_map,List.getElem_range]
      apply (letters j (by simpa using b)).symm
  have point : (k:ℤ)+1=((toString c).toList.length:ℤ)+z := by
    rw [len]; unfold countDigits; omega
  refine ⟨n,k,c,nval,ks,?_⟩
  rw [pair]
  dsimp only [smallReturn,decimalOutput]
  rw [bytes,point,←len]

#print axioms column_step
#print axioms small_witness
#print axioms small_public
end MarshalFloat.OldSmall
