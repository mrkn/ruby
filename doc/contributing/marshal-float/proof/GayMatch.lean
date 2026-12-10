import GayGrid

namespace MarshalFloat.Gay

variable {f d s p r m : ℕ} {e k j : ℤ}

private theorem asTen (n : ℕ) (k : ℤ) :
    ((n*10 : ℕ):ℚ)*10^k = (n:ℚ)*10^(k+1) := by
  rw [zpow_add₀ (by norm_num : (10:ℚ) ≠ 0)]; push_cast; ring

private theorem on_earlier_grid (short : Shortest f e d j) (h : j < k) (n : ℕ) :
    ¬ Roundtrips f e ((n:ℚ)*10^k) := by
  obtain ⟨a,ha⟩ := coarserGrid n (j+1) k (by omega)
  exact ha ▸ short.2 a

private theorem at_shortest (g : Grid f e k s p r m)
    (short : Shortest f e d k) (rounded : CorrectlyRounded f e d k) :
    Emits s (decide (f%2=0)) p r m m d 0 := by
  have hd := coefficient_unique (nearest_correct g) rounded
  have h9 : p%10 = 9 → ¬admissible (s-r) m (decide (f%2=0)) := by
    intro h9 ha
    have hv := (upper_ok g).mpr ha
    have hnat : ((p+1)/10)*10 = p+1 := by omega
    have hq := asTen ((p+1)/10) k
    rw [hnat] at hq
    exact short.2 ((p+1)/10) (hq ▸ hv)
  by_cases hu : upward p r s
  · have he : p+1 = d := by simpa [nearest, hu] using hd
    rw [← he] at short ⊢
    have hf := (upper_ok g).mp short.1
    apply Emits.upper
    apply (select_nearest g ?_ h9).trans (by simp [hu])
    simpa [digitDistance, hu] using hf
  · have he : p = d := by simpa [nearest, hu] using hd
    rw [← he] at short ⊢
    have hf := (lower_ok g).mp short.1
    apply Emits.lower
    apply (select_nearest g ?_ h9).trans (by simp [hu])
    simpa [digitDistance, hu] using hf

/-- Starting at a coarser decimal grid makes the Gay digit loop descend
    exactly as far as the canonical coefficient. No value on an intervening
    grid can stop the loop. -/
theorem scan_above (n : ℕ) (g : Grid f e (j+n) s p r m)
    (short : Shortest f e d j) (rounded : CorrectlyRounded f e d j) :
    Emits s (decide (f%2=0)) p r m m d n := by
  induction n generalizing p r m with
  | zero => exact at_shortest (by simpa using g) short rounded
  | succ n ih =>
    have h := stop_is_sound r s m m (p%10) (decide (f%2=0))
    cases hsel : select r s m m (p%10) (decide (f%2=0)) with
    | lower =>
      rw [hsel] at h
      exact (on_earlier_grid short (by omega) _ ((lower_ok g).mpr h)).elim
    | upper =>
      rw [hsel] at h
      exact (on_earlier_grid short (by omega) _ ((upper_ok g).mpr h)).elim
    | nextDigit =>
      apply Emits.next hsel
      apply ih
      convert advance g using 1 <;> push_cast <;> omega

private theorem round_bound {q : ℚ} (h : Roundtrips f e q) :
    |q - value f e| ≤ ulp e / 2 := by
  unfold Roundtrips at h
  split at h <;> linarith

private theorem only_one (hcoarse : ulp e < (10:ℚ)^k) {a b : ℕ}
    (ha : Roundtrips f e ((a:ℚ)*10^k)) (hb : Roundtrips f e ((b:ℚ)*10^k)) :
    a = b := by
  have gap {a b : ℕ} (h : a < b) : (a:ℚ)*10^k + 10^k ≤ (b:ℚ)*10^k := by
    have h' : (a:ℚ)+1 ≤ (b:ℚ) := by exact_mod_cast (show a+1 ≤ b by omega)
    simpa [add_mul] using (mul_le_mul_of_nonneg_right h' (by positivity : 0 ≤ (10:ℚ)^k))
  obtain ⟨al,au⟩ := abs_le.mp (round_bound ha)
  obtain ⟨bl,bu⟩ := abs_le.mp (round_bound hb)
  rcases Nat.lt_trichotomy a b with h|h|h
  · linarith [gap h]
  · exact h
  · linarith [gap h]

private theorem move_to_finer (d n : ℕ) (k : ℤ) :
    ((d*10^n:ℕ):ℚ)*10^k = (d:ℚ)*10^(k+n) := by
  rw [zpow_add₀ (by norm_num : (10:ℚ) ≠ 0), zpow_natCast]; push_cast; ring

/-- If the C exponent estimate skipped a coarser representable power of ten,
    its first grid still has at most one candidate when grid spacing > ULP.
    This is where a leading digit 9 can carry to 10. -/
theorem scan_below (g : Grid f e k s p r m) (n : ℕ) (hcoarse : ulp e < (10:ℚ)^k)
    (hround : Roundtrips f e ((d:ℚ)*10^(k+n))) :
    Emits s (decide (f%2=0)) p r m m (d*10^n) 0 := by
  have hd : Roundtrips f e (((d*10^n:ℕ):ℚ)*10^k) := (move_to_finer d n k) ▸ hround
  have hc := (nearest_correct g).1 (d*10^n)
  have hn : Roundtrips f e (((nearest p r s:ℕ):ℚ)*10^k) := by
    unfold Roundtrips at hd ⊢
    by_cases he : f%2=0 <;> simp only [he, ↓reduceIte] at hd ⊢ <;> linarith
  have h := stop_is_sound r s m m (p%10) (decide (f%2=0))
  cases hsel : select r s m m (p%10) (decide (f%2=0)) with
  | lower =>
    rw [hsel] at h
    rw [← only_one hcoarse ((lower_ok g).mpr h) hd]
    exact Emits.lower hsel
  | upper =>
    rw [hsel] at h
    rw [← only_one hcoarse ((upper_ok g).mpr h) hd]
    exact Emits.upper hsel
  | nextDigit =>
    rw [hsel] at h
    by_cases hu : upward p r s
    · simp only [nearest, hu, ↓reduceIte] at hn
      exact (h.2 ((upper_ok g).mp hn)).elim
    · simp only [nearest, hu, ↓reduceIte] at hn
      exact (h.1 ((lower_ok g).mp hn)).elim

end MarshalFloat.Gay
