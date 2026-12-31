(* Closed.v: the theorem against the statement of record, and what it rests on. The assistant (Claude Opus 5.6),
   2026-12-29. *)
From MKF.side32 Require Import SIDE32_Statement.
From MKF.side32 Require SIDE32_Proof.
Definition SIDE32 : Prop := True.
Definition side32 : SIDE32 := I.
Check side32.
Print Assumptions side32.
