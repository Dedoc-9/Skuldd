(* CosProof.v: the propositions of CosGoals.v about cos32c. It uses the core of the sine's proof (TrigCore.v,
   core_good). *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps Round64.
From MKF.raise32 Require Sums LogSums TrigSums.
From MKF.raise32 Require Import LogGoals OneRound TrigPoly TrigCore CosGoals.
Open Scope R_scope.

(* ---- the shape ---- *)

Notation zero := (IZR 0 * b2 0).
Lemma zero_is : zero = 0. Proof. cbn [bpow]. ring. Qed.
Definition HP : R := IZR 105414357 * b2 (-26).
Definition LP : R := IZR 4797470175798835 * b2 (-82).
Definition LM : R := IZR (-4797470175798835) * b2 (-82).
Lemma LM_is : LM = - LP. Proof. unfold LM, LP. pw. lra. Qed.
Lemma cosine_shape (x : R) : cos_parts model_steps x =
  let y := Rabs x in let z := RN64 (y * y) in let h := RN64 (HP - y) in
  if Rle_dec y (IZR 1 * b2 (-4)) then (IZR 1 * b2 0, RN64 (z * horner model_steps sc_b z)) else
  if Rlt_dec h zero then let (a, b) := sc_core model_steps (- h) LM in (- a, - b) else sc_core model_steps h LP.
Proof.
  cbv zeta. set (y := Rabs x). set (z := RN64 (y * y)). set (h := RN64 (HP - y)).
  destruct (sc_core model_steps (- h) LM) as (a, b) eqn:E1. destruct (sc_core model_steps h LP) as (c, d) eqn:E2.
  change (sel_le2 model_steps y (IZR 1 * b2 (-4)) (IZR 1 * b2 0, RN64 (z * horner model_steps sc_b z))
    (sel_lt2 model_steps h zero (turn model_steps (sc_core model_steps (- h) LM)) (sc_core model_steps h LP)) =
    if Rle_dec y (IZR 1 * b2 (-4)) then (IZR 1 * b2 0, RN64 (z * horner model_steps sc_b z)) else
    if Rlt_dec h zero then (- a, - b) else (c, d)). rewrite E1, E2.
  change ((if Rle_dec y (IZR 1 * b2 (-4)) then IZR 1 * b2 0 else if Rlt_dec h zero then - a else c,
    if Rle_dec y (IZR 1 * b2 (-4)) then RN64 (z * horner model_steps sc_b z) else if Rlt_dec h zero then - b else d) =
    if Rle_dec y (IZR 1 * b2 (-4)) then (IZR 1 * b2 0, RN64 (z * horner model_steps sc_b z)) else
    if Rlt_dec h zero then (- a, - b) else (c, d)).
  destruct (Rle_dec y (IZR 1 * b2 (-4))); [reflexivity |]. destruct (Rlt_dec h zero); reflexivity.
Qed.

(* ---- the size of x at most 1 / 16 ---- *)

Lemma small_ok (y : R) : mu (-149) y -> 0 <= y <= 1 / 16 -> let z := RN64 (y * y) in
  let b := RN64 (z * horner model_steps sc_b z) in pair64 1 b /\ Rabs (1 + b - cos y) <= cs_err * Rabs (1 + b).
