import GayCorrection

namespace LoadCheck.GayReader

/-- Coordinates count ULPs on an interval of constant spacing. A normal
    hardware addition rounds its destination, including parity on a tie.
    The scaled subnormal path truncates the positive adjustment first. -/
def addUnits (r : ℚ) (c n : ℤ) := if (c:ℚ)<r then c+n else c-n
def gap (r : ℚ) (c : ℤ) := |r-c|
def cell (r : ℚ) (c : ℤ) := gap r c≤1/2 ∧ (gap r c=1/2 → c%2=0)
def roundedUnits (c : ℤ) (u : ℚ) :=
  let k := ⌊u⌋
  if u-k>1/2 ∨ (u-k=1/2 ∧ (c+k)%2=1) then k+1 else k
def lowTol : ℚ := 9007197453301141/18014398509481984
def highTol : ℚ := 4503600528090421/9007199254740992

def correction (scaled : Bool) (c : ℤ) (q : ℚ) : ℤ :=
  if q≤2 then 1 else if scaled then ⌊q/2⌋ else roundedUnits c (q/2)

def stopAfterAdd (scaled : Bool) (q : ℚ) : Prop :=
  let u := if q≤2 then 1 else q/2
  scaled=false ∧ (u-⌊u⌋<lowTol ∨ highTol<u-⌊u⌋)

instance (s : Bool) (q : ℚ) : Decidable (stopAfterAdd s q) := by
  unfold stopAfterAdd; infer_instance

def uniformLoop (r : ℚ) (scaled : Bool) (ratio : ℤ → ℚ) : ℕ → ℤ → Option ℤ
  | 0,_ => none
  | fuel+1,c =>
    if gap r c≤1/2 then
      some (if gap r c=1/2 ∧ c%2=1 then addUnits r c 1 else c)
    else
      let q:=ratio c
      let next:=addUnits r c (correction scaled c q)
      if stopAfterAdd scaled q then some next else uniformLoop r scaled ratio fuel next

private theorem moved (r : ℚ) (c n : ℤ) : gap r (addUnits r c n) = |gap r c-n| := by
  unfold gap addUnits
  split
  · rename_i lower
    rw [abs_of_pos (sub_pos.mpr lower),Int.cast_add]
    ring_nf
  · rename_i upper
    rw [abs_of_nonpos (by linarith : r-c≤0),Int.cast_sub]
    rw [←abs_neg (r-((c:ℚ)-(n:ℚ)))]
    ring_nf

private theorem direct (r : ℚ) (c : ℤ) (p : gap r c≤1/2) :
    cell r (if gap r c=1/2 ∧ c%2=1 then addUnits r c 1 else c) := by
  split
  · rename_i h
    unfold cell; rw [moved,h.1]; norm_num
    unfold addUnits; split <;> omega
  · rename_i h; refine ⟨p,fun t=>?_⟩
    have odd : c%2≠1 := fun eq=>h ⟨t,eq⟩
    omega

private theorem near_step (r : ℚ) (c : ℤ) (x : ℚ) (s : Bool)
    (acc : |x-2*gap r c|<1/10000000) (far : 1/2<gap r c) (near : gap r c<5/4) :
    gap r (addUnits r c (correction s c x))<1/2 := by
  obtain ⟨lo,hi⟩:=abs_lt.mp acc
  have unit : correction s c x=1 := by
    unfold correction; split
    · rfl
    · rename_i h
      have floorEq : ⌊x/2⌋=(1:ℤ) := Int.floor_eq_iff.mpr ⟨by push_cast; linarith,by push_cast; linarith⟩
      cases s <;> simp only [Bool.false_eq_true,ite_false,ite_true,roundedUnits,floorEq]
      rw [ite_eq_right]; push_cast; intro bad; rcases bad with a|⟨a,_⟩ <;> linarith
  rw [unit,moved]; push_cast; apply abs_lt.mpr; constructor <;> linarith

