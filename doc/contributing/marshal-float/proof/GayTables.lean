import GayApprox

namespace LoadCheck.GayReader

def startWord (n : ℕ) : ℚ :=
  let raw : ℕ := n/2^52%2048
  value (2^52+n%2^52) ((raw:ℤ)-1075)

def tens : List ℕ := [0x3ff0000000000000,0x4024000000000000,0x4059000000000000,0x408f400000000000,0x40c3880000000000,0x40f86a0000000000,0x412e848000000000,0x416312d000000000,0x4197d78400000000,0x41cdcd6500000000,0x4202a05f20000000,0x42374876e8000000,0x426d1a94a2000000,0x42a2309ce5400000,0x42d6bcc41e900000,0x430c6bf526340000,0x4341c37937e08000,0x4376345785d8a000,0x43abc16d674ec800,0x43e158e460913d00,0x4415af1d78b58c40,0x444b1ae4d6e2ef50,0x4480f0cf064dd592]
def bigtens : List ℕ := [0x4341c37937e08000,0x4693b8b5b5056e17,0x4d384f03e93ff9f5,0x5a827748f9301d32,0x75154fdd7f73bf3c]
def tinytens : List ℕ := [0x3c9cd2b297d889bc,0x3949f623d5a8a733,0x32a50ffd44f4a73d,0x255bba08cf8c979d,0x1168062864ac6f43]

/-- Each compiled constant agrees with its intended decimal scale to one
    binary64 relative epsilon. The lowest tiny entry includes 2^106. -/
theorem actual_start_tables :
    (List.range 23).all (fun i => decide (startWord (tens[i]!)=(10:ℚ)^i)) = true ∧
    (List.range 5).all (fun i =>
      let e : ℤ := 16*(2:ℤ)^i
      let a := (10:ℚ)^e
      let b := (10:ℚ)^(-e)*(if i=4 then 2^106 else 1)
      decide (|startWord (bigtens[i]!)/a-1|≤eps ∧ |startWord (tinytens[i]!)/b-1|≤eps)) = true := by
  decide +kernel

#print axioms actual_start_tables
end LoadCheck.GayReader
