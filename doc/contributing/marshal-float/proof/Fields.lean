import DecimalScan
import FrameCore

namespace LoadCheck.ASCII
open MarshalFloat.Gay

def decDigits (n : ℕ) := if n=0 then [0] else (Nat.digits 10 n).reverse

private theorem zero_digit : digits [0] := by intro d hd; simp only [List.mem_singleton] at hd; omega

theorem folds_repr (ds : List ℕ) :
    fold 0 ds.reverse = Nat.ofDigits 10 ds := by
  induction ds with
  | nil => rfl
  | cons x xs ih =>
    rw [List.reverse_cons]; unfold fold at *
    simp only [List.foldl_append,List.foldl_cons,List.foldl_nil,Nat.ofDigits_cons]
    rw [ih]; ring

theorem decimal_digits (n : ℕ) :
    digits (decDigits n) ∧ decDigits n≠[] ∧ fold 0 (decDigits n)=n ∧
      (toString n).toList = (decDigits n).map Nat.digitChar := by
  by_cases z : n=0
  · subst n; exact ⟨zero_digit,by decide,rfl,rfl⟩
  · simp only [decDigits,z,ite_false]
    refine ⟨?_,by simpa using (Nat.digits_ne_nil_iff_ne_zero (b:=10)).mpr z,?_,?_⟩
    · intro d hd; exact Nat.digits_lt_base (by decide) (List.mem_reverse.mp hd)
    · rw [folds_repr,Nat.ofDigits_digits]
    · exact MarshalFloat.Target.Current.rendered n (by omega)

theorem ascii_chars (ds : List ℕ) (valid : digits ds) :
    (ds.map Nat.digitChar).map Char.toNat=ascii ds := by
  simp only [ascii,List.map_map]
  apply List.map_congr_left
  intro x hx
  have m := valid x hx
  interval_cases x <;> rfl

private theorem exponent_text (e : ℤ) (tail : List ℕ) :
    exponent (101::((toString e).toList.map Char.toNat ++0::tail)) = (e,0::tail) := by
  have part (neg : Bool) (n : ℕ) :
      exponent (101::((if neg then [45] else [])++(toString n).toList.map Char.toNat++0::tail)) =
        (if neg then -(n:ℤ) else n,0::tail) := by
    obtain ⟨digitsOK,notNil,eval,repr⟩ := decimal_digits n
    rw [repr,ascii_chars _ digitsOK]
    cases eq : decDigits n with
    | nil => exact (notNil eq).elim
    | cons d ds =>
      rw [eq] at digitsOK eval
      simpa only [Bool.false_eq_true,ite_false,eval] using exponent_bytes neg false false d ds tail digitsOK
  cases e with
  | ofNat n => exact part false n
  | negSucc n =>
    have h:=part true (n+1)
    change exponent (101::(("-"++toString (n+1)).toList.map Char.toNat++0::tail))=_
    rw [show Int.negSucc n= -((n+1:ℕ):ℤ) by omega]
    simpa [String.toList_append,List.append_assoc] using h

structure Fields where
  whole : List ℕ
  frac : List ℕ
  exponent : Option ℤ

def fields (ds : List ℕ) (p : ℤ) : Fields :=
  let pt := (ds.length:ℤ)+p
  if pt < -3 ∨ (ds.length:ℤ)<pt then ⟨ds.take 1,ds.drop 1,some (pt-1)⟩
  else if 0<pt then ⟨ds.take pt.toNat,ds.drop pt.toNat,none⟩
  else ⟨[0],List.replicate (-pt).toNat 0 ++ ds,none⟩

def payload (s : Fields) :=
  ascii s.whole ++ (if s.frac.isEmpty then [] else 46::ascii s.frac) ++
  (match s.exponent with | none=>[] | some e=>101::(toString e).toList.map Char.toNat)

def scan (s : List ℕ) : ℕ × ℤ × List ℕ :=
  let (a,b,rest) := splitPoint s
  let (e,tail) := exponent rest
  (fold (fold 0 a) b,e-(b.length:ℤ),tail)

