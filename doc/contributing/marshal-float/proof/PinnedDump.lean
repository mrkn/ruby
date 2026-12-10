import OldPublic
import FloatDump

namespace MarshalFloat.Compiled
open Words Gay OldSmall Target Target.NumericJoin CEstimate IEEEGrid

def splitOdd (f : ℕ) : ℕ×ℕ :=
  if 0<f ∧ f%2=0 then
    let z:=splitOdd (f/2)
    (z.1,z.2+1)
  else (f,0)
termination_by f
decreasing_by omega

theorem split_spec (f : ℕ) (fp : 0<f) :
    f=(splitOdd f).1*2^(splitOdd f).2 ∧ (splitOdd f).1%2=1 := by
  induction f using Nat.strong_induction_on with
  | ind f ih =>
    rw [splitOdd]
    split
    next h =>
      have low : 0<f/2 := by omega
      obtain ⟨eq,odd⟩:=ih (f/2) (by omega) low
      dsimp only
      rw [pow_succ,←Nat.mul_assoc,←eq]
      exact ⟨by omega,odd⟩
    next h => simp; omega

theorem split_unique (u t : ℕ) (odd : u%2=1) : splitOdd (u*2^t)=(u,t) := by
  induction t with
  | zero => simp only [pow_zero,Nat.mul_one]; rw [splitOdd,ite_eq_right (by omega)]
  | succ t ih =>
    let n:=u*2^t
    have pos : 0<n := Nat.mul_pos (by omega) (by positivity)
    rw [pow_succ,←Nat.mul_assoc,splitOdd,ite_eq_left (show 0<n*2 ∧ n*2%2=0 by omega)]
    change ((splitOdd (n*2/2)).1,(splitOdd (n*2/2)).2+1)=(u,t+1)
    rw [Nat.mul_div_cancel _ (by decide : 0<2)]
    exact congrArg (fun pair : ℕ×ℕ=>(pair.1,pair.2+1)) ih

def smallOutput (bits : BitVec 64) (k n : ℕ) :=
  (CSmall.fixedLoop (k+1) n (10^k) 0).map (fun z=>smallReturn bits k z.1)

theorem selected_output (bits : BitVec 64) (f u t : ℕ) (e : ℤ) (fa fb : Bool)
    (fp : 0<f) (fbnd : f<2^53) (ef : -1074≤e ∧ e≤971) (factor : f=u*2^t) (odd : u%2=1)
    (gate : 0≤e+t ∧ tableDecade (_root_.value f e) (estimate f e fa fb)<15) (other : ℕ×ℤ) :
    let x:=_root_.value f e
    let k:=tableDecade x (estimate f e fa fb)
    smallOutput bits k.toNat (x.num.toNat/x.den) = some (decimalOutput bits (withInteger f e other)) := by
  let k:=tableDecade (_root_.value f e) (estimate f e fa fb)
  have ssa:= (old_entry_decade f e fa fb fp fbnd ef).1
  obtain ⟨m,meq,_,limit,stored⟩:=
    (mode_zero_gate f u t e fa fb fp fbnd ef factor odd).mp ⟨gate.1,by rw [←ssa];exact gate.2⟩
  have dec : k=Nat.log 10 m := by rw [←ssa] at stored; exact stored
  obtain ⟨n,j,c,z,nval,positive,_,jval,pair,_,lg,_,length,_,_,letters,_⟩:=
    small_witness f u t e fa fb fp fbnd ef factor odd gate.1 gate.2 other
  have same : m=n := by exact_mod_cast meq.symm.trans nval
  subst m
  change (j:ℤ)=k at jval
  have log : j=Nat.log 10 n := by omega
  subst j
  have integer : (integerDigits (Nat.log 10 n) n 0).1=c := by
    cases p : integerDigits (Nat.log 10 n) n 0 with
    | mk d t0 =>
      simpa [withInteger,nval,positive,limit,p] using congrArg Prod.fst pair
  have chars : (List.range (countDigits c)).map (fun j=>48+c/10^(Nat.log 10 c-j)%10) =
      (toString c).toList.map Char.toNat := by
    apply List.ext_getElem
    · rw [List.length_map,List.length_map,List.length_range,length]
    · intro j a b
      simp only [List.getElem_map,List.getElem_range]
      exact (letters j (by simpa using b)).symm
  have point : (Nat.log 10 n:ℤ)+1=((toString c).toList.length:ℤ)+z := by
    rw [length]; unfold countDigits; omega
  change smallOutput bits k.toNat ((_root_.value f e).num.toNat/(_root_.value f e).den)=_
  rw [dec,nval]
  simp only [Int.toNat_natCast,Rat.num_natCast,Rat.den_natCast,Nat.div_one,Int.toNat_natCast]
  rw [smallOutput,CSmall.fixed_terminates _ _ _ (Nat.lt_pow_succ_log_self (by decide) n) limit,
      Option.map_some,integer,pair]
  dsimp only [smallReturn,decimalOutput]
  change some (Observation.mk _ ((Nat.log 10 n:ℤ)+1) (countDigits c)
    (((List.range (countDigits c)).map (fun j=>48+c/10^(Nat.log 10 c-j)%10))++[0]))=_
  rw [chars,point,←length]

def oldPublic (bits : BitVec 64) (fa fb : Bool) : Option Observation :=
  let m:=bits.toNat%2^63
  let raw:=m/2^52
  let frac:=m%2^52
  let f:=sig raw frac
  let e:=exp2 raw
  let ut:=splitOdd f
  let x:=_root_.value f e
  let k0:=estimate f e fa fb
  let k:=tableDecade x k0
  if 0≤e+ut.2 ∧ k<15 then smallOutput bits k.toNat (x.num.toNat/x.den)
  else largeOutput bits (startHeap ut.1 ut.2 e k0 k (asymmetry raw frac)) (decide (f%2=0))

