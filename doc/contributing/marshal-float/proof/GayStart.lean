import Significant

namespace LoadCheck.GayReader

abbrev Factor := ℚ × ℚ
def admissible (t : Factor) : Prop :=
  0<t.2 ∧ 1-eps≤t.1/t.2 ∧ t.1/t.2≤1+eps
instance (t : Factor) : Decidable (admissible t) := by unfold admissible; infer_instance

inductive Stage where
  | small (minus : Bool) (i : ℕ)
  | large (minus : Bool) (i : ℕ)

def tenExp : Stage → ℤ
  | .small m i => if m then -(i:ℤ) else (i:ℤ)
  | .large m i => if m then -(16*(2:ℤ)^i) else 16*(2:ℤ)^i

def twoExp : Stage → ℕ
  | .large true 4 => 106
  | _ => 0

def operand (s : Stage) : ℚ := match s with
  | .small m i => if m then (startWord (tens[i]!))⁻¹ else startWord (tens[i]!)
  | .large m i => startWord (if m then tinytens[i]! else bigtens[i]!)

def factorPair (s : Stage) : Factor := (operand s,(10:ℚ)^(tenExp s)*(2:ℚ)^(twoExp s))
def validStage : Stage → Bool
  | .small _ i => decide (i<16)
  | .large _ i => decide (i<5)

def schedule (p : ℤ) : List Stage :=
  let k:=p.natAbs
  let m:=decide (p<0)
  (if k%16=0 then [] else [Stage.small m (k%16)])++
    (((List.range 5).filter (fun j=>(k/16).testBit j)).map (Stage.large m))

def factors (p : ℤ) := (schedule p).map factorPair
def raised (p : ℤ) : ℚ := if p≤ -256 then 2^106 else 1
def nominal (ts : List Factor) := (ts.map Prod.snd).prod

private def checkRow (p : ℤ) : Bool :=
  let ts:=schedule p
  decide (ts.length≤6 ∧ (ts.map tenExp).sum=p ∧
    (ts.map twoExp).sum=(if p≤ -256 then 106 else 0)) && ts.all validStage

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem rows : (List.range 652).all (fun i=>checkRow ((i:ℤ)-343))=true := by decide +kernel

