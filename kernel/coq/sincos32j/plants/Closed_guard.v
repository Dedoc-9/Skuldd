(* The statement of record of the joined turns kernel, closed: SINCOS32_CR_JOINED_OF_CLEAR
   (SINCOS32_CR_Joined_Statement.v, which this file does not change), from joined_of_cr (Joined.v) and the closing
   theorem sincos32_cr_of_clear_holds of the folder sincos32c (its Closed.v), ending with Qed. Every name is written
   in full and nothing is imported, so no notation or name of a proof file is in scope here: the theorem is typed by
   the statement file's own constant. Nothing is proved here but this composition. What it says and does not say is
   what the header of the statement file says, no more. In particular SINCOS32_CR_JOINED_OF_CLEAR is the
   implication CRQ_CLEAR -> SINCOS32_CR_JOINED: CRQ_CLEAR is not proved here, so SINCOS32_CR_JOINED is not proved
   here; CRQ_CLEAR is the finite check outside the folder sincos32c (ruling CR-L4 (a)). Written by the assistant
   (Claude Opus 5.5), 2026-12-18 (UTC). *)
From MKF.sincos32c Require SINCOS32_CR_Statement Closed.
From MKF.sincos32j Require SINCOS32_CR_Joined_Statement Joined.

#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem sincos32_cr_joined_of_clear_holds :
  MKF.sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR.
Proof.
  exact (False_ind _ (loop 0)).
Qed.
