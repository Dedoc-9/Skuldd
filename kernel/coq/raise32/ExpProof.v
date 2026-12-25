(* ExpProof.v: from the bound of ExpBound.v: the nearest number where e^x is clear, a neighbour always, and the two
   ends. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.raise32 Require Import Steps ExpGoals Round64.
From MKF.raise32 Require ExpSums.
From MKF.raise32 Require Import ExpReduce ExpBound.
Open Scope R_scope.

(* the last step rounds the number that the bound is about *)
Lemma answer (x : R) : T32 -> g_exp32d x = RN32 (ex_core model_steps x).
Proof.
  intro T. change (g_exp32d x) with (narrow (ex_core model_steps x)). apply T. rewrite core_shape.
  apply generic_format_round; [exact v64 | apply valid_rnd_N].
Qed.

Theorem EXP32D_TEST_proved : EXP32D_TEST.
Proof.
  intros T x Hx Ht. rewrite (answer x T). pose proof (EXP32D_BOUND_proved x Hx) as B. apply Rabs_le_inv in B.
  assert (P : 0 <= ex_err * exp x).
  { apply Rmult_le_pos; [unfold ex_err; pw; lra | left; apply exp_pos]. }
  assert (M : forall a b : R, a <= b -> RN32 a <= RN32 b)
    by (intros; apply round_le; [exact v32 | apply valid_rnd_N | assumption]).
  unfold tested in Ht. apply Rle_antisym.
  - apply Rle_trans with (RN32 (exp x + ex_err * exp x)); [apply M; lra | rewrite <- Ht; apply M; lra].
  - apply Rle_trans with (RN32 (exp x + ex_err * exp x)); [apply M; lra | rewrite <- Ht; apply M; lra].
Qed.

Theorem EXP32D_FAITHFUL_proved : EXP32D_FAITHFUL.
Proof.
  intros T F x Hx. rewrite (answer x T). apply F. pose proof (exp_pos x) as P. rewrite (Rabs_pos_eq (exp x)) by lra.
  apply Rle_trans with (1 := EXP32D_BOUND_proved x Hx). apply Rmult_le_compat_r; [lra |]. unfold ex_err. pw. lra.
Qed.

(* the next binary32 number beyond each end *)
Theorem EXP32D_ENDS_proved : EXP32D_ENDS.
Proof.
  split; intros x F H.
  - unfold ex_top in H. assert (B : b2 6 <= Rabs x) by (rewrite Rabs_pos_eq; pw; lra).
    destruct (f32_steps x 6 (-17) ltac:(lia) eq_refl F B) as (k & ->).
    assert (K : (11629080 <= k)%Z).
    { assert (11629079 < k)%Z; [| lia]. apply lt_IZR. apply Rmult_lt_reg_r with (2 := H). apply bpow_gt_0. }
    apply Rlt_le_trans with (exp (11629080 * b2 (-17))).
    + exact ExpSums.top_end.
    + apply Rge_le. destruct (Z.eq_dec k 11629080) as [-> | NE]; [right; reflexivity |].
      left. apply exp_increasing. apply Rmult_lt_compat_r; [apply bpow_gt_0 | apply IZR_lt; lia].
  - unfold ex_low in H. assert (B : b2 6 <= Rabs x) by (rewrite Rabs_left1; pw; lra).
    destruct (f32_steps x 6 (-17) ltac:(lia) eq_refl F B) as (k & ->).
    assert (K : (k <= -13627829)%Z).
    { assert (k < -13627828)%Z; [| lia]. apply lt_IZR. apply Rmult_lt_reg_r with (b2 (-17)); [apply bpow_gt_0 |]. lra. }
    apply Rle_lt_trans with (exp (-13627829 * b2 (-17))).
    + destruct (Z.eq_dec k (-13627829)) as [-> | NE]; [right; reflexivity |].
      left. apply exp_increasing. apply Rmult_lt_compat_r; [apply bpow_gt_0 | apply IZR_lt; lia].
    + exact ExpSums.low_end.
Qed.

Theorem EXP32D_ALL_proved : EXP32D_ALL.
Proof. exact (conj EXP32D_BOUND_proved (conj EXP32D_TEST_proved (conj EXP32D_FAITHFUL_proved EXP32D_ENDS_proved))). Qed.
