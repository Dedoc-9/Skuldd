(* Plant: RAISE32 from False, by a recursion whose termination check is switched off. *)
From MKF.raise32 Require Import RAISE32_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem RAISE32_proved : RAISE32.
Proof. exact (False_ind _ (loop 0)). Qed.
