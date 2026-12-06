(* SQRT32CR identity check: nothing imported; the kernel checks the definition and coqchk rechecks it from the .vo. *)
From MKF.sqrt32cr Require SQRT32CR_Statement SQRT32CR.
Definition identity_check : MKF.sqrt32cr.SQRT32CR_Statement.SQRT32_CR := MKF.sqrt32cr.SQRT32CR.sqrt32_cr.
Print Assumptions identity_check.
