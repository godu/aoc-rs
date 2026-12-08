module
prelude
public import Trusted.MirSemantics

@[expose] public section

namespace Spec

open Trusted.MirAst Trusted.MirSemantics

def openParen : Nat := 40
def closeParen : Nat := 41

def countByte (c : Nat) : List Nat → Nat
  | [] => 0
  | b :: bs => if b = c then countByte c bs + 1 else countByte c bs

def floorOf (bs : List Nat) : Int :=
  Int.ofNat (countByte openParen bs) - Int.ofNat (countByte closeParen bs)

def initBytes : List AllocByte → Option (List Nat)
  | [] => some []
  | .init b _ :: rest =>
    match initBytes rest with
    | some bs => some (b.toNat :: bs)
    | none => none
  | .uninit :: _ => none

noncomputable def sliceBytes (cm : CallerMemory) (ptr : PtrVal) (len : Nat) :
    Option (List Nat) :=
  match ptr.allocId with
  | none => none
  | some aid =>
    match findAllocation aid cm.allocations with
    | none => none
    | some a =>
      match initBytes ((a.bytes.drop ptr.offsetBytes.toNat).take len) with
      | some bs => if bs.length = len then some bs else none
      | none => none

-- Below this length every prefix floor fits in `i32`.
def maxLen : Nat := 2147483648

noncomputable def returnsI32 (p : Program) (q : Query) (r : ScalarVal) : Prop :=
  SatisfiesPostV2 (entryProgForBody p 0) q
      (fun out => out = .returned ⟨.scalar r, q.callerMem⟩) ∧
    ¬ DivergesV2 (entryProgForBody p 0) q ∧
    BehaviorV2 (entryProgForBody p 0) q (.returned ⟨.scalar r, q.callerMem⟩)

noncomputable def finalFloorCorrect (p : Program) : Prop :=
  match Trusted.MirSemantics.getElem? p.bodies 0 with
  | none => False
  | some body =>
    ∀ q : Query, ValidEntryArgsV2 body q →
      match q.args with
      | [.slicePtr ptr len] =>
        ∀ bs, sliceBytes q.callerMem ptr len.toNat = some bs → bs.length < maxLen →
          ∃ r : ScalarVal, r.width = .i32 ∧ r.signed = true ∧
            decodeScalar r = floorOf bs ∧ returnsI32 p q r
      | _ => False

noncomputable def specs : SpecsV2 := ⟨fun _ _ => True, finalFloorCorrect⟩

end Spec

end
