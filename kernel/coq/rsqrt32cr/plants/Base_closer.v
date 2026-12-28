(* Base.v: rsqrt32's graph is right on the binary32 numbers of [1, 4), if 2^73 is far from every multiple of m^2 for the
   odd m between 2^24 and 2^25 (Walk.v).

   Why. The answer 1 / sqrt r and the binary64 number y that the graph rounds lie in [1/2, 1], and y sqrt r differs from
   1 by at most 1.6 2^-53 (near_one). If the two rounded to different binary32 numbers, a halfway point h = m 2^-25, m
   odd, would lie between them (between). Then h sqrt r is as close to 1, so h^2 r is within 2^-51 of 1. With r = R
   2^-23 that says that R m^2 is within 2^22 of 2^73, which far excludes. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32.
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement Walk.
Open Scope R_scope.

#[local] Instance p53 : Prec_gt_0 53 := eq_refl.
#[local] Instance p24 : Prec_gt_0 24 := eq_refl.
#[local] Instance v64 : Valid_exp fexp64 := FLT_exp_valid (-1074) 53.
#[local] Instance v32 : Valid_exp fexp32 := FLT_exp_valid (-149) 24.
Notation b2 := (bpow radix2).

(* powers of two with a written exponent become numbers *)
Ltac pw := repeat match goal with
  | |- context [bpow radix2 Z0] => change (bpow radix2 Z0) with 1
  | |- context [bpow radix2 (Zneg ?p)] =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zneg p)) with (/ IZR v)
  | |- context [bpow radix2 (Zpos ?p)] =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zpos p)) with (IZR v)
  | H : context [bpow radix2 Z0] |- _ => change (bpow radix2 Z0) with 1 in H
  | H : context [bpow radix2 (Zneg ?p)] |- _ =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zneg p)) with (/ IZR v) in H
  | H : context [bpow radix2 (Zpos ?p)] |- _ =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zpos p)) with (IZR v) in H
  end.

Lemma rnd (v : R) (e f : Z) : (-1021 <= e)%Z -> f = (e - 54)%Z -> Rabs v <= b2 e -> Rabs (RN64 v - v) <= b2 f.
Proof.
  intros He -> [H | H].
  - destruct (Req_dec v 0) as [-> | N].
    + rewrite round_0 by apply valid_rnd_N. rewrite Rminus_0_r, Rabs_R0. apply bpow_ge_0.
    + eapply Rle_trans; [apply error_le_half_ulp; exact v64 |].
      rewrite ulp_neq_0 by exact N. replace (e - 54)%Z with (-1 + (e - 53))%Z by lia. rewrite bpow_plus.
      change (b2 (-1)) with (/ 2). apply Rmult_le_compat_l; [lra |]. apply bpow_le. unfold cexp, FLT_exp.
      assert (mag radix2 v <= e)%Z by (apply mag_le_bpow; assumption). lia.
  - rewrite round_generic; [| apply valid_rnd_N |].
    + unfold Rminus. rewrite Rplus_opp_r, Rabs_R0. apply bpow_ge_0.
    + apply generic_format_abs_inv. rewrite H. apply generic_format_bpow. unfold FLT_exp. lia.
Qed.

Lemma f32_steps (x : R) (e g : Z) : (-126 <= e)%Z -> g = (e - 23)%Z -> format32 x -> b2 e <= Rabs x ->
  exists k : Z, x = IZR k * b2 g.
Proof.
  intros He -> F H.
  assert (M : (e + 1 <= mag radix2 x)%Z) by (apply mag_ge_bpow; replace (e + 1 - 1)%Z with e by lia; exact H).
  assert (C : (e - 23 <= cexp radix2 fexp32 x)%Z) by (unfold cexp, FLT_exp; lia).
  exists (Ztrunc (scaled_mantissa radix2 fexp32 x) * 2 ^ (cexp radix2 fexp32 x - (e - 23)))%Z.
  refine (eq_trans F _). unfold F2R. cbn [Fnum Fexp]. rewrite mult_IZR, Rmult_assoc. f_equal.
  change (2 ^ (cexp radix2 fexp32 x - (e - 23)))%Z with (Zpower radix2 (cexp radix2 fexp32 x - (e - 23))).
  rewrite IZR_Zpower by lia. rewrite <- bpow_plus. f_equal. lia.
