import CWordResult
namespace MarshalFloat.Words
open Gay

private theorem scale_choice (r s lo hi p n : ℕ) (even : Bool) (hn : 0<n) :
    select (r*n) (s*n) (lo*n) (hi*n) p even=select r s lo hi p even := by
  unfold select
  simp only [←Nat.mul_sub_right_distrib,←Nat.mul_assoc,Nat.mul_left_inj hn.ne',
    Nat.mul_lt_mul_right hn,Nat.mul_eq_zero,hn.ne',or_false]

private theorem scale_bounded (j s p r lo hi n : ℕ) (even : Bool) (hn : 0<n) :
    bounded j (s*n) p (r*n) (lo*n) (hi*n) even=bounded j s p r lo hi even := by
  induction j generalizing p r lo hi with
  | zero => rfl
  | succ j ih =>
    rw [bounded,bounded,scale_choice _ _ _ _ _ _ _ hn]
    cases sel:select r s lo hi (p%10) even with
    | lower | upper => rfl
    | nextDigit =>
      simp only [←Nat.mul_assoc,Nat.mul_div_mul_right _ _ hn,Nat.mul_mod_mul_right,ih]

def atFirst (j b s lo hi : ℕ) (even : Bool) := bounded j s (b/s) (b%s) lo hi even

private theorem start_scaled (j b s lo hi n : ℕ) (even : Bool) (hn : 0<n) :
    atFirst j (b*n) (s*n) (lo*n) (hi*n) even=atFirst j b s lo hi even := by
  unfold atFirst
  rw [Nat.mul_div_mul_right _ _ hn,Nat.mul_mod_mul_right,scale_bounded _ _ _ _ _ _ _ _ hn]

theorem same_ratios (j b s lo hi b' s' lo' hi' : ℕ) (even : Bool)
    (hs : 0<s) (ht : 0<s') (numEq : b*s'=b'*s) (lowEq : lo*s'=lo'*s) (highEq : hi*s'=hi'*s) :
    atFirst j b s lo hi even=atFirst j b' s' lo' hi' even := by
  rw [←start_scaled j b s lo hi s' even ht,←start_scaled j b' s' lo' hi' s even hs,
      numEq,lowEq,highEq,Nat.mul_comm s s']

private theorem common_margin {f s b m : ℕ} {e k : ℤ}
    (g : Grid f e k s (b/s) (b%s) m) : m*den e k=margin e k*s := by
  have ref:=initial f e k
  let u:ℚ:=ulp e*10^(-k)
  have a : (2:ℚ)*m=u*s := g.scale
  have d : (2:ℚ)*(margin e k)=u*(den e k) := ref.scale
  have x : ((2:ℚ)*m)*(den e k)=((2:ℚ)*(margin e k))*s := by rw [a,d]; ring
  have eq : (m:ℚ)*(den e k)=(margin e k:ℚ)*s := by linarith only [x]
  exact_mod_cast eq

/-- A regular working grid can use any common factors in its old Bigints.
    This covers the smallest subnormals as well. -/
theorem all_regular_payload (s b m : List ℕ) (f : ℕ) (e : ℤ) (neg : Bool)
    (ds : PosRep s) (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28) (br : Rep b) (mr : PosRep m)
    (g : Grid f e (leading f e) (num s) (num b/num s) (num b%num s) (num m))
    (lead : num s≤num b ∧ num b<10*num s) (fr : binary64.Regular f e) :
    (runArrays 17 b s m m 0 (decide (f%2=0))).map (fun z => floatWire neg (finish (leading f e) z))=
      some (floatWire neg (newDecimal f e)) := by
  let k:=leading f e
  let s0:=den e k
  let m0:=margin e k
  let a:=2*f*m0
  let ev:=decide (f%2=0)
  have denpos : 0<s0 := by dsimp [s0,den]; positivity
  have marginpos : 0<m0 := by dsimp [m0,margin]; positivity
  have mg : num m*s0=m0*num s := common_margin g
  have cent : num b=2*f*num m := (Nat.div_add_mod' (num b) (num s)).symm.trans g.center
  have mid : num b*s0=a*num s := by rw [cent,Nat.mul_assoc,mg]; dsimp only [a]; ring
  have matchGrid:=same_ratios 17 (num b) (num s) (num m) (num m) a s0 m0 m0 ev ds.pos denpos mid mg mg
  have run:=loop_exact 17 s ds top b m m 0 f ev br mr mr lead.2 (by simpa using cent)
  simp only [Nat.mul_zero,Nat.zero_add] at run
  change runArrays 17 b s m m 0 ev=atFirst 17 (num b) (num s) (num m) (num m) ev at run
  rw [matchGrid] at run
  have valid:=word_buffer s b m m f ev ds top br mr mr lead cent fr.sig_lt (Or.inl rfl)
  rw [run] at valid
  cases out:atFirst 17 a s0 m0 m0 ev with
  | none => contradiction
  | some pair =>
    obtain ⟨v,n⟩:=pair
    have emit:=bounded_emits 17 s0 (a/s0) (a%s0) m0 m0 v n ev out
    have numeric:=result_of_run emit (Nat.mod_lt _ denpos) marginpos
    have prev : oldRaw f e k=finish k (v,n) := congrArg (finish k) numeric
    change (runArrays 17 b s m m 0 ev).map _=_
    rw [run,out]
    change some (floatWire neg (finish k (v,n)))=_
    rw [←prev]
    exact congrArg some (all_regular_wire f e neg fr)

/-- The doubled denominator in powerState models unequal margins. At the
    minimum normal exponent the source keeps the two margins equal. -/
theorem power_payload (i : ℕ) (valid_i : i<2046) (s b lo hi : List ℕ) (neg : Bool)
    (ds : PosRep s) (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28) (br : Rep b) (lr : PosRep lo) (hr : PosRep hi)
    (g : Grid (2^52) ((i:ℤ)-1074) (leading (2^52) ((i:ℤ)-1074)) (num s) (num b/num s) (num b%num s) (num hi))
    (lead : num s≤num b ∧ num b<10*num s)
    (normal : if ((i:ℤ)-1074)= -1074 then num lo=num hi else num hi=2*num lo) :
    let e:ℤ:=(i:ℤ)-1074
    (runArrays 17 b s lo hi 0 true).map (fun z => floatWire neg (withInteger (2^52) e (finish (leading (2^52) e) z))) =
      some (floatWire neg (newPower e)) := by
  let e:ℤ:=(i:ℤ)-1074
  let k:=leading (2^52) e
  let s0:=2*den e k
  let hi0:=2*margin e k
  let lo0:=if e= -1074 then hi0 else hi0/2
  let a:=2*2^52*hi0
  have denpos : 0<s0 := by dsimp only [s0,den]; positivity
  have hipos : 0<hi0 := by dsimp only [hi0,margin]; positivity
  have lopos : 0<lo0 := by dsimp only [lo0]; split; exact hipos; dsimp only [hi0,margin]; rw [Nat.mul_div_cancel_left _ (by decide : 0<2)]; positivity
  have mg : num hi*den e k=margin e k*num s := common_margin g
  have upper : num hi*s0=hi0*num s := calc
    _ = 2*(num hi*den e k) := by dsimp only [s0]; ring
    _ = _ := by rw [mg]; dsimp only [hi0]; ring
  change (if e= -1074 then num lo=num hi else num hi=2*num lo) at normal
  have split : (num lo=num hi ∨ (num hi=2*num lo ∧ 2^52=(2^52:ℕ))) ∧ num lo*s0=lo0*num s := by
    by_cases eq:e= -1074
    · simp only [eq,ite_true] at normal
      exact ⟨Or.inl normal,by simpa only [lo0,eq,ite_true,normal] using upper⟩
    · simp only [eq,ite_false] at normal
      refine ⟨Or.inr ⟨normal,rfl⟩,?_⟩
      change num lo*s0=(if e= -1074 then hi0 else hi0/2)*num s
      rw [ite_eq_right eq,show hi0/2=margin e k by dsimp only [hi0]; omega]
      rw [normal] at upper
      change 2*num lo*s0=(2*margin e k)*num s at upper
      rw [Nat.mul_assoc,Nat.mul_assoc] at upper
      omega
  have center : num b=2*2^52*num hi := (Nat.div_add_mod' (num b) (num s)).symm.trans g.center
  have mid : num b*s0=a*num s := by rw [center,Nat.mul_assoc,upper]; dsimp only [a]; ring
  have same:=same_ratios 17 (num b) (num s) (num lo) (num hi) a s0 lo0 hi0 true ds.pos denpos mid split.2 upper
  have run:=loop_exact 17 s ds top b lo hi 0 (2^52) true br lr hr lead.2 (by simpa using center)
  simp only [Nat.mul_zero,Nat.zero_add] at run
  change runArrays 17 b s lo hi 0 true=atFirst 17 (num b) (num s) (num lo) (num hi) true at run
  rw [same] at run
  have terminates:=word_buffer s b lo hi (2^52) true ds top br lr hr lead center (by decide) split.1
  rw [run] at terminates
  cases out:atFirst 17 a s0 lo0 hi0 true with
  | none => contradiction
  | some pair =>
    obtain ⟨v,n⟩:=pair
    have emit:=bounded_emits 17 s0 (a/s0) (a%s0) lo0 hi0 v n true out
    have numeric:=result_of_run emit (Nat.mod_lt _ denpos) lopos
    have old : oldPower e=finish k (v,n) := congrArg (finish k) numeric
    change (runArrays 17 b s lo hi 0 true).map _=_
    rw [run,out]
    change some (floatWire neg (withInteger (2^52) e (finish k (v,n))))=_
    rw [←old]; exact congrArg some (all_power_wire i neg valid_i)

#print axioms power_payload

#print axioms same_ratios
#print axioms all_regular_payload
end MarshalFloat.Words
