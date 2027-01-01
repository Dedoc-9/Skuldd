(* Rest.v: the answer together with the rest, on patterns, with overflow. The assistant (Claude Opus 5.6), 2026-12-31 (UTC). *)
From Coq Require Import Reals ZArith Bool Lia Lra Psatz.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert.
From MKF.basic32 Require Import BASIC32_Statement Ops Arith.
From MKF.basic32 Require Cores.
Open Scope R_scope.

(* a right and finite answer is the rounded true value, and the true value lies below the threshold *)
Lemma answer (r : R) (s : bool) (q : Z) : right32 r s q -> fin32 q -> real32 q = RN32 r /\ Rabs r < OVF32.
Proof.
  intros (_ & A & B) [_ F]. destruct (Rlt_or_le (Rabs r) OVF32) as [L | L].
  - exact (conj (proj1 (proj2 (A L))) L).
  - exfalso. rewrite (B L) in F. discriminate F.
Qed.

Lemma make_rest (r g : R) : format32 (r - g) -> Rabs (r - g) < bpow radix2 128 -> rest32 r g.
Proof. intros F L. destruct (pattern_of (r - g) F L) as (t & T & V). exists t. split; [exact T | rewrite V; ring]. Qed.

Lemma low (u : Z) : Rabs (real32 u) < bpow radix2 128.
Proof. destruct (real_in u) as [_ B]. exact (Rle_lt_trans _ _ _ B fmax_lt). Qed.
Lemma fmt (u : Z) : format32 (real32 u).
Proof. exact (proj1 (real_in u)). Qed.
Lemma fmax_ovf : FMAX32 < OVF32.
Proof.
  rewrite <- fmax_is. unfold OVF32. pose proof (bpow_lt radix2 103 104 eq_refl). change (128 - 24)%Z with 104%Z. lra.
Qed.
Lemma ovf_low : OVF32 < bpow radix2 128.
Proof. unfold OVF32. pose proof (bpow_gt_0 radix2 103). lra. Qed.

Theorem pair_plus (a b : Z) : fin32 a -> fin32 b -> fin32 (W_add32 a b) ->
  rest32 (real32 a + real32 b) (real32 (W_add32 a b)).
Proof.
  intros Fa Fb F. destruct (BA_PLUS_proved a b (proj1 Fa) (proj1 Fb)) as (_ & _ & _ & _ & R).
  destruct (answer _ _ _ (R Fa Fb) F) as [V _]. rewrite V. apply make_rest.
  - exact (Cores.plus_pair _ _ (fmt a) (fmt b)).
  - apply Rle_lt_trans with (1 := Cores.closer (real32 a + real32 b) (real32 a) (fmt a)).
    replace (real32 a + real32 b - real32 a) with (real32 b) by ring. apply low.
Qed.
Theorem pair_minus (a b : Z) : fin32 a -> fin32 b -> fin32 (W_sub32 a b) ->
  rest32 (real32 a - real32 b) (real32 (W_sub32 a b)).
Proof.
  intros Fa Fb F. destruct (BA_MINUS_proved a b (proj1 Fa) (proj1 Fb)) as (_ & _ & _ & _ & R).
  destruct (answer _ _ _ (R Fa Fb) F) as [V _]. rewrite V. apply make_rest.
  - exact (Cores.minus_pair _ _ (fmt a) (fmt b)).
  - apply Rle_lt_trans with (1 := Cores.closer (real32 a - real32 b) (real32 a) (fmt a)).
    replace (real32 a - real32 b - real32 a) with (- real32 b) by ring. rewrite Rabs_Ropp. apply low.
Qed.
Theorem pair_times (a b : Z) : fin32 a -> fin32 b -> fin32 (W_mul32 a b) -> low_free (real32 a * real32 b) ->
  rest32 (real32 a * real32 b) (real32 (W_mul32 a b)).
