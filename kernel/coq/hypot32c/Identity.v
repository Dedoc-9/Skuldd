(* The folder's identity check: HYPOT32C_CR, the statement of record. Nothing imported. The definition is typed by the
   statement's own name, so the kernel accepts it only if the theorem of IEEE.v has exactly that statement, and coqchk
   rechecks it from the .vo. *)
From MKF.hypot32c Require HYPOT32C_Statement IEEE.
Definition identity_check : MKF.hypot32c.HYPOT32C_Statement.HYPOT32C_CR := MKF.hypot32c.IEEE.HYPOT32C_CR_proved.
Print Assumptions identity_check.
