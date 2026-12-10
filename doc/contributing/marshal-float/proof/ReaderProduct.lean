import Separation
import Mathlib.Tactic.LinearCombination

namespace LoadCheck

/-- Value kept by the two high multiplications, before extracting its high
    word. A borrow from the high word is included in this integer. -/
def accumulated (x : ℕ) (p : ℤ) : ℤ :=
  (x * (table p).1 : ℕ) - ((x * (table p).2 / W : ℕ):ℤ)

private def rowOK (p : ℤ) : Bool :=
  let t := table p
  let c : ℚ := (t.1:ℚ)*W-t.2
  decide (factor p * 2^129 ≤ c ∧ c < factor p * 2^129+1 ∧
    t.2 < W ∧ 0 < t.1 ∧ t.1 ≤ W ∧ 1/4 ≤ factor p ∧ factor p < 1/2)

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private theorem upperRows (b : ℕ) (hb : b<21) :
    (List.range (min 32 (652-32*b))).all (fun j =>
      decide (factor ((32*b+j:ℕ)-343:ℤ) ≤ (1:ℚ)/2-1/2^20)) = true := by
  interval_cases b <;> decide +kernel

theorem upper_factor (p : ℤ) (hl : -343≤p) (hh : p≤308) :
    factor p ≤ (1:ℚ)/2-1/2^20 := by
  let i := (p+343).toNat
  have hi : i<652 := by dsimp [i]; omega
  have h := List.all_eq_true.mp (upperRows (i/32) (by omega)) (i%32)
    (List.mem_range.mpr (show i%32 < min 32 (652-32*(i/32)) by omega))
  have he : (((32*(i/32)+i%32:ℕ):ℤ)-343) = p := by dsimp [i]; omega
  simpa only [he,decide_eq_true_eq] using h

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
private theorem rows (b : ℕ) (hb : b<21) :
    (List.range (min 32 (652-32*b))).all (fun j => rowOK ((32*b+j:ℕ)-343:ℤ)) = true := by
  interval_cases b <;> decide +kernel

theorem table_window (p : ℤ) (hl : -343≤p) (hh : p≤308) :
    let t := table p
    let c : ℚ := (t.1:ℚ)*W-t.2
    factor p*2^129 ≤ c ∧ c < factor p*2^129+1 ∧ t.2<W ∧ 0<t.1 ∧ t.1≤W ∧
      1/4 ≤ factor p ∧ factor p < 1/2 := by
  let i := (p+343).toNat
  have hi : i<652 := by dsimp [i]; omega
  have h := List.all_eq_true.mp (rows (i/32) (by omega)) (i%32)
    (List.mem_range.mpr (show i%32 < min 32 (652-32*(i/32)) by omega))
  have he : (((32*(i/32)+i%32:ℕ):ℤ)-343) = p := by dsimp [i]; omega
  simpa only [he,rowOK,decide_eq_true_eq] using h

theorem accumulated_bounds (p : ℤ) (x : ℕ) (hl : -343≤p) (hh : p≤308) (hx : x<W) :
    let target : ℚ := (x:ℚ)*factor p*2^65
    target ≤ (accumulated x p:ℚ) ∧ (accumulated x p:ℚ) < target+2 := by
  obtain ⟨lower,upper,_⟩ := table_window p hl hh
  let lo := (table p).2
  let hi := (table p).1
  change factor p*2^129 ≤ (hi:ℚ)*W - lo at lower
  change (hi:ℚ)*W-lo < factor p*2^129+1 at upper
  have rem := Nat.mod_add_div (x*lo) W
  have rlt := Nat.mod_lt (x*lo) (by decide : 0<W)
  have re : ((x*lo%W:ℕ):ℚ) + (W:ℚ)*((x*lo/W:ℕ):ℚ) = (x:ℚ)*lo := by exact_mod_cast rem
  have rbound : ((x*lo%W:ℕ):ℚ) < W := by exact_mod_cast rlt
  have xlt : (x:ℚ)<W := by exact_mod_cast hx
  have lprod := mul_le_mul_of_nonneg_left lower (Nat.cast_nonneg (α:=ℚ) x)
  have uprod := mul_le_mul_of_nonneg_left upper.le (Nat.cast_nonneg (α:=ℚ) x)
  change _ ≤ (accumulated x p:ℚ) ∧ (accumulated x p:ℚ) < _
  unfold accumulated
  push_cast
  change (x:ℚ)*factor p*2^65 ≤ x*hi-((x*lo/W:ℕ):ℚ) ∧
    x*hi-((x*lo/W:ℕ):ℚ) < (x:ℚ)*factor p*2^65+2
  norm_num [W] at re lprod uprod ⊢
  change ((x*lo%18446744073709551616:ℕ):ℚ) < 18446744073709551616 at rbound
  change (x:ℚ) < 18446744073709551616 at xlt
  constructor <;> nlinarith [Nat.cast_nonneg (α:=ℚ) (x*lo%18446744073709551616)]

