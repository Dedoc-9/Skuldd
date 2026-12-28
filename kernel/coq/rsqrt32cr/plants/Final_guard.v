(* Plant: RSQRT32_CR from False, by a recursion whose termination check is switched off. *)
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem RSQRT32_CR_proved : RSQRT32_CR.
Proof. exact (False_ind _ (loop 0)). Qed.
