import LoadBits

namespace LoadCheck.Legacy
open ASCII

/-- Ruby 1.8.7 uses %g, which may include an explicit '+' and leading
    zeros on its decimal exponent. Whole always starts with a digit.
    The digit values are exactly the ones used by each old C writer. -/
structure Printed where
  whole : List ℕ
  frac : List ℕ
  expDigits : Option (Bool × Bool × List ℕ)

def expOf : Option (Bool × Bool × List ℕ) → ℤ
  | none => 0
  | some (minus,_,ds) => if minus then -(fold 0 ds:ℤ) else (fold 0 ds:ℤ)

def expText : Option (Bool × Bool × List ℕ) → List ℕ
  | none => []
  | some (minus,plus,ds) => [101]++(if minus then [45] else if plus then [43] else [])++ascii ds

def prefixText (s : Printed) (neg : Bool) := (if neg then [45] else [])++
  (ascii s.whole++(if s.frac.isEmpty then [] else 46::ascii s.frac)++expText s.expDigits)

def appropriate (s : Printed) : Prop :=
  digits s.whole ∧ s.whole≠[] ∧ digits s.frac ∧
  (∀ m pl ds, s.expDigits=some (m,pl,ds) → digits ds ∧ ds≠[])

private theorem get_sign (s : Printed) (neg : Bool) (tail : List ℕ) (ok : appropriate s) :
    sign (prefixText s neg++tail) =
      (neg,ascii s.whole++(if s.frac.isEmpty then [] else 46::ascii s.frac)++expText s.expDigits++tail) := by
  cases he : s.whole with
  | nil => exact (ok.2.1 he).elim
  | cons d ds => cases neg <;> simp [prefixText,he,ascii,List.append_assoc] <;> rfl

def decodeUsing (read : ℕ → ℤ → ℕ) (bytes : List ℕ) : Bool × ℕ × List ℕ :=
  let (neg,rest):=sign bytes
  let (d,p,last):=scan rest
  (neg,read d p,last)

theorem decimal_end_with (read : ℕ → ℤ → ℕ) (s : Printed) (neg : Bool) (tail : List ℕ) (ok : appropriate s) :
    decodeUsing read (prefixText s neg++0::tail) =
      (neg,read (fold (fold 0 s.whole) s.frac) (expOf s.expDigits-s.frac.length),0::tail) := by
  have parts (c : ℕ) (endb : List ℕ) (stop : isDigit c=false) (nd : c≠46) :
      splitPoint (ascii s.whole++(if s.frac.isEmpty then [] else 46::ascii s.frac)++c::endb) =
        (s.whole,s.frac,c::endb) := by
    cases empty : s.frac.isEmpty with
    | true =>
      have nil := List.isEmpty_iff.mp empty
      simpa only [ite_true,Bool.false_eq_true,ite_false] using
        fixed_parts _ _ _ _ ok.1 ok.2.2.1 stop false (fun _=>nil) nd
    | false =>
      simpa only [Bool.false_eq_true,ite_false,ite_true] using
        fixed_parts _ _ _ _ ok.1 ok.2.2.1 stop true (by simp) nd
  unfold decodeUsing
  rw [get_sign _ _ _ ok]
  cases eq:s.expDigits with
  | none =>
    simp only [expText,List.append_nil,scan,parts 0 tail (by decide) (by decide)]
    rfl
  | some v =>
    obtain ⟨m,pl,ds⟩:=v
    obtain ⟨h,nn⟩:=ok.2.2.2 _ _ _ eq
    cases ds with
    | nil => contradiction
    | cons d ds =>
      let suffix := (if m then [45] else if pl then [43] else [])++ascii (d::ds)++0::tail
      have endA:=parts 101 suffix (by decide) (by decide)
      have endB:=exponent_bytes m pl false d ds tail h
      change exponent (101::suffix)=(if m then -(fold 0 (d::ds):ℤ) else (fold 0 (d::ds):ℤ),0::tail) at endB
      simp only [scan,expText,List.append_assoc,List.cons_append,List.nil_append] at endA ⊢
      dsimp only [suffix] at endA endB
      simp only [List.append_assoc] at endA endB
      simp only [endA,endB,expOf]

