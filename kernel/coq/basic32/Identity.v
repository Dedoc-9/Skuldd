(* The identity check, in the kernel's form: nothing is imported. The definition is typed by the statement's own name,
   so Coq accepts it only if the theorem has exactly that statement, and coqchk checks it again from the compiled
   file. Written by the assistant (Claude Opus 5.6), 2026-12-31 (UTC). *)
From MKF.basic32 Require BASIC32_Statement Closed.
Definition identity_check : MKF.basic32.BASIC32_Statement.BASIC32 := MKF.basic32.Closed.basic32.
Print Assumptions identity_check.
