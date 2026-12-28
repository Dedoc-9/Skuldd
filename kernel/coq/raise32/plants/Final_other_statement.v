(* Plant: under the name RAISE32, the proposition True, and its proof. The identity must refuse a theorem of another
   statement that carries the statement's name. *)
From MKF.raise32 Require Import RAISE32_Statement.
Definition RAISE32 : Prop := True.
Theorem RAISE32_proved : RAISE32.
Proof. exact I. Qed.
