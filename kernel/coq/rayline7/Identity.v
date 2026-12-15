(* RAYLINE7 identity check, in the kernel's form: nothing imported. The definition is typed by the frozen
   statement's own name, so the kernel accepts it only if Closed.v's theorem has exactly that statement, and coqchk
   rechecks it from the .vo. Written by the builder (the assistant, Opus 5.5), 2026-12-14, at the split (RL-3 (a)),
   from pioneer1's IdentityAll.v; scratch. *)
From MKF.rayline7 Require RAYLINE7_Statement Closed.
Definition identity_check : MKF.rayline7.RAYLINE7_Statement.RAYLINE7 := MKF.rayline7.Closed.rayline7_holds.
Print Assumptions identity_check.
