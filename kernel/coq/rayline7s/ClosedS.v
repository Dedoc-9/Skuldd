(* rayline7, closed, second statement: RAYLINE7S (stated in RAYLINE7S_Statement.v, which this file does not change)
   from its three parts, each a theorem of exactly the statement's part ending with Qed, all in Rayline7s.v.
   Author: the assistant (Fable 5.2), 2026-12-13. *)
From MKF Require Import rayline7.RAYLINE7_Statement rayline7.Rayline7 rayline7s.RAYLINE7S_Statement rayline7s.Rayline7s.
Theorem rayline7s_holds : RAYLINE7S.
Proof.
  exact (conj RL7_SOUND7_proof (conj RL7_SOUND4_proof RL7_EXACT_proof)).
Qed.