theorem decimal_end (s : Printed) (neg : Bool) (tail : List ℕ) (ok : appropriate s) :
    decodeFinite (prefixText s neg++0::tail) =
      (neg,fastRead (fold (fold 0 s.whole) s.frac) (expOf s.expDigits-s.frac.length),0::tail) :=
  decimal_end_with fastRead s neg tail ok

def textDigits (s : Printed) := fold (fold 0 s.whole) s.frac
def textScale (s : Printed) : ℤ := expOf s.expDigits-s.frac.length

/-- This is the entire finite payload, including the optional NUL and
    binary bytes, plus the extra NUL provided by a Ruby String. The parser
    returns the signed magnitude and the exact suffix pointer. -/
theorem genuine_legacy_prefix (s : Printed) (raw frac : ℕ) (neg : Bool) (ok : appropriate s)
    (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0)
    (good : round17 (textDigits s) (textScale s)
      (if raw=0 then frac else 2^52+frac) (if raw=0 then -1074 else (raw:ℤ)-1075)) :
    let f := if raw=0 then frac else 2^52+frac
    let suffix := saveTail (normalized f)
    decodeFinite (prefixText s neg++(suffix++[0])) = (neg,raw*2^52+frac,suffix++[0]) := by
  let f := if raw=0 then frac else 2^52+frac
  have numeric := restore_decimal17 _ _ _ _ hr hf nz good
  change fastRead (fold (fold 0 s.whole) s.frac) (expOf s.expDigits-s.frac.length)=_ at numeric
  have apply (t : List ℕ) :
      decodeFinite (prefixText s neg++0::t)=(neg,raw*2^52+frac,0::t) := by
    rw [decimal_end _ _ _ ok,numeric]
  dsimp only
  change decodeFinite (prefixText s neg++(saveTail (normalized f)++[0]))=
    (neg,raw*2^52+frac,saveTail (normalized f)++[0])
  by_cases low : normalized f%65536=0
  · simpa only [saveTail,low,ite_true,List.nil_append] using apply []
  · by_cases byte : normalized f%65536%256=0
    · simpa only [saveTail,low,byte,ite_false,ite_true,List.cons_append,List.nil_append] using
        apply [normalized f%65536/256,0]
    · simpa only [saveTail,low,byte,ite_false,List.cons_append,List.nil_append] using
        apply [normalized f%65536/256,normalized f%65536%256,0]

def restoredTail (parsed : ℕ) (suffix : List ℕ) : ℚ :=
  let raw : ℕ := parsed/2^52
  let frac : ℕ := parsed%2^52
  let f := if raw=0 then frac else 2^52+frac
  let e : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
  value (loadTail (normalized f) suffix) (e-leftShift f)

def loadLegacy (bytes : List ℕ) : Bool × ℚ :=
  let (neg,m,rest):=decodeFinite (bytes++[0])
  (neg,restoredTail m rest.dropLast)

theorem genuine_legacy (s : Printed) (raw frac : ℕ) (neg : Bool) (ok : appropriate s)
    (hr : raw<2047) (hf : frac<2^52) (nz : raw≠0 ∨ frac≠0)
    (good : round17 (textDigits s) (textScale s)
      (if raw=0 then frac else 2^52+frac) (if raw=0 then -1074 else (raw:ℤ)-1075)) :
    let f := if raw=0 then frac else 2^52+frac
    let e : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
    loadLegacy (prefixText s neg++saveTail (normalized f))=(neg,value f e) := by
  let f := if raw=0 then frac else 2^52+frac
  let e : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
  have fp : 0<f := by dsimp [f]; split <;> omega
  have fb : f<2^53 := by dsimp [f]; split <;> omega
  change loadLegacy (prefixText s neg++saveTail (normalized f))=(neg,value f e)
  have parsed := genuine_legacy_prefix s raw frac neg ok hr hf nz good
  change decodeFinite (prefixText s neg++(saveTail (normalized f)++[0]))=
    (neg,raw*2^52+frac,saveTail (normalized f)++[0]) at parsed
  unfold loadLegacy
  rw [List.append_assoc,parsed]
  have rawEq : (raw*2^52+frac)/2^52=raw := by omega
  have fracEq : (raw*2^52+frac)%2^52=frac := by omega
  simp only [List.dropLast_concat,restoredTail,rawEq,fracEq]
  exact congrArg (fun x=>(neg,x)) (restore_binary_tail f e fp fb)

#print axioms genuine_legacy_prefix
#print axioms genuine_legacy
end LoadCheck.Legacy
