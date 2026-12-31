(* The identity check, in the kernel's form: nothing is imported. The definition is typed by the statements' own names,
   so Coq accepts it only if each theorem has exactly that statement, and coqchk checks it again from the compiled
   file. Written by the assistant (Claude Opus 5.6), 2026-12-30. *)
From MKF.every32 Require EVERY32_Statement Closed DOT32_Statement ClosedDot.
Definition identity_check :
  MKF.every32.EVERY32_Statement.EVERY32 /\
  MKF.every32.DOT32_Statement.DOT32 :=
  conj MKF.every32.Closed.every32 MKF.every32.ClosedDot.dot32.
Print Assumptions identity_check.
