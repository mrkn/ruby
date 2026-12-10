import InitialImage
import SmallAgreement
import Returned

namespace MarshalFloat.Compiled
open Gay Words OldSmall IEEEGrid CEstimate Target Target.NumericJoin

def sig (raw frac : ℕ) := if raw=0 then frac else 2^52+frac
def exp2 (raw : ℕ) : ℤ := if raw=0 then -1074 else (raw:ℤ)-1075
def regularOrPower (raw frac : ℕ) :=
  let f:=sig raw frac
  let e:=exp2 raw
  if raw≠0 ∧ frac=0 then oldPower e else oldRaw f e (leading f e)

theorem model_fields (raw frac : ℕ) :
    oldPair raw frac=withInteger (sig raw frac) (exp2 raw) (regularOrPower raw frac) := by
  by_cases rn : raw=0 <;> by_cases f0 : frac=0 <;> simp [oldPair,sig,exp2,regularOrPower,rn,f0]

def estimate (f : ℕ) (e : ℤ) (fa fb : Bool) :=
  (evalSSA (normalizedI f e) (normalized (normalizedI f e) (normalizedM f)) fa fb).2

/-- The rejected physical gate cannot hide a value accepted by the model's
    integer shortcut. The decimal table is exact throughout [0,14]. -/
theorem rejected {f u t : ℕ} {e : ℤ} (fa fb : Bool) (pos : 0<f) (bound : f<2^53)
    (ef : -1074≤e ∧ e≤971) (factor : f=u*2^t) (odd : u%2=1)
    (gate : ¬(0≤e+t ∧ tableDecade (_root_.value f e) (estimate f e fa fb)<15)) (other : ℕ×ℤ) :
    withInteger f e other=other := by
  unfold withInteger
  dsimp only
  split
  next yes =>
    obtain ⟨eq,positive,lim⟩:=yes
    let n:=(_root_.value f e).num.toNat/(_root_.value f e).den
    change _root_.value f e=(n:ℚ) at eq
    change Nat.log 10 n≤14 at lim
    let k:=estimate f e fa fb
    obtain ⟨ssa,_,_,correct⟩:=old_entry_decade f e fa fb pos bound ef
    change k=firstEstimate f e fa fb at ssa
    change (if _root_.value f e < (10:ℚ)^k then k-1 else k)=Int.log 10 (_root_.value f e) at correct
    rw [eq,Int.log_natCast] at correct
    have decade : tableDecade (_root_.value f e) k = (Nat.log 10 n:ℤ) := by
      rw [eq]
      by_cases below : (n:ℚ)<(10:ℚ)^k
      · rw [ite_eq_left below] at correct
        rw [tableDecade,ite_eq_left ⟨by omega,by omega,below⟩]; exact correct
      · rw [ite_eq_right below] at correct
        rw [tableDecade,ite_eq_right (fun h=>below h.2.2)]
        exact correct
    have selected := (mode_zero_gate f u t e fa fb pos bound ef factor odd).mpr
      ⟨n,eq,positive,lim,ssa ▸ decade⟩
    exact (gate (by simpa only [←ssa] using selected)).elim
  next => rfl

private theorem margin_ratio {f s b high : ℕ} {e k : ℤ}
    (g : Grid f e k s (b/s) (b%s) high) : high*den e k=margin e k*s := by
  have ref:=Gay.initial f e k
  let v:ℚ:=ulp e*10^(-k)
  have a : (2:ℚ)*high=v*s := g.scale
  have d : (2:ℚ)*(margin e k)=v*(den e k) := ref.scale
  have cross : ((2:ℚ)*high)*(den e k)=((2:ℚ)*(margin e k))*s := by rw [a,d]; ring
  have x : (high:ℚ)*(den e k)=(margin e k:ℚ)*s := by linarith only [cross]
  exact_mod_cast x

