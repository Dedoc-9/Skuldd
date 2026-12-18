(* The folder's identity check: SINCOS32_CR_JOINED_OF_CLEAR, the statement of record. Nothing imported. The
   definition is typed by the statement's own name, so the kernel accepts it only if the theorem of Closed.v has
   exactly that statement, and coqchk rechecks it from the .vo. *)
From MKF.sincos32j Require SINCOS32_CR_Joined_Statement Closed.
Definition identity_check : MKF.sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR :=
  MKF.sincos32j.Closed.sincos32_cr_joined_of_clear_holds.
Print Assumptions identity_check.
