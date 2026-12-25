(* ExpReduce.v: the whole number that exp32d takes, and what it leaves of x. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.raise32 Require Import Steps ExpGoals Round64.
From MKF.raise32 Require ExpSums.
Open Scope R_scope.

(* ln 2 / 32, its two parts in the text, and the text's 32 / ln 2 *)
Definition L : R := ln 2 / 32.
Definition lh : R := IZR 381061692393 * b2 (-44).
Definition ll : R := IZR (-1707311890663821) * b2 (-98).
Definition cc : R := IZR 3248660424278399 * b2 (-46).
Lemma L_range : 2166 / 100000 <= L <= 21661 / 1000000.
Proof. exact ExpSums.L_range. Qed.
Lemma L_parts : Rabs (lh + ll - L) <= b2 (-106).
Proof. exact ExpSums.L_parts. Qed.
Lemma L_inverse : Rabs (cc * L - 1) <= b2 (-54).
Proof. exact ExpSums.L_inverse. Qed.
Lemma ll_small : Rabs ll <= b2 (-47).
Proof. unfold ll. ab. Qed.

(* the text's steps, written out *)
Lemma n_shape (x : R) :
  ex_n model_steps x = RN64 (RN64 (RN64 (x * cc) + IZR 3 * b2 51) - IZR 3 * b2 51).
Proof. reflexivity. Qed.
Lemma at_shape (x : R) : ex_at model_steps x = Z.to_nat (Ztrunc (RN64 (ex_n model_steps x + IZR 151 * b2 5))).
Proof. reflexivity. Qed.
Lemma r_shape (x : R) : ex_r model_steps x =
  RN64 (RN64 (x - RN64 (ex_n model_steps x * lh)) - RN64 (ex_n model_steps x * ll)).
Proof. reflexivity. Qed.

Lemma n_ok (x : R) : ex_dom x -> exists N : Z, ex_n model_steps x = IZR N /\ (-4801 <= N <= 4097)%Z /\
  Rabs (x - IZR N * L) <= 109 / 10000.
Proof.
  intros [_ [H1 H2]]. rewrite n_shape. unfold ex_low in H1. unfold ex_top in H2.
  assert (P : - (48001 / 10) <= x * cc <= 40961 / 10) by (unfold cc; pw; lra).
  assert (X : Rabs x <= 104) by ab.
  pose proof (rnd (x * cc) 13 (-41) ltac:(lia) eq_refl ltac:(ab)) as E.
  destruct (whole_ok (RN64 (x * cc)) ltac:(ab)) as (N & EN & D).
  exists N. split; [exact EN |]. split.
  - split; apply le_IZR; ab.
  - pose proof L_range as L1. pose proof L_inverse as L2.
    assert (A : Rabs (x * cc - IZR N) <= / 2 + b2 (-41)) by ab.
    assert (B : Rabs L <= 21661 / 1000000) by ab.
    pose proof (pb _ _ _ _ A B) as C1. pose proof (pb _ _ _ _ X L2) as C2. ab.
Qed.

Lemma at_ok (x : R) (N : Z) : ex_n model_steps x = IZR N -> (-4801 <= N <= 4097)%Z ->
  ex_at model_steps x = Z.to_nat (N + 4832).
Proof.
  intros E H. rewrite at_shape, E.
  replace (IZR N + IZR 151 * b2 5) with (IZR (N + 4832)) by (rewrite plus_IZR; pw; lra).
  rewrite same by (apply whole_fmt; lia). rewrite Ztrunc_IZR. reflexivity.
Qed.

Lemma r_ok (x : R) (N : Z) : ex_dom x -> ex_n model_steps x = IZR N -> (-4801 <= N <= 4097)%Z ->
  Rabs (x - IZR N * L) <= 109 / 10000 ->
  Rabs (ex_r model_steps x - (x - IZR N * L)) <= b2 (-60) + b2 (-88).
Proof.
  intros [F _] E HN HR. rewrite r_shape, E.
  assert (NR : Rabs (IZR N) <= 4801) by (rewrite <- abs_IZR; apply IZR_le; lia).
  pose proof L_range as L1. pose proof L_parts as L2. pose proof ll_small as L3.
  assert (E1 : IZR N * lh = IZR (N * 381061692393) * b2 (-44)) by (unfold lh; rewrite mult_IZR; ring).
  rewrite (same (IZR N * lh)) by (rewrite E1; apply fmt; lia).
  assert (Q1 := pb _ _ _ _ NR L2). assert (Q2 := pb _ _ _ _ NR L3).
  assert (S : Rabs (x - IZR N * lh) <= / 64) by ab.
  assert (G : format64 (x - IZR N * lh)).
  { destruct (Z.eq_dec N 0) as [-> | NZ].
    - replace (x - 0 * lh) with x by ring. apply f32_64. exact F.
    - assert (B : b2 (-7) <= Rabs x).
      { assert (T : 1 <= Rabs (IZR N)) by (rewrite <- abs_IZR; apply IZR_le; lia).
        assert (T' : L <= Rabs (IZR N * L)).
        { rewrite Rabs_mult, (Rabs_pos_eq L) by lra. rewrite <- (Rmult_1_l L) at 1. apply Rmult_le_compat_r; lra. }
        pose proof (Rabs_triang x (- (x - IZR N * L))) as T2. rewrite Rabs_Ropp in T2.
        replace (x + - (x - IZR N * L)) with (IZR N * L) in T2 by ring. pw. lra. }
      destruct (f32_steps x (-7) (-30) ltac:(lia) eq_refl F B) as (k & Ek).
      assert (E2 : x - IZR N * lh = IZR (k * 16384 - N * 381061692393) * b2 (-44)).
      { rewrite E1, Ek, minus_IZR, (mult_IZR k). pw. lra. }
      rewrite E2 in S |- *. apply fmt; [| lia]. apply lt_IZR. rewrite abs_IZR.
      apply Rle_lt_trans with 274877906944; [| apply IZR_lt; reflexivity]. ab. }
  rewrite (same _ G).
  pose proof (rnd (IZR N * ll) (-34) (-88) ltac:(lia) eq_refl ltac:(ab)) as E3.
  pose proof (rnd (x - IZR N * lh - RN64 (IZR N * ll)) (-6) (-60) ltac:(lia) eq_refl) as E4.
  assert (E5 : Rabs (RN64 (IZR N * ll) - IZR N * ll) <= b2 (-89)).
  { apply (rnd (IZR N * ll) (-35) (-89) ltac:(lia) eq_refl). unfold ll in *. clear - NR. ab. }
  clear E3. assert (S2 : Rabs (x - IZR N * lh - RN64 (IZR N * ll)) <= b2 (-6)).
  { assert (S3 : Rabs (x - IZR N * L - IZR N * (lh + ll - L)) <= 1091 / 100000) by ab. ab. }
  specialize (E4 S2). ab.
Qed.