private theorem result_matches {s b lo hi s' b' lo' hi' c n : ℕ} {even : Bool}
    (ds : 0<s) (ds' : 0<s') (lp : 0<lo')
    (bn : b*s'=b'*s) (ln : lo*s'=lo'*s) (hn : hi*s'=hi'*s)
    (hit : atFirst 17 b s lo hi even=some (c,n)) :
    digits s' (b'/s') (b'%s') lo' hi' even=(c,n) := by
  rw [same_ratios 17 _ _ _ _ _ _ _ _ _ ds ds' bn ln hn] at hit
  exact result_of_run (bounded_emits 17 _ _ _ _ _ _ _ even hit) (Nat.mod_lt _ ds') lp

theorem regular_result {f s b lo hi c n : ℕ} {e k : ℤ}
    (g : Grid f e k s (b/s) (b%s) hi) (equal : lo=hi)
    (hit : atFirst 17 b s lo hi (decide (f%2=0))=some (c,n)) :
    finish k (c,n)=oldRaw f e k := by
  subst lo
  have center : b=2*f*hi := (Nat.div_add_mod' b s).symm.trans g.center
  have m:=margin_ratio g
  have mid : b*den e k=(2*f*margin e k)*s := by rw [center,Nat.mul_assoc,m]; ring
  have pair:=result_matches (show 0<s by have := g.rem_lt; omega) (show 0<den e k by unfold den; positivity)
    (show 0<margin e k by unfold margin; positivity) mid m m hit
  exact (congrArg (finish k) pair).symm

theorem power_result {s b lo hi c n : ℕ} {e : ℤ}
    (g : Grid (2^52) e (leading (2^52) e) s (b/s) (b%s) hi)
    (normal : if e= -1074 then lo=hi else hi=2*lo)
    (hit : atFirst 17 b s lo hi true=some (c,n)) :
    finish (leading (2^52) e) (c,n)=oldPower e := by
  let k:=leading (2^52) e
  let st:=2*den e k
  let ht:=2*margin e k
  let lt0:=if e= -1074 then ht else ht/2
  have sp : 0<st := by dsimp [st,den]; positivity
  have lp : 0<lt0 := by
    dsimp only [lt0,ht]; split
    · unfold margin; positivity
    · rw [Nat.mul_div_cancel_left _ (by decide : 0<2)]; unfold margin; positivity
  have mg : hi*den e k=margin e k*s := margin_ratio g
  have upper : hi*st=ht*s := calc
    _ = 2*(hi*den e k) := by dsimp [st]; ring
    _ = _ := by rw [mg]; dsimp [ht]; ring
  have lower : lo*st=lt0*s := by
    by_cases eq:e= -1074
    · rw [ite_eq_left eq] at normal
      simpa only [lt0,eq,ite_true,normal] using upper
    · rw [ite_eq_right eq] at normal
      rw [show lt0=margin e k by simp [lt0,ht,eq]]
      rw [normal,Nat.mul_assoc] at upper
      change 2*(lo*st)=2*margin e k*s at upper
      rw [Nat.mul_assoc] at upper
      omega
  have center : b=2*2^52*hi := (Nat.div_add_mod' b s).symm.trans g.center
  have bn : b*st=(2*2^52*ht)*s := by rw [center,Nat.mul_assoc,upper]; ring
  have pair:=result_matches (show 0<s by have := g.rem_lt; omega) sp lp bn lower upper hit
  exact (congrArg (finish k) pair).symm

private theorem reduction (d : ℕ) (k : ℤ) :
    (reduceDecimal d k).1=0 ∨ (reduceDecimal d k).1%10≠0 := by
  fun_induction reduceDecimal d k with
  | case1 _ _ _ ih => exact ih
  | case2 _ _ stop => omega

theorem old_reduced (raw frac : ℕ) (range : raw<2047) (fraction : frac<2^52) (nz : raw≠0 ∨ frac≠0) :
    (oldPair raw frac).1%10≠0 := by
  obtain ⟨t,_,shape,canon⟩:=writer_shape_and_decimal raw frac range fraction nz
  have pos := (layout_digits t shape).1
  rw [pair_equal raw frac range fraction nz,←canon]
  exact (reduction (coeff t) t.exp).resolve_left pos.ne'

#print axioms rejected
#print axioms regular_result
#print axioms power_result
#print axioms old_reduced
end MarshalFloat.Compiled
