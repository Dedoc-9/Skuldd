(* LogErr.v: the error of the two numbers that log32c keeps. Three cases: x next to 1, where both parts go to 0 with x
   - 1; the two pieces beside it; and all others. u stands for 2^-66. *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.raise32 Require Import Steps Round64.
From MKF.raise32 Require Sums LogSums TrigSums.
From MKF.raise32 Require Import LogGoals OneRound LogParts.
Open Scope R_scope.

(* ---- the polynomial ---- *)

Definition p0 : R := IZR (-1) * b2 (-1).
Definition p1 : R := IZR 6004799503160661 * b2 (-54).
Definition p2 : R := IZR (-1) * b2 (-2).
Definition p3 : R := IZR 3602879701896397 * b2 (-54).
Definition p4 : R := IZR (-6004799503160661) * b2 (-55).
Definition p5 : R := IZR 2573485501354569 * b2 (-54).
Definition p6 : R := IZR (-1) * b2 (-3).
Definition p7 : R := IZR 2001599834386887 * b2 (-54).
Definition p8 : R := IZR (-3602879701896397) * b2 (-55).
Ltac ps := unfold p0, p1, p2, p3, p4, p5, p6, p7, p8.
Definition P (r : R) : R :=
  p0 + r * (p1 + r * (p2 + r * (p3 + r * (p4 + r * (p5 + r * (p6 + r * (p7 + r * p8))))))).
Definition lv (c r h : R) : R := RN64 (c + RN64 (r * h)).
Lemma p_shape (r : R) : horner model_steps lg_q r =
  lv p0 r (lv p1 r (lv p2 r (lv p3 r (lv p4 r (lv p5 r (lv p6 r (lv p7 r p8))))))).
Proof. reflexivity. Qed.

Lemma level (c r h H : R) : Rabs r <= 217 / 10000 -> Rabs c <= 334 / 1000 -> Rabs h <= 2 / 5 ->
  Rabs (h - H) <= b2 (-54) ->
  Rabs (lv c r h - (c + r * H)) <= 54 / 100 * b2 (-54) /\ Rabs (lv c r h - c) <= / 100.
Proof.
  intros Hr Hc Hh HH. pose proof (pb _ _ _ _ Hr Hh) as A. pose proof (pb _ _ _ _ Hr HH) as E. unfold lv.
  pose proof (rnd (r * h) (-6) (-60) ltac:(lia) eq_refl ltac:(ab)) as E1.
  pose proof (rnd (c + RN64 (r * h)) (-1) (-55) ltac:(lia) eq_refl ltac:(ab)) as E2. split; ab.
Qed.
Lemma next (c r h H : R) : Rabs r <= 217 / 10000 -> Rabs c <= 334 / 1000 -> Rabs h <= 2 / 5 ->
  Rabs (h - H) <= b2 (-54) -> Rabs (lv c r h) <= 2 / 5 /\ Rabs (lv c r h - (c + r * H)) <= b2 (-54).
Proof. intros Hr Hc Hh HH. destruct (level c r h H Hr Hc Hh HH) as [A B]. split; ab. Qed.

(* the whole polynomial: its error is a half unit below 1, and a quarter where r is not negative *)
Lemma p_ok (r : R) : Rabs r <= 217 / 10000 -> let h := horner model_steps lg_q r in
  Rabs (h - P r) <= 102 / 100 * b2 (-54) /\ (0 <= r -> Rabs (h - P r) <= 52 / 100 * b2 (-54)) /\
  Rabs h <= / 2 + 2 / 5 * Rabs r + b2 (-53) /\ 49 / 100 <= Rabs h.
Proof.
  intros Hr h. unfold h. rewrite p_shape. unfold P.
  assert (E8 : Rabs (p8 - p8) <= b2 (-54)) by (unfold Rminus; rewrite Rplus_opp_r, Rabs_R0; apply bpow_ge_0).
  destruct (next p7 r p8 p8 Hr ltac:(ps; ab) ltac:(ps; ab) E8) as [B7 E7].
  destruct (next p6 r _ _ Hr ltac:(ps; ab) B7 E7) as [B6 E6].
  destruct (next p5 r _ _ Hr ltac:(ps; ab) B6 E6) as [B5 E5].
  destruct (next p4 r _ _ Hr ltac:(ps; ab) B5 E5) as [B4 E4].
  destruct (next p3 r _ _ Hr ltac:(ps; ab) B4 E4) as [B3 E3].
  destruct (next p2 r _ _ Hr ltac:(ps; ab) B3 E3) as [B2 E2].
  destruct (level p1 r _ _ Hr ltac:(ps; ab) B2 E2) as [E1 D1]. set (h1 := lv p1 r _) in *. set (H1 := p1 + r * _) in *.
  assert (B1 : 32 / 100 <= h1 <= 344 / 1000) by (clear - D1; apply Rabs_le_inv in D1; unfold p1 in D1; pw; lra).
  assert (B1' : Rabs h1 <= 2 / 5) by (apply Rabs_le; lra).
  assert (B0 : Rabs h1 <= 344 / 1000) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Hr B0) as A.
  pose proof (pb _ _ _ _ Hr E1) as G. clear B2 E2 D1.
  assert (A' : Rabs (r * h1) <= 2 / 5 * Rabs r).
  { rewrite Rabs_mult, Rmult_comm. apply Rmult_le_compat_r; [apply Rabs_pos | exact B1']. }
  pose proof (rnd (r * h1) (-6) (-60) ltac:(lia) eq_refl ltac:(ab)) as F1.
  assert (F1' : Rabs (RN64 (r * h1) - r * h1) <= b2 (-61)).
  { apply (rnd (r * h1) (-7) (-61) ltac:(lia) eq_refl). pw. lra. }
  unfold lv at 1. unfold lv at 1. unfold lv at 1. unfold lv at 1. set (t := RN64 (r * h1)) in *.
  assert (V0 : p0 = - / 2) by (unfold p0; pw; lra). rewrite V0.
  pose proof (rnd (- / 2 + t) 0 (-54) ltac:(lia) eq_refl ltac:(ab)) as F2. split; [| split; [| split]].
  - clear - F2 F1' G. ab.
  - intro R0. assert (T0 : 0 <= t).
    { apply round_ge_generic; [exact v64 | apply valid_rnd_N | apply generic_format_0 | apply Rmult_le_pos; lra]. }
    pose proof (rnd (- / 2 + t) (-1) (-55) ltac:(lia) eq_refl ltac:(ab)) as F3. clear - F3 F1' G. ab.
  - clear - F2 F1' A'. assert (K : Rabs (RN64 (- / 2 + t)) <= Rabs (RN64 (- / 2 + t) - (- / 2 + t)) + (/ 2 + Rabs t)).
    { replace (RN64 (- / 2 + t)) with ((RN64 (- / 2 + t) - (- / 2 + t)) + (- / 2 + t)) at 1 by ring.
      eapply Rle_trans; [apply Rabs_triang |]. apply Rplus_le_compat_l. eapply Rle_trans; [apply Rabs_triang |].
      rewrite Rabs_Ropp, (Rabs_pos_eq (/ 2)) by lra. lra. }
    assert (K2 : Rabs t <= b2 (-61) + 2 / 5 * Rabs r).
    { replace t with ((t - r * h1) + r * h1) by ring. eapply Rle_trans; [apply Rabs_triang |]. lra. }
    pw. lra.
  - clear - F2 F1' A. rewrite Rabs_left1; ab.
Qed.

(* ---- ln (1 + r) is r + r^2 P(r), up to what the series leaves out ---- *)

Definition gap (r : R) : R := ln (1 + r) - (r + r * r * P r).
Lemma gap_wide (r : R) : Rabs r <= 217 / 10000 -> Rabs (gap r) <= 4 * b2 (-66).
Proof.
  exact (LogSums.gap_wide r).
Qed.
Lemma gap_near (r : R) : - (16115 / 1000000) <= r <= 1707 / 100000 -> Rabs (gap r) <= 28 / 100 * b2 (-66).
Proof.
  exact (LogSums.gap_near r).
Qed.
(* next to 1 the gap is measured against r *)
Lemma gap_rel (r : R) : Rabs r <= / 64 -> Rabs (gap r) <= 22 / 10 * b2 (-61) * Rabs r.
Proof. exact (LogSums.gap_rel r). Qed.

(* ---- the second part ---- *)

Lemma tail_ok (e t : R) : Rabs e <= 149 -> Rabs t <= b2 (-46) ->
  Rabs (RN64 (RN64 (e * LL) + t) - (e * LL + t)) <= b2 (-94) /\ Rabs (RN64 (RN64 (e * LL) + t)) <= b2 (-40).
Proof.
  intros He Ht. assert (B : Rabs LL <= 187 / 100 * / 1000000000000000) by (unfold LL; ab).
  pose proof (pb _ _ _ _ He B) as A. pose proof (rnd (e * LL) (-41) (-95) ltac:(lia) eq_refl ltac:(ab)) as E1.
  pose proof (rnd (RN64 (e * LL) + t) (-41) (-95) ltac:(lia) eq_refl ltac:(ab)) as E2. split; ab.
Qed.
Lemma second_ok (e r : R) (i : nat) : Rabs e <= 149 -> Rabs (look lg_tl i) <= b2 (-46) -> Rabs r <= 217 / 10000 ->
  Rabs (second e r i - (r * r * P r + (e * LL + look lg_tl i))) <=
    2 * b2 (-66) + b2 (-65) * (/ 2 + 2 / 5 * Rabs r) + r * r * Rabs (horner model_steps lg_q r - P r) + b2 (-90) /\
  Rabs (second e r i) <= b2 (-11).
Proof.
  intros He Ht Hr. destruct (tail_ok e _ He Ht) as [Q1 Q2]. destruct (p_ok r Hr) as (_ & _ & H3 & _). unfold second.
  set (t := look lg_tl i) in *. set (q := RN64 (RN64 (e * LL) + t)) in *. set (h := horner model_steps lg_q r) in *.
  pose proof (pb _ _ _ _ Hr Hr) as R2. assert (R0 : 0 <= r * r) by nra.
  pose proof (rnd (r * r) (-11) (-65) ltac:(lia) eq_refl ltac:(ab)) as E1. set (a := RN64 (r * r)) in *.
  assert (Hh : Rabs h <= 50869 / 100000) by (pw; lra). assert (Ha : Rabs a <= 471 / 1000000) by ab.
  pose proof (pb _ _ _ _ Ha Hh) as A2. pose proof (rnd (a * h) (-12) (-66) ltac:(lia) eq_refl ltac:(ab)) as E2.
  set (b := RN64 (a * h)) in *. pose proof (rnd (b + q) (-12) (-66) ltac:(lia) eq_refl ltac:(ab)) as E3.
  pose proof (pb _ _ _ _ E1 H3) as A3. assert (A4 : Rabs (r * r * (h - P r)) = r * r * Rabs (h - P r)).
  { rewrite Rabs_mult, (Rabs_pos_eq (r * r)) by exact R0. reflexivity. }
  assert (A5 : b2 (-65) * b2 (-53) <= b2 (-94)) by (rewrite <- bpow_plus; apply bpow_le; lia).
  split; [| clear - E3 E2 A2 Q2; ab].
  replace (RN64 (b + q) - (r * r * P r + (e * LL + t))) with
    ((RN64 (b + q) - (b + q)) + ((b - a * h) + ((a - r * r) * h + (r * r * (h - P r) + (q - (e * LL + t)))))) by ring.
  eapply Rle_trans; [apply Rabs_triang |]. eapply Rle_trans; [apply Rplus_le_compat_l, Rabs_triang |].
  eapply Rle_trans; [apply Rplus_le_compat_l, Rplus_le_compat_l, Rabs_triang |].
  eapply Rle_trans; [apply Rplus_le_compat_l, Rplus_le_compat_l, Rplus_le_compat_l, Rabs_triang |]. rewrite A4.
  rewrite Rmult_plus_distr_l in A3. clear - E3 E2 A3 A5 Q1. set (z := r * r * Rabs (h - P r)) in *.
  set (w := b2 (-65) * (/ 2 + 2 / 5 * Rabs r)) in *. pw. lra.
Qed.

(* ---- the constants ---- *)

Lemma two_ok : Rabs (ln 2 - LH - LL) <= b2 (-94).
Proof. unfold LH, LL. pose proof Sums.ln2_box as B. pw. apply Rabs_le. lra. Qed.
Lemma ln_parts (m c : R) : 0 < m -> 0 < c -> ln (1 + (m * c - 1)) = ln m + ln c.
Proof. intros M C. replace (1 + (m * c - 1)) with (m * c) by ring. apply ln_mult; assumption. Qed.
