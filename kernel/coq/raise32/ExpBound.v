(* ExpBound.v: exp32d's number before its last rounding is within 1.25 units of e^x. Each step's error is bounded by a
   power of two; together they come to less than 1.1 units. *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.raise32 Require Import Steps ExpGoals Round64.
From MKF.raise32 Require ExpSums.
From MKF.raise32 Require Import ExpReduce.
Open Scope R_scope.

(* ---- the polynomial ---- *)

(* one level c + r h, where h stands for H *)
Lemma level (c r h H : R) : Rabs r <= / 64 -> Rabs c <= / 2 -> Rabs h <= 1 -> Rabs (h - H) <= b2 (-52) ->
  Rabs (RN64 (c + RN64 (r * h)) - (c + r * H)) <= b2 (-52) /\ Rabs (RN64 (c + RN64 (r * h))) <= 1.
Proof.
  intros Hr Hc Hh HH. pose proof (pb _ _ _ _ Hr Hh) as P. pose proof (pb _ _ _ _ Hr HH) as E.
  pose proof (rnd (r * h) (-6) (-60) ltac:(lia) eq_refl ltac:(ab)) as A.
  pose proof (rnd (c + RN64 (r * h)) 0 (-54) ltac:(lia) eq_refl ltac:(ab)) as B. split; ab.
Qed.

Definition q0 : R := IZR 1 * b2 (-1).
Definition q1 : R := IZR 6004799503160661 * b2 (-55).
Definition q2 : R := IZR 6004799503160661 * b2 (-57).
Definition q3 : R := IZR 4803839602528529 * b2 (-59).
Definition q4 : R := IZR 6405119470038039 * b2 (-62).
Definition q5 : R := IZR 3660068268593165 * b2 (-64).
Definition Q (r : R) : R := q0 + r * (q1 + r * (q2 + r * (q3 + r * (q4 + r * q5)))).
Lemma q_shape (r : R) : horner model_steps ex_q r = RN64 (q0 + RN64 (r * RN64 (q1 + RN64 (r * RN64 (q2 + RN64 (r *
  RN64 (q3 + RN64 (r * RN64 (q4 + RN64 (r * q5)))))))))).
Proof. reflexivity. Qed.
Ltac qs := unfold q0, q1, q2, q3, q4, q5; pw; apply Rabs_le; lra.
Lemma q_ok (r : R) : Rabs r <= / 64 ->
  Rabs (horner model_steps ex_q r - Q r) <= b2 (-52) /\ Rabs (horner model_steps ex_q r) <= 1.
Proof.
  intro Hr. rewrite q_shape. unfold Q.
  assert (E5 : Rabs (q5 - q5) <= b2 (-52)) by (unfold Rminus; rewrite Rplus_opp_r, Rabs_R0; apply bpow_ge_0).
  destruct (level q4 r q5 q5 Hr ltac:(qs) ltac:(qs) E5) as [E4 B4].
  destruct (level q3 r _ _ Hr ltac:(qs) B4 E4) as [E3 B3]. destruct (level q2 r _ _ Hr ltac:(qs) B3 E3) as [E2 B2].
  destruct (level q1 r _ _ Hr ltac:(qs) B2 E2) as [E1 B1]. exact (level q0 r _ _ Hr ltac:(qs) B1 E1).
Qed.

(* e^r is that polynomial, to 2^-66 *)
Lemma taylor (r : R) : Rabs r <= 11 / 1000 -> Rabs (exp r - (1 + r + r * r * Q r)) <= b2 (-66).
Proof.
  exact (ExpSums.taylor r).
Qed.

(* ---- e^r - 1, as the text has it ---- *)

Definition U (r : R) : R := RN64 (r + RN64 (RN64 (r * r) * horner model_steps ex_q r)).
Lemma exp_near (r p : R) : Rabs p <= 109 / 10000 -> Rabs (r - p) <= b2 (-60) + b2 (-88) ->
  Rabs (exp r - exp p) <= 102 / 100 * b2 (-60).
Proof.
  intros Hp Hd. replace r with (p + (r - p)) by ring. rewrite exp_plus.
  replace (exp p * exp (r - p) - exp p) with (exp p * (exp (r - p) - 1)) by ring.
  assert (A : Rabs (exp p) <= 1012 / 1000) by exact (ExpSums.exp_p5 p Hp).
  assert (B : Rabs (exp (r - p) - 1) <= b2 (-60) + b2 (-80)).
  { exact (ExpSums.exp_d (r - p) Hd). }
  pose proof (pb _ _ _ _ A B). ab.
Qed.
Lemma u_ok (r p : R) : Rabs p <= 109 / 10000 -> Rabs (r - p) <= b2 (-60) + b2 (-88) ->
  Rabs (U r - (exp p - 1)) <= 11 / 5 * b2 (-60).
Proof.
  intros Hp Hd. assert (Hr : Rabs r <= 1091 / 100000) by ab. assert (Hr' : Rabs r <= / 64) by ab.
  pose proof (exp_near r p Hp Hd) as X. pose proof (taylor r ltac:(ab)) as T. destruct (q_ok r Hr') as [E B].
  unfold U. set (h := horner model_steps ex_q r) in *. set (q := Q r) in *.
  pose proof (pb _ _ _ _ Hr Hr) as R2.
  pose proof (rnd (r * r) (-12) (-66) ltac:(lia) eq_refl ltac:(ab)) as E1. set (s := RN64 (r * r)) in *.
  assert (S : Rabs s <= b2 (-12)) by ab.
  pose proof (pb _ _ _ _ S B) as P1. pose proof (rnd (s * h) (-12) (-66) ltac:(lia) eq_refl ltac:(ab)) as E2.
  pose proof (pb _ _ _ _ E1 B) as P2. pose proof (pb _ _ _ _ R2 E) as P3.
  pose proof (rnd (r + RN64 (s * h)) (-6) (-60) ltac:(lia) eq_refl ltac:(ab)) as E3.
  replace (RN64 (r + RN64 (s * h)) - (exp p - 1)) with
    ((RN64 (r + RN64 (s * h)) - (r + RN64 (s * h))) + (RN64 (s * h) - s * h) + (s - r * r) * h + r * r * (h - q)
     - (exp r - (1 + r + r * r * q)) + (exp r - exp p)) by ring.
  clear - E1 E2 E3 P2 P3 T X. repeat match goal with H : Rabs _ <= _ |- _ => apply Rabs_le_inv in H end.
  apply Rabs_le. pw. lra.
Qed.

(* ---- the lists ---- *)

Definition at_h (j : nat) : R := IZR (fst (nth j ex_h (0, 0)%Z)) * b2 (snd (nth j ex_h (0, 0)%Z)).
Definition at_l (j : nat) : R := IZR (fst (nth j ex_l (0, 0)%Z)) * b2 (snd (nth j ex_l (0, 0)%Z)).
Lemma lists (j : nat) : (j < 32)%nat ->
  1 <= at_h j <= 1958 / 1000 /\ Rabs (at_l j) <= b2 (-53) /\
  Rabs (at_h j + at_l j - exp (IZR (Z.of_nat j) * L)) <= b2 (-100).
Proof.
  intro H. pose proof (ExpSums.lists_near j H) as N. split; [| split; [| exact N]]; clear N; unfold at_h, at_l;
  do 32 (destruct j as [| j];
    [cbn [nth ex_h ex_l fst snd Z.of_nat Pos.of_succ_nat Pos.succ]; pw;
     first [lra | apply Rabs_le; lra] |]);
  lia.
Qed.

(* ---- 2^(j/32) e^r ---- *)

Lemma m_shape (x : R) : ex_m model_steps x =
  let j := Nat.modulo (ex_at model_steps x) 32 in
  RN64 (at_h j + RN64 (RN64 (at_h j * U (ex_r model_steps x)) + at_l j)).
Proof. reflexivity. Qed.
Lemma m_ok (h l t r p : R) : 1 <= h <= 1958 / 1000 -> Rabs l <= b2 (-53) -> Rabs (h + l - t) <= b2 (-100) ->
  Rabs p <= 109 / 10000 -> Rabs (r - p) <= b2 (-60) + b2 (-88) ->
  let m := RN64 (h + RN64 (RN64 (h * U r) + l)) in / 2 <= m /\ Rabs (m - t * exp p) <= ex_err * (t * exp p).
Proof.
  intros Hh Hl Ht Hp Hd m. pose proof (u_ok r p Hp Hd) as X. set (u := U r) in *.
  assert (Ep : 989 / 1000 <= exp p <= 1011 / 1000).
  { exact (ExpSums.exp_p p Hp). }
  set (e := exp p) in *. assert (Hu : Rabs u <= 112 / 10000) by ab.
  assert (Hh' : Rabs h <= 1958 / 1000) by (rewrite Rabs_pos_eq; lra).
  pose proof (pb _ _ _ _ Hh' Hu) as P1. pose proof (pb _ _ _ _ Hh' X) as P2.
  pose proof (rnd (h * u) (-5) (-59) ltac:(lia) eq_refl ltac:(ab)) as E1. set (a := RN64 (h * u)) in *.
  pose proof (rnd (a + l) (-5) (-59) ltac:(lia) eq_refl ltac:(ab)) as E2. set (b := RN64 (a + l)) in *.
  pose proof (rnd (h + b) 1 (-53) ltac:(lia) eq_refl ltac:(ab)) as E3. fold m in E3.
  assert (E1' : Rabs (e - 1) <= 11 / 1000) by (apply Rabs_le; lra).
  pose proof (pb _ _ _ _ Hl E1') as P3. assert (E4 : Rabs e <= 1011 / 1000) by (apply Rabs_le; lra).
  pose proof (pb _ _ _ _ Ht E4) as P4.
  assert (T : Rabs (m - t * e) <= 11 / 10 * b2 (-53)).
  { replace (m - t * e) with ((m - (h + b)) + (b - (a + l)) + (a - h * u) + h * (u - (e - 1)) - l * (e - 1)
      + (h + l - t) * e) by ring.
    clear - E1 E2 E3 P2 P3 P4. repeat match goal with H : Rabs _ <= _ |- _ => apply Rabs_le_inv in H end.
    apply Rabs_le. pw. lra. }
  assert (V : 988 / 1000 <= t * e).
  { apply Rle_trans with ((1 - b2 (-52)) * (989 / 1000)); [pw; lra |].
    apply Rmult_le_compat; try lra; [pw; lra | ab]. }
  split; [ab |]. apply Rle_trans with (1 := T). unfold ex_err. pw. lra.
Qed.

(* ---- all of it ---- *)

Lemma power_two (z : Z) : exp (IZR z * ln 2) = b2 z.
Proof. symmetry. exact (bpow_exp radix2 z). Qed.
Lemma core_shape (x : R) : ex_core model_steps x =
  RN64 (ex_m model_steps x * (IZR 1 * b2 (Z.of_nat (Nat.div (ex_at model_steps x) 32) - 151))).
Proof. reflexivity. Qed.

Theorem EXP32D_BOUND_proved : EXP32D_BOUND.
Proof.
  intros x Hx. destruct (n_ok x Hx) as (N & EN & HN & HR). pose proof (r_ok x N Hx EN HN HR) as D.
  rewrite core_shape, m_shape, (at_ok x N EN HN). cbv zeta. set (a := Z.to_nat (N + 4832)).
  assert (A : Z.of_nat a = (N + 4832)%Z) by (apply Z2Nat.id; lia).
  pose proof (Nat.mod_upper_bound a 32 ltac:(lia)) as J1. pose proof (Nat.div_mod_eq a 32) as J2.
  set (j := Nat.modulo a 32) in *. set (k := Nat.div a 32) in *.
  assert (EJ : N = (32 * (Z.of_nat k - 151) + Z.of_nat j)%Z) by lia. set (z := (Z.of_nat k - 151)%Z) in *.
  destruct (lists j J1) as (Hh & Hl & Ht).
  destruct (m_ok _ _ _ _ _ Hh Hl Ht HR D) as [M1 M2]. set (m := RN64 (at_h j + _)) in *.
  rewrite Rmult_1_l, (round_scale (-1) z m) by (try exact M1; unfold z; lia).
  assert (Fm : RN64 m = m) by (apply same; apply generic_format_round; [exact v64 | apply valid_rnd_N]). rewrite Fm.
  assert (E : exp x = exp (IZR (Z.of_nat j) * L) * exp (x - IZR N * L) * b2 z).
  { rewrite <- power_two, <- !exp_plus. f_equal. rewrite EJ, plus_IZR, mult_IZR. unfold L. field. }
  rewrite E. set (v := exp (IZR (Z.of_nat j) * L) * exp (x - IZR N * L)) in *.
  replace (m * b2 z - v * b2 z) with ((m - v) * b2 z) by ring.
  rewrite Rabs_mult, (Rabs_pos_eq (b2 z)) by apply bpow_ge_0.
  rewrite <- Rmult_assoc. apply Rmult_le_compat_r; [apply bpow_ge_0 | exact M2].
Qed.
