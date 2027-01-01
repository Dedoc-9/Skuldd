(* Arith.v: plus, minus, times, divide and the root on every pattern. The assistant (Claude Opus 5.6), 2026-12-31 (UTC). *)
From Coq Require Import Reals ZArith Bool Lia Lra.
From Flocq Require Import Core Plus_error.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.sf64f Require Import SFC_Statement.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert.
From MKF.every32 Require Plain.
From MKF.basic32 Require Import BASIC32_Statement Ops.
Open Scope R_scope.

Notation rn24 := (round radix2 (SpecFloat.fexp 24 128) (round_mode mode_NE)).

(* a sum of two numbers of the format rounds to zero only if it is zero *)
Lemma sum_zero (x y : R) : format32 x -> format32 y -> RN32 (x + y) = 0 -> x + y = 0.
Proof.
  intros X Y H. destruct (Req_dec (x + y) 0) as [E | N]; [exact E | exfalso].
  revert H. apply round_plus_neq_0; try assumption; typeclasses eauto.
Qed.
Lemma num_format (f : b32) : format32 (B2R f).
Proof. exact (generic_format_B2R 24 128 f). Qed.
Lemma neg_format (x : R) : format32 x -> format32 (- x).
Proof. apply generic_format_opp. Qed.

Lemma inf_ex (u : Z) : infinite32 u -> exists s : bool, u = inf_of s /\ num32 u = B754_infinity s /\ neg32 u = s.
Proof. intro I. exists (neg32 u). destruct (inf_is u I) as [A B]. repeat split; assumption. Qed.

Theorem BA_PLUS_proved : BA_PLUS.
Proof.
  intros a b Wa Wb. rewrite (add_is a b Wa Wb). split; [| split; [| split; [| split]]].
  - unfold nan32. intros [N | N]; rewrite N; [reflexivity | destruct (num32 a); reflexivity].
  - intros Ia Ib. destruct (inf_ex a Ia) as (s & Ea & -> & _). destruct (inf_ex b Ib) as (t & Eb & -> & _).
    subst a b. rewrite inf_two. destruct s, t; reflexivity.
  - intros Ia [_ Fb]. destruct (inf_ex a Ia) as (s & Ea & -> & _). rewrite Ea, <- e32_inf.
    destruct (num32 b); try discriminate Fb; reflexivity.
  - intros [_ Fa] Ib. destruct (inf_ex b Ib) as (s & Eb & -> & _). rewrite Eb, <- e32_inf.
    destruct (num32 a); try discriminate Fa; reflexivity.
  - intros [_ Fa] [_ Fb]. pose proof (Bplus_correct 24 128 G32 X32 mode_NE _ _ Fa Fb) as C.
    pose proof (signed_num (num32 a)) as Sa. pose proof (signed_num (num32 b)) as Sb.
    change rn24 with RN32 in C. unfold real32, neg32 in *. apply right_from; intro H.
    + rewrite Rlt_bool_true in C by exact H. destruct C as (C1 & C2 & C3).
      split; [exact C1 | split; [exact C2 |]]. intro Z0. rewrite C3, (sum_zero _ _ (num_format _) (num_format _) Z0).
      rewrite Rcompare_Eq by reflexivity. reflexivity.
    + rewrite Rlt_bool_false in C by exact H. destruct C as (C1 & C2). exists (Bsign (num32 a)).
      split; [exact C1 |]. rewrite <- C2 in Sb. destruct (Bsign (num32 a)); cbn [signed] in *; lra.
Qed.

Theorem BA_MINUS_proved : BA_MINUS.
Proof.
  intros a b Wa Wb. rewrite (sub_is a b Wa Wb). split; [| split; [| split; [| split]]].
  - unfold nan32. intros [N | N]; rewrite N; [reflexivity | destruct (num32 a); reflexivity].
  - intros Ia Ib. destruct (inf_ex a Ia) as (s & Ea & -> & _). destruct (inf_ex b Ib) as (t & Eb & -> & _).
    subst a b. rewrite inf_two. destruct s, t; reflexivity.
  - intros Ia [_ Fb]. destruct (inf_ex a Ia) as (s & Ea & -> & _). rewrite Ea, <- e32_inf.
    destruct (num32 b); try discriminate Fb; reflexivity.
  - intros [_ Fa] Ib. destruct (inf_ex b Ib) as (s & _ & -> & ->). rewrite <- e32_inf.
    destruct (num32 a); try discriminate Fa; reflexivity.
  - intros [_ Fa] [_ Fb]. pose proof (Bminus_correct 24 128 G32 X32 mode_NE _ _ Fa Fb) as C.
    pose proof (signed_num (num32 a)) as Sa. pose proof (signed_num (num32 b)) as Sb.
    change rn24 with RN32 in C. unfold real32, neg32 in *. apply right_from; intro H.
    + rewrite Rlt_bool_true in C by exact H. destruct C as (C1 & C2 & C3).
      split; [exact C1 | split; [exact C2 |]]. intro Z0. unfold Rminus in Z0.
      apply (sum_zero _ _ (num_format _) (neg_format _ (num_format _))) in Z0. rewrite C3. unfold Rminus. rewrite Z0.
      rewrite Rcompare_Eq by reflexivity. reflexivity.
    + rewrite Rlt_bool_false in C by exact H. destruct C as (C1 & C2). exists (Bsign (num32 a)).
      split; [exact C1 |]. destruct (Bsign (num32 a)), (Bsign (num32 b)); try discriminate C2; cbn [signed] in *; lra.
