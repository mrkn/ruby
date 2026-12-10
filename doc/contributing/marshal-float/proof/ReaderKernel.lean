import Std

/-! Integer models of the binary64 decimal fast path and a base-16 witness.
    All integer divisions below have positive denominators on their stated domain. -/
namespace LoadCheck

abbrev W : Nat := 2^64

def scale (n d : Nat) (k : Int) : Nat × Nat :=
  (n * 2^k.toNat, d * 2^(-k).toNat)

def ratio10 (p : Int) : Nat × Nat := (10^p.toNat, 10^(-p).toNat)

def log2pow10 (p : Int) : Int := p * 108853 / 32768

def table (p : Int) : Nat × Nat :=
  let (n,d) := ratio10 p
  let (n,d) := scale n d (127 - log2pow10 p)
  let c := (n + d - 1) / d
  let hi := (c + W - 1) / W
  (hi, hi * W - c)

def unRound (u : Nat) : Nat := (u + 1 + u / 4 % 2) / 4

def pack (m : Nat) (e : Int) : Nat :=
  if m &&& 2^52 = 0 then m
  else if e + 1075 ≥ 2047 then 2047 * 2^52
  else (m - 2^52) + (e + 1075).toNat * 2^52

/-- The two high products, conditional borrow and sticky bit of uscale. -/
def uscale (x : Nat) (s : Nat) (p : Int) : Nat :=
  let (hi,lo) := table p
  let a := x * hi / W
  let mid := x * hi % W
  let mid2 := x * lo / W
  let correct := a % 2^(s%64) = 0
  let corrected := if correct ∧ mid < mid2 then (a+W-1)%W else a
  let sticky := !decide correct || decide ((mid+W-mid2)%W > 1)
  (if s < 64 then corrected / 2^s else 0) ||| sticky.toNat

def fastRead (d : Nat) (p : Int) : Nat :=
  let b := d.log2 + 1
  let l := log2pow10 p
  let e := min 1074 (53 - (b:Int) - l)
  let s := (61 - (b:Int) - e - l).toNat
  let u := uscale (d * 2^(64-b)) s p
  let carry := decide (u ≥ 2^55 - 2)
  pack (unRound ((u / 2^carry.toNat) ||| (u%2))) (carry.toNat - e)

def roundEven (n d : Nat) : Nat :=
  let q := n / d
  let r := 2 * (n % d)
  q + (decide (r > d ∨ (r = d ∧ q%2 = 1))).toNat

/-- The digits after the dot in 0x1.0000000000000801p0. -/
def hexTail : List Nat := List.replicate 13 0 ++ [8,0,1]

/-- For 1.x with sixteen hex fractional digits, use units of 2^-64.
    Each binary64 addition in Gay's hex loop rounds to the 2^12 grid. -/
def gayHexUnit (ds : List Nat) : Nat :=
  let (a,_) := ds.foldl (fun (a,k) d =>
    (roundEven (a + d*16^k) (2^12) * 2^12, k-1)) (2^64,15)
  0x3ff0000000000000 + (a - 2^64) / 2^12

/-- PR #20557 retains fifteen fractional nibbles after the leading one.
    Normalizing that 61-bit integer contributes three zero bits.
    Remaining nonzero nibbles set sticky in the final rounding decision. -/
def prHexUnit (ds : List Nat) : Nat :=
  let m := (ds.take 15).foldl (fun a d => a*16+d) 1 * 8
  let sticky := (ds.drop 15).any (· != 0)
  let kept := m / 2^11
  let rest := m % 2^11
  let inc := decide (rest > 2^10 ∨ (rest = 2^10 ∧ (sticky = true ∨ kept%2 = 1)))
  0x3ff0000000000000 + (kept + inc.toNat - 2^52)

theorem hex_counterexample :
    gayHexUnit hexTail = 0x3ff0000000000000 ∧
    prHexUnit hexTail = 0x3ff0000000000001 := by decide +kernel

/-- In the long decimal witness the last 1 is one decimal place past the
    exact midpoint between 2^-11 and its successor. Units are 2^-63. -/
theorem decimal_counterexample :
    let n := 48828125000000005421010862427522170037264004349708557128906251
    (n-1)*2^64 = (2^53+1)*10^65 ∧
    roundEven ((n-1)*2^63) (10^65) = 2^52 ∧
    roundEven (n*2^63) (10^65) = 2^52+1 := by decide +kernel

#print axioms hex_counterexample
#print axioms decimal_counterexample
end LoadCheck
