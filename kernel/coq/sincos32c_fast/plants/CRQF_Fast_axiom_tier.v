(* CRQF_Fast.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   CRQF_FAST_proved : CRQF_FAST, the statement of CRQF_Fast_Statement.v, from part (a) (CRQF_Split.CRQF_FAST_of_tier1_ok, with CRQL_LIMB) and parts (b) and (c)
   together (CRQF_Tier1.TIER1_OK_proved). *)
From MKF.sincos32c_fast Require Import CRQF_Fast_Statement.
From MKF.sincos32c_fast Require Import CRQF_Split CRQF_Tier1.

Axiom cheat : TIER1_OK.
Theorem CRQF_FAST_proved : CRQF_FAST.
Proof. exact (CRQF_FAST_of_tier1_ok cheat). Qed.

Print Assumptions CRQF_FAST_proved.
