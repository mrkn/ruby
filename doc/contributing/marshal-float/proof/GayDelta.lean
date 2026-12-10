import GayApprox

namespace LoadCheck.GayReader

/-- Exponents and integer factors of the three Bigints actually compared.
    The shared cancellation shift may be any integer. -/
theorem bigints_ratio (a d : ℕ) (p bbe scale j cancel : ℤ) :
    let b5 := max (-p) 0
    let d5 := max p 0
    let b2 := b5+max bbe 0
    let d2 := d5+max (-bbe) 0
    let bb := (a:ℚ)*5^b5*2^(b2+j-cancel)
    let bd := (d:ℚ)*5^d5*2^(d2+j+scale-cancel)
    let bs := (5:ℚ)^b5*2^(b2-cancel)
    |bb-bd|/bs = |(a:ℚ)*2^(bbe-scale)-(d:ℚ)*10^p| * 2^(j+scale-bbe) := by
  let b5 := max (-p) 0; let d5 := max p 0
  let b2 := b5+max bbe 0; let d2 := d5+max (-bbe) 0
  let bs := (5:ℚ)^b5*2^(b2-cancel)
  let v := (a:ℚ)*2^(bbe-scale)
  let r := (d:ℚ)*10^p
  let m := (2:ℚ)^(j+scale-bbe)
  have bp : 0<bs := by dsimp [bs]; positivity
  have mp : 0<m := by dsimp [m]; positivity
  have h2 : (2:ℚ)≠0 := by norm_num
  have h5 : (5:ℚ)≠0 := by norm_num
  have n : (a:ℚ)*5^b5*2^(b2+j-cancel)=v*m*bs := by
    dsimp [v,m,bs]
    rw [show b2+j-cancel=(bbe-scale)+(j+scale-bbe)+(b2-cancel) by omega]
    simp only [zpow_add₀ h2]; ring
  have t : (d:ℚ)*5^d5*2^(d2+j+scale-cancel)=r*m*bs := by
    have p5 : d5=p+b5 := by dsimp [d5,b5]; omega
    have q2 : d2+j+scale-cancel=p+(j+scale-bbe)+(b2-cancel) := by
      dsimp [d2,b2,d5,b5]; omega
    dsimp [r,m,bs]
    rw [show (10:ℚ)=2*5 by norm_num,mul_zpow,p5,q2]
    simp only [zpow_add₀ h2,zpow_add₀ h5]; ring
  change |(a:ℚ)*5^b5*2^(b2+j-cancel)-(d:ℚ)*5^d5*2^(d2+j+scale-cancel)|/bs = |v-r| * m
  rw [n,t,←sub_mul,←sub_mul,abs_mul,abs_mul,abs_of_pos bp,abs_of_pos mp,mul_div_cancel_right₀ _ bp.ne']

def spacing (bbe scale bits : ℤ) := max (-1074) (bbe-scale+bits-53)
def halfExponent (bbe scale bits : ℤ) :=
  if bbe-scale+bits-1 < -1022 then bbe-scale+1075 else 54-bits

theorem flip_units (bbe scale bits : ℤ) :
    halfExponent bbe scale bits+scale-bbe=1-spacing bbe scale bits := by
  unfold halfExponent spacing; split <;> omega

theorem in_half_units (r x : ℚ) (e : ℤ) :
    |x-r| * (2:ℚ)^(1-e) = |r-x| / (ulp e/2) := by
  rw [abs_sub_comm,zpow_sub₀ (by norm_num : (2:ℚ)≠0)]; unfold ulp
  field_simp

/-- The common old integer scale has no effect on the nearest-even decision. -/
theorem adjustment_is_half_ulps (a d : ℕ) (p bbe scale bits cancel : ℤ) :
    let j := halfExponent bbe scale bits
    let b5 := max (-p) 0
    let d5 := max p 0
    let b2 := b5+max bbe 0
    let d2 := d5+max (-bbe) 0
    let bb := (a:ℚ)*5^b5*2^(b2+j-cancel)
    let bd := (d:ℚ)*5^d5*2^(d2+j+scale-cancel)
    let bs := (5:ℚ)^b5*2^(b2-cancel)
    |bb-bd|/bs = |(d:ℚ)*10^p-(a:ℚ)*2^(bbe-scale)|/(ulp (spacing bbe scale bits)/2) := by
  dsimp only
  rw [bigints_ratio,flip_units,in_half_units]

/-- The hardware constants are the dyadics present in the base LLVM
    module. Half of the ratio bound leaves room for both rounded literals. -/
theorem binary_tolerance (actual approx : ℚ) (k : ℤ)
    (acc : |actual-approx| < 1/20000000) (cell : (k:ℚ)≤approx ∧ approx<(k:ℚ)+1) :
    (approx-k<9007197453301141/18014398509481984 → |actual-k|<1/2) ∧
    (4503600528090421/9007199254740992<approx-k → |actual-((k:ℚ)+1)|<1/2) := by
  obtain ⟨l,h⟩ := abs_lt.mp acc
  constructor <;> intro bound <;> apply abs_lt.mpr <;> constructor <;> linarith [cell.1,cell.2]

#print axioms adjustment_is_half_ulps
#print axioms binary_tolerance
end LoadCheck.GayReader
