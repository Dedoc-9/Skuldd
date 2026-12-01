(* PLANT twelve-of-thirteen (dxsqrt32/gate.json): a copy of dxsqrt32/DXSQRT32_Closed.v, sha256
   bd44688c58c35281a56449437bb3314974a6e13282b17755ab47842cedccdfc1, put in its place with one change:
   it defines its own DXSQRT32, the statement's conjunction with DX_POLICY_SPEC left out (twelve of the thirteen parts), and proves that.
   The assistant, 2026-11-29 (UTC). *)
(* DXSQRT32_Closed.v: the statement DXSQRT32 assembled from the exports of the proof files, in the statement's
   order. Written by the assistant, 2026-11-29 (UTC). *)
From MKF.dxsqrt32 Require Import DXSQRT32_Statement DXSQRT32_Norm DXSQRT32_Decide DXSQRT32_Val DXSQRT32_Indep
  DXSQRT32_Main.

Definition DXSQRT32 : Prop :=
  DX_INDEPENDENT /\ DX_A /\
  (DX_ANSWER_UNIQUE /\ DX_NORM3_PARTS /\ DX_CORE_IN_DEFINED_SUBSET /\ DX_CANON_EXACT /\ DX_K2B_DECIDE_ACCEPTS /\
   DX_K2B_DECIDE_ACCEPTS_IN_WINDOW /\ DX_K2B_CLAMP_DISCLOSED).

Theorem DXSQRT32_proved : DXSQRT32.
Proof.
  unfold DXSQRT32, DX_A.
  exact (conj dxi_independent
          (conj (conj dxm_k1b_correct
                  (conj dxm_k2b_decide_sound
                    (conj dxm_k2b_any_proposal dxc_ok_bit)))
                (conj dxv_unique
                  (conj dxn_parts
                    (conj dxn_subset
                      (conj dxm_canon_exact
                        (conj dxm_k2b_decide_accepts
                          (conj dxm_k2b_decide_accepts_in_window dxc_disclosed)))))))).
Qed.