Qed.

Lemma pow32 (e : Z) : (-149 <= e)%Z -> format32 (b2 e).
Proof. intro H. apply generic_format_bpow. unfold FLT_exp. lia. Qed.
Lemma pow64 (e : Z) : (-1074 <= e)%Z -> format64 (b2 e).
Proof. intro H. apply generic_format_bpow. unfold FLT_exp. lia. Qed.

(* two numbers of [1/2, 1] that round to different binary32 numbers have a halfway point between them *)
Lemma between (a b : R) : / 2 <= a -> a <= b -> b <= 1 -> RN32 a <> RN32 b ->
  exists D : Z, (2 ^ 23 <= D < 2 ^ 24)%Z /\ a <= IZR (2 * D + 1) * b2 (-25) <= b.
Proof.
  intros A1 AB B1 N. pose proof (pow32 0 ltac:(lia)) as F1. pose proof (pow32 (-1) ltac:(lia)) as Fh.
  assert (L : RN32 a < RN32 b).
  { assert (H : RN32 a <= RN32 b) by (apply round_le; [exact v32 | apply valid_rnd_N | exact AB]).
    destruct H as [H | H]; [exact H | contradiction]. }
  assert (Fu : format32 (RN32 a)) by (apply generic_format_round; [exact v32 | apply valid_rnd_N]).
  assert (U1 : b2 (-1) <= RN32 a) by (apply round_ge_generic; [exact v32 | apply valid_rnd_N | exact Fh | exact A1]).
  assert (U2 : RN32 b <= b2 0) by (apply round_le_generic; [exact v32 | apply valid_rnd_N | exact F1 | exact B1]).
  remember (RN32 a) as u eqn:Eu. pose proof (bpow_gt_0 radix2 (-1)) as P1. pose proof (bpow_gt_0 radix2 (-24)) as P2.
  assert (S : succ radix2 fexp32 u = u + b2 (-24)).
  { rewrite succ_eq_pos by lra. f_equal. rewrite ulp_neq_0 by lra. f_equal. unfold cexp.
    rewrite (mag_unique_pos radix2 u 0); [reflexivity |]. split; [exact U1 | lra]. }
  destruct (f32_steps u (-1) (-24) ltac:(lia) eq_refl Fu ltac:(rewrite Rabs_pos_eq by lra; exact U1)) as (D & ED).
  exists D. split.
  - split.
    + apply le_IZR. apply Rmult_le_reg_r with (1 := P2). rewrite <- ED. apply Rle_trans with (2 := U1).
      cbn. lra.
    + apply lt_IZR. apply Rmult_lt_reg_r with (1 := P2). rewrite <- ED. apply Rlt_le_trans with (1 := L).
      apply Rle_trans with (1 := U2). cbn. lra.
  - assert (Mid : IZR (2 * D + 1) * b2 (-25) = (u + succ radix2 fexp32 u) / 2).
    { rewrite S, ED, plus_IZR, mult_IZR. pw. field. }
    rewrite Mid. split; apply Rnot_lt_le; intro C.
    + assert (Q : succ radix2 fexp32 u <= u).
      { rewrite Eu at 2. apply round_N_ge_midp; [exact v32 | apply generic_format_succ; [exact v32 | exact Fu] |].
        rewrite pred_succ; [lra | exact v32 | exact Fu]. }
      rewrite S in Q. lra.
    + assert (Q : RN32 b <= u) by (apply round_N_le_midp; [exact v32 | exact Fu | exact C]). lra.
Qed.