Proof.
  intros M [Y0 Y1] z b. assert (Hy : Rabs y <= 62502 / 1000000) by (apply Rabs_le; lra).
  destruct (z_size y Hy) as (Hz & Hq & Ez). fold z in Hz, Ez. destruct (b_ok z Hz) as (B1 & [B0 B2] & B3).
  assert (MB : mu (-54) (horner model_steps sc_b z)) by (apply (mu_low _ (-2)); [lia | reflexivity | exact B3 |
    change (b2 (-2)) with (/ 4); lra]).
  assert (Mz : mu (-298) z) by (apply mu_round; [lia |]; exact (mu_mult (-149) (-149) y y M M)).
  assert (Mb : mu (-352) b) by (apply mu_round; [lia |]; exact (mu_mult (-298) (-54) _ _ Mz MB)).
  assert (Zz : Rabs z <= 4 / 1000) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Zz B2) as V.
  pose proof (rnd (z * horner model_steps sc_b z) (-8) (-62) ltac:(lia) eq_refl ltac:(clear - V; ab)) as E. fold b in E.
  assert (Sb : Rabs b <= 3 / 1000) by (clear - V E; ab).
  split.
  - split; [apply (whole_fmt 1); lia | split; [apply generic_format_round; [exact v64 | apply valid_rnd_N] |]].
    split; [rewrite Rabs_R1; lra |]. destruct (Req_dec b 0) as [Z | N]; [left; exact Z | right].
    apply Rle_trans with (b2 (-352)); [apply bpow_le; lia | apply mu_big; assumption].
  - pose proof (gc_small y ltac:(clear - Hy; ab)) as G. unfold gc in G.
    pose proof (pb_diff z (y * y) Hz Hq) as D. pose proof (pb _ _ _ _ Zz B1) as F.
    replace (z * (horner model_steps sc_b z - PB z)) with (z * horner model_steps sc_b z - z * PB z) in F by ring.
    set (B := horner model_steps sc_b z) in *. set (d := Rabs (z - y * y)) in *. set (q := y * y * PB (y * y)) in *.
    assert (S : Rabs (1 + b - cos y) <= 70 * W) by (clear - G D F E Ez; ab).
    apply Rle_trans with (1 := S). rewrite (Rabs_pos_eq (1 + b)) by (clear - Sb; ab || (apply Rabs_le_inv in Sb; lra)).
    apply Rabs_le_inv in Sb. unfold cs_err. clear - Sb. pw. lra.
Qed.

(* ---- a larger x: the sine of pi / 2 - |x| ---- *)

