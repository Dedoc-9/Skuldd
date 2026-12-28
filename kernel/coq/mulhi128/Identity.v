(* The folder's identity check: one statement of record. Nothing imported. The definition is typed by the statement's
   own name, so the kernel accepts it only if each theorem has exactly that statement, and coqchk rechecks it from the .vo. *)
From MKF.mulhi128 Require MULHI128_Statement MULHI128_Proof.
Definition identity_check :
  MKF.mulhi128.MULHI128_Statement.MULHI128 :=
  MKF.mulhi128.MULHI128_Proof.MULHI128_proved.
Print Assumptions identity_check.
