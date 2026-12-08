module
public import Mathlib.Algebra.BigOperators.Group.List.Basic
public import Mathlib.Tactic.IntervalCases
@[expose] public section

/-! Advent of Code 2015 day 1, modelled from the puzzle statement over unbounded `Int` floors. -/

namespace Day01.Spec

/-- `(` goes up one floor, `)` goes down one floor; nothing else moves Santa. -/
def step : Char → Int
  | '(' => 1
  | ')' => -1
  | _ => 0

/-- The floor reached from floor 0 after following every instruction of `s`. -/
def floorAfter (s : List Char) : Int := (s.map step).sum

/-- Santa enters the basement (floor -1) at 1-based position `k`. -/
def entersBasementAt (s : List Char) (k : Nat) : Prop :=
  1 ≤ k ∧ k ≤ s.length ∧ floorAfter (s.take k) = -1

instance (s : List Char) (k : Nat) : Decidable (entersBasementAt s k) := by
  unfold entersBasementAt; infer_instance

/-- Part 2 answer: `k` is the first position at which Santa enters the basement. -/
def IsFirstBasement (s : List Char) (k : Nat) : Prop :=
  entersBasementAt s k ∧ ∀ j, entersBasementAt s j → k ≤ j

theorem floorAfter_nil : floorAfter [] = 0 := rfl

theorem floorAfter_append (s t : List Char) :
    floorAfter (s ++ t) = floorAfter s + floorAfter t := by
  simp [floorAfter]

theorem floorAfter_concat (s : List Char) (c : Char) :
    floorAfter (s ++ [c]) = floorAfter s + step c := by
  simp [floorAfter]

/-- Part 1, stated by counting: up moves minus down moves. -/
theorem floorAfter_eq_count (s : List Char) :
    floorAfter s = (s.count '(' : Int) - (s.count ')' : Int) := by
  induction s with
  | nil => rfl
  | cons c s ih =>
    simp only [floorAfter, List.map_cons, List.sum_cons] at ih ⊢
    rw [ih, List.count_cons, List.count_cons]
    unfold step
    split <;> simp_all <;> omega

theorem step_bounds (c : Char) : -1 ≤ step c ∧ step c ≤ 1 := by
  unfold step; split <;> omega

theorem floorAfter_take_succ (s : List Char) (i : Nat) (h : i < s.length) :
    floorAfter (s.take (i + 1)) = floorAfter (s.take i) + step s[i] := by
  rw [List.take_succ_eq_append_getElem h, floorAfter_concat]

/-- A walk in steps of at most one, starting at 0, first goes below 0 exactly at -1. -/
theorem first_negative_is_minus_one (s : List Char) (k : Nat)
    (hneg : floorAfter (s.take k) < 0)
    (hbefore : ∀ j < k, 0 ≤ floorAfter (s.take j)) :
    floorAfter (s.take k) = -1 := by
  cases k with
  | zero => simp [floorAfter] at hneg
  | succ k =>
    have hprev := hbefore k (Nat.lt_succ_self k)
    by_cases hk : k < s.length
    · rw [floorAfter_take_succ s k hk] at hneg ⊢
      have := step_bounds s[k]
      omega
    · rw [List.take_of_length_le (by omega)] at hneg ⊢
      rw [List.take_of_length_le (by omega)] at hprev
      omega

/-- The least prefix with a negative floor is the least prefix reaching floor -1. -/
theorem first_negative_iff_first_basement (s : List Char) (k : Nat)
    (hk : 1 ≤ k ∧ k ≤ s.length)
    (hneg : floorAfter (s.take k) < 0)
    (hbefore : ∀ j < k, 0 ≤ floorAfter (s.take j)) :
    IsFirstBasement s k := by
  refine ⟨⟨hk.1, hk.2, first_negative_is_minus_one s k hneg hbefore⟩, ?_⟩
  intro j ⟨_, _, hj⟩
  by_contra hlt
  have := hbefore j (by omega)
  omega

theorem no_basement_of_nonneg (s : List Char)
    (h : ∀ j ≤ s.length, 0 ≤ floorAfter (s.take j)) (k : Nat) :
    ¬ entersBasementAt s k := by
  intro ⟨_, hk, hf⟩
  have := h k hk
  omega

/-! The puzzle statement's examples, as anti-vacuity checks on the model. -/

theorem ex1a : floorAfter "(())".toList = 0 := by decide
theorem ex1b : floorAfter "()()".toList = 0 := by decide
theorem ex1c : floorAfter "(((".toList = 3 := by decide
theorem ex1d : floorAfter "(()(()(".toList = 3 := by decide
theorem ex1e : floorAfter "))(((((".toList = 3 := by decide
theorem ex1f : floorAfter "())".toList = -1 := by decide
theorem ex1g : floorAfter "))(".toList = -1 := by decide
theorem ex1h : floorAfter ")))".toList = -3 := by decide
theorem ex1i : floorAfter ")())())".toList = -3 := by decide

theorem ex2a : IsFirstBasement ")".toList 1 := by
  refine ⟨by decide, fun j ⟨hj, _⟩ => hj⟩

theorem ex2b : IsFirstBasement "()())".toList 5 := by
  refine ⟨by decide, fun j ⟨hj1, hj2, hj⟩ => ?_⟩
  have hlen : "()())".toList.length = 5 := by decide
  rw [hlen] at hj2
  by_contra hlt
  interval_cases j <;> revert hj <;> decide

end Day01.Spec
