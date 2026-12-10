import ReaderProduct

namespace LoadCheck

/-- Exact integer grid index, with the low bit forced to one when the
    rational lies strictly between two adjacent grid points. -/
def exactJam (v : ℚ) : ℕ :=
  let q := ⌊v⌋₊
  if v=(q:ℚ) then q else q|||1

end LoadCheck
