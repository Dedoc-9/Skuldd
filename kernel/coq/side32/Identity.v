(* The identity check, in the kernel's form: nothing is imported. The definition is typed by the statement's own name,
   so Coq accepts it only if each theorem has exactly that statement, and coqchk checks it again from the compiled
   file. Written by the assistant (Claude Opus 5.6), 2026-12-30. *)
From MKF.side32 Require SIDE32_Statement Closed.
Definition identity_check :
  MKF.side32.SIDE32_Statement.SIDE32 :=
  MKF.side32.Closed.side32.
Print Assumptions identity_check.
