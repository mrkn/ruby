import CArrayRun
namespace MarshalFloat.Words
open Gay

/-- When the grid spacing is less than the sum of the two margins, at
    least one endpoint already round-trips, whatever the parity. -/
theorem stops (j s p r lo hi : ℕ) (even : Bool) (rem_lt : r<s)
    (bound : s<10^j*(lo+hi)) : bounded (j+1) s p r lo hi even≠none := by
  induction j generalizing p r lo hi with
  | zero =>
    rw [bounded]
    cases h : select r s lo hi (p%10) even with
    | lower | upper => simp
    | nextDigit =>
      have st:=stop_is_sound r s lo hi (p%10) even
      rw [h] at st
      have a : lo≤r := by by_contra! no; exact st.1 (Or.inl no)
      have b : hi≤s-r := by by_contra! no; exact st.2 (Or.inl no)
      simp at bound; omega
  | succ j ih =>
    rw [bounded]
    cases h : select r s lo hi (p%10) even with
    | lower | upper => simp
    | nextDigit =>
      have scale : s<10^j*(10*lo+10*hi) := by
        convert bound using 1 <;> rw [pow_succ] <;> ring
      have next:=ih (10*p+10*r/s) (10*r%s) (10*lo) (10*hi) (Nat.mod_lt _ (by omega)) scale
      cases hit:bounded (j+1) s (10*p+10*r/s) (10*r%s) (10*lo) (10*hi) even with
      | none => contradiction
      | some pair => obtain ⟨a,b⟩:=pair; simp

/-- The normal and asymmetric margins give termination by the 17th digit,
    including subnormals. Gay allocates room for 18 digits and the NUL. -/
theorem within17 (b s lo hi f : ℕ) (even : Bool) (lead : s≤b) (pos : 0<s) (hp : 0<lo)
    (center : b=2*f*hi) (hf : f<2^53) (margins : lo=hi ∨ (hi=2*lo ∧ f=2^52)) :
    bounded 17 s (b/s) (b%s) lo hi even≠none := by
  apply stops 16 s (b/s) (b%s) lo hi even (Nat.mod_lt _ pos)
  apply lt_of_le_of_lt lead
  rw [center]
  rcases margins with eq|⟨eq,ff⟩
  · subst hi; have h:=Nat.mul_lt_mul_of_pos_right (show 2*f<2*10^16 by omega) hp
    convert h using 1 <;> ring
  · subst hi; subst f
    have h:=Nat.mul_lt_mul_of_pos_right (by decide : 4*2^52<3*10^16) hp
    convert h using 1 <;> ring

theorem word_buffer (s b lo hi : List ℕ) (f : ℕ) (even : Bool)
    (ds : PosRep s) (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28) (br : Rep b) (lr : PosRep lo) (hr : PosRep hi)
    (leading : num s≤num b ∧ num b<10*num s) (center : num b=2*f*num hi) (hf : f<2^53)
    (margins : num lo=num hi ∨ (num hi=2*num lo ∧ f=2^52)) :
    runArrays 17 b s lo hi 0 even≠none := by
  rw [loop_exact 17 s ds top b lo hi 0 f even br lr hr leading.2 (by simpa using center)]
  simpa using within17 _ _ _ _ f even leading.1 ds.pos lr.pos center hf margins

#print axioms word_buffer
end MarshalFloat.Words
