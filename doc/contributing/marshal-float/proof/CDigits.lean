import CDigitIR
import FloatDump
import CDigitLanes

namespace MarshalFloat.CDigits
set_option maxRecDepth 12000
set_option maxHeartbeats 1500000

/-- The first nine instructions of the arm64 writer: u128 multiply, logical
    shift, u64 truncate and the second u64 multiply/subtract. -/
def quotient (x : ℕ) : ℕ := (x*opM%2^128/2^opR)%2^64
def remainder (x : ℕ) : ℕ := (x+2^64-(quotient x*opD)%2^64)%2^64

private theorem reciprocal (x d m p limit : ℕ) (hx : x<limit) (hd : 0<d) (hp : 0<p)
    (hm : p≤d*m) (hmargin : (limit-1)/d*(d*m-p)+(d-1)*m < p) : x*m/p=x/d := by
  let q := x/d
  let r := x%d
  have hq : q≤(limit-1)/d := Nat.div_le_div_right (by omega)
  have hr : r≤d-1 := by have := Nat.mod_lt x hd; dsimp only [r]; omega
  have ex : r+d*q=x := Nat.mod_add_div x d
  have mp : d*m=p+(d*m-p) := by omega
  have eq : x*m=q*p+(q*(d*m-p)+r*m) := by
    calc
      _ = (r+d*q)*m := by rw [ex]
      _ = q*(d*m)+r*m := by ring
      _ = _ := by nth_rw 1 [mp]; ring
  have rem : q*(d*m-p)+r*m < p :=
    (Nat.add_le_add (Nat.mul_le_mul_right _ hq) (Nat.mul_le_mul_right _ hr)).trans_lt hmargin
  apply Nat.le_antisymm
  · have := (Nat.div_lt_iff_lt_mul hp).mpr (show x*m < (q+1)*p by rw [eq]; nlinarith)
    omega
  · exact (Nat.le_div_iff_mul_le hp).mpr (by dsimp only [q] at eq ⊢; omega)

theorem quotient_eq (x : ℕ) (hx : x < 10^16) : quotient x = x / 10^8 := by
  have noWrap : x*opM < 2^128 := by norm_num [opM] at *; omega
  have divOk := reciprocal x (10^8) opM (2^opR) (10^16) hx (by decide) (by decide)
    (by decide) (by decide)
  rw [quotient,Nat.mod_eq_of_lt noWrap,divOk,Nat.mod_eq_of_lt (by omega)]

theorem remainder_eq (x : ℕ) (hx : x < 10^16) : remainder x = x % 10^8 := by
  rw [remainder,quotient_eq _ hx]; norm_num [opD] at *; omega

/-- Signed saturating doubling high multiply on the nonnegative inputs of
    these lanes. Both operands are below the signed maximum. -/
def sq (w x k : ℕ) : ℕ := min (2^(w-1) - 1) (x*k / 2^(w-1))
def stage8 (x : ℕ) : ℕ :=
  (x + ((sq 32 x opK1 / 2^opS1) * opA1)%2^32)%2^32
def stage4 (x : ℕ) : ℕ := (x + (sq 32 x opK2 * opA2)%2^32)%2^32
def stage2 (x : ℕ) : ℕ := (x + (sq 16 x opK3 * opA3)%2^16)%2^16

def pick (w v : ℕ) (high : Bool) := if high then v / 2^w % 2^w else v % 2^w

private theorem unpack (w q r : ℕ) (hi : Bool) (hq : q < 2^w) (hr : r < 2^w) :
    pick w (r+2^w*q) hi = if hi then q else r := by
  cases hi <;> simp [pick, Nat.add_mul_div_left _ _ (show 0<2^w by positivity),
    Nat.mod_eq_of_lt hr, Nat.mod_eq_of_lt hq, Nat.div_eq_of_lt hr]

