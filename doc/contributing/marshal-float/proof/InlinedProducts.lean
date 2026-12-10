import CProduct
namespace MarshalFloat.CProduct.FromWriter
def subnormalProduct (h l y : Nat) : Nat × Nat :=
  let w35 := h
  let w36 := y
  let w37 := ((w36 * w35) % 2^128)
  let w38 := (w37 % 2^64)
  let w39 := l
  let w40 := ((w36 * w39) % 2^128)
  let w41 := (w40 / 2^64)
  let w42 := (w41 % 2^64)
  let w43 := ((w42 + w38) % 2^64)
  let w44 := (w37 / 2^64)
  let w45 := (w44 % 2^64)
  let w46 := if w43 < w38 then 1 else 0
  let w47 := w46
  let w48 := ((w47 + w45) % 2^64)
  (w48, w43)
theorem subnormal_agrees (h l y : Nat) : subnormalProduct h l y = product h l y := by
  simp only [subnormalProduct, product, Nat.mul_comm]
#print axioms subnormal_agrees
theorem subnormal_window (f h l s : ℕ) (hf : f<2^53) (hh : h<word) (hl : l<word) (hs : s≤6) :
    let z := subnormalProduct h l (f*2^s)
    (z.1*word+z.2)/2^6=window (f*(h*word+l)) s 6 := by
  simpa only [subnormal_agrees] using window_exact f h l s hf hh hl hs
def asymmetricProduct (h l y : Nat) : Nat × Nat :=
  let w117 := h
  let w118 := y
  let w119 := ((w117 * w118) % 2^128)
  let w120 := (w119 % 2^64)
  let w121 := l
  let w122 := ((w121 * w118) % 2^128)
  let w123 := (w122 / 2^64)
  let w124 := (w123 % 2^64)
  let w125 := ((w124 + w120) % 2^64)
  let w126 := (w119 / 2^64)
  let w127 := (w126 % 2^64)
  let w128 := if w125 < w120 then 1 else 0
  let w129 := w128
  let w130 := ((w129 + w127) % 2^64)
  (w130, w125)
theorem asymmetric_agrees (h l y : Nat) : asymmetricProduct h l y = product h l y := by
  simp only [asymmetricProduct, product, Nat.mul_comm]
#print axioms asymmetric_agrees
theorem asymmetric_window (f h l s : ℕ) (hf : f<2^53) (hh : h<word) (hl : l<word) (hs : s≤6) :
    let z := asymmetricProduct h l (f*2^s)
    (z.1*word+z.2)/2^6=window (f*(h*word+l)) s 6 := by
  simpa only [asymmetric_agrees] using window_exact f h l s hf hh hl hs
def regularProduct (h l y : Nat) : Nat × Nat :=
  let w179 := h
  let w180 := y
  let w181 := ((w180 * w179) % 2^128)
  let w182 := (w181 % 2^64)
  let w183 := l
  let w184 := ((w180 * w183) % 2^128)
  let w185 := (w184 / 2^64)
  let w186 := (w185 % 2^64)
  let w187 := ((w186 + w182) % 2^64)
  let w188 := (w181 / 2^64)
  let w189 := (w188 % 2^64)
  let w190 := if w187 < w182 then 1 else 0
  let w191 := w190
  let w192 := ((w191 + w189) % 2^64)
  (w192, w187)
theorem regular_agrees (h l y : Nat) : regularProduct h l y = product h l y := by
  simp only [regularProduct, product, Nat.mul_comm]
#print axioms regular_agrees
theorem regular_window (f h l s : ℕ) (hf : f<2^53) (hh : h<word) (hl : l<word) (hs : s≤6) :
    let z := regularProduct h l (f*2^s)
    (z.1*word+z.2)/2^6=window (f*(h*word+l)) s 6 := by
  simpa only [regular_agrees] using window_exact f h l s hf hh hl hs
end MarshalFloat.CProduct.FromWriter
