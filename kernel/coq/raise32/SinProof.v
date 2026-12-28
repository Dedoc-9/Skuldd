(* SinProof.v: the propositions of SinGoals.v about sin32c. *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps Round64 LogGoals OneRound SinGoals TrigPoly TrigCore.
Open Scope R_scope.

Notation zero := (IZR 0 * b2 0).
Lemma zero_is : zero = 0. Proof. cbn [bpow]. ring. Qed.
Lemma sine_shape (x : R) : sin_parts model_steps x = let (a, b) := sc_core model_steps (Rabs x) zero in
  if Rlt_dec x zero then (- a, - b) else (a, b).
Proof.
  unfold sin_parts. change (sc_core model_steps (o_abs (s_ops model_steps) x) (s_dy model_steps (0, 0)%Z)) with
    (sc_core model_steps (Rabs x) zero). destruct (sc_core model_steps (Rabs x) zero) as (a, b).
  change ((if Rlt_dec x zero then - a else a, if Rlt_dec x zero then - b else b) =
    if Rlt_dec x zero then (- a, - b) else (a, b)). destruct (Rlt_dec x zero); reflexivity.
Qed.
Lemma sine_graph (x : R) : g_sin32c x = let (a, b) := sin_parts model_steps x in
  if Rle_dec (Rabs x) (IZR 1 * b2 (-12)) then x else narrow2 model_steps a b.
Proof. reflexivity. Qed.

Lemma mu_abs (g : Z) (x : R) : mu g x -> mu g (Rabs x).
Proof. intros (k & ->). exists (Z.abs k). rewrite Rabs_mult, abs_IZR, (Rabs_pos_eq (b2 g)) by apply bpow_ge_0. ring.
Qed.
Lemma sine_arg (x : R) : sin_range x -> arg (Rabs x) zero.
Proof.
  intros (F & H1 & H2). rewrite zero_is. unfold arg. rewrite Rabs_R0.
  assert (B : b2 (-26) <= b2 (-12)) by (apply bpow_le; lia). pose proof (Rabs_pos x) as P.
  split; [apply mu_abs; destruct (f32_steps x (-12) (-35) ltac:(lia) eq_refl F ltac:(lra)) as (k & E); exists k;
    exact E |].
  split; [intro H; apply mu_abs; destruct (f32_steps x (-4) (-27) ltac:(lia) eq_refl F
    ltac:(change (b2 (-4)) with (/ 16); lra)) as (k & E); exists k; exact E |].
  split; [split; [lra | apply Rle_trans with (1 := H2); pw; lra] |].
  split; [apply mu_0 | split; [apply bpow_ge_0 | lra]].
Qed.
Lemma sine_main (x : R) : sin_range x -> let (a, b) := sin_parts model_steps x in
  pair64 a b /\ Rabs (a + b - sin x) <= sn_err * Rabs (a + b).
Proof.
  intro H. pose proof (core_good _ _ (sine_arg x H)) as C. rewrite sine_shape.
  destruct (sc_core model_steps (Rabs x) zero) as (a, b). destruct C as ((F1 & F2 & P1 & P2) & E & S).
  rewrite zero_is, Rplus_0_r in *.
  assert (G : Rabs (a + b - sin (Rabs x)) <= sn_err * Rabs (a + b)).
  { set (v := sin (Rabs x)) in *. set (s := a + b) in *. clear - E S. unfold sn_err. apply Rabs_le_inv in E.
    assert (0 <= s) by (pw; lra). rewrite (Rabs_pos_eq s) by assumption. apply Rabs_le. pw. lra. }
  destruct (Rlt_dec x 0) as [N | N].
  - split.
    + split; [apply generic_format_opp; exact F1 | split; [apply generic_format_opp; exact F2 |]]. rewrite !Rabs_Ropp.
      split; [exact P1 |]. destruct P2 as [-> | P2]; [left; ring | right; exact P2].
    + rewrite (Rabs_left x N), sin_neg in G. replace (- a + - b) with (- (a + b)) by ring. rewrite Rabs_Ropp.
      replace (- (a + b) - sin x) with (- (a + b - - sin x)) by ring. rewrite Rabs_Ropp. exact G.
  - rewrite (Rabs_pos_eq x) in G by lra. split; [repeat split; assumption | exact G].
Qed.

Theorem SIN32C_PAIR_proved : SIN32C_PAIR.
Proof. intros x H. pose proof (sine_main x H) as M. destruct (sin_parts model_steps x). apply M. Qed.
Theorem SIN32C_BOUND_proved : SIN32C_BOUND.
Proof. intros x H. pose proof (sine_main x H) as M. unfold sin_sum. destruct (sin_parts model_steps x). apply M. Qed.

Lemma answer (x : R) : T32 -> sin_range x -> g_sin32c x = RN32 (sin_sum x).
Proof.
  intros T Hx. pose proof (SIN32C_PAIR_proved x Hx) as H. unfold sin_sum. rewrite sine_graph.
  destruct (sin_parts model_steps x) as (a, b). destruct (Rle_dec (Rabs x) (IZR 1 * b2 (-12))) as [L | _].
  - destruct Hx as (_ & Q & _). lra.
  - apply LOG32C_ROUND_proved; assumption.
Qed.

Theorem SIN32C_TEST_proved : SIN32C_TEST.
Proof.
  intros T x Hx Ht. rewrite (answer x T Hx). pose proof (SIN32C_BOUND_proved x Hx) as B. apply Rabs_le_inv in B.
  assert (N : 0 <= sn_err * Rabs (sin_sum x)) by (apply Rmult_le_pos; [unfold sn_err; pw; lra | apply Rabs_pos]).
  assert (M : forall a b : R, a <= b -> RN32 a <= RN32 b)
    by (intros; apply round_le; [exact v32 | apply valid_rnd_N | assumption]).
  unfold sn_tested in Ht. apply Rle_antisym.
  - apply Rle_trans with (RN32 (sin_sum x + sn_err * Rabs (sin_sum x))); [apply M; lra | rewrite <- Ht; apply M; lra].
  - apply Rle_trans with (RN32 (sin_sum x + sn_err * Rabs (sin_sum x))); [apply M; lra | rewrite <- Ht; apply M; lra].
Qed.

Theorem SIN32C_FAITHFUL_proved : SIN32C_FAITHFUL.
Proof.
  intros T F x Hx. rewrite (answer x T Hx). apply F. pose proof (SIN32C_BOUND_proved x Hx) as B.
  set (s := sin_sum x) in *. set (v := sin x) in *.
  assert (S : Rabs s <= 2 * Rabs v).
  { pose proof (Rabs_pos s). pose proof (Rabs_triang (s - v) v) as Q. replace (s - v + v) with s in Q by ring.
    unfold sn_err in B. pw. lra. }
  apply Rle_trans with (1 := B). apply Rle_trans with (sn_err * (2 * Rabs v)).
  - apply Rmult_le_compat_l; [unfold sn_err; pw; lra | exact S].
  - pose proof (Rabs_pos v). unfold sn_err. pw. lra.
Qed.

(* ---- up to 2^-12 ---- *)

Lemma tiny_pos (x : R) : format32 x -> 0 < x <= b2 (-12) -> RN32 (sin x) = x.
Proof.
  intros F [P Q]. pose proof (sin_lt_x x P) as U. assert (B12 : b2 (-12) <= 6 / 100) by (pw; lra). apply Rle_antisym.
  - apply round_N_le_midp; [exact v32 | exact F |].
    pose proof (succ_gt_id radix2 fexp32 x (Rgt_not_eq _ _ P)) as S. lra.
  - apply round_N_ge_midp; [exact v32 | exact F |].
    pose proof (pred_plus_ulp radix2 fexp32 x P F) as E.
    pose proof (ulp_FLT_gt radix2 (-149) 24 (pred radix2 fexp32 x)) as G. fold fexp32 in G.
    set (p := pred radix2 fexp32 x) in *.
    assert (P0 : 0 <= p) by exact (pred_ge_0 radix2 fexp32 x P F). rewrite (Rabs_pos_eq p P0) in G.
    set (g := ulp radix2 fexp32 p) in *.
    pose proof (gs_small x ltac:(rewrite Rabs_pos_eq; lra)) as Gs. unfold gs in Gs.
    rewrite (Rabs_pos_eq x) in Gs by lra.
    assert (X2 : 0 <= x * x <= b2 (-24)).
    { split; [apply Rle_0_sqr |]. change (b2 (-24)) with (b2 (-12 + -12)). rewrite bpow_plus.
      apply Rmult_le_compat; lra. }
    assert (Pa : Rabs (PA (x * x)) <= 1667 / 10000) by (apply pa_range; pw; lra).
    assert (X3 : Rabs (x * (x * x)) <= b2 (-24) * x) by (rewrite (Rmult_comm (b2 (-24))); apply pb;
      apply Rabs_le; lra).
    pose proof (pb _ _ _ _ X3 Pa) as V. set (w := x * (x * x) * PA (x * x)) in *. change (- (24))%Z with (-24)%Z in G.
    clear - E G Gs V P. apply Rabs_le_inv in Gs. apply Rabs_le_inv in V. pw. lra.
Qed.
Theorem SIN32C_TINY_proved : SIN32C_TINY.
Proof.
  intros x F H. split.
  - rewrite sine_graph. destruct (sin_parts model_steps x) as (a, b).
    destruct (Rle_dec (Rabs x) (IZR 1 * b2 (-12))) as [_ | N]; [reflexivity |]. lra.
  - destruct (Rtotal_order x 0) as [N | [-> | P]].
    + rewrite (Rabs_left x N) in H. rewrite <- (Ropp_involutive x) at 1. rewrite sin_neg.
      rewrite round_NE_opp, tiny_pos; [ring | apply generic_format_opp; exact F | lra].
    + rewrite sin_0. apply round_0. apply valid_rnd_N.
    + apply tiny_pos; [exact F |]. rewrite (Rabs_pos_eq x) in H by lra. lra.
Qed.

Theorem SIN32C_ALL_proved : SIN32C_ALL.
Proof.
  exact (conj SIN32C_PAIR_proved (conj SIN32C_BOUND_proved (conj SIN32C_TEST_proved (conj SIN32C_FAITHFUL_proved
    SIN32C_TINY_proved)))).
Qed.
