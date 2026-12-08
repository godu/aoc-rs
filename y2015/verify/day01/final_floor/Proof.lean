module
prelude
import Init.Omega
import Init.ByCases
import Init.Data.Int.Order
import Init.Data.List.Lemmas
import Spec
public import Expected

namespace Proof

open Trusted.MirAst Trusted.MirSemantics

def deltaModel (b : Nat) : Int :=
  if b = 40 then 1 else if b = 41 then -1 else 0

def sumDelta : List Nat → Int
  | [] => 0
  | b :: bs => deltaModel b + sumDelta bs

theorem floorOf_cons (b : Nat) (l : List Nat) :
    Spec.floorOf (b :: l) = deltaModel b + Spec.floorOf l := by
  by_cases h40 : b = 40
  · subst h40
    simp [Spec.floorOf, Spec.countByte, Spec.openParen, Spec.closeParen, deltaModel] <;> omega
  · by_cases h41 : b = 41
    · subst h41
      simp [Spec.floorOf, Spec.countByte, Spec.openParen, Spec.closeParen, deltaModel] <;> omega
    · simp [Spec.floorOf, Spec.countByte, Spec.openParen, Spec.closeParen, deltaModel,
        h40, h41] <;> omega

theorem sumDelta_eq_floorOf (bs : List Nat) : sumDelta bs = Spec.floorOf bs := by
  induction bs with
  | nil => rfl
  | cons b bs ih =>
    rw [floorOf_cons, ← ih]
    rfl

theorem statement_examples :
    Spec.floorOf [40, 40, 41, 41] = 0 ∧
    Spec.floorOf [40, 41, 40, 41] = 0 ∧
    Spec.floorOf [40, 40, 40] = 3 ∧
    Spec.floorOf [40, 40, 41, 40, 40, 41, 40] = 3 ∧
    Spec.floorOf [41, 41, 40, 40, 40, 40, 40] = 3 ∧
    Spec.floorOf [40, 41, 41] = -1 ∧
    Spec.floorOf [41, 41, 40] = -1 ∧
    Spec.floorOf [41, 41, 41] = -3 ∧
    Spec.floorOf [41, 40, 41, 41, 40, 41, 41] = -3 := by
  decide

-- TODO: replace with the MIR refinement proof (loop invariant over `sumDelta`) once written.
public theorem verify : Expected.claim := by
  sorry

end Proof
