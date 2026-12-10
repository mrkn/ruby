import IEEEGrid
namespace MarshalFloat.IEEEGrid
open CEstimate
abbrev c0 : ℤ := -510423550381407695195061911147652317184
abbrev c1 : ℤ := 98521836161827513491530744720194011136
abbrev c2 : ℤ := 59920750425595764753106666622547918848
abbrev c3 : ℤ := 102435199438739289146207626861328990208
abbrev c4 : ℤ := 0
def evalSSA (e : ℤ) (m : ℕ) (fa fb : Bool) : ℤ × ℤ :=
  let v92 := (m : ℤ) * 2^76
  let v93 := gridRound (v92 + c0)
  let v94 := ma fa v93 c1 c2
  let v95 := e * unit
  let v96 := ma fb v95 c3 v94
  let v97 := v96.tdiv unit
  let v98 := decide (v96 < c4)
  let v99 := v97 * unit
  let v100 := decide (v96 ≠ v99)
  let v101 := v98 && v100
  let v102 := if v101 then (-1:ℤ) else 0
  let v103 := v102 + v97
  (v96,v103)
end MarshalFloat.IEEEGrid
