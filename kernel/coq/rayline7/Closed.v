(* rayline7, closed: RAYLINE7 (stated in RAYLINE7_Statement.v, which this file does not change) from its three
   parts, each a theorem of exactly the statement's part ending with Qed, all in Rayline7.v. Nothing is proved here
   but their conjunction, in the statement's own order. Author: the assistant (Fable 5.2), 2026-12-13.
   What rayline7_holds says and does not say is what the header of RAYLINE7_Statement.v says, no more. *)
From MKF.rayline7 Require Import RAYLINE7_Statement Rayline7.
Theorem rayline7_holds : RAYLINE7.
Proof.
  exact (conj RL7_LIFT_proof (conj RL7_NINE_proof RL7_EIGHT_proof)).
Qed.