theorem finite_return (bits : BitVec 64) (fa fb : Bool)
    (finite : bits.toNat%2^63<2047*2^52) (nz : bits.toNat%2^63≠0) :
    oldPublic bits fa fb=publicRun bits ∧ ∃ o, publicRun bits=some o := by
  let m:=bits.toNat%2^63
  let raw:=m/2^52
  let frac:=m%2^52
  let f:=sig raw frac
  let e:=exp2 raw
  let u:=(splitOdd f).1
  let t:=(splitOdd f).2
  have hr : raw<2047 := (Nat.div_lt_iff_lt_mul (by decide)).mpr finite
  have fr : frac<2^52 := Nat.mod_lt _ (by decide)
  have sum : frac+2^52*raw=m := Nat.mod_add_div _ _
  change m≠0 at nz
  have nonzero : raw≠0 ∨ frac≠0 := by omega
  have fp : 0<f := by dsimp [f,sig]; split <;> omega
  have fbnd : f<2^53 := by dsimp [f,sig]; split <;> omega
  have ef : -1074≤e ∧ e≤971 := by dsimp [e,exp2]; split <;> omega
  have parts:=split_spec f fp
  have zr : publicRun bits=some (decimalOutput bits (oldPair raw frac)) := same_public_fields bits finite nz
  refine ⟨?_,⟨_,zr⟩⟩
  rw [zr]
  dsimp only [oldPublic]
  by_cases gate : 0≤e+t ∧ tableDecade (_root_.value f e) (estimate f e fa fb)<15
  · rw [ite_eq_left gate]
    rw [model_fields]
    exact selected_output bits f u t e fa fb fp fbnd ef parts.1 parts.2 gate _
  · rw [ite_eq_right gate]
    exact large_return bits raw frac f u t e fa fb hr fr nonzero rfl rfl ef fp fbnd parts.1 parts.2 gate

private def record (payload : List Char) : List UInt8 :=
  [4,8,102,(payload.length+5).toUInt8] ++ payload.map (fun c=>c.toNat.toUInt8)

/-- The caller takes exactly the bytes before the returned end pointer. -/
def serialize (o : Observation) : List UInt8 :=
  let ds:=(o.bytesWithNul.take o.endOffset).map Char.ofNat
  let fraction:=fun (cs : List Char)=>if cs.isEmpty then [] else '.'::cs
  let body:=if o.point < -3 ∨ (o.endOffset:ℤ)<o.point then
      ds.take 1 ++ fraction (ds.drop 1) ++ ['e'] ++ (toString (o.point-1)).toList
    else if 0<o.point then ds.take o.point.toNat ++ fraction (ds.drop o.point.toNat)
    else ['0','.'] ++ List.replicate (-o.point).toNat '0' ++ ds
  record ((if o.negative then ['-'] else [])++body)

theorem serialize_decimal (bits : BitVec 64) (d : ℕ×ℤ) :
    serialize (decimalOutput bits d)=floatWire (decide (2^63≤bits.toNat)) d := by
  let ds:=(toString d.1).toList
  have take : ((ds.map Char.toNat)++[0]).take ds.length = ds.map Char.toNat := by
    conv_lhs => arg 1; rw [←List.length_map (f:=Char.toNat) (as:=ds)]
    exact List.take_left
  have letters : (ds.map Char.toNat).map Char.ofNat=ds := by
    simp [List.map_map,Function.comp_def]
  simp only [serialize,decimalOutput,←show ds=(toString d.1).toList from rfl,take,letters]
  rfl

def dumpWith (finiteWriter : BitVec 64 → Option Observation) (bits : BitVec 64) : Option (List UInt8) :=
  let m:=bits.toNat%2^63
  let neg:=decide (2^63≤bits.toNat)
  if m=0 then some (record (if neg then "-0" else "0").toList)
  else if m<2047*2^52 then (finiteWriter bits).map serialize
  else if m%2^52=0 then some (record (if neg then "-inf" else "inf").toList)
  else some (record "nan".toList)

/-- Both fixed writers return a record on every binary64 bit pattern. The
    only shared finite continuation consumes their complete observed result. -/
theorem pinned_bytes (bits : BitVec 64) (fa fb : Bool) :
    ∃ bytes, dumpWith (fun w=>oldPublic w fa fb) bits=some bytes ∧
      dumpWith publicRun bits=some bytes := by
  unfold dumpWith
  dsimp only
  split
  next => exact ⟨_,rfl,rfl⟩
  next nz =>
    split
    next finite =>
      obtain ⟨eq,o,ret⟩:=finite_return bits fa fb finite nz
      rw [eq,ret]
      exact ⟨_,rfl,rfl⟩
    next =>
      split <;> exact ⟨_,rfl,rfl⟩

theorem no_pinned_witness (fa fb : Bool) : ¬∃ bits : BitVec 64,
    dumpWith (fun w=>oldPublic w fa fb) bits ≠ dumpWith publicRun bits := by
  rintro ⟨bits,ne⟩
  obtain ⟨_,a,b⟩:=pinned_bytes bits fa fb
  exact ne (a.trans b.symm)

#print axioms split_unique
#print axioms selected_output
#print axioms finite_return
#print axioms serialize_decimal
#print axioms pinned_bytes
#print axioms no_pinned_witness
end MarshalFloat.Compiled
