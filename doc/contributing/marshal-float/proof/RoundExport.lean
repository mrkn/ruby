namespace MarshalFloat.Target.NumericJoin
def roundWords (p m h s b : Nat) : Nat × Nat × Nat :=
  let s0 : Nat := p
  let s1 : Nat := m
  let s2 : Nat := h
  let s3 : Nat := s
  let s4 : Nat := b
  let s8 : Nat := 6
  let s9 : Nat := s0 / 2^s8
  let s10 : Nat := 58
  let s11 : Nat := (s0 * 2^s10) % 2^64
  let s12 : Nat := s1 / 2^s8
  let s13 : Nat := s11 ||| s12
  let s14 : Nat := 7
  let s15 : Nat := (s14 + 2^64 - s3) % 2^64
  let s16 : Nat := 64
  let s17 : Prop := s15 ≥ s16
  let s18 : Nat := 0
  let s19 : Nat := s2 / 2^s15
  let s20 : Nat := if s17 then s18 else s19
  let s21 : Nat := (s4 + s20) % 2^64
  let s22 : Nat := (s13 + s21) % 2^64
  let s23 : Prop := s22 < s13
  let s24 : Nat := 1
  let s25 : Nat := if s23 then s24 else s18
  let s26 : Nat := (s9 + s25) % 2^64
  let s28 : Nat := 4611686018427387904
  let s29 : Prop := s13 = s28
  let s30 : Nat := 2
  let s31 : Nat := s18 * 2^64 + s13
  let s32 : Nat := 10
  let s33 : Nat := (s31 * s32) % 2^128
  let s34 : Nat := 9223372036854775814
  let s35 : Nat := (s33 + s34) % 2^128
  let s36 : Nat := (s35 / 2^64) % 2^64
  let s37 : Nat := if s29 then s30 else s36
  let s38 : Nat := (s37 / 2^0) % 2^32
  let s40 : Prop := s13 < s21
  let s41 : Prop := s23 ∨ s40
  let s42 : Nat := 0
  let s43 : Nat := 1
  let s44 : Nat := if s41 then s42 else s43
  (s26, s38, s44)
end MarshalFloat.Target.NumericJoin
