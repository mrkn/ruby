import CBigOps

namespace MarshalFloat.Words
open CQuorem

/-- The 64-bit accumulator and the two projections used by Multiply.cry. -/
def timesTenWords : List ℕ → ℕ → List ℕ × ℕ
  | [], c => ([],c)
  | w::ws, c =>
    let acc := (w*10+c)%2^64
    let rest := timesTenWords ws (acc/2^32)
    (acc%2^32 :: rest.1,rest.2)

private theorem timesTen_mac (ws : List ℕ) (c : ℕ) (hw : Bounded ws) (hc : c<10) :
    timesTenWords ws c = mac 10 ws (List.replicate ws.length 0) c := by
  induction ws generalizing c with
  | nil => rfl
  | cons w ws ih =>
    obtain ⟨word,tail⟩ := cons_words.mp hw
    have fits : w*10+c<2^64 := by dsimp [B,radix] at word; omega
    have carry : (w*10+c)/2^32<10 := by dsimp [B,radix] at word; omega
    simp only [timesTenWords,Nat.mod_eq_of_lt fits,List.length_cons,List.replicate_succ,mac,Nat.add_zero]
    rw [ih _ tail carry]
    rfl

/-- Concatenating the returned words and a nonzero carry represents exactly
    ten times the original integer, for every length accepted by the observer. -/
theorem timesTen_value (ws : List ℕ) (hw : Bounded ws) :
    let r := timesTenWords ws 0
    value (finishCarry r.1 r.2) = 10*value ws := by
  rw [timesTen_mac _ _ hw (by decide)]
  simpa [mulAdd] using (mulAdd_exact hw (by decide : 10<B) (by decide : 0<B))

#print axioms timesTen_value
end MarshalFloat.Words
