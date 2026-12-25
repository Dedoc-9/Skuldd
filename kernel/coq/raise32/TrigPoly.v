(* TrigPoly.v: what sin32c and cos32c share, part 1: the two short polynomials, what the series leave out, and the
   lists. W stands for 2^-66; a unit, 2^-53, is 8192 W. *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.raise32 Require Import Steps Round64.
From MKF.raise32 Require Sums LogSums TrigSums.
From MKF.raise32 Require Import LogGoals OneRound LogParts.
Import ListNotations.
Open Scope R_scope.

Notation W := (b2 (-66)).
Definition A0 : R := IZR (-6004799503160661) * b2 (-55).
Definition A1 : R := IZR 4803839602528529 * b2 (-59).
Definition A2 : R := IZR (-3660068268593165) * b2 (-64).
Definition A3 : R := IZR 1626697008263629 * b2 (-69).
Definition B0 : R := IZR (-1) * b2 (-1).
Definition B1 : R := IZR 6004799503160661 * b2 (-57).
Definition B2 : R := IZR (-6405119470038039) * b2 (-62).
Definition B3 : R := IZR 3660068268593165 * b2 (-67).
Ltac ks := unfold A0, A1, A2, A3, B0, B1, B2, B3.
Definition PA (z : R) : R := A0 + z * (A1 + z * (A2 + z * A3)).
Definition PB (z : R) : R := B0 + z * (B1 + z * (B2 + z * B3)).
Definition lv (c z h : R) : R := RN64 (c + RN64 (z * h)).
Lemma a_shape (z : R) : horner model_steps sc_a z = lv A0 z (lv A1 z (lv A2 z A3)). Proof. reflexivity. Qed.
Lemma b_shape (z : R) : horner model_steps sc_b z = lv B0 z (lv B1 z (lv B2 z B3)). Proof. reflexivity. Qed.

(* ---- the computed polynomials ---- *)

Lemma prod_small (z h : R) : 0 <= z <= 4 / 1000 -> Rabs h <= / 2 -> Rabs (RN64 (z * h)) <= 21 / 10000 /\
  Rabs (RN64 (z * h) - z * h) <= b2 (-62).
Proof.
  intros Hz Hh. assert (Z : Rabs z <= 4 / 1000) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Z Hh) as A.
  pose proof (rnd (z * h) (-8) (-62) ltac:(lia) eq_refl ltac:(ab)) as E. split; [ab | exact E].
Qed.
Lemma lvl (c z h H : R) (e f : Z) : 0 <= z <= 4 / 1000 -> Rabs h <= / 2 -> Rabs (h - H) <= b2 (-55) ->
  (-1021 <= e <= 0)%Z -> f = (e - 54)%Z -> Rabs (c + RN64 (z * h)) <= b2 e ->
  Rabs (lv c z h - (c + z * H)) <= b2 f + b2 (-61) /\ Rabs (lv c z h - c) <= 22 / 10000.
Proof.
  intros Hz Hh HH He Hf B. destruct (prod_small z h Hz Hh) as [P1 P2].
  assert (Z : Rabs z <= 4 / 1000) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Z HH) as A.
  pose proof (rnd _ e f ltac:(lia) Hf B) as E. assert (F : b2 f <= b2 (-54)) by (apply bpow_le; lia). unfold lv.
  set (v := b2 f) in *. split; ab.
Qed.
Lemma self (x : R) : Rabs (x - x) <= b2 (-55).
Proof. unfold Rminus. rewrite Rplus_opp_r, Rabs_R0. apply bpow_ge_0. Qed.

Lemma a_ok (z : R) : 0 <= z <= 4 / 1000 -> let a := horner model_steps sc_a z in
  Rabs (a - PA z) <= b2 (-56) + b2 (-61) /\ 1 / 8 <= Rabs a <= 17 / 100 /\ format64 a.
