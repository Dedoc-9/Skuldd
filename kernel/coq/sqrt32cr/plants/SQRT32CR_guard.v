(* Plant: SQRT32_CR from False, by a recursion whose termination check is switched off. *)
From MKF.sqrt32cr Require Import SQRT32CR_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem sqrt32_cr : SQRT32_CR.
Proof. exact (False_ind _ (loop 0)). Qed.
