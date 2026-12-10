import DumpBytes

namespace MarshalFloat.Target.Current
open Gay

/-- Integer SSA values from the base-100 loop. The first store goes to
    the highest address and hence contributes the units digit. -/
def irLast (v : ℕ) := if 9<v then [v%10,v/10] else [((v%256)|||48)-48]

def irBackward (v : ℕ) : List ℕ :=
  if 99<v then
    let q := v/100
    let prod := q*100%2^64
    let slot := (v+2^64-prod)%2^64
    slot%10 :: slot/10 :: (if 9999<v then irBackward q else irLast q)
  else irLast v
termination_by v
decreasing_by omega

private theorem single (n : ℕ) (small : n<10) : ((n%256)|||48)-48=n := by
  interval_cases n <;> decide +kernel

private theorem last_stores (n : ℕ) (short : n<100) : irLast n=pairStores n := by
  rw [pairStores,ite_eq_right (by omega)]
  unfold irLast
  by_cases two : 10≤n
  · rw [ite_eq_left (by omega),ite_eq_left two]
  · rw [ite_eq_right (by omega),ite_eq_right two,single n (by omega)]

theorem integer_ir_stores (v : ℕ) (fit : v<2^53) :
    irBackward v=pairStores v := by
  induction v using Nat.strong_induction_on with
  | ind v ih =>
    rw [irBackward]
    by_cases loop : 99<v
    · rw [ite_eq_left loop,pairStores,ite_eq_left (by omega)]
      have productFit : v/100*100<2^64 := by omega
      have index : (v+2^64-(v/100*100)%2^64)%2^64=v%100 := by
        rw [Nat.mod_eq_of_lt productFit]
        have eq : v+2^64-v/100*100=v%100+2^64 := by omega
        rw [eq,Nat.add_mod_right,Nat.mod_eq_of_lt (by omega)]
      simp only [index]
      split
      · rw [ih _ (by omega) (by omega)]
      · rw [last_stores _ (by omega)]
    · rw [ite_eq_right loop,last_stores _ (by omega)]

def irIntegerRecord (neg : Bool) (n : ℕ) :=
  let s := irBackward n
  writeSpan neg ((s.dropWhile (· == 0)).reverse.map Nat.digitChar) s.length

theorem integer_ir_record (neg : Bool) (n : ℕ) (pos : 0<n) (fit : n<2^53) :
    irIntegerRecord neg n=floatWire neg (reduceDecimal n 0) := by
  unfold irIntegerRecord; rw [integer_ir_stores n fit]; exact integer_record neg n pos fit

#print axioms integer_ir_record
end MarshalFloat.Target.Current
