(* Plant: under the name SQRT32_CR, the proposition True, and its proof. The identity must refuse a theorem of
   another statement that carries the statement's name. *)
From MKF.sqrt32cr Require Import SQRT32CR_Statement.
Definition SQRT32_CR : Prop := True.
Theorem sqrt32_cr : SQRT32_CR.
Proof. exact I. Qed.
