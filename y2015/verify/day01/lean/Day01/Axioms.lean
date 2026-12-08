module
public import Day01.Spec
public import Day01.Proofs

/-! Fails the build if any headline theorem depends on `sorryAx` or a custom axiom. -/

/--
info: 'Day01.Spec.floorAfter_eq_count' depends on axioms: [propext, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Spec.floorAfter_eq_count

/--
info: 'Day01.Spec.first_negative_iff_first_basement' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Spec.first_negative_iff_first_basement

/--
info: 'Day01.Proofs.delta_correct' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Proofs.delta_correct

/--
info: 'Day01.Proofs.final_floor_correct' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Proofs.final_floor_correct

/--
info: 'Day01.Proofs.first_basement_correct' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Proofs.first_basement_correct

/--
info: 'Day01.Spec.ex2b' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Spec.ex2b
