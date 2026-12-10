import CDigitIR
import FloatDump
namespace MarshalFloat.CDigits
/-- The low and high u32 lanes after or/shl in little endian. -/
theorem pack32 (q r : BitVec 64) (hq : q >>> 32 = 0) :
    (((r <<< 32) ||| q).extractLsb' 0 32 = q.extractLsb' 0 32) ∧
    (((r <<< 32) ||| q).extractLsb' 32 32 = r.extractLsb' 0 32)  := by
  have qs := congrArg BitVec.toNat hq
  simp only [BitVec.toNat_ushiftRight,Nat.shiftRight_eq_div_pow] at qs
  have x0 : (r <<< 32).extractLsb' 0 32 = 0 := by
    apply BitVec.eq_of_toNat_eq
    norm_num [BitVec.extractLsb'_toNat,BitVec.toNat_shiftLeft,Nat.shiftLeft_eq,Nat.shiftRight_eq_div_pow]
  have x1 : (r <<< 32).extractLsb' 32 32 = r.extractLsb' 0 32 := by
    apply BitVec.eq_of_toNat_eq
    norm_num [BitVec.extractLsb'_toNat,BitVec.toNat_shiftLeft,Nat.shiftLeft_eq,Nat.shiftRight_eq_div_pow]
    omega
  have q1 : q.extractLsb' 32 32 = 0 := by
    apply BitVec.eq_of_toNat_eq
    simp [BitVec.extractLsb'_toNat,Nat.shiftRight_eq_div_pow,qs]
  simp [BitVec.extractLsb'_or,x0,x1,q1]

/-- Signed comparison of a decimal digit and the s16-to-s8 mask packing
    in the digit count. A 4-bit lane is nonzero exactly for a nonzero digit. -/
theorem nibble_pair (a b : BitVec 8)
    (ha : a < 10#8) (hb : b < 10#8) :
    ((( (if b.slt 0#8 || b == 0#8 then 0#8 else 255#8) ++
        (if a.slt 0#8 || a == 0#8 then 0#8 else 255#8)) >>> opSHR).extractLsb' 0 8) =
    ((if b == 0#8 then 0#4 else 15#4) ++ (if a == 0#8 then 0#4 else 15#4)) := by
  let spec := fun (a b : BitVec 8) =>
    ((( (if b.slt 0#8 || b == 0#8 then 0#8 else 255#8) ++
        (if a.slt 0#8 || a == 0#8 then 0#8 else 255#8)) >>> opSHR).extractLsb' 0 8) =
    ((if b == 0#8 then 0#4 else 15#4) ++ (if a == 0#8 then 0#4 else 15#4))
  have tab : ∀ i j : Fin 10, spec (BitVec.ofNat 8 i) (BitVec.ofNat 8 j) := by
    dsimp only [spec]; decide +kernel
  have aa : a.toNat<10 := ha
  have bb : b.toNat<10 := hb
  have h := tab ⟨a.toNat,aa⟩ ⟨b.toNat,bb⟩
  change spec (BitVec.ofNat 8 a.toNat) (BitVec.ofNat 8 b.toNat) at h
  simpa [spec,BitVec.ofNat_toNat] using h

#print axioms pack32
#print axioms nibble_pair
end MarshalFloat.CDigits
