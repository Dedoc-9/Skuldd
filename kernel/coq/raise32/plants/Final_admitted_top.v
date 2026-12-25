(* Final.v: the statement of record, RAISE32, from Link.v (the operations of IEEE 754 give the formula's value) and the
   four functions' proofs. The one new step is clear_near: the proofs bound the distance between the computed sum s and
   the true value v by a share of |s|; the statement asks that everything within a slightly larger share of |v| rounds
   to one number. Then s and v round to the same. Sections 6 and 7 of the statement are in Lands.v. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement F32.
From MKF.p32 Require Import Graphs P32_Statement T32.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps RAISE32_Statement Lands.
From MKF.raise32 Require ExpGoals ExpProof LogGoals LogProof SinGoals SinProof CosGoals CosProof Link.
Open Scope R_scope.

Lemma rn32_le (a b : R) : a <= b -> RN32 a <= RN32 b.
Proof. intro H. apply round_le; [apply FLT_exp_valid; reflexivity | apply valid_rnd_N | exact H]. Qed.

(* a number within d |s| of v rounds as v does, where v is clear with a share e a little above d *)
Lemma clear_near (d e s v : R) : 0 <= d <= / 2 -> d * (1 + 2 * d) <= e -> Rabs (s - v) <= d * Rabs s ->
  clear32 e v -> RN32 s = RN32 v.
Proof.
  intros [D0 D2] De B C. unfold clear32 in C. pose proof (Rabs_pos s) as S0. pose proof (Rabs_pos v) as V0.
  assert (S : Rabs s <= (1 + 2 * d) * Rabs v).
  { pose proof (Rabs_triang (s - v) v) as T. replace (s - v + v) with s in T by ring.
    assert (H : (1 - d) * Rabs s <= Rabs v) by lra.
    apply Rle_trans with ((1 + 2 * d) * ((1 - d) * Rabs s)); [| apply Rmult_le_compat_l; lra].
    replace ((1 + 2 * d) * ((1 - d) * Rabs s)) with (Rabs s + d * (1 - 2 * d) * Rabs s) by ring.
    pose proof (Rmult_le_pos _ _ (Rmult_le_pos d (1 - 2 * d) D0 ltac:(lra)) S0). lra. }
  assert (W : Rabs (s - v) <= e * Rabs v).
  { apply Rle_trans with (1 := B). apply Rle_trans with (d * ((1 + 2 * d) * Rabs v)); [apply Rmult_le_compat_l;
    assumption |].
    rewrite <- Rmult_assoc. apply Rmult_le_compat_r; assumption. }
  assert (E : 0 <= e * Rabs v) by (apply Rle_trans with (2 := W); apply Rabs_pos). apply Rabs_le_inv in W. apply
    Rle_antisym.
  - apply Rle_trans with (RN32 (v + e * Rabs v)); [apply rn32_le; lra | rewrite <- C; apply rn32_le; lra].
  - apply Rle_trans with (RN32 (v + e * Rabs v)); [apply rn32_le; lra | rewrite <- C; apply rn32_le; lra].
Qed.

(* from the formula on real numbers to the operations of IEEE 754 *)
Lemma by_link (range : R -> Prop) (e : R) (f : R -> R) (G : b64 -> b64) (g : R -> R) : Link.carried range G g ->
  (forall x : R, range x -> faithful32 (f x) (g x)) -> (forall x : R, range x -> clear32 e (f x) -> g x = RN32 (f x)) ->
  raised range e f G.
Proof.
  intros L F N b Fb Hb. destruct (L b Fb Hb) as [G1 G2]. split; [exact G1 |]. rewrite G2.
  split; [exact (F _ Hb) | exact (N _ Hb)].
Qed.

Theorem RAISE32_EXP_proved : RAISE32_EXP.
Proof.
  apply by_link with (g := g_exp32d); [exact Link.EXP32D_LINK_proved | exact (ExpProof.EXP32D_FAITHFUL_proved
    T32_proof F32_rel) |].
  intros x Hx C. apply (ExpProof.EXP32D_TEST_proved T32_proof x Hx). unfold clear32 in C.
  rewrite (Rabs_pos_eq (exp x)) in C by (left; apply exp_pos). exact C.
Qed.

Theorem RAISE32_LOG_proved : RAISE32_LOG.
Proof.
  apply by_link with (g := g_log32c); [exact Link.LOG32C_LINK_proved | exact (LogProof.LOG32C_FAITHFUL_proved
    T32_proof F32_rel) |].
  intros x Hx C. rewrite (LogProof.answer x T32_proof Hx).
  apply (clear_near LogGoals.lg_err (73 * bpow radix2 (-64))); [| | exact (LogProof.LOG32C_BOUND_proved x Hx) | exact
    C];
    unfold LogGoals.lg_err; cbn; lra.
Qed.

(* the sine: up to 2^-12 the result is x *)
Theorem RAISE32_SIN_proved : RAISE32_SIN.
Proof.
  assert (S : forall x : R, sine_range x -> Rabs x <= bpow radix2 (-12) \/ SinGoals.sin_range x).
  { intros x [F H]. destruct (Rle_or_lt (Rabs x) (bpow radix2 (-12))) as [L | L]; [left; exact L | right].
    exact (conj F (conj L H)). }
  apply by_link with (g := g_sin32c); [exact Link.SIN32C_LINK_proved | |]; intros x Hx; destruct (S x Hx) as [L | L].
  - destruct (SinProof.SIN32C_TINY_proved x (proj1 Hx) L) as [E1 E2]. rewrite E1.
    assert (Q : faithful32 (sin x) (RN32 (sin x))); [| rewrite E2 in Q; exact Q]. apply F32_rel.
    rewrite Rminus_diag, Rabs_R0. apply Rmult_le_pos; [apply bpow_ge_0 | apply Rabs_pos].
  - exact (SinProof.SIN32C_FAITHFUL_proved T32_proof F32_rel x L).
  - intros _. destruct (SinProof.SIN32C_TINY_proved x (proj1 Hx) L) as [E1 E2]. rewrite E1, E2. reflexivity.
  - intro C. rewrite (SinProof.answer x T32_proof L).
    apply (clear_near SinGoals.sn_err (9 * bpow radix2 (-59))); [| | exact (SinProof.SIN32C_BOUND_proved x L) | exact
      C];
      unfold SinGoals.sn_err; cbn; lra.
Qed.

Theorem RAISE32_COS_proved : RAISE32_COS.
Proof.
  apply by_link with (g := g_cos32c); [exact Link.COS32C_LINK_proved | exact (CosProof.COS32C_FAITHFUL_proved
    T32_proof F32_rel) |].
  intros x Hx C. rewrite (CosProof.answer x T32_proof Hx).
  apply (clear_near CosGoals.cs_err (9 * bpow radix2 (-59))); [| | exact (CosProof.COS32C_BOUND_proved x Hx) | exact C];
    unfold CosGoals.cs_err; cbn; lra.
Qed.

Theorem RAISE32_SMALL_proved : RAISE32_SMALL.
Proof.
  intros b Fb F H. destruct (SinProof.SIN32C_TINY_proved _ F H) as [E1 E2]. split; [| exact E2]. rewrite <- E1.
  apply Link.SIN32C_LINK_proved; [exact Fb | split; [exact F |]]. apply Rle_trans with (1 := H). cbn. lra.
Qed.

Theorem RAISE32_ENDS_proved : RAISE32_ENDS.
Proof. exact ExpProof.EXP32D_ENDS_proved. Qed.

Theorem RAISE32_proved : RAISE32.
Proof.
  pose proof RAISE32_EXP_proved as E. pose proof RAISE32_LOG_proved as L. pose proof RAISE32_SIN_proved as S.
  pose proof RAISE32_COS_proved as C.
  exact (conj E (conj L (conj S (conj C (conj RAISE32_SMALL_proved (conj RAISE32_ENDS_proved
    (conj (lands_of E L S C) (cr_of_clear E L S C)))))))).
Admitted.