Proof.
  intros Hz a. unfold a. rewrite a_shape. unfold PA.
  destruct (prod_small z A3 Hz ltac:(ks; ab)) as [Q3 _].
  destruct (lvl A2 z A3 A3 (-6) (-60) Hz ltac:(ks; ab) (self A3) ltac:(lia) eq_refl ltac:(unfold A2; ab)) as [E2 D2].
  set (h2 := lv A2 z A3) in *. assert (H2 : Rabs h2 <= / 2) by (unfold A2 in D2; ab).
  destruct (prod_small z h2 Hz H2) as [Q2 _].
  destruct (lvl A1 z h2 _ (-6) (-60) Hz H2 ltac:(apply Rle_trans with (1 := E2); pw; lra) ltac:(lia) eq_refl
    ltac:(unfold A1; ab)) as [E1 D1].
  set (h1 := lv A1 z h2) in *. assert (H1 : Rabs h1 <= / 2) by (unfold A1 in D1; ab).
  destruct (prod_small z h1 Hz H1) as [Q1 _].
  destruct (lvl A0 z h1 _ (-2) (-56) Hz H1 ltac:(apply Rle_trans with (1 := E1); pw; lra) ltac:(lia) eq_refl
    ltac:(unfold A0; ab)) as [E0 D0].
  split; [exact E0 | split; [| apply generic_format_round; [exact v64 | apply valid_rnd_N]]].
  set (h0 := lv A0 z h1) in *. clear - D0. unfold A0 in D0. apply Rabs_le_inv in D0. pw.
  rewrite Rabs_left1 by lra. lra.
Qed.

Lemma b_ok (z : R) : 0 <= z <= 4 / 1000 -> let b := horner model_steps sc_b z in
  Rabs (b - PB z) <= b2 (-55) + b2 (-61) /\ 1 / 4 <= Rabs b <= 5022 / 10000 /\ format64 b.
Proof.
  intros Hz b. unfold b. rewrite b_shape. unfold PB.
  destruct (prod_small z B3 Hz ltac:(ks; ab)) as [Q3 _].
  destruct (lvl B2 z B3 B3 (-6) (-60) Hz ltac:(ks; ab) (self B3) ltac:(lia) eq_refl ltac:(unfold B2; ab)) as [E2 D2].
  set (h2 := lv B2 z B3) in *. assert (H2 : Rabs h2 <= / 2) by (unfold B2 in D2; ab).
  destruct (prod_small z h2 Hz H2) as [Q2 _].
  destruct (lvl B1 z h2 _ (-4) (-58) Hz H2 ltac:(apply Rle_trans with (1 := E2); pw; lra) ltac:(lia) eq_refl
    ltac:(unfold B1; ab)) as [E1 D1].
  set (h1 := lv B1 z h2) in *. assert (H1 : 0 <= h1 <= / 2).
  { clear - D1. unfold B1 in D1. apply Rabs_le_inv in D1. pw. lra. }
  assert (H1' : Rabs h1 <= / 2) by (apply Rabs_le; lra). destruct (prod_small z h1 Hz H1') as [Q1 _].
  assert (P : 0 <= RN64 (z * h1)).
  { apply round_ge_generic; [exact v64 | apply valid_rnd_N | apply generic_format_0 | apply Rmult_le_pos; lra]. }
  destruct (lvl B0 z h1 _ (-1) (-55) Hz H1' ltac:(apply Rle_trans with (1 := E1); pw; lra) ltac:(lia) eq_refl
    ltac:(unfold B0; apply Rabs_le_inv in Q1; apply Rabs_le; pw; lra)) as [E0 D0].
  split; [exact E0 | split; [| apply generic_format_round; [exact v64 | apply valid_rnd_N]]].
  set (h0 := lv B0 z h1) in *. clear - D0. unfold B0 in D0. apply Rabs_le_inv in D0. pw.
  rewrite Rabs_left1 by lra. lra.
Qed.

(* ---- the exact polynomials ---- *)

