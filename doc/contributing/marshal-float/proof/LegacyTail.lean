import MasterLoad

namespace LoadCheck.Legacy

/-- Ruby 1.8.7 emits NUL followed by the big-endian low 16 bits of the
    normalized significand, omitting trailing zero octets and an empty tail. -/
def saveTail (f : ℕ) : List ℕ :=
  let lo := f % 65536
  if lo = 0 then [] else if lo%256 = 0 then [0,lo/256] else [0,lo/256,lo%256]

/-- The common load_mantissa arithmetic expressed in units of 2^-16
    relative to its 37-bit integer part. Leaves a suffix-free prefix alone. -/
def loadTail (parsed : ℕ) : List ℕ → ℕ
  | [0, a] => parsed/65536*65536 + a*256
  | [0, a, b] => parsed/65536*65536 + a*256+b
  | _ => parsed

theorem suffix_recovers (f : ℕ) : loadTail f (saveTail f) = f := by
  simp only [saveTail]
  split <;> try rfl
  split <;> simp only [loadTail] <;> omega

theorem suffix_repairs_low_bits (f parsed : ℕ) (hn : f%65536 ≠ 0)
    (high : parsed/65536 = f/65536) : loadTail parsed (saveTail f) = f := by
  unfold saveTail
  rw [ite_eq_right hn]
  split <;> simp only [loadTail,high] <;> omega

/-- In the units of frexp, the 37-bit head and the binary suffix add to
    a number having at most the original 53 significant bits. The final
    ldexp produces exactly that original dyadic, including subnormals. -/
theorem dyadic_reassembly (f : ℕ) (e : ℤ) (fit : f<2^53) :
    f/65536<2^37 ∧ f%65536<2^16 ∧
    (((f/65536:ℕ):ℚ) + ((f%65536:ℕ):ℚ)/65536) * 2^(e+16) = value f e := by
  refine ⟨by omega,by omega,?_⟩
  have re : (f:ℚ) = ((f/65536:ℕ):ℚ)*65536 + ((f%65536:ℕ):ℚ) := by
    exact_mod_cast (Nat.div_add_mod' f 65536).symm
  rw [zpow_add₀ (by norm_num : (2:ℚ)≠0)]
  change _=(f:ℚ)*2^e
  rw [re]; ring

/-- A relative error smaller than 2^-54 lies strictly inside both
    neighbouring midpoints of every finite positive binary64, including
    asymmetric powers of two and the smallest subnormal. -/
theorem strict_in_cell (f : ℕ) (e : ℤ) (dec : ℚ)
    (hp : 0 < f) (hb : f < 2^53)
    (err : |dec-value f e| ≤ value f e/(2*10^16)) :
    |dec-value f e| < ulp e/(if f=2^52 then 4 else 2) := by
  have hu : 0 < ulp e := by unfold ulp; positivity
  have hv : value f e = (f:ℚ)*ulp e := rfl
  rw [hv] at err ⊢
  split
  · rename_i h
    subst f
    norm_num at err ⊢
    linarith
  · have hf : (f:ℚ) < 2^53 := by exact_mod_cast hb
    have hprod := mul_lt_mul_of_pos_right hf hu
    norm_num at hprod err ⊢
    linarith

/-- Relative error bound for rounding to 17 significant decimal digits.
    The decimal grid step t is expressed separately so the lemma also
    applies at a decimal-decade carry. -/
theorem rounded17_error (v dec t : ℚ) (hdecade : 10^16*t ≤ v)
    (hne : |dec-v| ≤ t/2) : |dec-v| ≤ v/(2*10^16) := by
  norm_num at *
  linarith

#print axioms suffix_recovers
#print axioms suffix_repairs_low_bits
#print axioms strict_in_cell
#print axioms rounded17_error
end LoadCheck.Legacy
