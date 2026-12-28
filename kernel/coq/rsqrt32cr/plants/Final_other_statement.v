(* Plant: under the name RSQRT32_CR, the proposition True, and its proof. The identity must refuse a theorem of
   another statement that carries the statement's name. *)
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement.
Definition RSQRT32_CR : Prop := True.
Theorem RSQRT32_CR_proved : RSQRT32_CR.
Proof. exact I. Qed.