theorem digit8 {x : ℕ} (hx : x < 10^8) (hi : Bool) :
    pick 16 (stage8 x) hi = if hi then x/10000 else x%10000 := by
  have bound : x*opK1 / 2^31 ≤ 2^31-1 := by norm_num [opK1] at *; omega
  have divOk := reciprocal x 10000 opK1 (2^40) 100000000 hx (by decide) (by decide) (by decide) (by decide)
  have noWrap : x/10000*opA1 < 2^32 := by norm_num [opA1] at *; omega
  have noWrap' : x + x/10000*opA1 < 2^32 := by norm_num [opA1] at *; omega
  have decomp := Nat.mod_add_div x 10000
  unfold stage8 sq
  rw [Nat.min_eq_right bound, Nat.div_div_eq_div_mul, show 2^31*2^opS1=(2:ℕ)^40 by decide, divOk, Nat.mod_eq_of_lt noWrap, Nat.mod_eq_of_lt noWrap']
  have layout : x + x/10000*opA1 = x%10000 + 2^16*(x/10000) := by
    norm_num [opA1] at *; omega
  rw [layout]; apply unpack <;> omega

theorem digit4 {x : ℕ} (hx : x < 10000) (hi : Bool) :
    pick 16 (stage4 x) hi = if hi then x/100 else x%100 := by
  have bound : x*opK2 / 2^31 ≤ 2^31-1 := by norm_num [opK2] at *; omega
  have divOk := reciprocal x 100 opK2 (2^31) 10000 hx (by decide) (by decide) (by decide) (by decide)
  have noWrap : x/100*opA2 < 2^32 := by norm_num [opA2] at *; omega
  have noWrap' : x + x/100*opA2 < 2^32 := by norm_num [opA2] at *; omega
  have decomp := Nat.mod_add_div x 100
  unfold stage4 sq
  rw [Nat.min_eq_right bound, divOk, Nat.mod_eq_of_lt noWrap, Nat.mod_eq_of_lt noWrap']
  have layout : x + x/100*opA2 = x%100 + 2^16*(x/100) := by
    norm_num [opA2] at *; omega
  rw [layout]; apply unpack <;> omega

theorem digit2 {x : ℕ} (hx : x < 100) (hi : Bool) :
    pick 8 (stage2 x) hi = if hi then x/10 else x%10 := by
  have bound : x*opK3 / 2^15 ≤ 2^15-1 := by norm_num [opK3] at *; omega
  have divOk := reciprocal x 10 opK3 (2^15) 100 hx (by decide) (by decide) (by decide) (by decide)
  have noWrap : x/10*opA3 < 2^16 := by norm_num [opA3] at *; omega
  have noWrap' : x + x/10*opA3 < 2^16 := by norm_num [opA3] at *; omega
  have decomp := Nat.mod_add_div x 10
  unfold stage2 sq
  rw [Nat.min_eq_right bound, divOk, Nat.mod_eq_of_lt noWrap, Nat.mod_eq_of_lt noWrap']
  have layout : x + x/10*opA3 = x%10 + 2^8*(x/10) := by
    norm_num [opA3] at *; omega
  rw [layout]; apply unpack <;> omega

/-- A single byte selected by the actual shuffle indices from the 2, 4
    and 8 SIMD lane blocks. -/
def rawByte (x j : ℕ) : ℕ :=
  let k := permutation[j]?.getD 0
  let a := if k < 8 then quotient x else remainder x
  let b := pick 16 (stage8 a) (decide (k/4%2=1))
  let c := pick 16 (stage4 b) (decide (k/2%2=1))
  pick 8 (stage2 c) (decide (k%2=1))

private def orderedParts (x j : ℕ) :=
  let k := permutation[j]?.getD 0
  let a := if k<8 then x/10^8 else x%10^8
  let b := if k/4%2=1 then a/10000 else a%10000
  let c := if k/2%2=1 then b/100 else b%100
  if k%2=1 then c/10 else c%10

private theorem order_correct (x j : ℕ) (hx : x < 10^16) (hj : j < 16) :
    orderedParts x j = x/10^(15-j)%10 := by
  interval_cases j <;> norm_num [orderedParts,permutation] <;> omega

theorem byte_eq (x j : ℕ) (hx : x < 10^16) (hj : j < 16) :
    rawByte x j = (x/10^(15-j))%10 := by
  let k := permutation[j]?.getD 0
  let a := if k < 8 then quotient x else remainder x
  have ha : a < 10^8 := by
    dsimp only [a]; split <;> simp only [quotient_eq _ hx,remainder_eq _ hx] <;> omega
  let b := pick 16 (stage8 a) (decide (k/4%2=1))
  have hb : b < 10000 := by dsimp only [b]; rw [digit8 ha]; split <;> omega
  let c := pick 16 (stage4 b) (decide (k/2%2=1))
  have hc : c < 100 := by dsimp only [c]; rw [digit4 hb]; split <;> omega
  change pick 8 (stage2 c) _ = _
  rw [digit2 hc]
  dsimp only [c]; rw [digit4 hb]; dsimp only [b]; rw [digit8 ha]
  dsimp only [a]; simp only [quotient_eq _ hx,remainder_eq _ hx]
  simp only [decide_eq_true_eq]
  exact order_correct x j hx hj

/-- The u16 add of 0x3030 does not carry across either ASCII byte lane. -/
theorem ascii_pair (a b : ℕ) (ha : a < 10) (hb : b < 10) :
    ((a+b*256+opASCII)%65536)%256 = 48+a ∧
    ((a+b*256+opASCII)%65536)/256 = 48+b := by norm_num [opASCII] at *; omega

/-- Independent definition: remove trailing zero characters from the
    sixteen bytes. Bit j of mask records whether byte j is nonzero. -/
def lengthSpec (mask : ℕ) := ((List.range 16).filter (fun i => mask.testBit i)).foldl (fun _ i => i+1) 0
def bitNibbles (mask : ℕ) := (List.range 16).foldl (fun r i =>
  r + (if mask.testBit i then 15 else 0)*16^i) 0
def lengthIR (mask : ℕ) :=
  let n := bitNibbles mask
  if n=0 then 0 else 16 - (63 - n.log2)/2^opCLZSHIFT

private def lenBlock (b : ℕ) := (List.range 256).all fun i =>
  decide (lengthIR (256*b+i) = lengthSpec (256*b+i))
set_option maxHeartbeats 0 in
private theorem lengthsChecked (b : ℕ) (h : b < 256) : lenBlock b = true := by
  interval_cases b <;> decide +kernel

theorem length_eq (mask : ℕ) (hm : mask < 2^16) : lengthIR mask = lengthSpec mask := by
  let b := mask/256
  let i := mask%256
  have hb : b < 256 := by dsimp [b]; omega
  have hi : i < 256 := by dsimp [i]; omega
  have hh := List.all_eq_true.mp (lengthsChecked b hb) i (List.mem_range.mpr hi)
  have he : 256*b+i=mask := by dsimp [i,b]; omega
  exact of_decide_eq_true (by simpa only [he] using hh)

#print axioms byte_eq
#print axioms length_eq
end MarshalFloat.CDigits
