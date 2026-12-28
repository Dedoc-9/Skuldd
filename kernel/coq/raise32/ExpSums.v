(* ExpSums.v: the numbers that exp32d's proof needs: its lists against 2^(j/32), its two parts of (ln 2) / 32, what
   its polynomial leaves out, and e^x at the two ends. From Sums.v. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From MKF.exp32 Require Import Taylor.
From MKF.raise32 Require Import Steps ExpGoals Round64 Sums.
Open Scope R_scope.

(* the definitions that ExpReduce.v and ExpBound.v use *)
Definition L : R := ln 2 / 32.
Definition lh : R := IZR 381061692393 * b2 (-44).
Definition ll : R := IZR (-1707311890663821) * b2 (-98).
Definition cc : R := IZR 3248660424278399 * b2 (-46).
Definition q0 : R := IZR 1 * b2 (-1).
Definition q1 : R := IZR 6004799503160661 * b2 (-55).
Definition q2 : R := IZR 6004799503160661 * b2 (-57).
Definition q3 : R := IZR 4803839602528529 * b2 (-59).
Definition q4 : R := IZR 6405119470038039 * b2 (-62).
Definition q5 : R := IZR 3660068268593165 * b2 (-64).
Definition Q (r : R) : R := q0 + r * (q1 + r * (q2 + r * (q3 + r * (q4 + r * q5)))).
Definition at_h (j : nat) : R := IZR (fst (nth j ex_h (0, 0)%Z)) * b2 (snd (nth j ex_h (0, 0)%Z)).
Definition at_l (j : nat) : R := IZR (fst (nth j ex_l (0, 0)%Z)) * b2 (snd (nth j ex_l (0, 0)%Z)).

(* 1 to 3: ln 2 / 32 *)
Lemma L_range : 2166 / 100000 <= L <= 21661 / 1000000.
Proof. unfold L. pose proof ln2_box. lra. Qed.
Lemma L_parts : Rabs (lh + ll - L) <= b2 (-106).
Proof. unfold lh, ll, L. pose proof ln2_box. ab. Qed.
Lemma L_inverse : Rabs (cc * L - 1) <= b2 (-54).
Proof. unfold cc, L. pose proof ln2_box. ab. Qed.

(* 4: the polynomial *)
Lemma taylor (r : R) : Rabs r <= 11 / 1000 -> Rabs (exp r - (1 + r + r * r * Q r)) <= b2 (-66).
Proof.
  intro H. pose proof (exp_tail r 7 ltac:(lra)) as T. rewrite sum7 in T. unfold tm in T. rewrite (fact_IZR 8 40320
    eq_refl) in T.
  assert (P : Rabs r ^ 8 <= (11 / 1000) ^ 8) by (apply pow_incr; split; [apply Rabs_pos | exact H]).
  assert (E : (11 / 1000) ^ 8 = 214358881 / 1000000000000000000000000) by (cbn [pow]; lra). rewrite E in P. clear E.
  set (y := Rabs r) in *. set (p8 := y ^ 8) in *. assert (T' : 2 * (/ 40320 * p8) <= 107 / 10000000000000000000000) by
    lra.
  pose proof (Rle_trans _ _ _ T T') as T2. clear T.
  set (d := (q1 - / 6) + r * ((q2 - / 24) + r * ((q3 - / 120) + r * ((q4 - / 720) + r * (q5 - / 5040))))).
  assert (D : Rabs d <= b2 (-55)).
  { assert (S : forall a b c, Rabs a <= c -> Rabs b <= b2 (-55) -> c <= b2 (-56) -> Rabs (a + r * b) <= b2 (-55)).
    { intros a b c Ha Hb Hc. pose proof (pb _ _ _ _ H Hb) as K. ab. }
    unfold d. repeat (eapply S; [apply Rle_refl | | unfold q1, q2, q3, q4; ab]). unfold q5; ab. }
  assert (R3 : Rabs (r * r * r) <= 2 / 1000000) by (pose proof (pb _ _ _ _ (pb _ _ _ _ H H) H); lra).
  pose proof (pb _ _ _ _ R3 D) as K.
  replace (exp r - (1 + r + r * r * Q r)) with ((exp r - (5040 + r * (5040 + r * (2520 + r * (840 + r * (210 + r *
    (42 + r * (7 + r))))))) / 5040) - r * r * r * d) by (unfold d, Q, q0; pw; field).
  ab.
Qed.

(* 5, 6, 8: small arguments *)
Lemma exp_p (p : R) : Rabs p <= 109 / 10000 -> 989 / 1000 <= exp p <= 1011 / 1000.
Proof.
  intro H. pose proof (exp_2 p ltac:(lra)) as T. pose proof (pb _ _ _ _ H H) as K2.
  assert (K3 : Rabs p * Rabs p * Rabs p <= 2 / 1000000).
  { pose proof (pb _ _ _ _ (pb _ _ _ _ H H) H) as K. rewrite !Rabs_mult in K. lra. }
  apply Rabs_le_inv in H, K2. assert (T' : Rabs (exp p - (1 + p + p * p / 2)) <= 1 / 1000000) by lra.
  apply Rabs_le_inv in T'. pose proof (Rle_0_sqr p) as S. unfold Rsqr in S. lra.
Qed.
Lemma exp_p5 (p : R) : Rabs p <= 109 / 10000 -> Rabs (exp p) <= 1012 / 1000.
Proof. intro H. pose proof (exp_p p H). apply Rabs_le. lra. Qed.
Lemma exp_d (d : R) : Rabs d <= b2 (-60) + b2 (-88) -> Rabs (exp d - 1) <= b2 (-60) + b2 (-80).
Proof.
  intro H. assert (O : Rabs d <= 1) by (apply Rle_trans with (1 := H); pw; lra).
  pose proof (exp_1 d O) as T. pose proof (pb _ _ _ _ H H) as K. ab.
Qed.

(* 7: the lists *)
Definition whole (p : Z * Z) : Z := (fst p * 2 ^ (snd p + 120))%Z.
Definition list_ok (j : nat) : bool := let p := nth j ex_h (0, 0)%Z in let q := nth j ex_l (0, 0)%Z in
  (0 <=? snd p + 120)%Z && (0 <=? snd q + 120)%Z && root_ok (whole p + whole q) 20 j.
Lemma whole_is (p : Z * Z) : (0 <= snd p + 120)%Z -> IZR (whole p) = IZR (fst p) * b2 (snd p) * IZR (2 ^ 120).
Proof.
  intro H. unfold whole. rewrite mult_IZR, Rmult_assoc. f_equal. change (2 ^ (snd p + 120))%Z with (Zpower radix2 (snd
    p + 120)).
  rewrite IZR_Zpower, bpow_plus by exact H. reflexivity.
Qed.
Lemma lists_ok : forallb list_ok (seq 0 32) = true. Proof. vm_compute. reflexivity. Qed.
Lemma lists_near (j : nat) : (j < 32)%nat -> Rabs (at_h j + at_l j - exp (IZR (Z.of_nat j) * L)) <= b2 (-100).
Proof.
  intro H. pose proof (proj1 (forallb_forall _ _) lists_ok j ltac:(apply in_seq; lia)) as O. unfold list_ok in O. cbv
    zeta in O.
  apply andb_prop in O. destruct O as [O O3]. apply andb_prop in O. destruct O as [O1 O2]. apply Z.leb_le in O1, O2.
  apply root_is in O3. rewrite plus_IZR, (whole_is _ O1), (whole_is _ O2), <- Rmult_plus_distr_r in O3.
  assert (N : IZR (2 ^ 120) <> 0) by (apply not_0_IZR; discriminate).
  unfold Rdiv at 1 in O3. rewrite (Rmult_assoc _ (IZR (2 ^ 120))), Rinv_r, Rmult_1_r in O3 by exact N.
  apply Rle_trans with (1 := O3). pw. change (IZR (2 ^ 20)) with 1048576.
  change (IZR (2 ^ 120)) with 1329227995784915872903807060280344576. lra.
Qed.

(* 9 and 10: the two ends *)
Lemma exp_two (n : nat) : exp (INR n * ln 2) = b2 (Z.of_nat n).
Proof. rewrite exp_ln2. rewrite <- IZR_Zpower by lia. rewrite pow_IZR. reflexivity. Qed.
Lemma top_end : b2 128 - b2 103 < exp (11629080 * b2 (-17)).
Proof.
  apply Rlt_trans with (b2 128); [pose proof (bpow_gt_0 radix2 103); lra |].
  change 128%Z with (Z.of_nat 128). rewrite <- exp_two. apply exp_increasing.
  replace (INR 128) with 128 by (rewrite INR_IZR_INZ; reflexivity). pose proof ln2_box. pw. lra.
Qed.
Lemma low_end : exp (-13627829 * b2 (-17)) < b2 (-150).
Proof.
  change (-150)%Z with (- Z.of_nat 150)%Z. rewrite bpow_opp, <- exp_two, <- exp_Ropp. apply exp_increasing.
  replace (INR 150) with 150 by (rewrite INR_IZR_INZ; reflexivity). pose proof ln2_box. pw. lra.
Qed.

Print Assumptions ln2_box.
Print Assumptions taylor.
Print Assumptions lists_near.
Print Assumptions low_end.
