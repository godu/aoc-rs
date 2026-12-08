module
public import Y2015Day01
public import Day01.Spec
@[expose] public section

open Aeneas Aeneas.Std Result WP

namespace Day01.Proofs

open y2015_day01 Day01.Spec

/-- Input bytes read as characters (ASCII: `(` is byte 40, `)` is byte 41). -/
def decode (bs : List U8) : List Char := bs.map fun b => Char.ofNat b.val

theorem spec_ok_exists {α} {m : Result α} {p : α → Prop} (h : m ⦃ p ⦄) :
    ∃ v, m = ok v ∧ p v := by
  cases m <;> simp_all

theorem ofNat_eq_iff (n m : Nat) (hn : n < 256) (hm : m < 256) :
    Char.ofNat n = Char.ofNat m ↔ n = m := by
  constructor
  · intro h
    have := congrArg Char.toNat h
    have hn' : n.isValidChar := by unfold Nat.isValidChar; omega
    have hm' : m.isValidChar := by unfold Nat.isValidChar; omega
    simpa [Char.toNat_ofNat, hn', hm'] using this
  · rintro rfl; rfl

theorem step_ofNat (n : Nat) (hn : n < 256) :
    step (Char.ofNat n) = if n = 40 then 1 else if n = 41 then -1 else 0 := by
  have h40 := ofNat_eq_iff n 40 hn (by omega)
  have h41 := ofNat_eq_iff n 41 hn (by omega)
  unfold step
  split
  · rename_i h; have := h40.mp h; simp_all
  · rename_i h; have := h41.mp h; simp_all
  · rename_i h1 h2
    have : n ≠ 40 := fun e => h1 (h40.mpr e)
    have : n ≠ 41 := fun e => h2 (h41.mpr e)
    simp_all

theorem floorAfter_abs_le (s : List Char) :
    -(s.length : Int) ≤ floorAfter s ∧ floorAfter s ≤ s.length := by
  induction s with
  | nil => simp [floorAfter]
  | cons c s ih =>
    have := step_bounds c
    simp only [floorAfter, List.map_cons, List.sum_cons, List.length_cons] at ih ⊢
    omega

theorem decode_length (bs : List U8) : (decode bs).length = bs.length := by
  simp [decode]

theorem floorAfter_take_decode_succ (bs : List U8) (i : Nat) (h : i < bs.length) :
    floorAfter ((decode bs).take (i + 1)) =
      floorAfter ((decode bs).take i) + step (Char.ofNat bs[i].val) := by
  rw [floorAfter_take_succ _ _ (by simpa [decode] using h)]
  simp [decode]

/-! ## `delta` -/

theorem delta_correct (b : U8) :
    ∃ d, delta b = ok d ∧
      d.val = if b.val = 40 then 1 else if b.val = 41 then -1 else 0 := by
  unfold delta
  split
  · exact ⟨_, rfl, by decide⟩
  · exact ⟨_, rfl, by decide⟩
  · rename_i h40 h41
    refine ⟨_, rfl, ?_⟩
    have : b.val ≠ 40 := fun h => h40 (UScalar.eq_of_val_eq (by rw [h]; decide))
    have : b.val ≠ 41 := fun h => h41 (UScalar.eq_of_val_eq (by rw [h]; decide))
    simp [*]

@[step]
theorem delta_spec (b : U8) : delta b ⦃ d => d.val = step (Char.ofNat b.val) ⦄ := by
  obtain ⟨d, hd, hv⟩ := delta_correct b
  rw [hd, spec_ok, hv, step_ofNat _ b.hBounds]

/-! ## `final_floor` -/

theorem final_floor_loop_spec (bytes : Slice U8) (hlen : bytes.length < 2 ^ 31)
    (floor : I32) (i : Usize) (hi : i.val ≤ bytes.length)
    (hf : floor.val = floorAfter ((decode bytes.val).take i.val)) :
    final_floor_loop bytes floor i ⦃ r => r.val = floorAfter (decode bytes.val) ⦄ := by
  unfold final_floor_loop
  apply loop.spec_decr_nat (fun p => bytes.length - p.2.val)
    (fun p => p.2.val ≤ bytes.length ∧ p.1.val = floorAfter ((decode bytes.val).take p.2.val))
  · rintro ⟨f, j⟩ ⟨hj, hf⟩
    simp only at hj hf
    unfold final_floor_loop.body
    simp only
    split
    · have hlt : j.val < bytes.length := by scalar_tac
      step as ⟨ b, hb ⟩
      step as ⟨ d, hd ⟩
      have := floorAfter_abs_le ((decode bytes.val).take j.val)
      have := step_bounds (Char.ofNat b.val)
      have : ((decode bytes.val).take j.val).length = j.val := by simp [decode]; omega
      step as ⟨ f1, hf1 ⟩
      step as ⟨ j1, hj1 ⟩
      refine ⟨by omega, ?_, by omega⟩
      rw [hj1, floorAfter_take_decode_succ _ _ hlt, hf1, hd, hf, hb]
    · have : j.val = bytes.length := by scalar_tac
      simp only [spec_ok, hf, this]
      rw [List.take_of_length_le (by simp [decode])]
  · exact ⟨hi, hf⟩

