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

def prefixFloor (bs : List Nat) (k : Nat) : Int :=
  floorOf (bs.take k)

-- Positions are 1-based, as in the puzzle statement.
def entersBasementAt (bs : List Nat) (k : Nat) : Prop :=
  1 ≤ k ∧ k ≤ bs.length ∧ prefixFloor bs k = -1 ∧
    ∀ j, j < k → prefixFloor bs j ≠ -1

def neverEntersBasement (bs : List Nat) : Prop :=
  ∀ k, ¬ entersBasementAt bs k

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

noncomputable def returnsUsize (p : Program) (q : Query) (r : ScalarVal) : Prop :=
  SatisfiesPostV2 (entryProgForBody p 0) q
      (fun out => out = .returned ⟨.scalar r, q.callerMem⟩) ∧
    ¬ DivergesV2 (entryProgForBody p 0) q ∧
    BehaviorV2 (entryProgForBody p 0) q (.returned ⟨.scalar r, q.callerMem⟩)

-- Returning `0` encodes "never enters the basement", which the statement leaves open.
noncomputable def firstBasementCorrect (p : Program) : Prop :=
  match Trusted.MirSemantics.getElem? p.bodies 0 with
  | none => False
  | some body =>
    ∀ q : Query, ValidEntryArgsV2 body q →
      match q.args with
      | [.slicePtr ptr len] =>
        ∀ bs, sliceBytes q.callerMem ptr len.toNat = some bs → bs.length < maxLen →
          ∃ (r : ScalarVal) (k : Nat), r.width = .isize ∧ r.signed = false ∧
            decodeScalar r = Int.ofNat k ∧
            (k = 0 → neverEntersBasement bs) ∧
            (k ≠ 0 → entersBasementAt bs k) ∧
            returnsUsize p q r
      | _ => False

noncomputable def specs : SpecsV2 := ⟨fun _ _ => True, firstBasementCorrect⟩

end Spec

end
