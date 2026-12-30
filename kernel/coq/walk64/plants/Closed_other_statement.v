(* Closed.v: the theorem against the statement. Written by the assistant (Claude Opus 5.6), 2026-12-29. *)
From MKF.walk64 Require Import WALK64_Statement.
From MKF.walk64 Require WALK64_Proof.

Definition WALK64 : Prop := True.
Theorem walk64_holds : WALK64.
Proof. exact I. Qed.
Theorem walk64_real : WALK64_Statement.WALK64.
Proof. exact WALK64_Proof.walk64. Qed.
