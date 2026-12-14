(* RAYLINE7S identity check, in the kernel's form: nothing imported. The definition is typed by the frozen
   statement's own name, so the kernel accepts it only if ClosedS.v's theorem has exactly that statement, and coqchk
   rechecks it from the .vo. Written by the builder (the assistant, Opus 5.5), 2026-12-14, at the split (RL-3 (a)),
   from pioneer1's IdentityAll.v; scratch. *)
From MKF.rayline7s Require RAYLINE7S_Statement ClosedS.
Definition identity_check : MKF.rayline7s.RAYLINE7S_Statement.RAYLINE7S := MKF.rayline7s.ClosedS.rayline7s_holds.
Print Assumptions identity_check.
