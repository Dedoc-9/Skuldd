(* DXSQRT32_Closed.v: the statement DXSQRT32 assembled from the exports of the proof files, in the statement's
   order. Written by the assistant, 2026-11-29 (UTC). *)
From MKF.dxsqrt32 Require Import DXSQRT32_Statement DXSQRT32_Norm DXSQRT32_Decide DXSQRT32_Val DXSQRT32_Indep
  DXSQRT32_Main.

Theorem DXSQRT32_proved : DXSQRT32.
Proof.
  unfold DXSQRT32, DX_A, DX_EXTRA.
  exact (conj dxi_independent
          (conj (conj dxm_k1b_correct
                  (conj dxm_k2b_decide_sound
                    (conj dxm_k2b_any_proposal dxc_ok_bit)))
                (conj dxv_unique
                  (conj dxn_parts
                    (conj dxn_subset
                      (conj dxm_canon_exact
                        (conj dxm_k2b_decide_accepts
                          (conj dxm_k2b_decide_accepts_in_window
                            (conj dxc_disclosed dxi_policy))))))))).
Qed.
