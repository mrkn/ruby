import WideInteger

namespace LoadCheck.GayReader

/-- Only the long integer spelling uses separate initial and exact
    coefficients in the old reader. The boundary observations are finite.
    Inside a binade, only the actual control-flow transfer is required. -/
structure PaddedSites (read : ℕ → ℕ → ℕ) : Prop where
  boundary (d k f : ℕ) (e : ℤ) : 10^16≤d → d<10^17 → 1≤k → k≤15 →
    2^52≤f → f<2^53 → -1074≤e → e≤971 → onEdge f →
    wireCell f e ((d:ℚ)*10^(k:ℤ)) → read d k=pack f e
  interior (d k f : ℕ) (e : ℤ) : 10^16≤d → d<10^17 → 1≤k → k≤15 →
    -1074≤e → e≤971 → interiorTarget false f → cell ((d:ℚ)*10^(k:ℤ)/2^e) f →
    ∃ (z : ℤ → ℕ) (allow : ℤ → ℤ → Bool),
      (∀ n, inside false n → n.toNat/2^(z n)*2^(z n)=n.toNat ∧ z n≤n.toNat.log2) ∧
      ∀ n, runProbes (physicalStep (d*10^k) 0 e 0 false z allow) 3 (firstProbe d k e)=some n →
        read d k=pack n.toNat e

theorem padded_master (read : ℕ → ℕ → ℕ) (sites : PaddedSites read)
    (d k : ℕ) (dl : 10^16≤d) (ds : d<10^17) (kl : 1≤k) (kh : k≤15) :
    read d k=fastRead d k := by
  let x:ℚ:=(d:ℚ)*10^(k:ℤ)
  have dp : 0<d := by omega
  have dk : (1:ℚ)≤10^(k:ℤ) := by
    rw [zpow_natCast,←pow_zero (10:ℚ)]
    exact pow_le_pow_right₀ (by norm_num) (Nat.zero_le k)
  have lo : 1≤x := (one_mul (1:ℚ)) ▸ (mul_le_mul (show (1:ℚ)≤d by exact_mod_cast dp) dk (by norm_num) (by positivity))
  have hi : x≤10^32 := by
    change (d:ℚ)*10^(k:ℤ)≤10^32
    rw [zpow_natCast]
    have bounds:=mul_le_mul (show (d:ℚ)≤10^17 by exact_mod_cast ds.le)
      (pow_le_pow_right₀ (by norm_num : (1:ℚ)≤10) kh) (by positivity) (by positivity)
    exact bounds.trans (by norm_num)
  obtain ov|⟨f,e,fp,fs,el,eh,sub,cell',power,packed⟩:=
    decimal_classes d k ds ((by decide +kernel : (2:ℚ)^(-1074:ℤ)/2<1).trans_le lo)
      (hi.trans (by decide +kernel))
  · exact (not_le_of_gt (hi.trans_lt (by decide +kernel : (10:ℚ)^32<overflowMid)) ov.1).elim
  have normal : 2^52≤f := by
    by_contra! small
    have eq:=sub small
    have left: x/2^e-(f:ℚ)≤1/2 := (abs_le.mp cell'.1).2
    have lim : (f:ℚ)<2^52 := by exact_mod_cast small
    have upper : x/2^e<2^53 := by linarith only [left,lim]
    rw [eq] at upper
    have falsebound:= (div_lt_iff₀ (by positivity)).mp upper
    exact (not_lt_of_ge lo) (falsebound.trans (by decide +kernel))
  by_cases edge : onEdge f
  · exact (sites.boundary d k f e dl ds kl kh normal fs el eh edge (edge_cell f e _ cell' power)).trans packed.symm
  have ed : ¬(f≤2^52+128 ∨ 2^53-128≤f) := by
    simpa only [onEdge,ite_eq_right (not_lt.mpr normal)] using edge
  have inter : interiorTarget false f := by change 2^52+128<(f:ℤ) ∧ (f:ℤ)<2^53-128; omega
  obtain ⟨z,allow,rep,run⟩:=sites.interior d k f e dl ds kl kh el eh inter cell'
  have ret:=wide_old_interior d k f e z allow dp kh el rep inter cell'
  simpa only [Int.toNat_natCast] using (run f ret).trans packed.symm

theorem both_padded (read : ℕ → ℕ → ℕ) (sites : PaddedSites read) (d k a : ℕ) (p : ℤ)
    (dl : 10^16≤d) (ds : d<10^17) (kl : 1≤k) (kh : k≤15)
    (j : rawWord a p=exactJam ((d:ℚ)*10^(k:ℤ)*2^(binaryShift a p+2)))
    (grid : mantScale (rawWord a p) (binaryShift a p)=mantScale (rawWord d k) (binaryShift d k)) :
    read d k=fastRead a p :=
  (padded_master read sites d k dl ds kl kh).trans (same_integer_grid d k a p (by omega) ds kh _ rfl j grid).symm

#print axioms padded_master
#print axioms both_padded
end LoadCheck.GayReader
