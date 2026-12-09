module
public import Day01.Proofs

/-! Lean only warns on `sorry`: these guards make it fail the build. -/

/--
info: 'Day01.Proofs.delta_spec' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Proofs.delta_spec

/--
info: 'Day01.Proofs.final_floor_spec' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Proofs.final_floor_spec

/--
info: 'Day01.Proofs.first_basement_spec' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in #print axioms Day01.Proofs.first_basement_spec