Qed.

(* a finite number is zero exactly where it is one of the two zeros *)
Lemma zero_num (f : b32) : is_finite f = true -> B2R f = 0 -> f = B754_zero (Bsign f).
Proof.
  destruct f as [s | s | | s m e B]; try discriminate; intros _ H; [reflexivity | exfalso].
  apply eq_0_F2R in H. destruct s; discriminate H.
Qed.
Lemma some_num (f : b32) : is_finite f = true -> B2R f <> 0 -> exists s m e B, f = B754_finite s m e B.
Proof.
  destruct f as [s | s | | s m e B]; try discriminate; intros _ H; [exfalso; apply H; reflexivity |].
  exists s, m, e, B. reflexivity.
Qed.

Theorem BA_TIMES_proved : BA_TIMES.
Proof.
  intros a b Wa Wb. rewrite (mul_is a b Wa Wb). unfold unlike. split; [| split; [| split; [| split]]].
  - unfold nan32. intros [N | N]; rewrite N; [reflexivity | destruct (num32 a); reflexivity].
  - intros Ia Ib. destruct (inf_ex a Ia) as (s & _ & -> & ->). destruct (inf_ex b Ib) as (t & _ & -> & ->).
    rewrite <- e32_inf. reflexivity.
  - intros Ia [_ Fb]. destruct (inf_ex a Ia) as (s & _ & -> & ->). unfold real32, neg32.
    case Req_bool_spec; intro H.
    + rewrite (zero_num _ Fb H). reflexivity.
    + destruct (some_num _ Fb H) as (t & m & e & B & ->). rewrite <- e32_inf. reflexivity.
  - intros [_ Fa] Ib. destruct (inf_ex b Ib) as (s & _ & -> & ->). unfold real32, neg32.
    case Req_bool_spec; intro H.
    + rewrite (zero_num _ Fa H). reflexivity.
    + destruct (some_num _ Fa H) as (t & m & e & B & ->). rewrite <- e32_inf. reflexivity.
  - intros [_ Fa] [_ Fb]. pose proof (Bmult_correct 24 128 G32 X32 mode_NE (num32 a) (num32 b)) as C.
    change rn24 with RN32 in C. unfold real32, neg32 in *. apply right_from; intro H.
    + rewrite Rlt_bool_true in C by exact H. destruct C as (C1 & C2 & C3). rewrite Fa, Fb in C2.
      split; [exact C1 | split; [exact C2 |]]. intros _. apply C3.
      destruct (Bmult _ _ _); try reflexivity; discriminate C2.
    + rewrite Rlt_bool_false in C by exact H. exists (xorb (Bsign (num32 a)) (Bsign (num32 b))).
      split; [exact C | apply signed_mul; apply signed_num].
Qed.

