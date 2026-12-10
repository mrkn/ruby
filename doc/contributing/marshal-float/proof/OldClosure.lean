import GayExponent
import EdgeCells

namespace LoadCheck.GayReader

def inside (denorm : Bool) (n : ℤ) : Prop :=
  1≤n ∧ (if denorm then n<2^52 else 2^52≤n ∧ n<2^53)

def interiorTarget (denorm : Bool) (w : ℤ) : Prop :=
  if denorm then 1≤w ∧ w<2^52-128 else 2^52+128<w ∧ w<2^53-128

theorem cut_or_interior (raw frac : ℕ) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    (raw=0 ∧ 2^52-128≤frac) ∨
    (raw≠0 ∧ (frac≤128 ∨ 2^52-128≤frac)) ∨
    interiorTarget (decide (raw=0)) (if raw=0 then frac else 2^52+(frac:ℤ)) := by
  unfold interiorTarget
  by_cases z : raw=0 <;> simp [z] <;> omega

private theorem frame (s : Bool) (w n : ℤ) (r : ℚ) (target : interiorTarget s w)
    (hw : cell r w) (pos : 1≤n) (near : gap r n≤34) : inside s n := by
  obtain ⟨lo,hi⟩:=gated_span r w n hw near
  cases s <;> simp [interiorTarget,inside] at * <;> omega

theorem interior_margin (w n : ℤ) (r : ℚ) (target : interiorTarget false w)
    (hw : cell r w) (near : gap r n≤34) : 2^52+64≤n ∧ n<2^53-64 := by
  obtain ⟨lo,hi⟩:=gated_span r w n hw near
  simp [interiorTarget] at target; omega

