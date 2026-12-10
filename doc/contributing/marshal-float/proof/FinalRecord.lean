import CallDomain

namespace MarshalFloat.Compiled
open Gay Target Target.NumericJoin

private def specialRecord (s : String) : List UInt8 :=
  [4,8,102,(s.length+5).toUInt8]++s.toList.map (fun c=>c.toNat.toUInt8)

private def fields (raw frac : ℕ) (neg : Bool) : List UInt8 :=
  if raw=2047 then specialRecord (if frac=0 then (if neg then "-inf" else "inf") else "nan")
  else if raw=0 ∧ frac=0 then specialRecord (if neg then "-0" else "0")
  else floatWire neg (targetDecimal raw frac)

/-- Relate the standalone record to the earlier independent Marshal 4.8
    model, including biased exponent extraction and the smallest normal. -/
private theorem from_bits (bits : BitVec 64) :
    let m:=bits.toNat%2^63
    dumpBits .zmij bits=fields (m/2^52) (m%2^52) (decide (2^63≤bits.toNat)) := by
  let n:=bits.toNat
  let m:=n%2^63
  let r:=m/2^52
  let f:=m%2^52
  let neg:=decide (2^63≤n)
  have exp : n/2^52%2048=r := by dsimp [r,m]; omega
  have frac : n%2^52=f := by dsimp [f,m]; omega
  change (if n/2^52%2048=2047 then (if n%2^52=0 then specialRecord (if neg then "-inf" else "inf") else specialRecord "nan")
    else if n/2^52%2048=0 then (if n%2^52=0 then specialRecord (if neg then "-0" else "0")
      else floatWire neg (newDecimal (n%2^52) (-1074)))
    else if n%2^52=0 then floatWire neg (newPower (((n/2^52%2048-1:ℕ):ℤ)-1074))
    else floatWire neg (newDecimal (2^52+n%2^52) ((n/2^52%2048:ℕ)-1075)))=fields r f neg
  rw [exp,frac]
  by_cases inf:r=2047
  · by_cases z:f=0 <;> simp [inf,z,fields]
  by_cases zero:r=0
  · by_cases z:f=0 <;> simp [inf,zero,z,fields,targetDecimal]
  have shift : ((r-1:ℕ):ℤ)-1074=(r:ℤ)-1075 := by omega
  by_cases z:f=0 <;> simp [inf,zero,z,fields,targetDecimal,shift]

theorem new_record (bits : BitVec 64) : dumpWith publicRun bits=some (dumpBits .zmij bits) := by
  let m:=bits.toNat%2^63
  let r:=m/2^52
  let f:=m%2^52
  let neg:=decide (2^63≤bits.toNat)
  have exp : r≤2047 := by dsimp [r,m]; omega
  have sum : f+2^52*r=m := Nat.mod_add_div _ _
  rw [from_bits,dumpWith]
  by_cases zero:m=0
  · rw [ite_eq_left zero]
    change some _=some (fields r f neg)
    have rr : r=0 := by dsimp [r]; rw [zero]
    have ff : f=0 := by dsimp [f]; rw [zero]
    rw [←show neg=decide (2^63≤bits.toNat) from rfl]
    cases neg <;> rw [rr,ff] <;> rfl
  rw [ite_eq_right zero]
  by_cases fin:m<2047*2^52
  · rw [ite_eq_left fin,zmij_public_result bits fin zero,Option.map_some,serialize_decimal]
    change some (floatWire neg (targetDecimal r f))=some (fields r f neg)
    have small : r<2047 := (Nat.div_lt_iff_lt_mul (by decide)).mpr fin
    have nz : ¬(r=0 ∧ f=0) := by omega
    simp [fields,small.ne,nz]
  · rw [ite_eq_right fin]
    have rr : r=2047 := by dsimp [r] at *; omega
    change (if f=0 then some _ else some _)=some (fields r f neg)
    rw [←show neg=decide (2^63≤bits.toNat) from rfl]
    by_cases z:f=0 <;> cases neg <;> simp only [fields,rr,ite_true,z,ite_false] <;> rfl

theorem old_record (bits : BitVec 64) (fa fb : Bool) :
    dumpWith (fun b=>oldPublic b fa fb) bits=some (dumpBits .gay bits) := by
  obtain ⟨bytes,old,new⟩:=pinned_bytes bits fa fb
  rw [bytes_equal]
  exact old.trans (new.symm.trans (new_record bits))

#print axioms new_record
#print axioms old_record
end MarshalFloat.Compiled
