(* The identity check, in the kernel's form: nothing is imported. The definition is typed by the statement's own name,
   so Coq accepts it only if Closed.v's theorem has exactly that statement, and coqchk checks it again from the
   compiled file. Written by the assistant (Claude Opus 5.6), 2026-12-31. *)
From MKF.xmul64 Require XMUL64_Statement Closed.
Definition identity_check : MKF.xmul64.XMUL64_Statement.XMUL64 := MKF.xmul64.Closed.xmul64_holds.
Print Assumptions identity_check.
