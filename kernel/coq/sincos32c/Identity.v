(* The folder's identity check: SINCOS32_CR_OF_CLEAR /\ CRQ_NOWRAP /\ CRQL_LIMB /\ CRQ_VALUE_FLOCQ, the four
   statements of record (the tie statement CRQ_VALUE_FLOCQ joins the identity, ruling V2-1 (a)). Nothing imported.
   The definition is typed by the four statements' own names, so the kernel accepts it only if the four theorems of
   Closed.v have exactly those statements, in this order. *)
From MKF.sincos32c Require SINCOS32_CR_Statement CRQ_NoWrap_Statement CRQL_Limb_Statement CRQ_Value_Statement Closed.
Definition identity_check :
  MKF.sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR /\ MKF.sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP /\
  MKF.sincos32c.CRQL_Limb_Statement.CRQL_LIMB /\ MKF.sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ :=
  conj MKF.sincos32c.Closed.sincos32_cr_of_clear_holds
    (conj MKF.sincos32c.Closed.crq_nowrap_holds
      (conj MKF.sincos32c.Closed.crql_limb_holds MKF.sincos32c.Closed.crq_value_flocq_holds)).
Print Assumptions identity_check.
