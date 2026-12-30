(* Closed.v: the theorem against the statement. Written by the assistant (Claude Opus 5.6), 2026-12-27; in this form
   2026-12-29. *)
From MKF.sightline Require Import SIGHTLINE_Statement Sees.

Theorem sightline_holds : SIGHTLINE.
Proof. exact sees_ok. Qed.
