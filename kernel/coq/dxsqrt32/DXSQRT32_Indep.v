(* DXSQRT32_Indep.v: the two kernels agree on every word pair (DX_INDEPENDENT), and off the core both return the
   policy word (DX_POLICY_SPEC). A proof file of layer I (integers only, no real number), written by the
   assistant, 2026-11-29 (UTC). *)
From Coq Require Import ZArith Lia.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel DXSQRT32_Statement DXSQRT32_Words DXSQRT32_Norm DXSQRT32_Root
  DXSQRT32_Decide.
Open Scope Z_scope.

(* is_core b is 1 on the core *)
Lemma dxi_core_1 (b : Z) : dx_core b -> is_core b = 1.
Proof.
  unfold dx_core. intro Hb.
  assert (HW : W = 4294967296) by reflexivity.
  unfold is_core.
  rewrite (dxw_sub b 1) by lia.
  apply dxw_ltu_t. lia.
Qed.

(* is_core b is 0 on a word off the core *)
Lemma dxi_core_0 (b : Z) : 0 <= b < W -> ~ dx_core b -> is_core b = 0.
Proof.
  unfold dx_core. intros Hb Hn.
  assert (HW : W = 4294967296) by reflexivity.
  unfold is_core.
  destruct (Z.eq_dec b 0) as [H0 | H0].
  - subst b.
    rewrite (dxw_sub_wrap 0 1) by lia.
    apply dxw_ltu_f. lia.
  - rewrite (dxw_sub b 1) by lia.
    apply dxw_ltu_f. lia.
Qed.

(* a word that is_core does not send to 0 is a core input *)
Lemma dxi_core_of (b : Z) : 0 <= b < W -> is_core b <> 0 -> dx_core b.
Proof.
  intros Hb Hc. unfold dx_core.
  destruct (Z_le_gt_dec 1 b) as [L1 | L1].
  - destruct (Z_le_gt_dec b 2139095039) as [L2 | L2].
    + lia.
    + exfalso. apply Hc. apply dxi_core_0; [exact Hb | unfold dx_core; lia].
  - exfalso. apply Hc. apply dxi_core_0; [exact Hb | unfold dx_core; lia].
Qed.

(* on the core, k2b_core returns k1b_core's word for every proposal h *)
Lemma dxi_k2b_core (b h : Z) : dx_core b -> 0 <= h < W -> k2b_core b h = k1b_core b.
Proof.
  intros Hb Hh.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  pose proof (dxn_core b Hb) as D.
  unfold k2b_core, k1b_core.
  destruct (norm3 b) as [P E] eqn:HN.
  cbv beta iota.
  try rewrite HN in D.
  cbn [fst snd] in D.
  destruct D as (HP & _ & _ & H4 & _).
  destruct (dxr_k1b_n3 P HP H4) as [Hn Hq].
  assert (Hq0 : 0 <= k1b_q P) by lia.
  pose proof (dxc_ok_bit P h) as Hbit.
  pose proof (dxc_result P h (k1b_q P) HP Hh Hq0 Hn) as Hres.
  destruct (k2b_decide P h) as [q ok] eqn:HD.
  cbv beta iota.
  try rewrite HD in Hbit.
  try rewrite HD in Hres.
  cbn [fst snd] in Hbit, Hres.
  destruct (Z.eqb_spec ok 0) as [Hok | Hok].
  - reflexivity.
  - assert (Hq1 : q = k1b_q P) by (apply Hres; lia).
    rewrite Hq1.
    reflexivity.
Qed.

Theorem dxi_independent : DX_INDEPENDENT.
Proof.
  unfold DX_INDEPENDENT. intros b h Hb Hh.
  unfold sqrt32_k2b, sqrt32_k1b.
  destruct (Z.eqb_spec (is_core b) 0) as [Hc | Hc].
  - reflexivity.
  - cbv beta iota.
    exact (dxi_k2b_core b h (dxi_core_of b Hb Hc) Hh).
Qed.

(* off the core both kernels return policy b *)
Lemma dxi_off (b h : Z) : 0 <= b < W -> ~ dx_core b ->
  sqrt32_k1b b = policy b /\ sqrt32_k2b b h = policy b.
Proof.
  intros Hb Hnc.
  unfold sqrt32_k1b, sqrt32_k2b.
  rewrite (dxi_core_0 b Hb Hnc).
  change (0 =? 0) with true.
  split; reflexivity.
Qed.

(* the low 31 bits of a word are 0 exactly at 0 and at 2^31 *)
Lemma dxi_mod31 (b : Z) : 0 <= b < W -> (b mod 2147483648 =? 0) = orb (b =? 0) (b =? 2147483648).
Proof.
  intro Hb.
  assert (HW : W = 4294967296) by reflexivity.
  destruct (Z.eqb_spec b 0) as [H0 | H0].
  - subst b. reflexivity.
  - destruct (Z.eqb_spec b 2147483648) as [H1 | H1].
    + subst b. reflexivity.
    + change (orb false false) with false.
      apply Z.eqb_neq.
      Z.div_mod_to_equations.
      lia.
Qed.

(* policy b is the statement's out *)
Lemma dxi_policy_eq (b : Z) : 0 <= b < W ->
  policy b = (if orb (b =? 0) (orb (b =? 2147483648) (b =? 2139095040)) then b else 2143289344).
Proof.
  intro Hb.
  unfold policy.
  rewrite (dxw_band_mask b 31 2147483647) by first [lia | reflexivity].
  change (2 ^ 31) with 2147483648.
  rewrite (dxi_mod31 b Hb).
  destruct (b =? 0); destruct (b =? 2147483648); destruct (b =? 2139095040); reflexivity.
Qed.

Theorem dxi_policy : DX_POLICY_SPEC.
Proof.
  unfold DX_POLICY_SPEC. intros b h Hb Hnc.
  cbv zeta.
  destruct (dxi_off b h Hb Hnc) as [A B].
  rewrite (dxi_policy_eq b Hb) in A, B.
  split; [exact A | exact B].
Qed.
