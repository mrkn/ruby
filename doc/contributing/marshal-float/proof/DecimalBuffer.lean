import Returned
import Wire

namespace MarshalFloat.Compiled
open Target.NumericJoin Gay

private def numerals (n : ℕ) : List Char :=
  if n/10=0 then [Nat.digitChar (n%10)] else numerals (n/10) ++ [Nat.digitChar (n%10)]
termination_by n
decreasing_by omega

private theorem standard_core (fuel n : ℕ) (acc : List Char) (fit : n+1≤fuel) :
    Nat.toDigitsCore 10 fuel n acc = numerals n ++ acc := by
  induction fuel generalizing n acc with
  | zero => omega
  | succ fuel ih =>
    rw [Nat.toDigitsCore,numerals]
    by_cases z : n/10=0
    · simp [z]
    · simpa only [z,ite_false,List.append_assoc,List.singleton_append] using
        (ih (n/10) ((n%10).digitChar::acc) (by omega))

private theorem printed (n : ℕ) : (toString n).toList=numerals n := by
  change (String.ofList (Nat.toDigits 10 n)).toList=_
  rw [String.toList_ofList,Nat.toDigits,standard_core _ _ _ (by omega),List.append_nil]

def digitValue (ds : List ℕ) := ds.foldl (fun p d => 10*p+d) 0

private theorem extend (ds : List ℕ) (bound : ∀ d∈ds, d<10) (p : ℕ) (pos : 0<p) :
    numerals (ds.foldl (fun a b=>10*a+b) p) = numerals p ++ ds.map Nat.digitChar := by
  induction ds generalizing p with
  | nil => simp
  | cons d ds ih =>
    have small:=bound d List.mem_cons_self
    have last : numerals (10*p+d)=numerals p++[Nat.digitChar d] := by
      rw [numerals]
      simp only [show (10*p+d)/10=p by omega,show (10*p+d)%10=d by omega,ite_eq_right pos.ne']
    simp only [List.foldl_cons,List.map_cons]
    rw [ih (fun x hx=>bound x (List.mem_cons_of_mem _ hx)) _ (by omega),last,List.append_assoc,List.singleton_append]

theorem written_digits (ds : List ℕ) (first : 0<ds.headD 0) (bound : ∀ d∈ds, d<10) :
    (toString (digitValue ds)).toList.map Char.toNat = ds.map (48+·) := by
  cases ds with
  | nil => exact (Nat.not_lt_zero _ first).elim
  | cons d ds =>
    have small:=bound d List.mem_cons_self
    change 0<d at first
    have one : numerals d=[Nat.digitChar d] := by
      rw [numerals,ite_eq_left (by omega),Nat.mod_eq_of_lt small]
    rw [printed]
    simp only [digitValue,List.foldl_cons,Nat.mul_zero,Nat.zero_add]
    rw [extend ds (fun x hx=>bound x (List.mem_cons_of_mem _ hx)) d first,one]
    simp only [List.singleton_append,List.map_cons,List.map_map,digit_ascii _ small,List.cons.injEq,true_and]
    apply List.map_congr_left
    intro x hx
    exact digit_ascii x (bound x (List.mem_cons_of_mem _ hx))

/-- The carry entry already saw and stored a final nine. Walk the preceding
    digits backwards, as in the 1..17 byte carry contracts. -/
def carryBuffer : List ℕ → List ℕ × Bool
  | [] => ([1],true)
  | d::rest => if d=9 then carryBuffer rest else (rest.reverse++[d+1],false)

def observe (bits : BitVec 64) (k : ℤ) (ds : List ℕ) : Observation :=
  ⟨decide (2^63≤bits.toNat),k+1,ds.length,ds.map (48+·)++[0]⟩

def returned (bits : BitVec 64) (k : ℤ) (prior : List ℕ) (q : ℕ) (up : Bool) : Observation :=
  if up=true ∧ q=9 then
    let out:=carryBuffer prior.reverse
    observe bits (if out.2 then k+1 else k) out.1
  else observe bits k (prior++[q+up.toNat])

/-- With a reduced mathematical coefficient, rounding a final nine can only
    produce the one-digit overflow. Otherwise the coefficient would end in
    zero. This discharges every possible carry entry for the *same* trace. -/
theorem buffer_image (bits : BitVec 64) (k : ℤ) (prior : List ℕ) (q : ℕ) (up : Bool)
    (first : 0<(prior++[q]).headD 0) (bound : ∀ d∈prior++[q], d<10)
    (reduced : (finish k (10*digitValue prior+q+up.toNat,prior.length)).1%10≠0) :
    returned bits k prior q up =
      decimalOutput bits (finish k (10*digitValue prior+q+up.toNat,prior.length)) := by
  let c:=10*digitValue prior+q+up.toNat
  have qr := bound q (by simp)
  by_cases carry : up=true ∧ q=9
  · obtain ⟨rfl,rfl⟩:=carry
    have co : c%10=0 := by dsimp [c]; omega
    change (finish k (c,prior.length)).1%10≠0 at reduced
    have h : prior.length=0 ∧ c=10 := by
      by_contra no
      exact reduced (by rw [finish,ite_eq_right no]; exact co)
    have nil:=List.length_eq_zero_iff.mp h.1
    subst prior
    change observe bits (k+1) [1]=decimalOutput bits (1,k+1)
    have one : (toString (1:ℕ)).toList=['1'] := by decide +kernel
    simp only [observe,decimalOutput,one,List.length_singleton,Nat.cast_one]
    congr 1 <;> first | omega | rfl
  · let d:=q+up.toNat
    have last : d<10 := by
      cases up with
      | false => simpa [d] using qr
      | true =>
        have neq : q≠9 := fun eq=>carry ⟨rfl,eq⟩
        change q+1<10
        omega
    have no : ¬(prior.length=0 ∧ c=10) := by
      rintro ⟨nil,exactTen⟩
      have := List.length_eq_zero_iff.mp nil
      subst prior
      change 10*(0:ℕ)+q+up.toNat=10 at exactTen
      omega
    let ds:=prior++[d]
    have value : digitValue ds=c := by
      dsimp [digitValue,ds,c,d]
      rw [List.foldl_append]; simp [Nat.add_assoc]
    have bd : ∀ x∈ds, x<10 := by
      intro x hx
      rcases List.mem_append.mp hx with left|right
      · exact bound x (List.mem_append_left _ left)
      · exact (List.mem_singleton.mp right) ▸ last
    have fp : 0<ds.headD 0 := by
      cases prior with
      | nil => change 0<q at first; change 0<q+up.toNat; omega
      | cons x xs => exact first
    have chars:=written_digits ds fp bd
    rw [value] at chars
    have len : (toString c).toList.length=ds.length := by simpa using congrArg List.length chars
    have length : ds.length=prior.length+1 := by simp [ds]
    change returned bits k prior q up=decimalOutput bits (finish k (c,prior.length))
    rw [returned,ite_eq_right carry]
    change observe bits k ds=_
    simp only [finish,ite_eq_right no,decimalOutput,observe,chars,len]
    congr 1
    rw [length,Nat.cast_add,Nat.cast_one]
    omega

#print axioms written_digits
#print axioms buffer_image
end MarshalFloat.Compiled