theorem scan_payload (f : Fields) (tail : List ℕ) (h : digits f.whole) (g : digits f.frac) :
    scan (payload f ++ 0::tail)=(fold (fold 0 f.whole) f.frac,
      (f.exponent.getD 0)-(f.frac.length:ℤ),0::tail) := by
  have sig (c : ℕ) (rest : List ℕ) (sep : isDigit c=false) (nd : c≠46) :
      splitPoint (ascii f.whole++(if f.frac.isEmpty then [] else 46::ascii f.frac)++c::rest) =
        (f.whole,f.frac,c::rest) := by
    cases z : f.frac.isEmpty with
    | true =>
      have nil := List.isEmpty_iff.mp z
      simpa only [nil,ite_true,Bool.false_eq_true,ite_false] using
        fixed_parts f.whole f.frac c rest h g sep false (fun _=>nil) nd
    | false =>
      simpa only [Bool.false_eq_true,ite_false,ite_true] using
        fixed_parts f.whole f.frac c rest h g sep true (by simp) nd
  cases ex : f.exponent with
  | none =>
    simp only [scan,payload,ex,List.append_nil,sig 0 tail (by decide) (by decide)]
    rfl
  | some e =>
    have sep:=sig 101 ((toString e).toList.map Char.toNat++0::tail) (by decide) (by decide)
    unfold scan payload
    simp only [ex,List.append_assoc,List.cons_append] at sep ⊢
    rw [sep]; change (fold (fold 0 f.whole) f.frac,
      (exponent (101::((toString e).toList.map Char.toNat++0::tail))).1-f.frac.length,
      (exponent (101::((toString e).toList.map Char.toNat++0::tail))).2) = _
    rw [exponent_text]; rfl

private theorem folded_zeros (k : ℕ) : fold 0 (List.replicate k 0)=0 := by
  induction k with
  | zero => rfl
  | succ k ih => simpa [List.replicate_succ,fold] using ih

theorem inverse_layout (n : ℕ) (p : ℤ) (tail : List ℕ) :
    scan (payload (fields (decDigits n) p) ++ 0::tail)=(n,p,0::tail) := by
  obtain ⟨valid,nz,val,_⟩ := decimal_digits n
  let ds := decDigits n
  let pt : ℤ := (ds.length:ℤ)+p
  have len : 0<ds.length := List.length_pos_iff.mpr nz
  have cut (k : ℕ) : fold (fold 0 (ds.take k)) (ds.drop k)=n := by
    unfold fold; rw [←List.foldl_append,List.take_append_drop]; exact val
  have vd (k : ℕ) : digits (ds.take k) ∧ digits (ds.drop k) := by
    exact ⟨fun _ hx=>valid _ (List.mem_of_mem_take hx),fun _ hx=>valid _ (List.mem_of_mem_drop hx)⟩
  change scan (payload (fields ds p)++0::tail)=_
  dsimp only [fields]
  split
  · have h:=scan_payload (Fields.mk (ds.take 1) (ds.drop 1) (some (pt-1))) tail (vd 1).1 (vd 1).2
    rw [h,cut]; simp only [Option.getD_some,List.length_drop]
    congr 2; dsimp [pt]; omega
  · split
    · rename_i mid
      have h:=scan_payload (Fields.mk (ds.take pt.toNat) (ds.drop pt.toNat) none)
        tail (vd _).1 (vd _).2
      rw [h,cut]; simp only [Option.getD_none,List.length_drop]
      congr 2; dsimp [pt] at *; omega
    · rename_i neg
      have all : digits (List.replicate (-pt).toNat 0++ds) := by
        intro d hd; rcases List.mem_append.mp hd with l|r
        · have := (List.mem_replicate.mp l).2; omega
        · exact valid _ r
      have h:=scan_payload (Fields.mk [0] (List.replicate (-pt).toNat 0++ds) none)
        tail zero_digit all
      rw [h]
      have f : fold (fold 0 [0]) (List.replicate (-pt).toNat 0++ds)=n := by
        change fold 0 (List.replicate _ _ ++ ds)=n
        unfold fold; rw [List.foldl_append,show (List.replicate (-pt).toNat 0).foldl _ 0=0 from folded_zeros _]
        exact val
      simp only [f,Option.getD_none,List.length_append,List.length_replicate]
      congr 2; dsimp [pt] at *; omega

#print axioms scan_payload
#print axioms inverse_layout
end LoadCheck.ASCII
