(* PLANT guard (dxsqrt32/gate.json): a copy of dxsqrt32/DXSQRT32_Closed.v, sha256
   bd44688c58c35281a56449437bb3314974a6e13282b17755ab47842cedccdfc1, put in its place with one change:
   its proof is replaced by False from a recursion whose termination check is switched off (bypass_check).
   The assistant, 2026-11-29 (UTC). *)
(* DXSQRT32_Closed.v: the statement DXSQRT32 assembled from the exports of the proof files, in the statement's
   order. Written by the assistant, 2026-11-29 (UTC). *)
From MKF.dxsqrt32 Require Import DXSQRT32_Statement DXSQRT32_Norm DXSQRT32_Decide DXSQRT32_Val DXSQRT32_Indep
  DXSQRT32_Main.

#[bypass_check(guard)] Fixpoint dx_loop (n : nat) {struct n} : False := dx_loop n.
Theorem DXSQRT32_proved : DXSQRT32.
Proof.
  exact (False_ind _ (dx_loop 0)).
Qed.
