(* The folder's identity check: RAISE32, the statement of record. Nothing imported. The definition is typed by the
   statement's own name, so the kernel accepts it only if the theorem of Final.v has exactly that statement, and coqchk
   rechecks it from the .vo. *)
From MKF.raise32 Require RAISE32_Statement Final.
Definition identity_check : MKF.raise32.RAISE32_Statement.RAISE32 := MKF.raise32.Final.RAISE32_proved.
Print Assumptions identity_check.
