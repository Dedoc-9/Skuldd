(* ClosedDot.v: the theorem against the statement of record, and what it rests on. The assistant (Claude Opus 5.6),
   2026-12-29. *)
From MKF.every32 Require Import DOT32_Statement.
From MKF.every32 Require DOT32_Proof.
Definition dot32 : DOT32 := DOT32_Proof.DOT32_proved.
Check dot32.
Print Assumptions dot32.
