import SAWQuorem
namespace MarshalFloat.SAW.Export
def fromSMT (x y q : BitVec 32) (c b : BitVec 64) (w : BitVec 32) (h l : BitVec 64) : Prop :=
  let s8 := (0 : BitVec 32)
  let s20 := (32 : BitVec 64)
  let s24 := (1 : BitVec 64)
  let s0 := x
  let s1 := y
  let s2 := q
  let s3 := c
  let s4 := b
  let s5 := w
  let s6 := h
  let s7 := l
  let s9 := s0.setWidth 64
  let s10 := s1.setWidth 64
  let s11 := s2.setWidth 64
  let s12 := s10 * s11
  let s13 := s3 + s12
  let s14 := s13.setWidth 32
  let s15 := s14.setWidth 64
  let s16 := s4 + s15
  let s17 := s9 - s16
  let s18 := s17.setWidth 32
  let s19 := (s5 = s18)
  let s21 := s13 >>> (32 : Nat)
  let s22 := (s6 = s21)
  let s23 := s17 >>> (32 : Nat)
  let s25 := s23 &&& s24
  let s26 := (s7 = s25)
  let s27 := (s22 ∧ s26)
  let s28 := (s19 ∧ s27)
  s28

theorem agrees (x y q : BitVec 32) (c b : BitVec 64) (w : BitVec 32) (h l : BitVec 64) :
    fromSMT x y q c b w h l ↔ (w,h,l) = step64 x y q c b := by
  simp only [fromSMT, step64, Prod.mk.injEq, BitVec.add_comm c]
#print axioms agrees

theorem natural_words (x y q : BitVec 32) (c b : BitVec 64) (w : BitVec 32) (h l : BitVec 64)
    (hc : c.toNat < Words.B) (hb : b.toNat ≤ 1) (obs : fromSMT x y q c b w h l) :
    let z := Words.step q.toNat x.toNat y.toNat c.toNat b.toNat
    w.toNat = z.word ∧ h.toNat = z.carry ∧ l.toNat = z.borrow := by
  have eq := (agrees ..).mp obs
  have spec := step64_exact x y q c b hc hb
  rw [← eq] at spec
  exact spec
#print axioms natural_words
theorem quotient_below_32 (a b : Nat) (ha : a < 2^32) (hb : 2^27 ≤ b) :
    a/(b+1)<32 := by
  apply (Nat.div_lt_iff_lt_mul (by omega)).2
  omega
#print axioms quotient_below_32
end MarshalFloat.SAW.Export
