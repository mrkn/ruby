import CProduct
namespace MarshalFloat.CProduct.FromRound
def exported (p m v : BitVec 64) : Prop :=
  let s3 := (58 : BitVec 64)
  let s5 := (6 : BitVec 64)
  let s0 := p
  let s1 := m
  let s2 := v
  let s4 := s0 <<< s3.toNat
  let s6 := s1 >>> s5.toNat
  let s7 := s4 ||| s6
  let s8 := s2 = s7
  s8

theorem agrees (p m v : BitVec 64) :
    exported p m v ↔ v = (((p ++ m) >>> (6:Nat)).setWidth 64) := by
  change (v = (p <<< (58:Nat)) ||| (m >>> (6:Nat))) ↔ _
  suffices bits : (p <<< (58:Nat)) ||| (m >>> (6:Nat)) =
      (((p ++ m) >>> (6:Nat)).setWidth 64) by rw [bits]
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  have app (j : ℕ) : ((p ++ m) : BitVec 128).getLsbD j =
      (if j<64 then m.getLsbD j else p.getLsbD (j-64)) :=
    BitVec.getLsbD_append (x:=p) (y:=m)
  simp only [BitVec.getLsbD_or,BitVec.getLsbD_shiftLeft,BitVec.getLsbD_setWidth,
    BitVec.getLsbD_ushiftRight,app,hi,decide_true,Bool.true_and]
  by_cases h : i < 58
  · have ht : 6+i<64 := by omega
    have ht' : i+6<64 := by omega
    simp [h,ht]
  · have ht : ¬6+i<64 := by omega
    have ht' : ¬i+6<64 := by omega
    have eq : 6+i-64=i-58 := by omega
    have eq' : i+6-64=i-58 := by omega
    simp [h,ht,eq,BitVec.getLsbD_of_ge m _ (Nat.le_of_not_gt ht)]

theorem natural_window (p m v : BitVec 64) (h : exported p m v) :
    v.toNat = ((p.toNat*2^64+m.toNat)/2^6)%2^64 := by
  rw [(agrees ..).mp h, BitVec.toNat_setWidth, BitVec.toNat_ushiftRight,
      BitVec.toNat_append_eq_mul_add, Nat.shiftRight_eq_div_pow]
#print axioms agrees
#print axioms natural_window
end MarshalFloat.CProduct.FromRound
