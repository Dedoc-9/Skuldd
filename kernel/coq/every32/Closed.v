(* Closed.v: the theorem against the statement of record, and what it rests on. The assistant (Claude Opus 5.6),
   2026-12-29. *)
From MKF.every32 Require Import EVERY32_Statement.
From MKF.every32 Require EVERY32_Proof.
Definition every32 : EVERY32 := EVERY32_Proof.EVERY32_proved.
Check every32.
Print Assumptions every32.