private theorem large_step (r : ℚ) (c : ℤ) (q : ℚ) (s : Bool)
    (acc : |q-2*gap r c|<1/10000000) (large : 2<q) :
    gap r (addUnits r c (correction s c q))<5/4 ∧
    (stopAfterAdd s q → gap r (addUnits r c (correction s c q))<1/2) := by
  let u:=q/2
  let k:=⌊u⌋
  have fl : (k:ℚ)≤u := Int.floor_le _
  have fu : u<(k:ℚ)+1 := Int.lt_floor_add_one _
  obtain ⟨lo,hi⟩ := abs_lt.mp acc
  have fit : |gap r c-u|<1/20000000 := by dsimp [u]; apply abs_lt.mpr; constructor <;> linarith
  have toll := binary_tolerance (gap r c) u k fit ⟨fl,fu⟩
  rw [moved]
  unfold correction stopAfterAdd
  simp only [ite_eq_right large.not_ge]
  change |gap r c-((if s then k else roundedUnits c u : ℤ):ℚ)|<5/4 ∧
    (s=false ∧ (u-k<lowTol ∨ highTol<u-k) → |gap r c-((if s then k else roundedUnits c u : ℤ):ℚ)|<1/2)
  obtain ⟨flr,fur⟩:=abs_lt.mp fit
  cases s with
  | true =>
    simp only [ite_true,Bool.true_eq_false,false_and,false_implies,and_true]
    apply abs_lt.mpr; constructor <;> linarith
  | false =>
    simp only [Bool.false_eq_true,ite_false,true_and]
    by_cases up : u-k>1/2 ∨ u-k=1/2 ∧ (c+k)%2=1
    · have picked : roundedUnits c u=k+1 := ite_eq_left up
      rw [picked,Int.cast_add,Int.cast_one]
      have ge : 1/2≤u-k := by rcases up with a|⟨a,_⟩ <;> linarith
      refine ⟨abs_lt.mpr ⟨by linarith,by linarith⟩,?_⟩
      rintro (bad|good)
      · exfalso; unfold lowTol at bad; linarith
      · exact toll.2 good
    · have picked : roundedUnits c u=k := ite_eq_right up
      rw [picked]
      have half : u-k≤1/2 := le_of_not_gt (fun a=>up (Or.inl a))
      refine ⟨abs_lt.mpr ⟨by linarith,by linarith⟩,?_⟩
      rintro (good|bad)
      · exact toll.1 good
      · exfalso; unfold highTol at bad; linarith

/-- The unchanged-exponent, interior branch of the old correction loop.
    Three probes suffice, even when the error is arbitrarily close to a
    midpoint. The ratio premise is a local arithmetic contract only for
    calls that the loop can make on this interval. -/
theorem finishes_uniform (r : ℚ) (scaled : Bool) (ratio : ℤ → ℚ) (c : ℤ)
    (valid : ∀ n, 1/2<gap r n → gap r n≤2^19 → |ratio n-2*gap r n|<1/10000000)
    (bounded : gap r c≤2^19) :
    ∃ n, uniformLoop r scaled ratio 3 c=some n ∧ cell r n := by
  have done (fuel : ℕ) (k : ℤ) (h : gap r k≤1/2) :
      ∃ n, uniformLoop r scaled ratio (fuel+1) k=some n ∧ cell r n :=
    ⟨_,by rw [uniformLoop,ite_eq_left h],direct r k h⟩
  have close (k : ℤ) (h : gap r k<5/4) :
      ∃ n, uniformLoop r scaled ratio 2 k=some n ∧ cell r n := by
    by_cases now : gap r k≤1/2
    · exact done 1 _ now
    have next := near_step r k (ratio k) scaled (valid k (lt_of_not_ge now) (by linarith)) (lt_of_not_ge now) h
    rw [uniformLoop,ite_eq_right now]; dsimp only
    split
    · exact ⟨_,rfl,next.le,fun eq=>False.elim (next.ne eq)⟩
    · exact done 0 _ next.le
  by_cases now : gap r c≤1/2
  · exact done 2 _ now
  let q:=ratio c
  have acc:=valid c (lt_of_not_ge now) bounded
  rw [uniformLoop,ite_eq_right now]; dsimp only
  by_cases small : q≤2
  · obtain ⟨lo,hi⟩:=abs_lt.mp acc
    change ratio c≤2 at small
    have h : gap r c<5/4 := by linarith
    have next:=near_step r c (ratio c) scaled acc (lt_of_not_ge now) h
    split
    · exact ⟨_,rfl,next.le,fun eq=>False.elim (next.ne eq)⟩
    · exact done 1 _ next.le
  · obtain ⟨near,early⟩:=large_step r c q scaled acc (lt_of_not_ge small)
    split
    · rename_i stop
      have h:=early stop
      exact ⟨_,rfl,h.le,fun eq=>False.elim (h.ne eq)⟩
    · exact close _ near

#print axioms finishes_uniform

/-- Scale can disable the fast exit even where the original grid is normal.
    The exit guard may depend on both the old and new exponent. -/
def gatedLoop (r : ℚ) (truncate : Bool) (allow : ℤ → ℤ → Bool)
    (ratio : ℤ → ℚ) : ℕ → ℤ → Option ℤ
  | 0,_ => none
  | fuel+1,c =>
    if gap r c≤1/2 then
      some (if gap r c=1/2 ∧ c%2=1 then addUnits r c 1 else c)
    else
      let q:=ratio c
      let next:=addUnits r c (correction truncate c q)
      if allow c next ∧ stopAfterAdd truncate q then some next
      else gatedLoop r truncate allow ratio fuel next

