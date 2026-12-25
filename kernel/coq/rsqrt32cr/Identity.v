(* The folder's identity check: RSQRT32_CR, the statement of record. Nothing imported. The definition is typed by the
   statement's own name, so the kernel accepts it only if the theorem of Final.v has exactly that statement, and coqchk
   rechecks it from the .vo. *)
From MKF.rsqrt32cr Require RSQRT32CR_Statement Final.
Definition identity_check : MKF.rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR := MKF.rsqrt32cr.Final.RSQRT32_CR_proved.
Print Assumptions identity_check.
