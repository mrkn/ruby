import Writes
import ReferencePair

namespace MarshalFloat.Compiled
open Words Gay OldSmall Target Target.NumericJoin IEEEGrid CEstimate

def asymmetry (raw frac : ℕ) : ℕ := if 1<raw ∧ frac=0 then 1 else 0

def startHeap (u t : ℕ) (e k0 k : ℤ) (sym : ℕ) :=
  initial u t e k (chosenAlign t e k sym) sym (tableDelay k0)

def largeOutput (bits : BitVec 64) (first : First) (even : Bool) :=
  (loop 17 (pack first.numerator) (pack first.denominator)
    (pack first.low) (pack first.high) even).map fun out =>
    returned bits first.decade out.prior out.digit out.up

/-- Including all active words at the first header, not just the number they
    represent. The physical positive values are canonical. -/
theorem large_words (bits : BitVec 64) (z : First) (even : Bool)
    {b s lo hi : List ℕ} (br : PosRep b) (sr : PosRep s) (lr : PosRep lo) (hr : PosRep hi)
    (bn : num b=z.numerator) (sn : num s=z.denominator) (ln : num lo=z.low) (hn : num hi=z.high) :
    (loop 17 b s lo hi even).map (fun o=>returned bits z.decade o.prior o.digit o.up) =
      largeOutput bits z even := by
  rw [largeOutput,←bn,←sn,←ln,←hn,←positive_unique br,←positive_unique sr,←positive_unique lr,←positive_unique hr]

