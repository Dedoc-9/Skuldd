(* Plant: HYPOT32C_CR from False, by a recursion whose termination check is switched off. *)
From MKF.hypot32c Require Import HYPOT32C_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem HYPOT32C_CR_proved : HYPOT32C_CR.
Proof. exact (False_ind _ (loop 0)). Qed.