/-- Only probes within the initial error bound need a quotient contract.
    After the first update the remaining error is below 5/4 ULP. -/
theorem finishes_gated (r : ℚ) (trunc : Bool) (allow : ℤ → ℤ → Bool) (ratio : ℤ → ℚ)
    (valid : ∀ n, 1/2<gap r n → gap r n≤34 → |ratio n-2*gap r n|<1/10000000)
    (c : ℤ) (initial : gap r c≤34) :
    ∃ n, gatedLoop r trunc allow ratio 3 c=some n ∧ cell r n := by
  have done (fuel : ℕ) (k : ℤ) (h : gap r k≤1/2) :
      ∃ n, gatedLoop r trunc allow ratio (fuel+1) k=some n ∧ cell r n :=
    ⟨_,by rw [gatedLoop,ite_eq_left h],direct r k h⟩
  have close (k : ℤ) (h : gap r k<5/4) :
      ∃ n, gatedLoop r trunc allow ratio 2 k=some n ∧ cell r n := by
    by_cases now : gap r k≤1/2
    · exact done 1 _ now
    have next:=near_step r k (ratio k) trunc (valid k (lt_of_not_ge now) (by linarith)) (lt_of_not_ge now) h
    rw [gatedLoop,ite_eq_right now]; dsimp only
    split
    · exact ⟨_,rfl,next.le,fun eq=>False.elim (next.ne eq)⟩
    · exact done 0 _ next.le
  by_cases now : gap r c≤1/2
  · exact done 2 _ now
  let q:=ratio c
  have acc:=valid c (lt_of_not_ge now) initial
  rw [gatedLoop,ite_eq_right now]; dsimp only
  by_cases small : q≤2
  · obtain ⟨lo,hi⟩:=abs_lt.mp acc
    change ratio c≤2 at small
    have h : gap r c<5/4 := by linarith
    have next:=near_step r c (ratio c) trunc acc (lt_of_not_ge now) h
    split
    · exact ⟨_,rfl,next.le,fun eq=>False.elim (next.ne eq)⟩
    · exact done 1 _ next.le
  · obtain ⟨near,early⟩:=large_step r c q trunc acc (lt_of_not_ge small)
    split
    · rename_i stop
      have h:=early stop.2
      exact ⟨_,rfl,h.le,fun eq=>False.elim (h.ne eq)⟩
    · exact close _ near

theorem gated_span (r : ℚ) (w c : ℤ) (h : cell r w) (bound : gap r c≤34) :
    w-35<c ∧ c<w+35 := by
  obtain ⟨l,u⟩:=abs_le.mp bound
  obtain ⟨a,b⟩:=abs_le.mp h.1
  have hl : (w:ℚ)-35<(c:ℚ) := by linarith
  have hu : (c:ℚ)<(w:ℚ)+35 := by linarith
  exact ⟨by exact_mod_cast hl,by exact_mod_cast hu⟩

#print axioms finishes_gated
#print axioms gated_span

inductive Decision where
  | finish (n : ℤ)
  | repeat (n : ℤ)

def runProbes (probe : ℤ → Decision) : ℕ → ℤ → Option ℤ
  | 0,_ => none
  | fuel+1,c => match probe c with
    | .finish n => some n
    | .repeat n => runProbes probe fuel n

/-- The integer update on the scaled lattice cannot move a positive
    candidate below one if the decimal rounds to a positive number. -/
theorem scaled_positive (r : ℚ) (c : ℤ) (q : ℚ) (rp : 1/2<r) (cp : 1≤c)
    (far : 1/2<gap r c) (acc : |q-2*gap r c|<1/10000000) :
    1≤addUnits r c (correction true c q) := by
  unfold addUnits correction
  obtain ⟨l,h⟩:=abs_lt.mp acc
  by_cases up : (c:ℚ)<r
  · rw [ite_eq_left up]
    split
    · omega
    · rename_i big; simp only [ite_true]
      have hp : (1:ℤ)≤⌊q/2⌋ := Int.le_floor.mpr (by push_cast; linarith)
      omega
  · rw [ite_eq_right up]
    have eq : gap r c=c-r := by unfold gap; rw [abs_of_nonpos (by linarith)]; ring
    rw [eq] at h far
    split
    · have cp' : (1:ℚ)<c := by linarith
      have : (1:ℤ)<c := by exact_mod_cast cp'
      omega
    · simp only [ite_true]
      have hf : ⌊q/2⌋<c := Int.floor_lt.mpr (by linarith)
      omega

