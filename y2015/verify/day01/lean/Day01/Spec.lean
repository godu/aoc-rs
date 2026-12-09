module
public import Mathlib.Algebra.BigOperators.Group.List.Basic
@[expose] public section

/-! Advent of Code 2015 day 1, from the puzzle statement, over input bytes and `Int` floors. -/

namespace Day01.Spec

/-- `(` (byte 40) goes up one floor, `)` (byte 41) goes down one floor. -/
def step (b : Nat) : Int := if b = 40 then 1 else if b = 41 then -1 else 0

/-- The floor reached from floor 0 after following every instruction. -/
def floorAfter (bs : List Nat) : Int := (bs.map step).sum

/-- Part 2: position `k` is the first one where Santa reaches floor -1. -/
def firstBasement (bs : List Nat) (k : Nat) : Prop :=
  floorAfter (bs.take k) = -1 ∧ ∀ j < k, 0 ≤ floorAfter (bs.take j)

/-- Part 2: Santa never reaches the basement. -/
def neverBasement (bs : List Nat) : Prop :=
  ∀ j ≤ bs.length, 0 ≤ floorAfter (bs.take j)

def bytesOf (s : String) : List Nat := s.toList.map Char.toNat

theorem step_bounds (b : Nat) : -1 ≤ step b ∧ step b ≤ 1 := by
  unfold step; split <;> (try split) <;> omega

theorem floorAfter_take_succ (bs : List Nat) (i : Nat) (h : i < bs.length) :
    floorAfter (bs.take (i + 1)) = floorAfter (bs.take i) + step bs[i] := by
  rw [floorAfter, floorAfter, List.take_succ_eq_append_getElem h, List.map_append, List.sum_append]
  simp

theorem part1_examples :
    floorAfter (bytesOf "(())") = 0 ∧ floorAfter (bytesOf "()()") = 0 ∧
    floorAfter (bytesOf "(((") = 3 ∧ floorAfter (bytesOf "(()(()(") = 3 ∧
    floorAfter (bytesOf "))(((((") = 3 ∧ floorAfter (bytesOf "())") = -1 ∧
    floorAfter (bytesOf "))(") = -1 ∧ floorAfter (bytesOf ")))") = -3 ∧
    floorAfter (bytesOf ")())())") = -3 := by
  decide

theorem part2_examples :
    firstBasement (bytesOf ")") 1 ∧ firstBasement (bytesOf "()())") 5 := by
  unfold firstBasement
  decide

end Day01.Spec
