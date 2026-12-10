import Fields

namespace LoadCheck.ASCII
open MarshalFloat.Gay

def fieldChars (s : Fields) :=
  s.whole.map Nat.digitChar ++
  (if s.frac.isEmpty then [] else '.'::s.frac.map Nat.digitChar) ++
  (match s.exponent with | none=>[] | some e=>'e'::(toString e).toList)

theorem layout_digits (ds : List ℕ) (p : ℤ) (ok : digits ds) (nz : ds≠[]) :
    let f := fields ds p
    digits f.whole ∧ digits f.frac ∧ f.whole≠[] := by
  have lh : 0<ds.length := List.length_pos_iff.mpr nz
  have spread (k : ℕ) (kp : 0<k) :
      digits (ds.take k) ∧ digits (ds.drop k) ∧ ds.take k≠[] := by
    exact ⟨fun _ h=>ok _ (List.mem_of_mem_take h),fun _ h=>ok _ (List.mem_of_mem_drop h),
      List.length_pos_iff.mp (by simp [List.length_take,kp,lh])⟩
  dsimp only [fields]
  split
  · exact spread 1 (by decide)
  · split
    · exact spread _ (by omega)
    · refine ⟨?_,?_,by simp⟩
      · intro x h; simp only [List.mem_singleton] at h; omega
      · intro x h
        rcases List.mem_append.mp h with l|r
        · have := (List.mem_replicate.mp l).2; omega
        · exact ok _ r

private theorem as_payload (s : Fields) (a : digits s.whole) (b : digits s.frac) :
    (fieldChars s).map Char.toNat=payload s := by
  cases eq:s.exponent <;> cases h:s.frac.isEmpty <;>
    simp [fieldChars,payload,eq,h,ascii_chars _ a,ascii_chars _ b,Char.toNat]

private theorem signed_digits (ds : List ℕ) (valid : digits ds) (nz : ds≠[]) (tail : List ℕ) (neg : Bool) :
    sign ((if neg then [45] else [])++(ascii ds++tail))=(neg,ascii ds++tail) := by
  cases ds with
  | nil => contradiction
  | cons d ds => cases neg <;> rfl

theorem sign_layout (ds : List ℕ) (p : ℤ) (neg : Bool) (tail : List ℕ) (valid : digits ds) (nz : ds≠[]) :
    let f := fields ds p
    sign ((if neg then [45] else [])++(payload f++tail)) = (neg,payload f++tail) := by
  obtain ⟨ok,_,nn⟩ := layout_digits ds p valid nz
  unfold payload; simp only [List.append_assoc]
  exact signed_digits _ ok nn _ neg

private theorem bounded_exp (e : ℤ) (x : ℕ) (hx : x∈(toString e).toList.map Char.toNat) : x<256 := by
  have nat (n : ℕ) : ∀ y∈(toString n).toList.map Char.toNat, y<256 := by
    obtain ⟨ok,_,_,pr⟩ := decimal_digits n
    rw [pr,ascii_chars _ ok]
    intro y hy; obtain ⟨a,h,rfl⟩:=List.mem_map.mp hy
    have hh:=ok a h; omega
  cases e with
  | ofNat n => exact nat n _ hx
  | negSucc n =>
    change x∈("-" ++ (toString (n+1))).toList.map Char.toNat at hx
    simp only [String.toList_append,List.map_append,List.mem_append] at hx
    rcases hx with h|h
    · change x∈[45] at h; simp only [List.mem_singleton] at h; omega
    · exact nat _ _ h

private theorem byte_bounds (s : Fields) (a : digits s.whole) (b : digits s.frac) :
    ∀ x∈payload s, x<256 := by
  have bound (ds : List ℕ) (h : digits ds) : ∀ x∈ascii ds,x<256 := by
    intro x hx; obtain ⟨d,hd,rfl⟩:=List.mem_map.mp hx; have :=h d hd; omega
  intro x hx; unfold payload at hx; simp only [List.mem_append] at hx
  rcases hx with (w|f)|e
  · exact bound _ a _ w
  · split at f
    · contradiction
    · rcases List.mem_cons.mp f with rfl|tail
      · decide
      · exact bound _ b _ tail
  · split at e
    · contradiction
    · rcases List.mem_cons.mp e with rfl|tail
      · decide
      · exact bounded_exp _ _ tail