Proof.
  intros Fa Fb F S. destruct (BA_TIMES_proved a b (proj1 Fa) (proj1 Fb)) as (_ & _ & _ & _ & R).
  destruct (answer _ _ _ (R Fa Fb) F) as [V L]. rewrite V. apply make_rest.
  - exact (Cores.times_pair _ _ (fmt a) (fmt b) S).
  - apply Rle_lt_trans with (1 := Cores.closer (real32 a * real32 b) 0 zero32). rewrite Rminus_0_r.
    exact (Rlt_trans _ _ _ L ovf_low).
Qed.
Theorem pair_divide (a b : Z) : fin32 a -> fin32 b -> real32 b <> 0 -> fin32 (W_div32 a b) -> low_free (real32 a) ->
  rest32 (real32 a) (real32 (W_div32 a b) * real32 b).
Proof.
  intros Fa Fb N F S. destruct (BA_DIVIDE_proved a b (proj1 Fa) (proj1 Fb)) as (_ & _ & _ & _ & _ & R).
  destruct (answer _ _ _ (R Fa Fb N) F) as [V _]. rewrite V. apply make_rest.
  - exact (Cores.divide_pair _ _ (fmt a) (fmt b) N S).
  - set (x := real32 a) in *. set (y := real32 b) in *.
    replace (x - RN32 (x / y) * y) with ((x / y - RN32 (x / y)) * y) by (field; exact N). rewrite Rabs_mult.
    apply Rle_lt_trans with (2 := low a). fold x. apply Rle_trans with (Rabs (x / y) * Rabs y).
    + apply Rmult_le_compat_r; [apply Rabs_pos |].
      pose proof (Cores.closer (x / y) 0 zero32) as C. rewrite Rminus_0_r in C. exact C.
    + rewrite <- Rabs_mult. right. f_equal. field. exact N.
Qed.
Theorem pair_root (a : Z) : fin32 a -> 0 <= real32 a -> low_free (real32 a) ->
  rest32 (real32 a) (real32 (W_root32 a) * real32 (W_root32 a)).
Proof.
  intros Fa P S. pose proof (root_fin a Fa P) as R. pose proof (low a) as La. rewrite (Rabs_pos_eq _ P) in La.
  destruct (root_low _ P La) as [S0 S1]. assert (F : fin32 (W_root32 a)).
  { destruct R as (W & A & _). split; [exact W |]. apply A. rewrite (Rabs_pos_eq _ S0). apply Rlt_trans with (1 := S1).
    apply Rlt_trans with (bpow radix2 127); [apply bpow_lt; reflexivity |].
    exact (Rle_lt_trans _ _ _ fmax_ge fmax_ovf). }
  destruct (answer _ _ _ R F) as [V _]. rewrite V. set (x := real32 a) in *.
  assert (S' : x = 0 \/ bpow radix2 (-102) <= x).
  { destruct S as [S | S]; [left; exact S | right; rewrite (Rabs_pos_eq _ P) in S; exact S]. }
  apply make_rest; [exact (Cores.root_pair x (fmt a) S') |].
  assert (Q0 : 0 <= RN32 (sqrt x)) by (rewrite <- (rn_same 0 zero32); apply rn_le; exact S0).
  assert (Q1 : RN32 (sqrt x) <= bpow radix2 64).
  { rewrite <- (rn_same (bpow radix2 64)); [apply rn_le; lra |]. apply generic_format_bpow. discriminate. }
  assert (E : bpow radix2 128 = bpow radix2 64 * bpow radix2 64) by (rewrite <- bpow_plus; reflexivity).
  destruct (Req_dec x 0) as [Z0 | N].
  - rewrite Z0, sqrt_0, (rn_same 0 zero32), Rmult_0_l, Rminus_0_r, Rabs_R0. apply bpow_gt_0.
  - apply Rabs_lt. assert (T : RN32 (sqrt x) * RN32 (sqrt x) <= bpow radix2 64 * bpow radix2 64)
      by (apply Rmult_le_compat; assumption). pose proof (Rmult_le_pos _ _ Q0 Q0). lra.
Qed.

Theorem BA_PAIR_proved : BA_PAIR.
Proof. exact (conj pair_plus (conj pair_minus (conj pair_times (conj pair_divide pair_root)))). Qed.