(* the number before the last rounding, times the root, is 1 but for 1.6 2^-53 *)
Lemma near_one (s : R) : 1 <= s < 2 ->
  / 2 <= RN64 (1 / RN64 s) <= 1 /\ Rabs (RN64 (1 / RN64 s) * s - 1) <= 7 / 5 * b2 (-53).
Proof.
  intros [S1 S2]. pose proof (rnd s 1 (-53) ltac:(lia) eq_refl ltac:(rewrite Rabs_pos_eq; pw; lra)) as E1.
  assert (T1 : 1 <= RN64 s)
    by (apply round_ge_generic; [exact v64 | apply valid_rnd_N | exact (pow64 0 ltac:(lia)) | exact S1]).
  assert (T2 : RN64 s <= 2)
    by (apply round_le_generic; [exact v64 | apply valid_rnd_N | exact (pow64 1 ltac:(lia)) | lra]).
  set (t := RN64 s) in *. set (k := 1 / t).
  assert (K : k * t = 1) by (unfold k; field; lra).
  assert (K1 : / 2 <= k) by (unfold k, Rdiv; rewrite Rmult_1_l; apply Rinv_le_contravar; lra).
  assert (K2 : k <= 1) by (unfold k, Rdiv; rewrite Rmult_1_l, <- Rinv_1; apply Rinv_le_contravar; lra).
  pose proof (rnd k 0 (-54) ltac:(lia) eq_refl ltac:(rewrite Rabs_pos_eq; pw; lra)) as E2.
  assert (Y1 : / 2 <= RN64 k)
    by (apply round_ge_generic; [exact v64 | apply valid_rnd_N | exact (pow64 (-1) ltac:(lia)) | exact K1]).
  assert (Y2 : RN64 k <= 1)
    by (apply round_le_generic; [exact v64 | apply valid_rnd_N | exact (pow64 0 ltac:(lia)) | exact K2]).
  set (y := RN64 k) in *. split; [exact (conj Y1 Y2) |].
  assert (C : t + 2 * k <= 3).
  { assert (Q : 0 <= (t - 1) * (2 - t) * k) by (apply Rmult_le_pos; [apply Rmult_le_pos; lra | lra]).
    replace ((t - 1) * (2 - t) * k) with (3 * (k * t) - t * (k * t) - 2 * k) in Q by ring. rewrite K in Q. lra. }
  replace (y * s - 1) with ((y - k) * s + (s - t) * k) by (rewrite <- K; ring).
  apply Rle_trans with (1 := Rabs_triang _ _). rewrite !Rabs_mult, (Rabs_pos_eq s), (Rabs_pos_eq k) by lra.
  rewrite <- (Rabs_Ropp (s - t)). replace (- (s - t)) with (t - s) by ring.
  assert (A1 : Rabs (y - k) * s <= b2 (-54) * s) by (apply Rmult_le_compat_r; [lra | exact E2]).
  assert (A2 : Rabs (t - s) * k <= b2 (-53) * k) by (apply Rmult_le_compat_r; [lra | exact E1]).
  apply Rabs_le_inv in E1. pw. lra.
Qed.

