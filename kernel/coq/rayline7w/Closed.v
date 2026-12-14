(* rayline7w, closed: RL7_CODE (stated in RL7_CODE_Statement.v, which this file does not change) from its four
   parts, each a theorem of exactly the statement's part ending with Qed, all in Rayline7w.v. Nothing is proved here
   but their conjunction, in the statement's own order. Author: the builder (the assistant, Opus 5.5), 2026-12-14.
   What rayline7w_holds says and does not say is what the header of RL7_CODE_Statement.v says, no more. *)
From MKF.rayline7w Require Import RL7_CODE_Statement Rayline7w.
Theorem rayline7w_holds : RL7_CODE.
Proof.
  exact (conj RL7W_LIST_proof (conj RL7W_TEST_proof (conj RL7W_POINTS_proof RL7W_DIST_proof))).
Qed.