private theorem stage_correct (s : Stage) (ok : validStage s=true) : admissible (factorPair s) := by
  cases s with
  | small m i =>
    have bound : i<16 := of_decide_eq_true ok
    have eq:=of_decide_eq_true (List.all_eq_true.mp actual_start_tables.1 i (List.mem_range.mpr (by omega)))
    change startWord (tens[i]!)=(10:ℚ)^i at eq
    have self (x : ℚ) (pos : 0<x) : admissible (x,x) := by
      change 0<x ∧ 1-eps≤x/x ∧ x/x≤1+eps
      rw [div_self pos.ne']
      exact ⟨pos,by norm_num [eps],by norm_num [eps]⟩
    cases m with
    | false =>
      change admissible (startWord (tens[i]!),(10:ℚ)^(i:ℤ)*2^(0:ℕ))
      rw [eq]; simp only [zpow_natCast,pow_zero,mul_one]; exact self _ (by positivity)
    | true =>
      change admissible ((startWord (tens[i]!))⁻¹,(10:ℚ)^(-(i:ℤ))*2^(0:ℕ))
      rw [eq]; simp only [zpow_neg,zpow_natCast,pow_zero,mul_one]; exact self _ (by positivity)
  | large m i =>
    have bound : i<5 := of_decide_eq_true ok
    have eq:=of_decide_eq_true (List.all_eq_true.mp actual_start_tables.2 i (List.mem_range.mpr bound))
    let e:ℤ:=16*(2:ℤ)^i
    change |startWord (bigtens[i]!)/(10:ℚ)^e-1|≤eps ∧
      |startWord (tinytens[i]!)/((10:ℚ)^(-e)*(if i=4 then 2^106 else 1))-1|≤eps at eq
    cases m with
    | false =>
      obtain ⟨lo,hi⟩:=abs_le.mp eq.1
      simp only [admissible,factorPair,operand,tenExp,twoExp,Bool.false_eq_true,ite_false,pow_zero,mul_one]
      change 0<(10:ℚ)^e ∧ _
      exact ⟨by positivity,by linarith,by linarith⟩
    | true =>
      obtain ⟨lo,hi⟩:=abs_le.mp eq.2
      have hs : twoExp (.large true i)=(if i=4 then 106 else 0) := by interval_cases i <;> rfl
      have tw : (2:ℚ)^(if i=4 then (106:ℕ) else 0)=(if i=4 then 2^106 else 1) := by split <;> simp_all
      simp only [admissible,factorPair,operand,tenExp,hs,tw,ite_true]
      change 0<(10:ℚ)^(-e)*(if i=4 then 2^106 else 1) ∧ _
      exact ⟨by split <;> positivity,by linarith,by linarith⟩

private theorem product (ts : List Stage) : nominal (ts.map factorPair)=
    (10:ℚ)^(ts.map tenExp).sum*(2:ℚ)^(ts.map twoExp).sum := by
  induction ts with
  | nil => simp [nominal]
  | cons t ts ih =>
    change (10:ℚ)^(tenExp t)*2^(twoExp t)*nominal (ts.map factorPair)=_
    simp only [List.map_cons,List.sum_cons,zpow_add₀ (by norm_num : (10:ℚ)≠0),pow_add,ih]
    ring

theorem start_factors (p : ℤ) (lo : -343≤p) (hi : p≤308) :
    (factors p).length≤6 ∧ nominal (factors p)=(10:ℚ)^p*raised p ∧
      ∀ t∈factors p, admissible t := by
  have key:= List.all_eq_true.mp rows (p+343).toNat (List.mem_range.mpr (by omega))
  rw [Int.toNat_of_nonneg (by omega),show p+343-343=p by omega] at key
  obtain ⟨a,b⟩:=Bool.and_eq_true_iff.mp key
  obtain ⟨len,num,sc⟩:=of_decide_eq_true a
  refine ⟨by simpa only [factors,List.length_map] using len,?_,?_⟩
  · rw [factors,product,num,sc]; unfold raised; split <;> simp_all
  · intro t ht
    obtain ⟨s,hs,rfl⟩:=List.mem_map.mp ht
    exact stage_correct s (List.all_eq_true.mp b s hs)

noncomputable def calcFactors (x : ℚ) (ts : List Factor) := ts.foldl (fun v f=>significant 2 52 (v*f.1)) x

private theorem form (x : ℚ) (ts : List Factor) (xp : 0<x) (good : ∀ f∈ts, admissible f) :
    ∃ g : List ℚ, g.length=2*ts.length ∧
      (∀ t∈g, 1-eps≤t ∧ t≤1+eps) ∧ calcFactors x ts=x*nominal ts*g.prod := by
  induction ts generalizing x with
  | nil => exact ⟨[],by simp,by simp,by simp [calcFactors,nominal]⟩
  | cons f ts ih =>
    obtain ⟨ideal,lo,hi⟩:=good f (by simp)
    let a:=f.1/f.2
    let v:=significant 2 52 (x*f.1)
    let b:=v/(x*f.1)
    have epsSmall : 0<1-eps := by norm_num [eps]
    have ap : 0<a := lt_of_lt_of_le epsSmall lo
    have act : 0<f.1 := by simpa only [a,div_mul_cancel₀ _ ideal.ne'] using mul_pos ap ideal
    have val:=mul_pos xp act
    have rnd:=rn_relative _ val
    have bp : 0<b := lt_of_lt_of_le epsSmall rnd.1
    have vp : 0<v := by simpa only [b,div_mul_cancel₀ _ val.ne'] using mul_pos bp val
    obtain ⟨g,len,gr,run⟩:=ih v vp (fun t ht=>good t (by simp [ht]))
    refine ⟨a::b::g,by simp; omega,?_,?_⟩
    · intro t ht
      rcases List.mem_cons.mp ht with rfl|rest
      · exact ⟨lo,hi⟩
      rcases List.mem_cons.mp rest with rfl|tail
      · exact rnd
      · exact gr _ tail
    · change calcFactors v ts=x*(f.2*nominal ts)*(a*(b*g.prod))
      rw [run]; dsimp only [a,b]; field_simp

/-- The C reader's head multiplication is exact even for 17 digits.
    Each of the two integer operands preceding the final addition fits
    the binary64 significand after its powers of two have been removed. -/
theorem head_product (y k : ℕ) (small : y<10^9) (nk : k≤8) : exactNat (y*10^k) := by
  refine ⟨y*5^k,k,?_,?_⟩
  · have bound:=Nat.pow_le_pow_right (by decide : 0<5) nk
    have h:=Nat.mul_le_mul (Nat.le_of_lt small) bound
    exact h.trans_lt (by decide)
  · rw [mul_assoc,←mul_pow]; norm_num

/-- The starting estimate using the actual binary table and normal RNE
    operations, including the 2^106 scaled negative-exponent path.
    The conversion back from a bounded-exponent machine operation, its
    overflow clamp and the subnormal bit masking are separate steps. -/
theorem starting_bound (d : ℕ) (p : ℤ) (u : ℚ) (dp : 0<d) (lo : -343≤p) (hi : p≤308)
    (up : 0<u) (size : (d:ℚ)*10^p≤2^53*u) :
    |calcFactors (significant 2 52 d) (factors p)/raised p-(d:ℚ)*10^p|<33*u := by
  have positive : (0:ℚ)<d := by exact_mod_cast dp
  have first:=rn_relative _ positive
  let a:=significant 2 52 d/(d:ℚ)
  have initial : 0<significant 2 52 d := by
    have a0 : 0<a := lt_of_lt_of_le (by norm_num [eps]) first.1
    simpa only [a,div_mul_cancel₀ _ positive.ne'] using mul_pos a0 positive
  obtain ⟨len,nom,ad⟩:=start_factors p lo hi
  obtain ⟨g,gl,good,body⟩:=form _ (factors p) initial ad
  have rp : 0<raised p := by unfold raised; split <;> norm_num
  have eq : calcFactors (significant 2 52 d) (factors p)/raised p=
      ((d:ℚ)*10^p)*(a::g).prod := by
    rw [body,nom,List.prod_cons]; dsimp only [a]; field_simp
  rw [eq]
  apply estimate_error _ _ _ up (by positivity) size
  · simp; omega
  · intro t ht; rcases List.mem_cons.mp ht with rfl|ht
    · exact first
    · exact good _ ht

#print axioms start_factors
#print axioms head_product
#print axioms starting_bound
end LoadCheck.GayReader