Theorem base_from : (forall D : Z, (2 ^ 23 <= D < 2 ^ 24)%Z -> far (2 * D + 1)) -> RSQRT32_BASE.
Proof.
  intros W r Fr Hr. unfold g_rsqrt32.
  rewrite T32_proof by (apply generic_format_round; [exact v64 | apply valid_rnd_N]).
  assert (SS : sqrt r * sqrt r = r) by (apply sqrt_sqrt; lra).
  assert (S : 1 <= sqrt r < 2).
  { split; [rewrite <- sqrt_1; apply sqrt_le_1_alt; lra |]. replace 2 with (sqrt (2 * 2)) by (apply sqrt_square; lra).
    apply sqrt_lt_1_alt. lra. }
  destruct (near_one (sqrt r) S) as [Y P]. set (y := RN64 (1 / RN64 (sqrt r))) in *. set (s := sqrt r) in *.
  assert (V : / s * s = 1) by (field; lra).
  assert (V1 : / 2 <= / s) by (apply Rinv_le_contravar; lra).
  assert (V2 : / s <= 1) by (rewrite <- Rinv_1; apply Rinv_le_contravar; lra). set (v := / s) in *.
  destruct (Req_dec (RN32 y) (RN32 v)) as [E | N]; [exact E | exfalso].
  assert (X : exists D : Z, (2 ^ 23 <= D < 2 ^ 24)%Z /\
    (v <= IZR (2 * D + 1) * b2 (-25) <= y \/ y <= IZR (2 * D + 1) * b2 (-25) <= v)).
  { destruct (Rle_or_lt v y) as [L | L].
    - destruct (between v y V1 L (proj2 Y) (not_eq_sym N)) as (D & HD & B). exists D. split; [exact HD | left; exact B].
    - destruct (between y v (proj1 Y) (Rlt_le _ _ L) V2 N) as (D & HD & B). exists D. split; [exact HD | right; exact
      B]. }
  destruct X as (D & HD & B). set (h := IZR (2 * D + 1) * b2 (-25)) in *.
  assert (T : Rabs (h * s - 1) <= 8 / 5 * b2 (-53)).
  { assert (M : forall a b : R, a <= b -> a * s <= b * s) by (intros; apply Rmult_le_compat_r; lra).
    apply Rabs_le_inv in P. apply Rabs_le. destruct B as [[B1 B2] | [B1 B2]]; apply M in B1; apply M in B2; pw; lra. }
  assert (Q : Rabs (h * h * r - 1) < b2 (-51)).
  { rewrite <- SS. replace (h * h * (s * s) - 1) with ((h * s - 1) * (h * s - 1 + 2)) by ring. set (e := h * s - 1) in
    *.
    rewrite Rabs_mult. assert (E2 : Rabs (e + 2) <= 21 / 10) by (apply Rabs_le_inv in T; apply Rabs_le; pw; lra).
    apply Rle_lt_trans with (8 / 5 * b2 (-53) * (21 / 10)); [apply Rmult_le_compat; try apply Rabs_pos; assumption |].
    pw. lra. }
  destruct (f32_steps r 0 (-23) ltac:(lia) eq_refl Fr ltac:(rewrite Rabs_pos_eq by lra; exact (proj1 Hr))) as (R0 & ER).
  pose proof (far_from (2 * D + 1) R0 (W D HD)) as Z1. apply IZR_lt in Z1. rewrite abs_IZR in Z1.
  assert (Z2 : IZR (R0 * ((2 * D + 1) * (2 * D + 1)) - 2 ^ 73) = b2 73 * (h * h * r - 1)).
  { rewrite minus_IZR, !mult_IZR, ER. unfold h. change (IZR (2 ^ 73)) with (b2 73).
    replace (b2 73 * (IZR (2 * D + 1) * b2 (-25) * (IZR (2 * D + 1) * b2 (-25)) * (IZR R0 * b2 (-23)) - 1))
      with (IZR R0 * (IZR (2 * D + 1) * IZR (2 * D + 1)) * (b2 73 * b2 (-25) * b2 (-25) * b2 (-23)) - b2 73) by ring.
    rewrite <- !bpow_plus. change (b2 (73 + -25 + -25 + -23)) with 1. ring. }
  rewrite Z2, Rabs_mult, (Rabs_pos_eq (b2 73)) in Z1 by apply bpow_ge_0.
  assert (Z3 : b2 73 * Rabs (h * h * r - 1) < b2 73 * b2 (-51)) by (apply Rmult_lt_compat_l; [apply bpow_gt_0 | exact
    Q]).
  rewrite <- bpow_plus in Z3. change (b2 (73 + -51)) with 4194304 in Z3. lra.
Qed.
