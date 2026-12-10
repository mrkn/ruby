import AllPowers

namespace MarshalFloat.Gay

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private theorem power_checks (b : ℕ) (hb : b<64) :
    blockPowers (32*b) (min 32 (2046-32*b))=true := by
  interval_cases b <;> decide +kernel

theorem power_pair (i : ℕ) (hi : i<2046) :
    let e:ℤ:=(i:ℤ)-1074
    withInteger (2^52) e (oldPower e)=newPower e := by
  let b:=i/32
  let j:=i%32
  have hb : b<64 := by dsimp [b]; omega
  have hj : j<min 32 (2046-32*b) := by dsimp [j,b]; omega
  have idx : 32*b+j=i := by dsimp [b,j]; omega
  have ok:=List.all_eq_true.mp (power_checks b hb) j (List.mem_range.mpr hj)
  rw [idx] at ok
  exact powerCheck_sound i ok

#print axioms power_pair
end MarshalFloat.Gay