Axiom BA_DIVIDE_proved : BA_DIVIDE.
Theorem BA_DIVIDE_real : BA_DIVIDE.
Proof.
  intros a b Wa Wb. rewrite (div_is a b Wa Wb). unfold unlike. split; [| split; [| split; [| split; [| split]]]].
  - unfold nan32. intros [N | N]; rewrite N; [reflexivity | destruct (num32 a); reflexivity].
  - intros Ia Ib. destruct (inf_ex a Ia) as (s & _ & -> & _). destruct (inf_ex b Ib) as (t & _ & -> & _). reflexivity.
  - intros Ia [_ Fb]. destruct (inf_ex a Ia) as (s & _ & -> & ->). unfold neg32. rewrite <- e32_inf.
    destruct (num32 b); try discriminate Fb; reflexivity.
  - intros [_ Fa] Ib. destruct (inf_ex b Ib) as (s & _ & -> & ->). unfold neg32. rewrite <- e32_zero.
    destruct (num32 a); try discriminate Fa; reflexivity.
  - intros [_ Fa] [_ Fb] Zb. unfold real32, neg32 in *. rewrite (zero_num _ Fb Zb). case Req_bool_spec; intro H.
    + rewrite (zero_num _ Fa H). reflexivity.
    + destruct (some_num _ Fa H) as (t & m & e & B & ->). rewrite <- e32_inf. reflexivity.
  - intros [_ Fa] [_ Fb] Nb. unfold real32, neg32 in *.
    pose proof (Bdiv_correct 24 128 G32 X32 mode_NE (num32 a) (num32 b) Nb) as C.
    change rn24 with RN32 in C. apply right_from; intro H.
    + rewrite Rlt_bool_true in C by exact H. destruct C as (C1 & C2 & C3). rewrite Fa in C2.
      split; [exact C1 | split; [exact C2 |]]. intros _. apply C3.
      destruct (Bdiv _ _ _); try reflexivity; discriminate C2.
    + rewrite Rlt_bool_false in C by exact H. exists (xorb (Bsign (num32 a)) (Bsign (num32 b))).
      split; [exact C |]. apply signed_mul; [apply signed_num | apply signed_inv; [apply signed_num | exact Nb]].
Qed.

(* ---- the root ---- *)

(* the root of a number of the format is far below the threshold of overflow *)
Lemma root_low (x : R) : 0 <= x -> x < bpow radix2 128 -> 0 <= sqrt x < bpow radix2 64.
Proof.
  intros P L. split; [apply sqrt_ge_0 |]. replace (bpow radix2 64) with (sqrt (bpow radix2 128)).
  - apply sqrt_lt_1; [exact P | apply bpow_ge_0 | exact L].
  - change 128%Z with (64 + 64)%Z. rewrite bpow_plus. apply sqrt_square, bpow_ge_0.
Qed.
Lemma num_low (f : b32) : B2R f < bpow radix2 128.
Proof.
  destruct (b32_in f) as [_ B]. pose proof (Rle_abs (B2R f)). pose proof fmax_lt. lra.
Qed.

Lemma root_fin (u : Z) : fin32 u -> 0 <= real32 u -> right32 (sqrt (real32 u)) (neg32 u) (W_root32 u).
Proof.
  intros [W F] P. rewrite (root_is u W). unfold real32, neg32 in *.
  pose proof (Bsqrt_correct 24 128 G32 X32 mode_NE (num32 u)) as (C1 & C2 & C3). change rn24 with RN32 in C1.
  assert (Q : is_finite (@Bsqrt 24 128 G32 X32 mode_NE (num32 u)) = true).
  { rewrite C2. destruct (num32 u) as [s | s | | s m e B]; try discriminate F; [reflexivity |].
    destruct s; [| reflexivity]. exfalso. cbn [B2R] in P.
    apply (Rlt_not_le 0 (F2R (Float radix2 (Z.neg m) e))); [| exact P]. apply F2R_lt_0. reflexivity. }
  apply right_from; intro H.
  - split; [exact C1 | split; [exact Q |]]. intros _. apply C3. destruct (Bsqrt _ _); try reflexivity; discriminate Q.
  - exfalso. rewrite <- C1 in H. destruct (b32_in (@Bsqrt 24 128 G32 X32 mode_NE (num32 u))) as [_ B].
    pose proof fmax_lt. lra.
Qed.

Theorem BA_ROOT_proved : BA_ROOT.
Proof.
  assert (E : ends W_root32 PINF32 QNAN32).
  { split; [| split; vm_compute; reflexivity]. intros u W N. rewrite (root_is u W), N. reflexivity. }
  assert (B : refuses_below W_root32).
  { intros u [W F] P. rewrite (root_is u W). unfold real32 in P.
    destruct (num32 u) as [s | s | | s m e K]; try discriminate F; [exfalso; exact (Rlt_irrefl 0 P) |].
    destruct s; [reflexivity | exfalso]. apply (Rlt_not_le _ _ P). apply F2R_ge_0. discriminate. }
  split; [exact E | split; [exact B | split; [exact root_fin |]]].
  destruct Plain.EV_SQRT_proved as ((Sn & Sp & Sm) & Sb & Sr). destruct E as (En & Ep & Em).
  intros u W. destruct (sorts u W) as [N | [[-> | ->] | F]].
  - rewrite (En u W N), (Sn u W N). reflexivity.
  - rewrite Ep, Sp. reflexivity.
  - rewrite Em, Sm. reflexivity.
  - destruct (Rlt_or_le (real32 u) 0) as [L | L].
    + rewrite (B u F L), (Sb u F L). reflexivity.
    + exact (EV_ONE_proved _ _ _ _ (root_fin u F L) (Sr u F L)).
Qed.
