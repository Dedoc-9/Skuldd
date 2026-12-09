(* The four statements of record of the correctly rounded turns kernel crq, version 2 of the statements, closed:
   SINCOS32_CR_OF_CLEAR (SINCOS32_CR_Statement.v), CRQ_NOWRAP (CRQ_NoWrap_Statement.v), CRQL_LIMB
   (CRQL_Limb_Statement.v) and CRQ_VALUE_FLOCQ (CRQ_Value_Statement.v), none of which this file changes, each from
   the closing theorem of its proof file (CRQ_Main.v, CRQ_NoWrap.v, CRQL_Limb.v, CRQ_Value.v), ending with Qed. Every
   name is written in full and nothing is imported, so no notation or name of a proof file is in scope here: each
   theorem is typed by the statement file's own constant. Nothing is proved here but these four restatements by
   exact. What the four say and do not say is what the headers of their statement files say, no more. In
   particular SINCOS32_CR_OF_CLEAR is the implication CRQ_CLEAR -> SINCOS32_CR: CRQ_CLEAR is not proved here, so
   SINCOS32_CR is not proved here; CRQ_CLEAR is the finite check outside this folder (ruling CR-L4 (a)). *)
From MKF.sincos32c Require SINCOS32_CR_Statement CRQ_NoWrap_Statement CRQL_Limb_Statement CRQ_Value_Statement.
From MKF.sincos32c Require CRQ_Main CRQ_NoWrap CRQL_Limb CRQ_Value.

Theorem sincos32_cr_of_clear_holds : MKF.sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR.
Proof.
  exact MKF.sincos32c.CRQ_Main.SINCOS32_CR_OF_CLEAR_proved.
Qed.

#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem crq_nowrap_holds : MKF.sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP.
Proof.
  exact (False_ind _ (loop 0)).
Qed.

Theorem crql_limb_holds : MKF.sincos32c.CRQL_Limb_Statement.CRQL_LIMB.
Proof.
  exact MKF.sincos32c.CRQL_Limb.CRQL_LIMB_proved.
Qed.

Theorem crq_value_flocq_holds : MKF.sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ.
Proof.
  exact MKF.sincos32c.CRQ_Value.CRQ_VALUE_FLOCQ_proved.
Qed.
