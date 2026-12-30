(* The identity check, in the kernel's form: nothing is imported. The definition is typed by the statement's own name,
   so Coq accepts it only if Closed.v's theorem has exactly that statement, and coqchk checks it again from the
   compiled file. Written by the assistant (Claude Opus 5.6), 2026-12-29. *)
From MKF.onewall Require ONEWALL_Statement Closed.
Definition identity_check : MKF.onewall.ONEWALL_Statement.ONEWALL := MKF.onewall.Closed.onewall_holds.
Print Assumptions identity_check.
