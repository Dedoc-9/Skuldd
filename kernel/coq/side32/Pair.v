(* Pair.v: a sum a + b of two 64-bit numbers held against the 32-bit answer q (pair_ok): the side says how q lies to
   a + b. The rounded sum less the answer is exact, for the answer that rounds a + b once (rest_ok) and for one that
   rounds the rounded sum (rest_one). Where the true value r is farther from q than a + b can be from r, the side of
   a + b is the side of r (apart_told). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement.
From MKF.raise32 Require Import Steps RAISE32_Statement Round64 OneRound LogGoals.
From MKF.raise32 Require Link.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert Raised.
From MKF.every32 Require Same.
From MKF.side32 Require Import SD_Model SIDE32_Statement Near.
Open Scope R_scope.

Lemma pair_ok (p : Z * Z) (a b : R) (q : Z) : num (fst p) a 400 -> num (snd p) b 400 -> format64 a -> format64 b ->
  Rabs b <= Rabs a -> fin32 q -> format64 (RN64 (a + b) - real32 q) -> told (real32 q) (a + b) (pair_side p q).
Proof.
  destruct p as [i j]. cbn [fst snd]. intros A B Fa Fb H F G. unfold pair_side. cbv zeta.
  pose proof (n_add _ _ _ _ _ _ A B eq_refl) as S. pose proof (n_sub _ _ _ _ _ _ A S eq_refl) as D.
  pose proof (n_add _ _ _ _ _ _ D B eq_refl) as E. rewrite (lost a b Fa Fb H) in E.
  pose proof (n_sub _ _ _ _ _ _ S (n_in q F) eq_refl) as M. rewrite (same _ G) in M.
  destruct (against_ok _ _ _ _ _ _ (n_neg _ _ _ E) M) as [[-> K] | [[-> K] | [-> K]]];
    [left | right; left | right; right]; (split; [reflexivity | lra]).
Qed.

(* the rounded sum less the answer is exact *)
Lemma rest_ok (a b : R) : pair64 a b -> format64 (RN64 (a + b) - RN32 (a + b)).
Proof.
  intros (Fa & Fb & H & S). destruct (steps a b Fa Fb H S) as (_ & E1 & _ & E3). cbv zeta in E1, E3.
  assert (G : format64 (RN64 (a + b) - RN32 (RN64 (a + b)))).
  { rewrite <- E1. apply generic_format_round; [exact v64 | apply valid_rnd_N]. }
  rewrite <- E3. set (y := RN64 (a + b)) in *. set (f := RN32 y) in *.
  assert (G' : format64 (y - (2 * y - f))).
  { replace (y - (2 * y - f)) with (- (y - f)) by ring. apply generic_format_opp. exact G. }
  destruct (Rlt_dec 0 _); [| exact G]. destruct (Rle_dec _ _); [| exact G]. destruct (Rle_dec _ _); [exact G' | exact G].
Qed.
Lemma rest_one (y : R) : format64 y -> format64 (y - RN32 y).
Proof.
  intro F. pose proof (rest_ok y 0) as H. rewrite Rplus_0_r, (same y F) in H. apply H.
  split; [exact F | split; [apply generic_format_0 | split; [rewrite Rabs_R0; apply Rabs_pos | left; reflexivity]]].
Qed.

(* ---- from the sum to the true value ---- *)

Lemma apart_told (q m r e : R) (s : Z) : told q m s -> Rabs (m - r) <= e * Rabs r -> e * Rabs r < Rabs (q - r) ->
  told q r s.
Proof.
  intros T B A. apply Rabs_le_inv in B. destruct (Rle_or_lt r q) as [L | L].
  - rewrite (Rabs_pos_eq (q - r)) in A by lra. destruct T as [[-> T] | [[-> T] | [-> T]]]; [exfalso; lra | | exfalso; lra].
    right. left. split; [reflexivity | lra].
  - rewrite (Rabs_left (q - r)) in A by lra. destruct T as [[-> T] | [[-> T] | [-> T]]]; [| exfalso; lra | exfalso; lra].
    left. split; [reflexivity | exact L].
Qed.

(* a bound by a part of the sum is a bound by a slightly larger part of the true value (Final.v, clear_near) *)
Lemma near_true (d e s v : R) : 0 <= d <= / 2 -> d * (1 + 2 * d) <= e -> Rabs (s - v) <= d * Rabs s ->
  Rabs (s - v) <= e * Rabs v.
Proof.
  intros [D0 D2] De B. pose proof (Rabs_pos s) as S0. pose proof (Rabs_pos v) as V0.
  assert (S : Rabs s <= (1 + 2 * d) * Rabs v).
  { pose proof (Rabs_triang (s - v) v) as T. replace (s - v + v) with s in T by ring.
    assert (H : (1 - d) * Rabs s <= Rabs v) by lra.
    apply Rle_trans with ((1 + 2 * d) * ((1 - d) * Rabs s)); [| apply Rmult_le_compat_l; lra].
    replace ((1 + 2 * d) * ((1 - d) * Rabs s)) with (Rabs s + d * (1 - 2 * d) * Rabs s) by ring.
    pose proof (Rmult_le_pos _ _ (Rmult_le_pos d (1 - 2 * d) D0 ltac:(lra)) S0). lra. }
  apply Rle_trans with (1 := B). apply Rle_trans with (d * ((1 + 2 * d) * Rabs v)); [apply Rmult_le_compat_l; assumption |].
  rewrite <- Rmult_assoc. apply Rmult_le_compat_r; assumption.
Qed.

(* ---- the number of the answer, by the formula on real numbers ---- *)

Lemma core_value (dom : R -> Prop) (G : forall T : Type, STEPS T -> T -> T) (g : R -> R) (u : Z) :
  Same.same_on dom G -> Link.carried dom (G b64 ieee_steps) g -> lands dom (G b64 ieee_steps) -> fin32 u ->
  dom (real32 u) -> real32 (path1 (G Z whole_steps) u) = g (real32 u).
Proof.
  intros S C L F D. rewrite (core_is dom G u S F D). destruct F as [W F]. destruct (up_ok u F) as (U1 & U2 & _).
  rewrite <- U2 in D. destruct (C _ U1 D) as [C1 C2]. destruct (down_ok _ C1 (L _ U1 D)) as (_ & V & _).
  rewrite V, C2, U2. reflexivity.
Qed.

(* ---- one of the two numbers beside a true value that is not tiny is not zero ---- *)

Lemma faith_zero (r v : R) : faithful32 r v -> b2 (-149) <= Rabs r -> v <> 0.
Proof.
  intros H L Z0. assert (G : format32 (b2 (-149))) by (apply generic_format_bpow; vm_compute; discriminate).
  pose proof (bpow_gt_0 radix2 (-149)) as P. destruct (round_DN_pt radix2 fexp32 r) as (_ & D1 & D2).
  destruct (round_UP_pt radix2 fexp32 r) as (_ & U1 & U2). destruct (Rle_or_lt 0 r) as [S | S].
  - rewrite Rabs_pos_eq in L by exact S. pose proof (D2 _ G L). destruct H as [H | H]; lra.
  - rewrite Rabs_left in L by exact S. pose proof (U2 _ (generic_format_opp _ _ _ G) ltac:(lra)). destruct H as [H | H]; lra.
Qed.

(* the answer beside the true value, from the pair whose sum it rounds *)
Theorem pair_sided (p : Z * Z) (a b r e : R) (q : Z) : num (fst p) a 400 -> num (snd p) b 400 -> format64 a ->
  format64 b -> Rabs b <= Rabs a -> format64 (RN64 (a + b) - real32 q) -> beside32 r q ->
  Rabs (a + b - r) <= e * Rabs r -> e * Rabs r < Rabs (real32 q - r) -> - FMAX32 <= r ->
  (real32 q = 0 -> neg32 q = false /\ 0 <= r) -> sided r (q, pair_side p q).
Proof.
  intros A B Fa Fb H G (F & Fr & _) Er Ap Lo Z0. apply sided_from; [exact F | exact Fr | | exact Lo | intros Q _; exact (Z0 Q)].
  exact (apart_told _ _ _ _ _ (pair_ok p a b q A B Fa Fb H F G) Er Ap).
Qed.
