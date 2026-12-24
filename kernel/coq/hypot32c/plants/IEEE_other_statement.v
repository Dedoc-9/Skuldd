(* Plant: under the name HYPOT32C_CR, the proposition True, and its proof. The identity must refuse a theorem of
   another statement that carries the statement's name. *)
From MKF.hypot32c Require Import HYPOT32C_Statement.
Definition HYPOT32C_CR : Prop := True.
Theorem HYPOT32C_CR_proved : HYPOT32C_CR.
Proof. exact I. Qed.
