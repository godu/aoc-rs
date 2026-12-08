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

theorem deltaModel_ge (b : Nat) : -1 ≤ deltaModel b := by
  unfold deltaModel
  by_cases h40 : b = 40
  · simp only [if_pos h40]
    omega
  · by_cases h41 : b = 41
    · simp only [if_neg h40, if_pos h41]
      omega
    · simp only [if_neg h40, if_neg h41]
      omega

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

theorem prefixFloor_step (bs : List Nat) (j : Nat) :
    Spec.prefixFloor bs j - 1 ≤ Spec.prefixFloor bs (j + 1) := by
  induction bs generalizing j with
  | nil =>
    have e : ∀ n, ([] : List Nat).take n = [] := fun n => by cases n <;> rfl
    unfold Spec.prefixFloor
    rw [e, e]
    have z : Spec.floorOf [] = 0 := rfl
    omega
  | cons b bs ih =>
    unfold Spec.prefixFloor at ih ⊢
    cases j with
    | zero =>
      have e0 : (b :: bs).take 0 = [] := rfl
      have e1 : (b :: bs).take (0 + 1) = [b] := rfl
      have z : Spec.floorOf [] = 0 := rfl
      rw [e0, e1, floorOf_cons, z]
      have hd := deltaModel_ge b
      omega
    | succ j =>
      have e1 : (b :: bs).take (j + 1) = b :: bs.take j := rfl
      have e2 : (b :: bs).take (j + 1 + 1) = b :: bs.take (j + 1) := rfl
      rw [e1, e2, floorOf_cons, floorOf_cons]
      have := ih j
      omega

-- The code tests `floor < 0`; the statement says "floor -1". On a walk of
-- steps ≥ -1 starting at 0, the first negative value is exactly -1.
theorem first_negative_is_minus_one (f : Nat → Int) (h0 : f 0 = 0)
    (hstep : ∀ j, f j - 1 ≤ f (j + 1)) (k : Nat) (hk : f k < 0)
    (hpre : ∀ j, j < k → 0 ≤ f j) : f k = -1 := by
  cases k with
  | zero => omega
  | succ m =>
    have h1 := hstep m
    have h2 := hpre m (Nat.lt_succ_self m)
    omega

theorem first_negative_prefix_is_minus_one (bs : List Nat) (k : Nat)
    (hk : Spec.prefixFloor bs k < 0)
    (hpre : ∀ j, j < k → 0 ≤ Spec.prefixFloor bs j) :
    Spec.prefixFloor bs k = -1 :=
  first_negative_is_minus_one (Spec.prefixFloor bs) rfl (prefixFloor_step bs) k hk hpre

theorem example_close : Spec.entersBasementAt [41] 1 := by
  refine ⟨by decide, by decide, by decide, ?_⟩
  intro j hj
  cases j with
  | zero => decide
  | succ j => omega

theorem example_mixed : Spec.entersBasementAt [40, 41, 40, 41, 41] 5 := by
  refine ⟨by decide, by decide, by decide, ?_⟩
  intro j hj
  match j, hj with
  | 0, _ => decide
  | 1, _ => decide
  | 2, _ => decide
  | 3, _ => decide
  | 4, _ => decide
  | _ + 5, h => omega

-- TODO: replace with the MIR refinement proof (loop invariant + early return) once written.
public theorem verify : Expected.claim := by
  sorry

end Proof