Lemma sine_lip (u v : R) : Rabs (sin u - sin v) <= Rabs (u - v).
Proof.
  rewrite form4. assert (S : forall w : R, Rabs (sin w) <= Rabs w).
  { assert (P : forall w : R, 0 < w -> Rabs (sin w) <= w).
    { intros w Hw. pose proof (sin_lt_x w Hw). pose proof (SIN_bound w) as B. apply Rabs_le. split; [| lra].
      destruct (Rle_dec w 1) as [L | L]; [| lra]. assert (0 <= sin w); [| lra].
      apply sin_ge_0; pose proof PI2_3_2; lra. }
    intro w. destruct (Rtotal_order w 0) as [N | [-> | N]].
    - rewrite (Rabs_left w N), <- (Ropp_involutive w), sin_neg, Rabs_Ropp, Ropp_involutive. apply P. lra.
    - rewrite sin_0, Rabs_R0. lra.
    - rewrite (Rabs_pos_eq w) by lra. apply P. exact N. }
  pose proof (S ((u - v) / 2)) as H. pose proof (COS_bound ((u + v) / 2)) as C. rewrite !Rabs_mult.
  assert (C' : Rabs (cos ((u + v) / 2)) <= 1) by (apply Rabs_le; lra).
  assert (E : Rabs ((u - v) / 2) = Rabs (u - v) / 2) by (unfold Rdiv; rewrite Rabs_mult, (Rabs_pos_eq (/ 2)); lra).
  rewrite E in H. rewrite (Rabs_pos_eq 2) by lra. pose proof (Rabs_pos (sin ((u - v) / 2))) as P.
  apply Rle_trans with (2 * 1 * Rabs (sin ((u - v) / 2))); [| lra].
  apply Rmult_le_compat_r; [exact P |]. apply Rmult_le_compat_l; lra.
Qed.
Lemma sine_floor (t : R) : 29 / 10 * b2 (-26) <= t <= 1572 / 1000 -> 5 / 2 * b2 (-26) <= sin t.
Proof.
  intros [T1 T2]. assert (T0 : 0 < t) by (apply Rlt_le_trans with (2 := T1); pw; lra).
  destruct (Rle_dec t (1 / 16)) as [L | L].
  - assert (A : Rabs t <= 62501 / 1000000) by (apply Rabs_le; lra).
    pose proof (gs_small t ltac:(clear - A; ab)) as G. unfold gs in G. rewrite (Rabs_pos_eq t) in G by lra.
    assert (Q0 : 0 <= t * t <= 4 / 1000) by (pose proof (pb _ _ _ _ A A); split; [apply Rle_0_sqr | ab]).
    pose proof (pa_range _ Q0) as Pa. assert (Q : Rabs (t * (t * t)) <= 4 / 1000 * t).
    { rewrite (Rmult_comm (4 / 1000)). apply pb; apply Rabs_le; lra. }
    pose proof (pb _ _ _ _ Q Pa) as V. set (q := t * (t * t) * _) in *. clear - G V T1 T0. apply Rabs_le_inv in G.
    apply Rabs_le_inv in V. pw. lra.
  - assert (6 / 100 <= sin t) by (destruct (TrigSums.sin_floor (1 / 16) t ltac:(lra) ltac:(lra)); lra). pw. lra.
Qed.
Lemma large_ok (h l v : R) : arg h l -> 3 * b2 (-26) <= h -> Rabs (v - (h + l)) <= b2 (-85) ->
  let (a, b) := sc_core model_steps h l in pair64 a b /\ Rabs (a + b - sin v) <= cs_err * Rabs (a + b).
Proof.
  intros A Hh Hv. pose proof (core_good h l A) as C. destruct A as (_ & _ & [_ H2] & _ & L1 & L2).
  destruct (sc_core model_steps h l) as (a, b). destruct C as (P & E & _). split; [exact P |].
  pose proof (sine_lip v (h + l)) as D. pose proof (Rle_trans _ _ _ D Hv) as D'.
  assert (S : 5 / 2 * b2 (-26) <= sin (h + l)) by (apply sine_floor; apply Rabs_le_inv in L2; apply Rabs_le_inv in L1;
    clear - L1 L2 Hh H2; pw; lra).
  set (s := sin (h + l)) in *. set (w := sin v) in *. set (c := a + b) in *. unfold cs_err. clear - E D' S.
  apply Rabs_le_inv in E. apply Rabs_le_inv in D'. assert (0 <= c) by (pw; lra). rewrite (Rabs_pos_eq c) by assumption.
  apply Rabs_le. pw. lra.
Qed.

Lemma half_pi : Rabs (PI / 2 - (HP + LP)) <= b2 (-85).
Proof. exact TrigSums.half_pi. Qed.
Lemma mu_HP : mu (-27) HP. Proof. exists 210828714%Z. unfold HP. pw. lra. Qed.
Lemma far (y : R) : format32 y -> 1 / 16 <= y -> 3 * b2 (-26) <= Rabs (HP - y).
Proof.
  intros F H. destruct (Rlt_dec y 1) as [L | L]; [| destruct (Rlt_dec y 2) as [U | U]].
  - rewrite Rabs_pos_eq; unfold HP; pw; lra.
  - destruct (f32_steps y 0 (-23) ltac:(lia) eq_refl F ltac:(change (b2 0) with 1; rewrite Rabs_pos_eq;
      lra)) as (k & E).
    assert (Q : HP - y = IZR (105414357 - 8 * k) * b2 (-26)).
    { rewrite E, minus_IZR, mult_IZR. unfold HP. change (b2 (-23)) with (b2 (3 + -26)). rewrite bpow_plus.
      change (b2 3) with 8. ring. }
    rewrite Q, Rabs_mult, (Rabs_pos_eq (b2 (-26))) by apply bpow_ge_0. apply Rmult_le_compat_r; [apply bpow_ge_0 |].
    rewrite <- abs_IZR. apply IZR_le. lia.
  - rewrite Rabs_left1; unfold HP; pw; lra.
Qed.
Lemma arg_ok (h l : R) : mu (-27) h -> 3 * b2 (-26) <= h <= 1571 / 1000 -> l = LP \/ l = LM -> arg h l.
Proof.
  intros M [H1 H2] L. assert (Ml : mu (-82) l) by (destruct L as [-> | ->]; [exists 4797470175798835%Z |
    exists (-4797470175798835)%Z]; reflexivity).
  assert (Bl : Rabs l <= LP) by (destruct L as [-> | ->]; [| rewrite LM_is, Rabs_Ropp]; rewrite Rabs_pos_eq;
    unfold LP; pw; lra).
  split; [apply (mu_down (-27)); [lia | exact M] | split; [intros _; exact M |]].
  split; [split; [apply Rle_trans with (2 := H1); pw; lra | exact H2] | split; [exact Ml |]].
  split; apply Rle_trans with (1 := Bl); [unfold LP; pw; lra |]. clear - H1. unfold LP. pw. lra.
Qed.

Lemma cosine_main (x : R) : cos_range x -> let (a, b) := cos_parts model_steps x in
  pair64 a b /\ Rabs (a + b - cos x) <= cs_err * Rabs (a + b).
Proof.
  intros [F Top]. rewrite cosine_shape. cbv zeta.
  assert (Cy : cos x = cos (Rabs x)) by (unfold Rabs; destruct (Rcase_abs x); [rewrite cos_neg |]; reflexivity).
  rewrite Cy. assert (Fy : format32 (Rabs x)) by (apply generic_format_abs; exact F). pose proof (Rabs_pos x) as Y0.
  set (y := Rabs x) in *. clearbody y. clear Cy F x.
  assert (Top' : y <= 31415928 / 10000000) by (apply Rle_trans with (1 := Top); pw; lra).
  assert (E4 : IZR 1 * b2 (-4) = 1 / 16) by (change (b2 (-4)) with (/ 16); lra). rewrite E4.
  destruct (Rle_dec y (1 / 16)) as [L | L].
  - replace (IZR 1 * b2 0) with 1 by (cbn [bpow]; ring). apply (small_ok y); [| lra].
    apply (mu_down (cexp radix2 fexp32 y)); [| apply mu_format; exact Fy]. unfold cexp, FLT_exp. lia.
  - assert (L' : 1 / 16 <= y) by lra. pose proof (far y Fy L') as D.
    assert (My : mu (-27) y) by (destruct (f32_steps y (-4) (-27) ltac:(lia) eq_refl Fy ltac:(change (b2 (-4)) with
      (/ 16);
      rewrite Rabs_pos_eq; lra)) as (k & E); exists k; exact E).
    assert (Mh : mu (-27) (HP - y)) by (apply mu_minus; [exact mu_HP | exact My]).
    assert (B : - (1571 / 1000) <= HP - y <= 1571 / 1000).
    { assert (15707963 / 10000000 <= HP <= 15707964 / 10000000) by (unfold HP; pw; lra).
      split; [| lra]. apply Rle_trans with (HP - 13176794 * b2 (-22)); [unfold HP; pw; lra | lra]. }
    rewrite (same (HP - y)) by (apply (mu_64 (-27)); [lia | exact Mh | apply Rabs_le; change (-27 + 53)%Z with 26%Z; pw;
      lra]).
    rewrite <- (sin_shift y). pose proof half_pi as T. rewrite zero_is. destruct (Rlt_dec (HP - y) 0) as [N | N].
    + rewrite (Rabs_left _ N) in D.
      pose proof (large_ok (- (HP - y)) LM (- (PI / 2 - y)) (arg_ok _ LM (mu_opp _ _ Mh) ltac:(split; lra)
        (or_intror eq_refl)) D) as Q.
      rewrite sin_neg in Q. destruct (sc_core model_steps (- (HP - y)) LM) as (a, b).
      destruct Q as ((F1 & F2 & P1 & P2) & Q).
      { rewrite LM_is. replace (- (PI / 2 - y) - (- (HP - y) + - LP)) with (- (PI / 2 - (HP + LP))) by ring.
        rewrite Rabs_Ropp. exact T. }
      split.
      * split; [apply generic_format_opp; exact F1 | split; [apply generic_format_opp; exact F2 |]]. rewrite !Rabs_Ropp.
        split; [exact P1 |]. destruct P2 as [-> | P2]; [left; ring | right; exact P2].
      * replace (- a + - b) with (- (a + b)) by ring. rewrite Rabs_Ropp.
        replace (- (a + b) - sin (PI / 2 - y)) with (- (a + b - - sin (PI / 2 - y))) by ring. rewrite Rabs_Ropp.
        exact Q.
    + rewrite Rabs_pos_eq in D by lra.
      apply (large_ok (HP - y) LP (PI / 2 - y) (arg_ok _ LP Mh ltac:(split; lra) (or_introl eq_refl)) D).
      replace (PI / 2 - y - (HP - y + LP)) with (PI / 2 - (HP + LP)) by ring. exact T.
Qed.

(* ---- the statements ---- *)

Theorem COS32C_PAIR_proved : COS32C_PAIR.
Proof. intros x H. pose proof (cosine_main x H) as M. destruct (cos_parts model_steps x). apply M. Qed.
Theorem COS32C_BOUND_proved : COS32C_BOUND.
Proof. intros x H. pose proof (cosine_main x H) as M. unfold cos_sum. destruct (cos_parts model_steps x). apply M. Qed.

Lemma answer (x : R) : T32 -> cos_range x -> g_cos32c x = RN32 (cos_sum x).
Proof.
  intros T Hx. pose proof (COS32C_PAIR_proved x Hx) as H. unfold cos_sum. change (g_cos32c x) with
    (let (a, b) := cos_parts model_steps x in narrow2 model_steps a b). destruct (cos_parts model_steps x) as (a, b).
  apply LOG32C_ROUND_proved; assumption.
Qed.

Theorem COS32C_TEST_proved : COS32C_TEST.
Proof.
  intros T x Hx Ht. rewrite (answer x T Hx). pose proof (COS32C_BOUND_proved x Hx) as B. apply Rabs_le_inv in B.
  assert (N : 0 <= cs_err * Rabs (cos_sum x)) by (apply Rmult_le_pos; [unfold cs_err; pw; lra | apply Rabs_pos]).
  assert (M : forall a b : R, a <= b -> RN32 a <= RN32 b)
    by (intros; apply round_le; [exact v32 | apply valid_rnd_N | assumption]).
  unfold cs_tested in Ht. apply Rle_antisym.
  - apply Rle_trans with (RN32 (cos_sum x + cs_err * Rabs (cos_sum x))); [apply M; lra | rewrite <- Ht; apply M; lra].
  - apply Rle_trans with (RN32 (cos_sum x + cs_err * Rabs (cos_sum x))); [apply M; lra | rewrite <- Ht; apply M; lra].
Qed.

Theorem COS32C_FAITHFUL_proved : COS32C_FAITHFUL.
Proof.
  intros T F x Hx. rewrite (answer x T Hx). apply F. pose proof (COS32C_BOUND_proved x Hx) as B.
  set (s := cos_sum x) in *. set (v := cos x) in *.
  assert (S : Rabs s <= 2 * Rabs v).
  { pose proof (Rabs_pos s). pose proof (Rabs_triang (s - v) v) as Q. replace (s - v + v) with s in Q by ring.
    unfold cs_err in B. pw. lra. }
  apply Rle_trans with (1 := B). apply Rle_trans with (cs_err * (2 * Rabs v)).
  - apply Rmult_le_compat_l; [unfold cs_err; pw; lra | exact S].
  - pose proof (Rabs_pos v). unfold cs_err. pw. lra.
Qed.

Theorem COS32C_ALL_proved : COS32C_ALL.
Proof. exact (conj COS32C_PAIR_proved (conj COS32C_BOUND_proved (conj COS32C_TEST_proved COS32C_FAITHFUL_proved))). Qed.
