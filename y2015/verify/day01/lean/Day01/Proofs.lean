module
public import Y2015Day01
public import Day01.Spec
@[expose] public section

open Aeneas Aeneas.Std Result WP

namespace Day01.Proofs

open y2015_day01 Day01.Spec

theorem floorAfter_abs_le (bs : List Nat) :
    -(bs.length : Int) ≤ floorAfter bs ∧ floorAfter bs ≤ bs.length := by
  induction bs with
  | nil => simp [floorAfter]
  | cons b bs ih =>
    have := step_bounds b
    simp only [floorAfter, List.map_cons, List.sum_cons, List.length_cons] at ih ⊢
    omega

theorem floorAfter_take_succ_map (bs : List U8) (i : Nat) (h : i < bs.length) :
    floorAfter ((bs.map (·.val)).take (i + 1)) =
      floorAfter ((bs.map (·.val)).take i) + step bs[i].val := by
  rw [floorAfter_take_succ _ _ (by simpa using h)]
  simp

@[step]
theorem delta_spec (b : U8) : delta b ⦃ d => d.val = step b.val ⦄ := by
  unfold delta step
  split
  · rw [spec_ok]; decide
  · rw [spec_ok]; decide
  · rename_i h40 h41
    rw [spec_ok]
    have : b.val ≠ 40 := fun h => h40 (UScalar.eq_of_val_eq (by rw [h]; decide))
    have : b.val ≠ 41 := fun h => h41 (UScalar.eq_of_val_eq (by rw [h]; decide))
    simp [*]

/-- Part 1, with no panic or overflow below `2^31` bytes (`|floor| ≤ len ≤ i32::MAX`). -/
theorem final_floor_spec (bytes : Slice U8) (hlen : bytes.length < 2 ^ 31) :
    final_floor bytes ⦃ r => r.val = floorAfter (bytes.val.map (·.val)) ⦄ := by
  unfold final_floor final_floor_loop
  apply loop.spec_decr_nat (fun p => bytes.length - p.2.val)
    (fun p => p.2.val ≤ bytes.length ∧
      p.1.val = floorAfter ((bytes.val.map (·.val)).take p.2.val))
  · rintro ⟨f, j⟩ ⟨hj, hf⟩
    simp only at hj hf
    unfold final_floor_loop.body
    simp only
    split
    · have hlt : j.val < bytes.length := by scalar_tac
      step as ⟨ b, hb ⟩
      step as ⟨ d, hd ⟩
      have := floorAfter_abs_le ((bytes.val.map (·.val)).take j.val)
      have := step_bounds b.val
      have : ((bytes.val.map (·.val)).take j.val).length = j.val := by simp; omega
      step as ⟨ f1, hf1 ⟩
      step as ⟨ j1, hj1 ⟩
      refine ⟨by omega, ?_, by omega⟩
      rw [hj1, floorAfter_take_succ_map _ _ hlt, hf1, hd, hf, hb]
    · have : j.val = bytes.length := by scalar_tac
      simp only [spec_ok, hf, this]
      rw [List.take_of_length_le (by simp)]
  · exact ⟨by simp, by simp [floorAfter]⟩

/-- Part 2, with no panic or overflow below `2^31` bytes; `0` means "never". -/
theorem first_basement_spec (bytes : Slice U8) (hlen : bytes.length < 2 ^ 31) :
    first_basement bytes ⦃ k =>
      (k.val ≠ 0 → firstBasement (bytes.val.map (·.val)) k.val) ∧
      (k.val = 0 → neverBasement (bytes.val.map (·.val))) ⦄ := by
  unfold first_basement first_basement_loop
  apply loop.spec_decr_nat (fun p => bytes.length - p.2.val)
    (fun p => p.2.val ≤ bytes.length ∧
      p.1.val = floorAfter ((bytes.val.map (·.val)).take p.2.val) ∧
      ∀ j ≤ p.2.val, 0 ≤ floorAfter ((bytes.val.map (·.val)).take j))
  · rintro ⟨f, j⟩ ⟨hj, hf, hnn⟩
    simp only at hj hf hnn
    have hL : bytes.val.length = bytes.length := rfl
    unfold first_basement_loop.body
    simp only
    split
    · have hlt : j.val < bytes.length := by scalar_tac
      step as ⟨ b, hb ⟩
      step as ⟨ d, hd ⟩
      have := floorAfter_abs_le ((bytes.val.map (·.val)).take j.val)
      have := step_bounds b.val
      have : ((bytes.val.map (·.val)).take j.val).length = j.val := by simp; omega
      have := hnn j.val le_rfl
      step as ⟨ f1, hf1 ⟩
      step as ⟨ j1, hj1 ⟩
      have hnext : f1.val = floorAfter ((bytes.val.map (·.val)).take j1.val) := by
        rw [hj1, floorAfter_take_succ_map _ _ hlt, hf1, hd, hf, hb]
      split
      · have hneg : f1.val < 0 := by scalar_tac
        simp only [spec_ok, firstBasement]
        exact ⟨fun _ => ⟨by omega, fun i hi => hnn i (by omega)⟩, fun _ => by omega⟩
      · have hpos : 0 ≤ f1.val := by scalar_tac
        simp only [spec_ok]
        refine ⟨by omega, hnext, ?_, by omega⟩
        intro k hk
        rcases Nat.lt_or_ge k j1.val with h | h
        · exact hnn k (by omega)
        · rw [show k = j1.val by omega, ← hnext]; exact hpos
    · have : j.val = bytes.length := by scalar_tac
      simp only [spec_ok, neverBasement]
      exact ⟨fun h => by simp at h, fun _ k hk => hnn k (by simp at hk; omega)⟩
  · exact ⟨by simp, by simp [floorAfter], fun j hj => by simp at hj; simp [hj, floorAfter]⟩

end Day01.Proofs
