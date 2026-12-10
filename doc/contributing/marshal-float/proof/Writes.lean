import LoopImage
import DecimalBuffer

namespace MarshalFloat.Compiled
open Words CQuorem Gay OldHeap

/-- The first quotient, every written digit, and the exact number of writes
    belong to this execution, including runs that terminate at the first digit. -/
theorem writes {fuel : ℕ} {b s lo hi : List ℕ} {even : Bool} {out : Exit}
    (hit : loop fuel b s lo hi even=some out) :
    (out.prior++[out.digit]).headD 0=(quoremExec b s).1 ∧
    (∀ d∈out.prior++[out.digit],d<10) ∧ out.prior.length+1≤fuel := by
  induction fuel generalizing b lo hi out with
  | zero => contradiction
  | succ n ih =>
    let z:=quoremExec b s
    rw [loop] at hit
    have g : canRead b s lo hi=true := by
      by_contra ng
      rw [ite_eq_right ng] at hit; contradiction
    rw [ite_eq_left g] at hit
    dsimp only at hit
    rw [←show z=quoremExec b s from rfl] at hit
    have c : canCompare z.2 s hi z.1=true := by
      by_contra nc
      rw [ite_eq_right nc] at hit; contradiction
    rw [ite_eq_left c] at hit
    have q : z.1<10 := (of_decide_eq_true c).1
    cases step : fromHeap z.2 s lo hi (delta s hi) even z.1 with
    | lower =>
      rw [step] at hit
      cases hit
      simpa [z] using q
    | upper =>
      rw [step] at hit
      cases hit
      simpa [z] using q
    | nextDigit =>
      rw [step] at hit
      cases h : loop n (mulAdd z.2 10 0) s (mulAdd lo 10 0) (mulAdd hi 10 0) even with
      | none => simp [h] at hit
      | some next =>
        rw [h] at hit
        cases hit
        obtain ⟨_,bound,len⟩:=ih h
        refine ⟨rfl,?_,?_⟩
        · intro d hd
          change d∈z.1::(next.prior++[next.digit]) at hd
          rcases List.mem_cons.mp hd with eq|tail
          · exact eq ▸ q
          · exact bound d tail
        · change (next.prior.length+1)+1≤n+1; omega

/-- liveness, digit bounds, the first nonzero byte and the abstract result
    hold jointly, for one concrete trace. No return is inferred from none. -/
theorem first_exit {s b lo hi : List ℕ} {f : ℕ} (even : Bool)
    (dr : PosRep s) (br : Rep b) (lr : PosRep lo) (hr : PosRep hi)
    (sw : s.length≤25) (sv : num s<2^800)
    (top : 2^27≤s.getLastD 0 ∧ s.getLastD 0<2^28)
    (lead : num s≤num b ∧ num b<10*num s) (center : num b=2*f*num hi)
    (fp : 0<f) (fb : f<2^53) (margins : num lo=num hi ∨ num hi=2*num lo ∧ f=2^52) :
    ∃ out, loop 17 b s lo hi even=some out ∧
      0<(out.prior++[out.digit]).headD 0 ∧ (∀ d∈out.prior++[out.digit],d<10) ∧
      out.prior.length+1≤17 ∧
      atFirst 17 (num b) (num s) (num lo) (num hi) even =
        some (coefficient out 0,out.prior.length) := by
  have mh : num hi≤num b := by
    rw [center]
    have c:=Nat.mul_le_mul_right (num hi) (show 1≤2*f by omega)
    simpa using c
  have ml : num lo≤num hi := by rcases margins with h|⟨h,_⟩ <;> omega
  have run:=loop_image 17 s dr sw sv top b lo hi 0 f even ⟨br,dr.pos.trans_le lead.1⟩ lr hr lead.2
    (by omega) (by omega) (by simpa using center)
  have terminate:=within17 (num b) (num s) (num lo) (num hi) f even lead.1 dr.pos lr.pos center fb margins
  simp only [Nat.mul_zero,Nat.zero_add] at run
  change (loop 17 b s lo hi even).map _ = atFirst 17 (num b) (num s) (num lo) (num hi) even at run
  cases h : loop 17 b s lo hi even with
  | none => rw [h] at run; exact (terminate run.symm).elim
  | some out =>
    rw [h] at run
    obtain ⟨head,all,len⟩:=writes h
    have quot:=quorem_exact br.bounded dr.bounded br.header dr.header dr.pos
      (numerator_length br.header dr.bounded dr.pos top.2 lead.2) (by have := top.1; omega) lead.2
    refine ⟨out,rfl,?_,all,len,run.symm⟩
    rw [head,quot.1]
    exact Nat.div_pos lead.1 dr.pos

#print axioms writes
#print axioms first_exit
end MarshalFloat.Compiled