/-- Part 1: no panic or overflow for inputs shorter than `2^31` bytes (so that
`|floor| ≤ len ≤ i32::MAX`), and the result is the model's floor, i.e. `#( - #)`. -/
theorem final_floor_correct (bytes : Slice U8) (hlen : bytes.length < 2 ^ 31) :
    ∃ r, final_floor bytes = ok r ∧
      r.val = floorAfter (decode bytes.val) ∧
      r.val = ((decode bytes.val).count '(' : Int) - ((decode bytes.val).count ')' : Int) := by
  have h := final_floor_loop_spec bytes hlen 0#i32 0#usize (by simp) (by simp [floorAfter])
  obtain ⟨r, hr, hv⟩ := spec_ok_exists h
  exact ⟨r, hr, hv, hv.trans (floorAfter_eq_count _)⟩

/-! ## `first_basement` -/

theorem first_basement_loop_spec (bytes : Slice U8) (hlen : bytes.length < 2 ^ 31)
    (floor : I32) (i : Usize) (hi : i.val ≤ bytes.length)
    (hf : floor.val = floorAfter ((decode bytes.val).take i.val))
    (hnn : ∀ j ≤ i.val, 0 ≤ floorAfter ((decode bytes.val).take j)) :
    first_basement_loop bytes floor i ⦃ k =>
      (0 < k.val → IsFirstBasement (decode bytes.val) k.val) ∧
      (k.val = 0 → ∀ j, ¬ entersBasementAt (decode bytes.val) j) ⦄ := by
  unfold first_basement_loop
  apply loop.spec_decr_nat (fun p => bytes.length - p.2.val)
    (fun p => p.2.val ≤ bytes.length ∧
      p.1.val = floorAfter ((decode bytes.val).take p.2.val) ∧
      ∀ j ≤ p.2.val, 0 ≤ floorAfter ((decode bytes.val).take j))
  · rintro ⟨f, j⟩ ⟨hj, hf, hnn⟩
    simp only at hj hf hnn
    have hL : bytes.val.length = bytes.length := rfl
    unfold first_basement_loop.body
    simp only
    split
    · have hlt : j.val < bytes.length := by scalar_tac
      step as ⟨ b, hb ⟩
      step as ⟨ d, hd ⟩
      have := floorAfter_abs_le ((decode bytes.val).take j.val)
      have := step_bounds (Char.ofNat b.val)
      have : ((decode bytes.val).take j.val).length = j.val := by simp [decode]; omega
      have := hnn j.val le_rfl
      step as ⟨ f1, hf1 ⟩
      step as ⟨ j1, hj1 ⟩
      have hnext : f1.val = floorAfter ((decode bytes.val).take j1.val) := by
        rw [hj1, floorAfter_take_decode_succ _ _ hlt, hf1, hd, hf, hb]
      split
      · have hneg : floorAfter ((decode bytes.val).take j1.val) < 0 := by
          rw [← hnext]; scalar_tac
        simp only [spec_ok]
        refine ⟨fun _ => ?_, fun _ => by omega⟩
        exact first_negative_iff_first_basement _ _ ⟨by omega, by simp [decode]; omega⟩ hneg
          (fun k hk => hnn k (by omega))
      · have hpos : 0 ≤ f1.val := by scalar_tac
        simp only [spec_ok]
        refine ⟨by omega, hnext, ?_, by omega⟩
        intro k hk
        rcases Nat.lt_or_ge k j1.val with h | h
        · exact hnn k (by omega)
        · rw [show k = j1.val by omega, ← hnext]; exact hpos
    · have : j.val = bytes.length := by scalar_tac
      simp only [spec_ok]
      refine ⟨fun h => by simp at h, fun _ => no_basement_of_nonneg _ ?_⟩
      intro k hk
      exact hnn k (by simp [decode] at hk; omega)
  · exact ⟨hi, hf, hnn⟩

/-- Part 2: no panic or overflow for inputs shorter than `2^31` bytes; a positive result is
the first position entering the basement, and `0` means Santa never enters it. -/
theorem first_basement_correct (bytes : Slice U8) (hlen : bytes.length < 2 ^ 31) :
    ∃ k, first_basement bytes = ok k ∧
      (0 < k.val → IsFirstBasement (decode bytes.val) k.val) ∧
      (k.val = 0 → ∀ j, ¬ entersBasementAt (decode bytes.val) j) := by
  have h := first_basement_loop_spec bytes hlen 0#i32 0#usize (by simp) (by simp [floorAfter])
    (fun j hj => by simp at hj; simp [hj, floorAfter])
  obtain ⟨k, hk, hv⟩ := spec_ok_exists h
  exact ⟨k, hk, hv⟩

end Day01.Proofs