theorem scaled_gap (p : ℤ) (y : ℕ) (j : ℤ) (hl : -343≤p) (hh : p≤308)
    (hp : 0<y) (hb : y<2^57) :
    let t : ℚ := (y:ℚ)*factor p*2^72
    let k : ℚ := (j:ℚ)*2^72
    t=k ∨ t+2≤k ∨ k+2≤t := by
  have gap := decimal_grid_separation p (y:ℤ) j hl hh (by exact_mod_cast hp)
    (by change (y:ℤ)≤2^57-1; omega)
  let d := (factor p).den
  let n := (factor p).num
  have hd : (0:ℚ)<d := by exact_mod_cast (factor p).den_pos
  have hf : factor p * (d:ℚ) = n := by
    dsimp [n,d]
    exact ((div_eq_iff (by exact_mod_cast (factor p).den_pos.ne' :
      ((factor p).den:ℚ) ≠ 0)).mp (Rat.num_div_den (factor p))).symm
  change _ = _ ∨ _ ∨ _
  change n*(y:ℤ) = (d:ℤ)*j ∨ (d:ℤ) ≤ precision*|n*(y:ℤ)-(d:ℤ)*j| at gap
  rcases gap with h|h
  · left
    have hh' : (n:ℚ)*y=(d:ℚ)*j := by exact_mod_cast h
    apply mul_right_cancel₀ hd.ne'
    linear_combination (y:ℚ)*2^72*hf + 2^72*hh'
  · rcases le_total (n*(y:ℤ)) ((d:ℤ)*j) with hle|hge
    · right; left
      rw [abs_of_nonpos (sub_nonpos.mpr hle)] at h
      have h' : (d:ℚ) ≤ 2^71*(-((n:ℚ)*y-d*j)) := by exact_mod_cast h
      apply (mul_le_mul_iff_of_pos_right hd).mp
      linear_combination 2*h' + (y:ℚ)*2^72*hf
    · right; right
      rw [abs_of_nonneg (sub_nonneg.mpr hge)] at h
      have h' : (d:ℚ) ≤ 2^71*((n:ℚ)*y-d*j) := by exact_mod_cast h
      apply (mul_le_mul_iff_of_pos_right hd).mp
      linear_combination 2*h' - (y:ℚ)*2^72*hf

/-- At every boundary inspected by the unrounded conversion, comparison of
    the implementation's integer to [k,k+1] has exactly the three outcomes
    of comparing the exact rational product to k. -/
theorem boundary_comparison (p : ℤ) (y j : ℕ) (hl : -343≤p) (hh : p≤308)
    (hy : 0<y) (hb : y<2^57) :
    let t : ℚ := (y:ℚ)*factor p*2^72
    let k : ℤ := (j:ℤ)*2^72
    let z := accumulated (128*y) p
    (t<k ↔ z<k) ∧ (t=k ↔ k≤z ∧ z≤k+1) ∧ (k<t ↔ k+1<z) := by
  obtain ⟨lower,upper⟩ := accumulated_bounds p (128*y) hl hh (by unfold W; omega)
  have g := scaled_gap p y (j:ℤ) hl hh hy hb
  push_cast at lower upper g
  let t : ℚ := (y:ℚ)*factor p*2^72
  let k : ℤ := (j:ℤ)*2^72
  let z := accumulated (128*y) p
  have hlo : t ≤ (z:ℚ) := by dsimp [t,z]; linarith
  have hup : (z:ℚ) < t+2 := by dsimp [t,z]; linarith
  have hg : t=(k:ℚ) ∨ t+2≤k ∨ (k:ℚ)+2≤t := by
    dsimp [t,k]; push_cast; norm_num at g ⊢; exact g
  change (t<(k:ℚ) ↔ z<k) ∧ (t=k ↔ k≤z ∧ z≤k+1) ∧ ((k:ℚ)<t ↔ k+1<z)
  rcases hg with h|h|h
  · have lo : k≤z := by exact_mod_cast (show (k:ℚ)≤z by linarith)
    have hi : z<k+2 := by exact_mod_cast (show (z:ℚ)<k+2 by linarith)
    exact ⟨by constructor <;> intro hh <;> linarith,
           ⟨fun _ => ⟨lo,by omega⟩,fun _ => h⟩,
           by constructor <;> intro hh <;> linarith⟩
  · have hi : z<k := by exact_mod_cast (show (z:ℚ)<k by linarith)
    exact ⟨⟨fun _ => hi, fun _ => by linarith⟩,
           by constructor <;> intro h' <;> linarith,
           by constructor <;> intro h' <;> linarith⟩
  · have lo : k+2≤z := by exact_mod_cast (show (k:ℚ)+2≤z by linarith)
    exact ⟨by constructor <;> intro h' <;> linarith,
           by constructor <;> intro h' <;> linarith,
           ⟨fun _ => by omega, fun _ => by linarith⟩⟩

#print axioms boundary_comparison
end LoadCheck
