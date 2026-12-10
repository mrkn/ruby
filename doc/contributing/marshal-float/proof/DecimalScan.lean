import LegacyRead

namespace LoadCheck.ASCII

def isDigit (c : ℕ) : Bool := decide (48≤c ∧ c<58)
def ascii (ns : List ℕ) := ns.map (· + 48)
def digits (ns : List ℕ) : Prop := ∀ d∈ns, d<10

def run : List ℕ → List ℕ × List ℕ
  | [] => ([],[])
  | c::s => if isDigit c then
      let (ds,rest) := run s
      ((c-48)::ds,rest)
    else ([],c::s)

theorem read_run (ns : List ℕ) (c : ℕ) (tail : List ℕ) (h : digits ns) (stop : isDigit c=false) :
    run (ascii ns ++ c::tail) = (ns,c::tail) := by
  induction ns with
  | nil => simp [ascii,run,stop]
  | cons d ds ih =>
    have small := h d (by simp)
    have bd : isDigit (d+48)=true := by simp only [isDigit,decide_eq_true_eq]; omega
    have hd : digits ds := fun x hx=>h x (by simp [hx])
    simp only [ascii,List.map_cons,List.cons_append,run,bd,ite_true]
    exact (by rw [show run (List.map (·+48) ds++c::tail)=(ds,c::tail) from ih hd]; simp)

def fold (n : ℕ) (ds : List ℕ) := ds.foldl (fun x d=>10*x+d) n

def sign : List ℕ → Bool × List ℕ
  | 45::s => (true,s)
  | 43::s => (false,s)
  | s => (false,s)

def exponent (s : List ℕ) : ℤ × List ℕ :=
  match s with
  | (101::t) | (69::t) =>
    let (neg,t') := sign t
    let (ds,rest) := run t'
    if ds.isEmpty then (0,s)
    else (if neg then -(fold 0 ds:ℤ) else (fold 0 ds:ℤ),rest)
  | _ => (0,s)

def splitPoint (s : List ℕ) : List ℕ × List ℕ × List ℕ :=
  let (intpart,t) := run s
  match t with
  | 46::tail => let (frac,rest) := run tail; (intpart,frac,rest)
  | _ => (intpart,[],t)

theorem exponent_bytes (minus plus upper : Bool) (d : ℕ) (ds tail : List ℕ)
    (h : digits (d::ds)) :
    exponent ((if upper then 69 else 101)::((if minus then [45] else if plus then [43] else []) ++
        ascii (d::ds) ++ 0::tail)) =
      (if minus then -(fold 0 (d::ds):ℤ) else (fold 0 (d::ds):ℤ),0::tail) := by
  have stop := read_run (d::ds) 0 tail h (by decide)
  have eSign : sign ((if minus then [45] else if plus then [43] else [])++
      (ascii (d::ds)++0::tail)) = (minus,ascii (d::ds)++0::tail) := by
    cases minus <;> cases plus <;> rfl
  cases upper <;> simp only [ite_true,Bool.false_eq_true,ite_false,List.append_assoc,exponent,eSign,stop]
    <;> rfl

theorem fixed_parts (a b : List ℕ) (c : ℕ) (tail : List ℕ) (ha : digits a) (hb : digits b)
    (sep : isDigit c=false) (fraction : Bool) (unused : fraction=false → b=[]) (ndot : c≠46) :
    splitPoint (ascii a++(if fraction then 46::ascii b else [])++c::tail) = (a,b,c::tail) := by
  cases fraction with
  | false =>
    have z := unused rfl; subst b
    simp only [Bool.false_eq_true,ite_false,List.append_nil,splitPoint,read_run a c tail ha sep]
    split <;> simp_all
  | true =>
    simp only [ite_true,List.append_assoc,List.cons_append,splitPoint]
    simp only [read_run a 46 (ascii b++c::tail) ha (by decide),read_run b c tail hb sep]

/-- The old decimal scanner delays zeroes after the point until the next
    nonzero digit. The new scanner consumes them immediately. -/
structure Pending where
  coefficient : ℕ
  places : ℕ
  zeros : ℕ

def pendingStep (s : Pending) (d : ℕ) : Pending :=
  if d=0 then ⟨s.coefficient,s.places,s.zeros+1⟩
  else ⟨s.coefficient*10^(s.zeros+1)+d,s.places+s.zeros+1,0⟩

theorem pending_fold (ds : List ℕ) (s : Pending) :
    let endState := ds.foldl pendingStep s
    endState.coefficient*10^endState.zeros = fold (s.coefficient*10^s.zeros) ds ∧
      endState.places+endState.zeros = s.places+s.zeros+ds.length := by
  induction ds generalizing s with
  | nil => simp [fold]
  | cons d ds ih =>
    dsimp only [List.foldl_cons,List.length_cons]
    obtain ⟨left,right⟩ := ih (pendingStep s d)
    dsimp only [fold,List.foldl_cons] at left ⊢
    by_cases z : d=0
    · subst d; simp only [pendingStep,ite_true,pow_succ,Nat.add_zero] at left right ⊢
      refine ⟨?_,by omega⟩
      rw [left]; congr 1; ring
    · simp only [pendingStep,z,ite_false,pow_zero,Nat.mul_one,Nat.add_zero,pow_succ] at left right ⊢
      refine ⟨?_,by omega⟩
      rw [left]; congr 1; ring

theorem same_decimal (whole frac : List ℕ) (e : ℤ) :
    let finish := frac.foldl pendingStep ⟨fold 0 whole,0,0⟩
    (finish.coefficient:ℚ)*10^(e-finish.places) =
      (fold (fold 0 whole) frac:ℚ)*10^(e-frac.length) := by
  let s : Pending := ⟨fold 0 whole,0,0⟩
  let t := frac.foldl pendingStep s
  obtain ⟨eq,len⟩ := pending_fold frac s
  change t.coefficient*10^t.zeros=fold (s.coefficient*10^s.zeros) frac at eq
  change t.places+t.zeros=s.places+s.zeros+frac.length at len
  simp only [s,pow_zero,Nat.mul_one,Nat.zero_add] at eq len
  change (t.coefficient:ℚ)*10^(e-t.places) = _
  rw [←eq,Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat,mul_assoc,←zpow_natCast (10:ℚ),←zpow_add₀ (by norm_num : (10:ℚ)≠0)]
  congr 2; omega

#print axioms exponent_bytes
#print axioms fixed_parts
#print axioms same_decimal
end LoadCheck.ASCII