theorem exponent_delta (a b : ℕ) (bp : 0<b) (lower : b<a) (upper : a≤68*b) :
    b.log2≤a.log2 ∧ a.log2≤b.log2+7 := by
  have ap : 0<a := lt_trans bp lower
  refine ⟨(Nat.le_log2 ap.ne').mpr ((Nat.log2_self_le bp.ne').trans lower.le),?_⟩
  have h : b < 2^(b.log2+1) := Nat.lt_log2_self
  have j : a < 2^(b.log2+1)*128 := by omega
  have endp : 2^(b.log2+1)*128=2^(b.log2+1+7) := by rw [pow_add (2:ℕ) (b.log2+1) 7]; norm_num
  rw [endp] at j
  have := (Nat.log2_lt ap.ne').mpr j
  omega

structure Operands where
  left : ℕ
  right : ℕ
  half : ℕ

def fromCandidate (d : ℕ) (p e sc : ℤ) (z : ℕ) (n : ℤ) : Operands :=
  let a:=n.toNat/2^z
  let h:=align p (e+sc+z) sc ((n.toNat.log2:ℤ)+1-z)
  ⟨mulShift a h.b5 h.bb, mulShift d h.d5 h.bd, mulShift 1 h.b5 h.bs⟩

theorem physical_grid (d : ℕ) (p e sc : ℤ) (s : Bool) (n : ℤ) (z : ℕ)
    (g : inside s n) (el : -1074≤e) (es : s=true → e= -1074) (sn : 0≤sc)
    (split : n.toNat/2^z * 2^z = n.toNat) (width : z≤n.toNat.log2) :
    let o:=fromCandidate d p e sc z n
    let r:=(d:ℚ)*10^p/(2:ℚ)^e
    0<o.half ∧ (o.left<o.right ↔ (n:ℚ)<r) ∧
      (difference o.left o.right:ℚ)/o.half=2*gap r n := by
  have np:=g.1
  have npositive : n.toNat≠0 := by omega
  have nword : n.toNat<2^53 := by cases s <;> simp [inside] at g <;> omega
  have nl : n.toNat.log2<53 := (Nat.log2_lt npositive).mpr nword
  have ns : (n.toNat:ℚ)=(n:ℚ) := by exact_mod_cast (Int.toNat_of_nonneg (by omega : 0≤n))
  have grid : spacing (e+sc+z) sc ((n.toNat.log2:ℤ)+1-z)=e := by
    cases s with
    | true => have := es rfl; unfold spacing; omega
    | false =>
      have nh : 2^52≤n.toNat := by simp [inside] at g; omega
      have := (Nat.le_log2 npositive).mpr nh
      unfold spacing; omega
  have pp:=physical_operands (n.toNat/2^z) d p (e+sc+z) sc ((n.toNat.log2:ℤ)+1-z)
    ⟨by omega,by omega,by omega,sn⟩
  have base : (0:ℚ)<2^e := by positivity
  have xeq : ((n.toNat/2^z:ℕ):ℚ)*2^(e+sc+z-sc)=(n:ℚ)*2^e := by
    have q0 : ((n.toNat/2^z:ℕ):ℚ)*((2:ℚ)^z)=n.toNat := by exact_mod_cast split
    have q := q0.trans ns
    rw [show e+sc+(z:ℤ)-sc=(z:ℤ)+e by omega,zpow_add₀ (by norm_num : (2:ℚ)≠0),zpow_natCast,←mul_assoc,q]
  change 0<_ ∧ (_ ↔ _) ∧ _ at pp
  rw [xeq,grid] at pp
  refine ⟨pp.1,pp.2.1.trans ((lt_div_iff₀ base).symm),?_⟩
  refine pp.2.2.trans ?_
  unfold gap ulp
  rw [show (d:ℚ)*10^p/2^e-n=((d:ℚ)*10^p-n*2^e)/2^e by field_simp,abs_div,abs_of_pos base]
  ring

noncomputable def physicalStep (d : ℕ) (p e sc : ℤ) (s : Bool) (z : ℤ → ℕ)
    (allow : ℤ → ℤ → Bool) (n : ℤ) : Decision :=
  let o:=fromCandidate d p e sc (z n) n
  let a:=difference o.left o.right
  let up:=o.left<o.right
  if a≤o.half then
    .finish (if a=o.half ∧ n%2=1 then (if up then n+1 else n-1) else n)
  else
    let q:=oldDivision a o.half
    let k:=correction s n q
    let t:=if up then n+k else n-k
    if allow n t ∧ stopAfterAdd s q then .finish t else .repeat t

/-- For interior cells, this is the projection of the base reader's
    three physical Bigint operands. It permits every power-of-two
    factorization the d2b contract can return and every stricter exit
    guard. There is no correctness assumption on a parser or a quotient. -/
theorem interior_result (d : ℕ) (p e sc : ℤ) (s : Bool) (w c : ℤ)
    (z : ℤ → ℕ) (allow : ℤ → ℤ → Bool)
    (el : -1074≤e) (es : s=true → e= -1074) (sn : 0≤sc)
    (rep : ∀ n, inside s n → n.toNat/2^(z n)*2^(z n)=n.toNat ∧ z n≤n.toNat.log2)
    (target : interiorTarget s w)
    (rp : 1/2<(d:ℚ)*10^p/2^e) (hc : 1≤c)
    (initial : gap ((d:ℚ)*10^p/2^e) c≤34)
    (nearest : cell ((d:ℚ)*10^p/2^e) w) :
    runProbes (physicalStep d p e sc s z allow) 3 c=some w := by
  let r:=(d:ℚ)*10^p/2^e
  let good (n : ℤ):=1≤n ∧ gap r n≤34
  have facts (n : ℤ) (hn : good n) :=
    let ing:=frame s w n r target nearest hn.1 hn.2
    physical_grid d p e sc s n (z n) ing el es sn (rep n ing).1 (rep n ing).2
  have cut (n : ℤ) (hn : good n) :=
    let o:=fromCandidate d p e sc (z n) n
    let a:=difference o.left o.right
    have h:=facts n hn
    have bp : (0:ℚ)<o.half := by exact_mod_cast h.1
    have key : (a:ℚ)/o.half=2*gap r n := h.2.2
    have le : a≤o.half ↔ gap r n≤1/2 := by
      rw [←Nat.cast_le (α:=ℚ)]
      have eq:((a:ℚ)≤o.half) ↔ (a:ℚ)/o.half≤1 := by rw [div_le_iff₀ bp,one_mul]
      rw [eq,key]; constructor <;> intro u <;> linarith
    have mid : a=o.half ↔ gap r n=1/2 := by
      rw [←Nat.cast_inj (R:=ℚ)]
      have eq:((a:ℚ)=(o.half:ℚ)) ↔ (a:ℚ)/o.half=1 := by rw [div_eq_iff bp.ne',one_mul]
      rw [eq,key]; constructor <;> intro u <;> linarith
    And.intro le mid
  obtain ⟨n,run,near⟩:=driver_refinement r s good (physicalStep d p e sc s z allow) c ⟨hc,initial⟩ initial (by
    intro n hn hnnear
    simp only [physicalStep,addUnits,(cut n hn).1,(cut n hn).2,(facts n hn).2.1,hnnear,ite_true,r]) (by
    intro n hn far bound
    let o:=fromCandidate d p e sc (z n) n
    let a:=difference o.left o.right
    have hp:=facts n hn
    have gt : o.half<a := lt_of_not_ge (fun h=>(not_le_of_gt far) ((cut n hn).1.mp h))
    have aa : 0<a := hp.1.trans gt
    have qlo : (a:ℚ)/o.half=2*gap r n := hp.2.2
    have acc := rounded_ratio a o.half aa hp.1 (by rw [qlo]; linarith)
    rw [qlo] at acc
    let q:=oldDivision a o.half
    let k:=addUnits r n (correction s n q)
    have nb:=next_bound r n q s far acc
    have kp : 1≤k := by
      cases s with
      | true => exact scaled_positive r n q rp hn.1 far acc
      | false =>
        have near' := gated_span r w k nearest (by linarith : gap r k≤34)
        simp [interiorTarget] at target
        omega
    refine ⟨q,acc,⟨kp,by linarith⟩,?_⟩
    simp only [physicalStep,(cut n hn).1,not_le_of_gt far,ite_false,hp.2.1]
    change ((if allow n k ∧ stopAfterAdd s q then Decision.finish k else .repeat k)=.finish k ∧
      stopAfterAdd s q) ∨ (if allow n k ∧ stopAfterAdd s q then Decision.finish k else .repeat k)=.repeat k
    split <;> simp_all)
  rwa [cell_identifies r n w near nearest] at run

#print axioms cut_or_interior
#print axioms exponent_delta
#print axioms physical_grid
#print axioms interior_result
end LoadCheck.GayReader
