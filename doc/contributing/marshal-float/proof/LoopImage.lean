import HeapCut
import CStorageBound
import CDigitBound

namespace MarshalFloat.Compiled
open Words CQuorem Gay OldHeap

/-- The active magnitude returned by the signed difference. Nonzero canonical
    word vectors of the same value are equal by positive_unique. -/
def delta (s hi : List ℕ) : List ℕ :=
  if num s=num hi then [0] else
    pack (if num s<num hi then num hi-num s else num s-num hi)

theorem delta_image {s hi actual : List ℕ} (r : Rep actual)
    (zero : num s=num hi → actual=[0])
    (gt : num hi<num s → num actual=num s-num hi)
    (lt : num s<num hi → num actual=num hi-num s) : actual=delta s hi := by
  rcases lt_trichotomy (num s) (num hi) with h|h|h
  · have val:=lt h
    have pos : 0<num actual := by omega
    simp [delta,h,h.ne,←val,←positive_unique (show PosRep actual from ⟨r,pos⟩)]
  · simp [delta,h,zero h]
  · have val:=gt h
    have pos : 0<num actual := by omega
    simp [delta,h.not_gt,h.ne',←val,←positive_unique (show PosRep actual from ⟨r,pos⟩)]

structure Exit where
  prior : List ℕ
  digit : ℕ
  up : Bool
  deriving DecidableEq

def prepend (q : ℕ) (out : Exit) : Exit := ⟨q::out.prior,out.digit,out.up⟩
def pushDigit (p d : ℕ) := 10*p+d
def coefficient (out : Exit) (p : ℕ) :=
  pushDigit (out.prior.foldl pushDigit p) out.digit + out.up.toNat

/-- These guards are the size preconditions of the pinned LLVM cut contracts.
    Returning none records both an out-of-domain call and exhausted fuel. -/
def canRead (b s lo hi : List ℕ) : Bool :=
  decide (0<s.length ∧ s.length≤25 ∧ 0<b.length ∧ b.length≤s.length ∧
    0<lo.length ∧ lo.length≤128 ∧ 0<hi.length ∧ hi.length≤128 ∧
    2^27≤s.getLastD 0 ∧ s.getLastD 0<2^28)

def canCompare (r s hi : List ℕ) (q : ℕ) : Bool :=
  decide (q<10 ∧ r.length≤128 ∧ (delta s hi).length≤128 ∧ (shifted r 1).length≤128)

/-- Source word division, memory comparisons, multiply-by-ten, and the
    ordered sequence of writes to the 19-byte allocation. The last q is
    retained separately because the exit branch can round or carry it. -/
def loop : ℕ → List ℕ → List ℕ → List ℕ → List ℕ → Bool → Option Exit
  | 0,_,_,_,_,_ => none
  | n+1,b,s,lo,hi,even =>
    if canRead b s lo hi then
      let z:=quoremExec b s
      let q:=z.1
      let r:=z.2
      if canCompare r s hi q then
        match fromHeap r s lo hi (delta s hi) even q with
        | .lower => some ⟨[],q,false⟩
        | .upper => some ⟨[],q,true⟩
        | .nextDigit => (loop n (mulAdd r 10 0) s (mulAdd lo 10 0) (mulAdd hi 10 0) even).map (prepend q)
      else none
    else none

private theorem nonempty {a : List ℕ} (pos : 0<num a) : 0<a.length := by
  apply List.length_pos_iff.mpr
  rintro rfl
  exact Nat.not_lt_zero _ pos

private theorem ten {a : List ℕ} (r : PosRep a) :
    PosRep (mulAdd a 10 0) ∧ num (mulAdd a 10 0)=10*num a := by
  obtain ⟨b,h,e⟩:=times_ten_rep r.bounded r.header r.pos
  exact ⟨⟨⟨b,h⟩,by change 0<CQuorem.value (mulAdd a 10 0); rw [e]; exact Nat.mul_pos (by decide) r.pos⟩,e⟩

private theorem delta_bounds (s hi : List ℕ) :
    Rep (delta s hi) ∧ num (delta s hi)≤max (num s) (num hi) ∧
      (num s>num hi → num (delta s hi)=num s-num hi) ∧ (num s=num hi → delta s hi=[0]) := by
  by_cases same : num s=num hi
  · have z : Rep [0] := ⟨by simp [Bounded,B,radix],by simp [Header,CQuorem.value]⟩
    simp only [delta,same,ite_true]
    exact ⟨z,Nat.zero_le _,by omega,fun _ => trivial⟩
  · simp only [delta,same,ite_false]
    generalize h : (if num s<num hi then num hi-num s else num s-num hi)=n
    rw [(packed n).2]
    exact ⟨(packed n).1,by split at h <;> omega,by intro gt; rw [ite_eq_right (by omega)] at h; omega,by simp⟩

/-- Every reached physical call is inside its verified width. A continuing
    step implies lo ≤ r and hi ≤ s-r, so all new operands fit again. The
    accumulator denotes precisely the ordered digits written so far. -/
theorem loop_image (fuel : ℕ) (s : List ℕ) (ds : PosRep s)
    (sw : s.length≤25) (sv : num s<2^800)
    (top : 2^27≤s.getLastD 0 ∧ s.getLastD 0<2^28)
    (b lo hi : List ℕ) (prev f : ℕ) (even : Bool)
    (br : PosRep b) (lr : PosRep lo) (hr : PosRep hi)
    (less : num b<10*num s) (low : num lo≤10*num s) (high : num hi≤10*num s)
    (center : 10*prev*num s+num b=2*f*num hi) :
    (loop fuel b s lo hi even).map (fun z => (coefficient z prev,z.prior.length)) =
      bounded fuel (num s) (10*prev+num b/num s) (num b%num s) (num lo) (num hi) even := by
  induction fuel generalizing b lo hi prev with
  | zero => rfl
  | succ n ih =>
    have slim : 10*num s<2^4096 := lt_of_lt_of_le
      (Nat.mul_lt_mul_of_pos_left sv (by decide : 0<10)) (by decide +kernel)
    have blen:=numerator_length br.header ds.bounded ds.pos top.2 less
    have c : canRead b s lo hi=true := decide_eq_true ⟨nonempty ds.pos,sw,nonempty br.pos,blen,
      nonempty lr.pos,limbs_128 lr.header (low.trans_lt slim),nonempty hr.pos,
      limbs_128 hr.header (high.trans_lt slim),top⟩
    let z:=quoremExec b s
    obtain ⟨q,r,bw,rh⟩:=quorem_exact br.bounded ds.bounded br.header ds.header ds.pos blen
      (show 10≤s.getLastD 0 by have := top.1; omega) less
    change z.1=num b/num s at q
    change num z.2=num b%num s at r
    have rr : Rep z.2 := ⟨bw,rh⟩
    let p:=10*prev+z.1
    have digit : z.1<10 := q ▸ (Nat.div_lt_iff_lt_mul ds.pos).mpr less
    have mod : p%10=z.1 := by dsimp [p]; omega
    have rem : num z.2<num s := r ▸ Nat.mod_lt _ ds.pos
    have center' : p*num s+num z.2=2*f*num hi := by
      rw [show p=10*prev+z.1 from rfl,Nat.add_mul,Nat.add_assoc,q,r,Nat.div_add_mod',center]
    obtain ⟨dr,dlt,dmag,deq⟩:=delta_bounds s hi
    have dbl:=shift_return rr.bounded rr.header 1
    have twice : num (shifted z.2 1)=2*num z.2 := by simpa [num] using dbl.2.2
    have cc : canCompare z.2 s hi z.1=true := by
      apply decide_eq_true
      refine ⟨digit,limbs_128 rh (show num z.2 < 2^4096 by omega),
        limbs_128 dr.header (show num (delta s hi)<2^4096 by omega),limbs_128 dbl.2.1 ?_⟩
      change num (shifted z.2 1)<_
      omega
    have choose:=decision rr ds lr dr dmag deq p f even rem center'
    rw [mod] at choose
    rw [loop,ite_eq_left c]
    dsimp only
    rw [←show z=quoremExec b s from rfl,ite_eq_left cc]
    rw [bounded,←q,←r,←show p=10*prev+z.1 from rfl,mod,choose]
    cases act : select (num z.2) (num s) (num lo) (num hi) z.1 even with
    | lower => simp [coefficient,pushDigit,p]
    | upper => simp [coefficient,pushDigit,p]
    | nextDigit =>
      have stop:=stop_is_sound (num z.2) (num s) (num lo) (num hi) z.1 even
      rw [act] at stop
      have l : num lo≤num z.2 := by by_contra! bad; exact stop.1 (Or.inl bad)
      have h : num hi≤num s-num z.2 := by by_contra! bad; exact stop.2 (Or.inl bad)
      obtain ⟨nr,bval⟩:=ten (show PosRep z.2 from ⟨rr,lt_of_lt_of_le lr.pos l⟩)
      obtain ⟨nl,lval⟩:=ten lr
      obtain ⟨nh,hval⟩:=ten hr
      have cent : 10*p*num s+num (mulAdd z.2 10 0)=2*f*num (mulAdd hi 10 0) := by
        rw [bval,hval]
        calc
          _ = 10*(p*num s+num z.2) := by ring
          _ = _ := by rw [center']; ring
      have following:=ih _ _ _ p nr nl nh (by rw [bval]; omega) (by rw [lval]; omega)
        (by rw [hval]; omega) cent
      rw [bval,lval,hval] at following
      rw [←following]
      cases out : loop n (mulAdd z.2 10 0) s (mulAdd lo 10 0) (mulAdd hi 10 0) even with
      | none => rfl
      | some o => rfl

#print axioms delta_image
#print axioms loop_image
end MarshalFloat.Compiled
