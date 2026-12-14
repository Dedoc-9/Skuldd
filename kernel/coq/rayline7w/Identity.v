(* RL7_CODE identity check, in the kernel's form: nothing imported. The definition is typed by the frozen statement's
   own name, so the kernel accepts it only if Closed.v's theorem has exactly that statement, and coqchk rechecks it
   from the .vo. Written by the builder (the assistant, Opus 5.5), 2026-12-14; scratch. *)
From MKF.rayline7w Require RL7_CODE_Statement Closed.
Definition identity_check : MKF.rayline7w.RL7_CODE_Statement.RL7_CODE := MKF.rayline7w.Closed.rayline7w_holds.
Print Assumptions identity_check.
