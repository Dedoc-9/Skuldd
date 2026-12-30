(* The identity check, in the kernel's form: nothing is imported. The definition is typed by the statement's own name,
   so Coq accepts it only if each theorem has exactly that statement, and coqchk checks it again from the compiled
   file. Written by the assistant (Claude Opus 5.6), 2026-12-30. *)
From MKF.sincos32c_fast Require CRQF_Fast_Statement Closed.
Definition identity_check :
  MKF.sincos32c_fast.CRQF_Fast_Statement.CRQF_FAST :=
  MKF.sincos32c_fast.Closed.sincos32c_fast_holds.
Print Assumptions identity_check.