def signedBody (neg : Bool) (s : Fields) := (if neg then [45] else [])++payload s

theorem emitted (neg : Bool) (n : ℕ) (p : ℤ) :
    let wire := floatWire neg (n,p)
    (wire.drop 4).map UInt8.toNat = signedBody neg (fields (decDigits n) p) := by
  obtain ⟨ok,nn,_,pr⟩ := decimal_digits n
  let ds:=decDigits n
  let f:=fields ds p
  have chars :
      let cs := ds.map Nat.digitChar
      let pt : ℤ := (ds.length:ℤ)+p
      let fract := fun (l : List Char)=>if l.isEmpty then [] else '.'::l
      (if pt < -3 ∨ (ds.length:ℤ)<pt then cs.take 1++fract (cs.drop 1)++['e']++(toString (pt-1)).toList
       else if 0<pt then cs.take pt.toNat++fract (cs.drop pt.toNat)
       else ['0','.']++List.replicate (-pt).toNat '0'++cs) = fieldChars f := by
    dsimp only [f,fields]
    split
    · cases ds with
      | nil => rfl
      | cons d tail => cases tail <;> simp [fieldChars,List.append_assoc]
    · split
      · simp [fieldChars,List.map_take,List.map_drop]
      · have nonempty (k:ℕ) : (List.replicate k 0++ds).isEmpty=false := by
          simp [List.isEmpty_iff,show ds≠[] from nn]
        simp [fieldChars,nonempty,Nat.digitChar,ds]
  have bound := layout_digits ds p ok nn
  have asciiEq:=as_payload f bound.1 bound.2.1
  let signed := (if neg then ['-'] else [])++fieldChars f
  have sg : signed.map Char.toNat=signedBody neg f := by
    cases neg <;> simp [signed,signedBody,asciiEq]
  have lim : ∀ x∈signedBody neg f, x<256 := by
    intro x hx; cases neg <;> simp [signedBody] at hx
    · exact byte_bounds f bound.1 bound.2.1 x hx
    · rcases hx with l|h
      · subst x; decide
      · exact byte_bounds f bound.1 bound.2.1 x h
  unfold floatWire
  simp only [pr,List.length_map]
  change ((([4,8,102,_] : List UInt8)++((if neg then ['-'] else [])++_).map (fun c : Char=>c.toNat.toUInt8)).drop 4).map UInt8.toNat=_
  rw [chars]
  change (signed.map (fun c=>c.toNat.toUInt8)).map UInt8.toNat=signedBody neg f
  rw [←sg,List.map_map]
  apply List.map_congr_left
  intro c h
  have hc : c.toNat∈signedBody neg f := sg ▸ List.mem_map_of_mem h
  exact Nat.mod_eq_of_lt (lim _ hc)

/-- Input is the payload already obtained by r_bytes. A C string has a
    terminator at the end. Appending an arbitrary binary tail after that
    terminator retains its exact starting offset and all subsequent bytes. -/
def decodeFinite (payloadBytes : List ℕ) : Bool × ℕ × List ℕ :=
  let (neg,rest) := sign payloadBytes
  let (d,p,tail) := scan rest
  (neg,fastRead d p,tail)

theorem decode_wire (neg : Bool) (n : ℕ) (p : ℤ) (tail : List ℕ) :
    decodeFinite (((floatWire neg (n,p)).drop 4).map UInt8.toNat++0::tail) =
      (neg,fastRead n p,0::tail) := by
  obtain ⟨ok,nn,_,_⟩ := decimal_digits n
  rw [emitted]; unfold decodeFinite signedBody
  simp only [List.append_assoc,sign_layout (decDigits n) p neg (0::tail) ok nn,inverse_layout]

theorem decode_master_finite (raw frac : ℕ) (neg : Bool) (hr : raw<2047) (hf : frac<2^52)
    (nz : raw≠0 ∨ frac≠0) :
    decodeFinite (((floatWire neg (MarshalFloat.Target.targetDecimal raw frac)).drop 4).map UInt8.toNat++[0]) =
      (neg,raw*2^52+frac,[0]) := by
  rw [decode_wire]; exact congrArg (fun w=>(neg,w,[0])) (read_master_finite _ _ hr hf nz)

#print axioms emitted
#print axioms decode_master_finite
end LoadCheck.ASCII
