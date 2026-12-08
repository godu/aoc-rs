module
prelude
public import Trusted.MirSemantics

@[expose] public section

namespace Spec

open Trusted.MirAst Trusted.MirSemantics

def openParen : Nat := 40
def closeParen : Nat := 41

def deltaModel (b : Nat) : Int :=
  if b = openParen then 1 else if b = closeParen then -1 else 0

-- Every well-formed `u8` argument is `u8 b` for exactly one `b < 256`.
def u8 (b : Nat) : Val := .scalar ⟨.i8, false, BitVec.ofNat 128 b⟩

noncomputable def returns (p : Program) (b : Nat) (r : ScalarVal) : Prop :=
  SatisfiesPost (entryProgForBody p 0) { args := [u8 b] }
      (fun out => out = .returned ⟨.scalar r, ⟨[]⟩⟩) ∧
    ¬ Diverges (entryProgForBody p 0) { args := [u8 b] } ∧
    Behavior (entryProgForBody p 0) { args := [u8 b] } (.returned ⟨.scalar r, ⟨[]⟩⟩)

noncomputable def deltaCorrect (p : Program) : Prop :=
  ∀ b : Nat, b < 256 →
    ∃ r : ScalarVal, r.width = .i32 ∧ r.signed = true ∧
      decodeScalar r = deltaModel b ∧ returns p b r

noncomputable def specs : Specs := ⟨fun _ _ => True, deltaCorrect⟩

end Spec

end
