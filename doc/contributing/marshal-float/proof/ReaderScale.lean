import ReaderRound

namespace LoadCheck

def bitCount (d : ℕ) := d.log2+1
def binaryShift (d : ℕ) (p : ℤ) : ℤ := min 1074 (53-(bitCount d:ℤ)-log2pow10 p)
def productShift (d : ℕ) (p : ℤ) : ℕ := (61-(bitCount d:ℤ)-binaryShift d p-log2pow10 p).toNat
def normalizedY (d : ℕ) := d*2^(57-bitCount d)

theorem normalize17 (d : ℕ) (positive : 0<d) (small : d<10^17) :
    bitCount d ≤ 57 ∧ 2^56 ≤ normalizedY d ∧ normalizedY d < 2^57 ∧
      d*2^(64-bitCount d) = 128*normalizedY d := by
  have bl := (Nat.log2_lt positive.ne').mpr (show d<2^57 by omega)
  have bmax : bitCount d ≤ 57 := by dsimp [bitCount]; omega
  have lm : 2^d.log2 ≤ d := (Nat.le_log2 positive.ne').mp (le_refl _)
  have um : d<2^(bitCount d) := (Nat.log2_lt positive.ne').mp (by dsimp [bitCount]; omega)
  have a := Nat.mul_le_mul_right (2^(57-bitCount d)) lm
  have b := Nat.mul_lt_mul_of_pos_right um (by positivity : 0<2^(57-bitCount d))
  rw [←pow_add,show d.log2+(57-bitCount d)=56 by dsimp [bitCount]; omega] at a
  rw [←pow_add,show bitCount d+(57-bitCount d)=57 by omega] at b
  refine ⟨bmax,a,b,?_⟩
  rw [show 64-bitCount d=(57-bitCount d)+7 by omega,pow_add]
  dsimp [normalizedY]; ring

theorem product_scale (d : ℕ) (p : ℤ) (positive : 0<d) (small : d<10^17) :
    let s := productShift d p
    8≤s ∧ (((normalizedY d:ℕ):ℚ)*factor p*2^72) / ((2:ℚ)^s*W) =
      (d:ℚ)*10^p*2^(binaryShift d p+2) := by
  let b := bitCount d
  let e := binaryShift d p
  let l := log2pow10 p
  have ub : b≤57 := (normalize17 d positive small).1
  have cap : e≤53-(b:ℤ)-l := min_le_right ..
  have sn : 0≤61-(b:ℤ)-e-l := by omega
  let s := productShift d p
  have se : (s:ℤ)=61-(b:ℤ)-e-l := Int.toNat_of_nonneg sn
  refine ⟨by change 8≤s; omega,?_⟩
  have ydef : (normalizedY d:ℚ)=(d:ℚ)*2^((57:ℤ)-b) := by
    unfold normalizedY
    push_cast
    rw [← zpow_natCast (2:ℚ),Nat.cast_sub ub]; rfl
  change ((normalizedY d:ℚ)*((10:ℚ)^p/(2:ℚ)^(l+2))*2^72)/
    ((2:ℚ)^s*W)=(d:ℚ)*10^p*2^(e+2)
  rw [ydef,← zpow_natCast (2:ℚ) s]
  have hw : (W:ℚ)=(2:ℚ)^(64:ℤ) := by norm_num [W]
  have h72 : (2:ℚ)^(72:ℕ)=(2:ℚ)^(72:ℤ) := by norm_num
  rw [hw,h72]
  have h2 : (2:ℚ) ≠ 0 := by norm_num
  field_simp
  change (2:ℚ)^(57-(b:ℤ)) * 2^(8:ℤ) = 2^(l+2) * 2^(s:ℤ) * 2^(e+2)
  simp only [←zpow_add₀ h2]
  congr 1; omega

#print axioms normalize17
#print axioms product_scale
end LoadCheck