theorem large_return (bits : BitVec 64) (raw frac f u t : ℕ) (e : ℤ) (fa fb : Bool)
    (rawBound : raw<2047) (fracBound : frac<2^52) (nz : raw≠0 ∨ frac≠0)
    (fs : f=sig raw frac) (es : e=exp2 raw) (ef : -1074≤e ∧ e≤971)
    (fp : 0<f) (fbnd : f<2^53) (factor : f=u*2^t) (odd : u%2=1)
    (gate : ¬(0≤e+t ∧ tableDecade (_root_.value f e) (estimate f e fa fb)<15)) :
    let k0:=estimate f e fa fb
    let k:=tableDecade (_root_.value f e) k0
    largeOutput bits (startHeap u t e k0 k (asymmetry raw frac)) (decide (f%2=0)) =
      some (decimalOutput bits (oldPair raw frac)) := by
  let k0:=estimate f e fa fb
  let k:=tableDecade (_root_.value f e) k0
  let sym:=asymmetry raw frac
  let z:=startHeap u t e k0 k sym
  change largeOutput bits z _=_
  have oddPos : 0<u := by omega
  have corr := (old_entry_decade f e fa fb fp fbnd ef).2.2.2
  obtain ⟨near,adjust⟩:=table_state (k0:=k0) corr
  change k=leading f e ∨ k=leading f e+1 at near
  change tableDelay k0=false → k=leading f e at adjust
  have sg : sym≤1 := by dsimp [sym,asymmetry]; split <;> omega
  obtain ⟨_,_,_,_,splitMargin,dk,g,lead,less⟩ :=
    physical_grid u t e k (chosenAlign t e k sym) sym (tableDelay k0) oddPos
      (factor ▸ near) (factor ▸ adjust)
  change z.high=z.low*2^sym at splitMargin
  change z.decade=leading (u*2^t) e at dk
  change Grid (u*2^t) e z.decade z.denominator (z.numerator/z.denominator)
    (z.numerator%z.denominator) z.high at g
  change z.denominator≤z.numerator at lead
  change z.numerator<10*z.denominator at less
  rw [←factor] at dk g
  rw [dk] at g
  have hp:=g.margin_pos
  have lp : 0<z.low := by by_contra! zero; rw [show z.low=0 by omega,Nat.zero_mul] at splitMargin; omega
  have sp : 0<z.denominator := by have := g.rem_lt; omega
  have bp : 0<z.numerator := sp.trans_le lead
  have center : z.numerator=2*f*z.high := (Nat.div_add_mod' _ _).symm.trans g.center
  let denWords:=pack z.denominator
  let power:=pack (5^k.toNat)
  obtain ⟨top,ub,len,sv⟩ := physical_divisor (u:=u) (t:=t) (sym:=sym) (e:=e) (k:=k)
    (dst:=denWords) (src:=power) (tableDelay k0) ef oddPos (factor ▸ fbnd) (factor ▸ near) sg
    (positive_pack (by positivity)) (packed _).2 (positive_pack sp) (packed _).2
  have margins : z.low=z.high ∨ z.high=2*z.low ∧ f=2^52 := by
    by_cases a:1<raw ∧ frac=0
    · have h : sym=1 := ite_eq_left a
      rw [h,pow_one,Nat.mul_comm] at splitMargin
      exact Or.inr ⟨splitMargin,by rw [fs]; simp [sig,show raw≠0 by omega,a.2]⟩
    · have h : sym=0 := ite_eq_right a
      rw [h,pow_zero,Nat.mul_one] at splitMargin
      exact Or.inl splitMargin.symm
  let ev:=decide (f%2=0)
  obtain ⟨out,run,first,all,_,trace⟩:=first_exit (s:=denWords) (b:=pack z.numerator)
    (lo:=pack z.low) (hi:=pack z.high) (f:=f) ev (positive_pack sp) (positive_pack bp).toRep
    (positive_pack lp) (positive_pack hp) len sv ⟨top,ub⟩
    (by simpa only [denWords,(packed _).2] using And.intro lead less)
    (by simpa only [(packed _).2] using center) fp fbnd (by simpa only [(packed _).2] using margins)
  simp only [denWords,(packed _).2] at trace
  have rawResult : finish (leading f e) (coefficient out 0,out.prior.length)=regularOrPower raw frac := by
    unfold regularOrPower
    dsimp only
    rw [←fs,←es]
    by_cases powerCase : raw≠0 ∧ frac=0
    · rw [ite_eq_left powerCase]
      have ff : f=2^52 := by rw [fs];simp [sig,powerCase.1,powerCase.2]
      have norm : if e= -1074 then z.low=z.high else z.high=2*z.low := by
        by_cases minExp : e= -1074
        · rw [ite_eq_left minExp]
          have rr : raw=1 := by rw [es,exp2,ite_eq_right powerCase.1] at minExp; omega
          simpa only [sym,asymmetry,rr,lt_irrefl,false_and,ite_false,pow_zero,Nat.mul_one] using splitMargin.symm
        · rw [ite_eq_right minExp]
          have r : 1<raw := by rw [es,exp2,ite_eq_right powerCase.1] at minExp; omega
          have sy : sym=1 := ite_eq_left (show 1<raw ∧ frac=0 from ⟨r,powerCase.2⟩)
          simpa only [sy,pow_one,Nat.mul_comm] using splitMargin
      rw [ff] at g ⊢
      have even : ev=true := by simp [ev,ff]
      rw [even] at trace
      exact power_result g norm trace
    · rw [ite_eq_right powerCase]
      have a : ¬(1<raw ∧ frac=0) := fun h=>powerCase ⟨by omega,h.2⟩
      have same : z.low=z.high := by simpa only [sym,asymmetry,ite_eq_right a,pow_zero,Nat.mul_one] using splitMargin.symm
      exact regular_result g same trace
  have old : oldPair raw frac = regularOrPower raw frac := by
    rw [model_fields,←fs,←es]
    exact rejected fa fb fp fbnd ef factor odd gate _
  have result : finish z.decade (coefficient out 0,out.prior.length)=oldPair raw frac := by
    rw [dk,rawResult,old]
  have red := old_reduced raw frac rawBound fracBound nz
  rw [←result] at red
  have observed := buffer_image bits z.decade out.prior out.digit out.up first all red
  change returned bits z.decade out.prior out.digit out.up = decimalOutput bits (finish z.decade (coefficient out 0,out.prior.length)) at observed
  rw [largeOutput]
  change (loop 17 _ denWords _ _ ev).map _=_
  rw [run,Option.map_some,observed,result]

#print axioms large_words
#print axioms large_return
end MarshalFloat.Compiled
