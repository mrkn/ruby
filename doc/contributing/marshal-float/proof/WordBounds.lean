import WordCell

namespace LoadCheck

private theorem quotients (x h l : ℕ) (xlo : 2^63≤x) (xhi : x+1<W)
    (hl : 2^63≤h) (hh : h≤W) (ll : l<W) :
    0<x*h/W ∧ x*h/W<W ∧ x*l/W+1<W := by
  have wp : 0<W := by decide
  refine ⟨Nat.div_pos ((show W≤2^63*2^63 by decide).trans (Nat.mul_le_mul xlo hl)) wp,
      (Nat.div_lt_iff_lt_mul wp).mpr ((Nat.mul_le_mul_left x hh).trans_lt
        (Nat.mul_lt_mul_of_pos_right (show x<W by omega) wp)),?_⟩
  have hb : x*l/W≤x := Nat.div_le_of_le_mul (by
    simpa [Nat.mul_comm] using (Nat.mul_le_mul_left x ll.le))
  omega

private theorem high_bound (hi lo : ℕ) (f : ℚ) (fl : 1/4≤f)
    (tl : f*2^129≤(hi:ℚ)*W-lo) : 2^63≤hi := by
  have h : (2:ℚ)^63≤hi := by
    norm_num [W] at tl
    linarith only [tl,fl,Nat.cast_nonneg (α:=ℚ) lo]
  exact_mod_cast h

private theorem joined (x h l : ℕ) :
    ((x*h/W:ℕ):ℤ)*W+(x*h%W:ℕ)-(x*l/W:ℕ) =
        ((x*h:ℕ):ℤ)-(x*l/W:ℕ) := by
  exact congrArg (fun v:ℤ => v-(x*l/W:ℕ))
    (show ((x*h/W:ℕ):ℤ)*W+(x*h%W:ℕ)=((x*h:ℕ):ℤ) by exact_mod_cast Nat.div_add_mod' (x*h) W)

private theorem scale_word (x s : ℕ) (p : ℤ) (hs : s<64) :
    uscale x s p = wordCode (x*(table p).1/W) (x*(table p).1%W)
      (x*(table p).2/W) (2^s) := by
  simp only [uscale,wordCode,Nat.mod_eq_of_lt hs,ite_eq_left hs]

theorem normalized_cell (x s : ℕ) (p : ℤ) (xlo : 2^63≤x) (xhi : x+1<W)
    (hl : -343≤p) (hh : p≤308) (shi : s<64) :
    cellCode (accumulated x p) (2^s) (uscale x s p) := by
  let h := (table p).1
  let l := (table p).2
  obtain ⟨tl,_,ll,_,hh',fl,_⟩ := table_window p hl hh
  have high : 2^63≤h := high_bound h l (factor p) fl tl
  obtain ⟨apos,aw,bw⟩ := quotients x h l xlo xhi high hh' ll
  have cg := word_cell (x*h/W) (x*h%W) (x*l/W) (2^s) (by positivity) apos aw
    (Nat.mod_lt _ (by decide)) bw
  have j := joined x h l
  rw [j] at cg
  rw [scale_word _ _ _ shi]
  exact cg

theorem uscale_cell (y s : ℕ) (p : ℤ) (hy : 2^56≤y) (hb : y<2^57)
    (hl : -343≤p) (hh : p≤308) (_slo : 8≤s) (shi : s<64) :
    cellCode (accumulated (128*y) p) (2^s) (uscale (128*y) s p) := by
  let x := 128*y
  exact normalized_cell x s p (by dsimp [x]; omega) (by dsimp [x,W]; omega) hl hh shi

#print axioms normalized_cell
#print axioms uscale_cell
end LoadCheck
