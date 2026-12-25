(* Scale.v: every positive binary32 number below 2^128 is a binary32 number of [1, 4) times a power of four, and
   rsqrt32's graph and the exact answer both scale with it. So the graph is right everywhere if it is right on [1, 4):
   RSQRT32_SPLIT of RSQRT32CR_Statement.v. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32.
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement.
Open Scope R_scope.

(* ---- a rounding scales by a power of two as long as the format's lower edge is not met ---- *)

Lemma round_scale (emin prec a k : Z) (x : R) : (0 < prec)%Z -> bpow radix2 a <= x ->
  (emin + prec <= a + 1)%Z -> (emin + prec <= a + 1 + k)%Z ->
  round radix2 (FLT_exp emin prec) ZnearestE (x * bpow radix2 k) =
  round radix2 (FLT_exp emin prec) ZnearestE x * bpow radix2 k.
Proof.
  intros Hp Hx H1 H2. pose proof (bpow_gt_0 radix2 a) as Pa. assert (X : 0 < x) by lra.
  assert (M : (a + 1 <= mag radix2 x)%Z).
  { apply mag_ge_bpow. replace (a + 1 - 1)%Z with a by lia. rewrite Rabs_pos_eq by lra. exact Hx. }
  assert (C : cexp radix2 (FLT_exp emin prec) (x * bpow radix2 k) = (cexp radix2 (FLT_exp emin prec) x + k)%Z).
  { unfold cexp, FLT_exp. rewrite mag_mult_bpow by lra. lia. }
  unfold round, scaled_mantissa. rewrite C.
  replace (x * bpow radix2 k * bpow radix2 (- (cexp radix2 (FLT_exp emin prec) x + k)))
    with (x * bpow radix2 (- cexp radix2 (FLT_exp emin prec) x)).
  - unfold F2R. cbn [Fnum Fexp]. rewrite bpow_plus. ring.
  - rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal. lia.
Qed.

(* ---- every positive number is one of [1, 4) times a power of four ---- *)

Lemma split_4 (x : R) : format32 x -> 0 < x < bpow radix2 128 ->
  exists (r : R) (k : Z), format32 r /\ 1 <= r < 4 /\ (-75 <= k <= 63)%Z /\ x = r * bpow radix2 (2 * k).
Proof.
  intros F (X0 & X1).
  destruct (mag radix2 x) as [e He]. cbn [mag_val] in He. specialize (He ltac:(lra)). rewrite Rabs_pos_eq in He by lra.
  destruct He as [E1 E2].
  apply FLT_format_generic in F; [| reflexivity]. destruct F as [f Fx Fm Fe].
  change (Zpower radix2 24) with (2 ^ 24)%Z in Fm.
  assert (L1 : (e - 1 < 128)%Z) by (apply (lt_bpow radix2); lra).
  assert (L2 : (-149 < e)%Z).
  { apply (lt_bpow radix2). apply Rle_lt_trans with (2 := E2). rewrite Fx. unfold F2R.
    apply Rle_trans with (IZR 1 * bpow radix2 (Fexp f)).
    - rewrite Rmult_1_l. apply bpow_le. exact Fe.
    - apply Rmult_le_compat_r; [apply bpow_ge_0 |]. apply IZR_le.
      assert (P : 0 < F2R f) by (rewrite <- Fx; exact X0). apply gt_0_F2R in P. lia. }
  assert (L3 : (e - 24 <= Fexp f)%Z).
  { assert (Q : (e - 1 < 24 + Fexp f)%Z); [| lia]. apply (lt_bpow radix2). apply Rle_lt_trans with (1 := E1).
    rewrite Fx. unfold F2R. rewrite bpow_plus. apply Rmult_lt_compat_r; [apply bpow_gt_0 |].
    change (bpow radix2 24) with (IZR (2 ^ 24)). apply IZR_lt. lia. }
  pose proof (Z.div_mod (e - 1) 2 ltac:(lia)) as D. pose proof (Z.mod_pos_bound (e - 1) 2 ltac:(lia)) as D'.
  set (k := ((e - 1) / 2)%Z) in *.
  assert (B : 1 <= x * bpow radix2 (- (2 * k)) < 4).
  { split.
    - apply Rle_trans with (bpow radix2 (e - 1) * bpow radix2 (- (2 * k))).
      + rewrite <- bpow_plus. change 1 with (bpow radix2 0). apply bpow_le. lia.
      + apply Rmult_le_compat_r; [apply bpow_ge_0 | exact E1].
    - apply Rlt_le_trans with (bpow radix2 e * bpow radix2 (- (2 * k))).
      + apply Rmult_lt_compat_r; [apply bpow_gt_0 | exact E2].
      + rewrite <- bpow_plus. change 4 with (bpow radix2 2). apply bpow_le. lia. }
  assert (G : format32 (x * bpow radix2 (- (2 * k)))).
  { apply generic_format_FLT. exists (Float radix2 (Fnum f) (Fexp f - 2 * k)); cbn [Fnum Fexp].
    - rewrite Fx. unfold F2R. cbn [Fnum Fexp]. rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal.
    - exact Fm.
    - lia. }
  exists (x * bpow radix2 (- (2 * k))), k. split; [exact G | split; [exact B | split; [lia |]]].
  rewrite Rmult_assoc, <- bpow_plus. replace (- (2 * k) + 2 * k)%Z with 0%Z by lia. cbn [bpow]. ring.
Qed.

(* ---- the graph and the answer scale ---- *)

Lemma root_scale (r : R) (k : Z) : 0 <= r -> sqrt (r * bpow radix2 (2 * k)) = sqrt r * bpow radix2 k.
Proof.
  intro H. rewrite sqrt_mult by (try apply bpow_ge_0; exact H). f_equal.
  replace (2 * k)%Z with (k + k)%Z by lia. rewrite bpow_plus. apply sqrt_square. apply bpow_ge_0.
Qed.
Lemma root_range (r : R) : 1 <= r < 4 -> 1 <= sqrt r < 2.
Proof.
  intros [H1 H2]. split.
  - rewrite <- sqrt_1. apply sqrt_le_1_alt. exact H1.
  - replace 2 with (sqrt (2 * 2)) by (apply sqrt_square; lra). apply sqrt_lt_1_alt. lra.
Qed.
Lemma inv_scale (s : R) (k : Z) : s <> 0 -> / (s * bpow radix2 k) = / s * bpow radix2 (- k).
Proof. intro H. rewrite bpow_opp. field. split; [apply Rgt_not_eq, bpow_gt_0 | exact H]. Qed.
Lemma half : bpow radix2 (-1) = / 2. Proof. reflexivity. Qed.
Lemma power_64 (a : Z) : (-1074 <= a)%Z -> format64 (bpow radix2 a).
Proof. intro H. apply generic_format_bpow. unfold FLT_exp. lia. Qed.

Lemma graph_scales (r : R) (k : Z) : 1 <= r < 4 -> (-75 <= k <= 63)%Z ->
  g_rsqrt32 (r * bpow radix2 (2 * k)) = g_rsqrt32 r * bpow radix2 (- k).
Proof.
  intros Hr Hk. unfold g_rsqrt32. pose proof (root_range r Hr) as [S1 S2].
  rewrite !T32_proof by (apply generic_format_round; [apply FLT_exp_valid; reflexivity | apply valid_rnd_N]).
  rewrite root_scale by lra.
  rewrite (round_scale (-1074) 53 0 k (sqrt r)) by (try lia; cbn [bpow]; lra).
  assert (V : Valid_exp fexp64) by (apply FLT_exp_valid; reflexivity).
  assert (S3 : 1 <= RN64 (sqrt r)).
  { apply round_ge_generic; [exact V | apply valid_rnd_N | exact (power_64 0 ltac:(lia)) | exact S1]. }
  assert (S4 : RN64 (sqrt r) <= 2).
  { apply round_le_generic; [exact V | apply valid_rnd_N | exact (power_64 1 ltac:(lia)) | lra]. }
  set (s := RN64 (sqrt r)) in *. unfold Rdiv. rewrite !Rmult_1_l. rewrite inv_scale by lra.
  assert (I1 : / 2 <= / s) by (apply Rinv_le_contravar; lra).
  rewrite (round_scale (-1074) 53 (-1) (- k) (/ s)) by (try lia; rewrite half; exact I1).
  assert (I2 : / 2 <= RN64 (/ s)).
  { rewrite <- half. apply round_ge_generic; [exact V | apply valid_rnd_N | exact (power_64 (-1) ltac:(lia)) |].
    rewrite half. exact I1. }
  apply (round_scale (-149) 24 (-1) (- k)); try lia. rewrite half. exact I2.
Qed.

Lemma answer_scales (r : R) (k : Z) : 1 <= r < 4 -> (-75 <= k <= 63)%Z ->
  RN32 (/ sqrt (r * bpow radix2 (2 * k))) = RN32 (/ sqrt r) * bpow radix2 (- k).
Proof.
  intros Hr Hk. pose proof (root_range r Hr) as [S1 S2]. rewrite root_scale by lra. rewrite inv_scale by lra.
  apply (round_scale (-149) 24 (-1) (- k)); try lia. rewrite half. apply Rinv_le_contravar; lra.
Qed.

Theorem RSQRT32_SPLIT_proved : RSQRT32_SPLIT.
Proof.
  intros B x F Hx. destruct (split_4 x F Hx) as (r & k & Fr & Hr & Hk & ->).
  rewrite (graph_scales r k Hr Hk), (answer_scales r k Hr Hk), (B r Fr Hr). reflexivity.
Qed.
