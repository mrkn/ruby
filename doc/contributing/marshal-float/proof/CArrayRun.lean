import CWordLoop
import PowerAlgorithms

namespace MarshalFloat.Words
open Gay
abbrev num := CQuorem.value

/-- Digit loop over immutable views of the active little-endian words.
    A continuing step updates the remainder and both margins by the actual
    multiply-by-ten word recurrence. Shared margins have the same value. -/
def runArrays : ℕ → List ℕ → List ℕ → List ℕ → List ℕ → ℕ → Bool → Option (ℕ×ℕ)
  | 0,_,_,_,_,_,_ => none
  | n+1,b,s,low,high,prev,even =>
    let z:=chooseWords b s (num low) (num high) even
    let p:=10*prev+z.1
    match z.2.2 with
    | .lower => some (p,0)
    | .upper => some (p+1,0)
    | .nextDigit => do
      let (c,j) ← runArrays n (mulAdd z.2.1 10 0) s (mulAdd low 10 0) (mulAdd high 10 0) p even
      return (c,j+1)

structure Rep (xs : List ℕ) : Prop where
  bounded : Bounded xs
  header : Header xs
structure PosRep (xs : List ℕ) : Prop extends Rep xs where
  pos : 0<num xs

private theorem times_ten {xs : List ℕ} (r : PosRep xs) : PosRep (mulAdd xs 10 0) ∧ num (mulAdd xs 10 0)=10*num xs := by
  obtain ⟨b,h,e⟩:=times_ten_rep r.bounded r.header r.pos
  exact ⟨⟨⟨b,h⟩,by change 0<CQuorem.value (mulAdd xs 10 0); rw [e]; exact Nat.mul_pos (by decide) r.pos⟩,e⟩

private theorem must_continue {r s lo hi p : ℕ} {even : Bool} (pos : 0<lo)
    (h : select r s lo hi (p%10) even=.nextDigit) : 0<r := by
  have st:=stop_is_sound r s lo hi (p%10) even
  rw [h] at st
  by_contra! zero
  exact st.1 (Or.inl (by omega))

/-- For every number of digit iterations, the word-array program produces
    exactly the same termination, carry and decimal coefficient as Gay's
    independent rational-grid model. No limb limit or bound on fuel. -/
theorem loop_exact (fuel : ℕ) (s : List ℕ) (ds : PosRep s) (top : 10≤s.getLastD 0 ∧ s.getLastD 0<2^28)
    (b lo hi : List ℕ) (prev f : ℕ) (even : Bool) (br : Rep b) (lr : PosRep lo) (hr : PosRep hi)
    (less : num b<10*num s) (center : 10*prev*num s+num b=2*f*num hi) :
    runArrays fuel b s lo hi prev even =
      bounded fuel (num s) (10*prev+num b/num s) (num b%num s) (num lo) (num hi) even := by
  induction fuel generalizing b lo hi prev with
  | zero => rfl
  | succ n ih =>
    let z:=chooseWords b s (num lo) (num hi) even
    let q:=num b/num s
    let remn:=num b%num s
    let p:=10*prev+q
    have result:=iteration_exact b s (num lo) (num hi) prev f even br.bounded ds.bounded br.header ds.header ds.pos top lr.pos less center
    change z.1=q ∧ num z.2.1=remn ∧ Bounded z.2.1 ∧ Header z.2.1 ∧ z.2.2=select remn (num s) (num lo) (num hi) (p%10) even at result
    obtain ⟨digit,remainder,wb,hb,choice⟩:=result
    rw [runArrays,bounded]
    rw [←show z=chooseWords b s (num lo) (num hi) even from rfl]
    rw [digit,choice]
    simp only [←show remn=num b%num s from rfl,←show q=num b/num s from rfl,←show p=10*prev+q from rfl]
    cases act : select remn (num s) (num lo) (num hi) (p%10) even with
    | lower => rfl
    | upper => rfl
    | nextDigit =>
      have rp:=must_continue lr.pos act
      have rv : PosRep z.2.1 := ⟨⟨wb,hb⟩,by rw [remainder]; exact rp⟩
      obtain ⟨nr,bval⟩:=times_ten rv
      rw [remainder] at bval
      obtain ⟨nl,lval⟩:=times_ten lr
      obtain ⟨nh,hval⟩:=times_ten hr
      have bound : num (mulAdd z.2.1 10 0)<10*num s := by
        rw [bval]; exact Nat.mul_lt_mul_of_pos_left (Nat.mod_lt _ ds.pos) (by decide)
      have decomp : q*num s+remn=num b := Nat.div_add_mod' _ _
      have cent : p*num s+remn=2*f*num hi := by dsimp only [p]; rw [Nat.add_mul,Nat.add_assoc,decomp,center]
      have scaled : 10*p*num s+num (mulAdd z.2.1 10 0)=2*f*num (mulAdd hi 10 0) := by
        rw [bval,hval]; calc
          _ = 10*(p*num s+remn) := by ring
          _ = _ := by rw [cent]; ring
      have next_result:=ih _ _ _ p nr.toRep nl nh bound scaled
      rw [bval,lval,hval] at next_result
      simp only [next_result]

#print axioms loop_exact
end MarshalFloat.Words