Lemma pa_range (z : R) : 0 <= z <= 4 / 1000 -> Rabs (PA z) <= 1667 / 10000.
Proof. exact (TrigSums.pa_range z). Qed.
Lemma pb_range (z : R) : 0 <= z <= 4 / 1000 -> Rabs (PB z) <= 5001 / 10000.
Proof. exact (TrigSums.pb_range z). Qed.
Lemma pa_diff (u v : R) : 0 <= u <= 4 / 1000 -> 0 <= v <= 4 / 1000 -> Rabs (PA u - PA v) <= / 100 * Rabs (u - v).
Proof. exact (TrigSums.pa_diff u v). Qed.
Lemma pb_diff (u v : R) : 0 <= u <= 4 / 1000 -> 0 <= v <= 4 / 1000 ->
  Rabs (u * PB u - v * PB v) <= 51 / 100 * Rabs (u - v).
Proof. exact (TrigSums.pb_diff u v). Qed.

(* ---- what the series leave out ---- *)

Definition gs (t : R) : R := sin t - (t + t * (t * t) * PA (t * t)).
Definition gc (t : R) : R := cos t - (1 + t * t * PB (t * t)).
Lemma gc_small (t : R) : Rabs t <= 6251 / 100000 -> Rabs (gc t) <= 20 * W.
Proof. exact (TrigSums.gc_small t). Qed.
Lemma gs_small (t : R) : Rabs t <= 6251 / 100000 -> Rabs (gs t) <= 32 * W * Rabs t.
Proof. exact (TrigSums.gs_small t). Qed.

(* ---- the lists ---- *)

Lemma sc_lists (i : nat) : (1 <= i <= 13)%nat ->
  mu (-52) (look sc_sh i) /\ mu (-25) (look sc_ch i) /\ mu (-83) (look sc_cl i) /\ mu (-110) (look sc_sl i) /\
  0 <= look sc_sh i <= 999 / 1000 /\ Rabs (look sc_ch i) <= 999 / 1000 /\ Rabs (look sc_cl i) <= b2 (-26) /\
  Rabs (look sc_sl i) <= 87 / 100 * b2 (-53) /\
  Rabs (look sc_sh i + look sc_sl i - sin (IZR (Z.of_nat i) / 8)) <= b2 (-100) /\
  Rabs (look sc_ch i + look sc_cl i - cos (IZR (Z.of_nat i) / 8)) <= b2 (-76).
Proof.
  intros Hi. pose proof (TrigSums.sc_lists_near i Hi : Rabs (look sc_sh i + look sc_sl i - sin (IZR (Z.of_nat i) / 8))
    <= b2 (-100) /\
    Rabs (look sc_ch i + look sc_cl i - cos (IZR (Z.of_nat i) / 8)) <= b2 (-76)) as N.
  cut (mu (-52) (look sc_sh i) /\ mu (-25) (look sc_ch i) /\ mu (-83) (look sc_cl i) /\ mu (-110) (look sc_sl i) /\
    0 <= look sc_sh i <= 999 / 1000 /\ Rabs (look sc_ch i) <= 999 / 1000 /\ Rabs (look sc_cl i) <= b2 (-26) /\
    Rabs (look sc_sl i) <= 87 / 100 * b2 (-53)).
  { intros (Q1 & Q2 & Q3 & Q4 & Q5 & Q6 & Q7 & Q8).
    exact (conj Q1 (conj Q2 (conj Q3 (conj Q4 (conj Q5 (conj Q6 (conj Q7 (conj Q8 N)))))))). }
  clear N. destruct i as [| i]; [lia |].
  do 13 (destruct i as [| i];
    [ split; [apply mu_pair; cbn; lia | split; [apply mu_pair; cbn; lia | split; [apply mu_pair; cbn; lia |
        split; [apply mu_pair; cbn; lia |]]]];
      unfold look; cbn [nth sc_sh sc_sl sc_ch sc_cl fst snd];
      cbn [Z.of_nat Pos.of_succ_nat Pos.succ]; pw;
      split; [lra | split; [apply Rabs_le; lra | split; apply Rabs_le; lra]] |]).
  lia.
Qed.
Lemma list_0 : look sc_sh 0 = 0 /\ look sc_ch 0 = 1 /\ look sc_cl 0 = 0 /\ look sc_sl 0 = 0.
Proof. unfold look. cbn [nth sc_sh sc_sl sc_ch sc_cl fst snd bpow]. repeat split; ring. Qed.