/-- Local refinement rule for the executable reader, which may suppress
    any early exit. Its quotient is required only at reachable probes. -/
theorem driver_refinement (r : ℚ) (trunc : Bool) (good : ℤ → Prop)
    (probe : ℤ → Decision) (c : ℤ) (gc : good c) (initial : gap r c≤34)
    (directCut : ∀ k, good k → gap r k≤1/2 →
       probe k=.finish (if gap r k=1/2 ∧ k%2=1 then addUnits r k 1 else k))
    (updateCut : ∀ k, good k → 1/2<gap r k → gap r k≤34 →
       ∃ q : ℚ, |q-2*gap r k|<1/10000000 ∧
         let n:=addUnits r k (correction trunc k q)
         good n ∧ ((probe k=.finish n ∧ stopAfterAdd trunc q) ∨ probe k=.repeat n)) :
    ∃ n, runProbes probe 3 c=some n ∧ cell r n := by
  have done (fuel : ℕ) (k : ℤ) (g : good k) (d : gap r k≤1/2) :
      ∃ n, runProbes probe (fuel+1) k=some n ∧ cell r n :=
    ⟨_,by rw [runProbes,directCut k g d], direct r k d⟩
  have close (k : ℤ) (g : good k) (small : gap r k<5/4) :
      ∃ n, runProbes probe 2 k=some n ∧ cell r n := by
    by_cases ok : gap r k≤1/2
    · exact done 1 _ g ok
    obtain ⟨q,acc,gn,action⟩:=updateCut k g (lt_of_not_ge ok) (by linarith)
    have b:=near_step r k q trunc acc (lt_of_not_ge ok) small
    rcases action with ⟨fin,_⟩|again
    · exact ⟨_,by rw [runProbes,fin],b.le,fun eq=>False.elim (b.ne eq)⟩
    · simpa only [runProbes,again] using done 0 _ gn b.le
  by_cases ok : gap r c≤1/2
  · exact done 2 _ gc ok
  obtain ⟨q,acc,gn,action⟩:=updateCut c gc (lt_of_not_ge ok) initial
  by_cases small : q≤2
  · obtain ⟨lo,hi⟩:=abs_lt.mp acc
    have near:=near_step r c q trunc acc (lt_of_not_ge ok) (by linarith)
    rcases action with ⟨fin,_⟩|again
    · exact ⟨_,by rw [runProbes,fin],near.le,fun eq=>False.elim (near.ne eq)⟩
    · simpa only [runProbes,again] using done 1 _ gn near.le
  · obtain ⟨near,early⟩:=large_step r c q trunc acc (lt_of_not_ge small)
    rcases action with ⟨fin,stop⟩|again
    · have h:=early stop
      exact ⟨_,by rw [runProbes,fin],h.le,fun eq=>False.elim (h.ne eq)⟩
    · simpa only [runProbes,again] using close _ gn near

#print axioms scaled_positive
#print axioms driver_refinement

theorem next_bound (r : ℚ) (c : ℤ) (q : ℚ) (trunc : Bool) (far : 1/2<gap r c)
    (acc : |q-2*gap r c|<1/10000000) :
    gap r (addUnits r c (correction trunc c q))<5/4 := by
  by_cases small : q≤2
  · obtain ⟨lo,hi⟩:=abs_lt.mp acc
    exact (near_step r c q trunc acc far (by linarith)).trans (by norm_num)
  · exact (large_step r c q trunc acc (lt_of_not_ge small)).1

theorem cell_identifies (r : ℚ) (k w : ℤ) (hk : cell r k) (hw : cell r w) : k=w := by
  have ordered (n m : ℤ) (a : cell r n) (b : cell r m) (lt : n<m) : False := by
    obtain ⟨l,u⟩:=abs_le.mp a.1
    obtain ⟨j,v⟩:=abs_le.mp b.1
    have step : (n:ℚ)+1≤(m:ℚ) := by exact_mod_cast (show n+1≤m by omega)
    have mid : r-(n:ℚ)=1/2 := by linarith
    have low : r-(m:ℚ)=-(1/2) := by linarith
    have adjacent : m=n+1 := by exact_mod_cast (show (m:ℚ)=(n:ℚ)+1 by linarith)
    have even:=a.2 (by unfold gap; rw [mid]; norm_num)
    have odd:=b.2 (by unfold gap; rw [low]; norm_num)
    omega
  exact le_antisymm (le_of_not_gt (ordered w k hw hk)) (le_of_not_gt (ordered k w hk hw))

#print axioms cell_identifies
end LoadCheck.GayReader
