(* PC_W32_Words.v: the proof of the contract's Words_Statement over the contract's version 2 (ruling PF-1 (a)):
   every value of a run whose obligations hold is a word. Version 1's proof (words/src/PC_W32_Words.v, entry 78)
   with one change: run and obligations unfold by their equations (PC_W32_Unfold.v), not by cbn. By induction
   over the instruction list, a case for each of the 15 instructions. Scoping is not needed: `get` gives 0 outside
   the list, and 0 is a word. Written by the assistant (Opus 5.5) on 2026-12-09. Scratch. *)
From Coq Require Import ZArith List Lia.
From MKF.mulhi128 Require Import PC_W32_Contract PC_W32_Unfold.
Import ListNotations.
Open Scope Z_scope.

Lemma W_val : W = 4294967296.
Proof. reflexivity. Qed.

Lemma get_word : forall env i, Forall is_word env -> is_word (get env i).
Proof.
  unfold get. induction env as [|x env IH]; intros i H.
  - destruct i; unfold is_word; rewrite W_val; simpl; lia.
  - inversion H as [|y l Hx Hl]; subst. destruct i as [|i]; simpl; [exact Hx | apply IH; exact Hl].
Qed.

Lemma word_mod : forall x, is_word (x mod W).
Proof. intro x. unfold is_word. apply Z.mod_pos_bound. rewrite W_val. lia. Qed.

Lemma word_log2_lt : forall x, is_word x -> Z.log2 x < 32.
Proof.
  intros x [H0 H1]. destruct (Z.eq_dec x 0) as [->|Hx].
  - simpl. lia.
  - apply (proj1 (Z.log2_lt_pow2 x 32 ltac:(lia))). exact H1.
Qed.

Lemma log2_word : forall x, 0 <= x -> Z.log2 x < 32 -> is_word x.
Proof.
  intros x H0 Hl. unfold is_word. split; [exact H0|].
  destruct (Z.eq_dec x 0) as [->|Hx]; [rewrite W_val; lia|].
  destruct (Z.log2_spec x ltac:(lia)) as [_ Hs].
  eapply Z.lt_le_trans; [exact Hs|]. unfold W. apply Z.pow_le_mono_r; lia.
Qed.

Lemma word_land : forall a b, is_word a -> is_word b -> is_word (Z.land a b).
Proof.
  intros a b Ha Hb. pose proof (word_log2_lt a Ha) as La. pose proof (word_log2_lt b Hb) as Lb.
  destruct Ha as [Ha0 _], Hb as [Hb0 _]. apply log2_word.
  - apply Z.land_nonneg. left. exact Ha0.
  - pose proof (Z.log2_land a b Ha0 Hb0). lia.
Qed.

Lemma word_lor : forall a b, is_word a -> is_word b -> is_word (Z.lor a b).
Proof.
  intros a b Ha Hb. pose proof (word_log2_lt a Ha) as La. pose proof (word_log2_lt b Hb) as Lb.
  destruct Ha as [Ha0 _], Hb as [Hb0 _]. apply log2_word.
  - apply Z.lor_nonneg. split; assumption.
  - rewrite (Z.log2_lor a b Ha0 Hb0). lia.
Qed.

Lemma word_lxor : forall a b, is_word a -> is_word b -> is_word (Z.lxor a b).
Proof.
  intros a b Ha Hb. pose proof (word_log2_lt a Ha) as La. pose proof (word_log2_lt b Hb) as Lb.
  destruct Ha as [Ha0 _], Hb as [Hb0 _]. apply log2_word.
  - apply Z.lxor_nonneg. split; intros; assumption.
  - pose proof (Z.log2_lxor a b Ha0 Hb0). lia.
Qed.

Lemma eval_op_word : forall env o, Forall is_word env -> op_ok env o -> is_word (eval_op env o).
Proof.
  intros env o He Hok.
  assert (G : forall i, is_word (get env i)) by (intro i; apply get_word; exact He).
  pose proof W_val as HW.
  destruct o as [c|a b|a b|a b|a b|a k|a k|a b|a b|a b|a|a b|m a b|a|a]; cbn [eval_op op_ok] in *.
  - exact Hok.
  - apply word_mod.
  - apply word_mod.
  - apply word_mod.
  - destruct Hok as [Ha Hb]. destruct (G a) as [Ga _]. destruct (G b) as [Gb _].
    change (2 ^ 16) with 65536 in Ha, Hb. unfold is_word. split.
    + apply Z.mul_nonneg_nonneg; assumption.
    + rewrite HW. apply Z.lt_le_trans with (65536 * 65536); [apply Z.mul_lt_mono_nonneg; lia | lia].
  - apply word_mod.
  - destruct (G a) as [G0 G1].
    assert (Hd : 0 < 2 ^ amt_val k) by (apply Z.pow_pos_nonneg; [lia | unfold amt_val; lia]).
    unfold is_word. split.
    + apply Z.div_pos; lia.
    + apply Z.le_lt_trans with (get env a); [|exact G1].
      apply Z.div_le_upper_bound; [exact Hd | nia].
  - apply word_land; apply G.
  - apply word_lor; apply G.
  - apply word_lxor; apply G.
  - destruct (G a) as [G0 G1]. unfold is_word, MASK. lia.
  - destruct (get env a <? get env b); unfold is_word, MASK; lia.
  - destruct (G m) as [G0 G1]. apply word_lor; apply word_land; try apply G. unfold is_word, MASK. lia.
  - destruct (Z.mod_pos_bound (get env a) (2 ^ 16) ltac:(reflexivity)) as [M0 M1].
    set (t := get env a mod 2 ^ 16) in *. change (2 ^ 16) with 65536 in M1. unfold is_word. lia.
  - apply G.
Qed.

Lemma run_words : forall b env, Forall is_word env -> obligations env b -> Forall is_word (run env b).
Proof.
  induction b as [|o r IH]; intros env He Ho;
    rewrite ?run_nil, ?run_cons, ?obligations_nil, ?obligations_cons in *.
  - exact He.
  - destruct Ho as [Hok Hr]. apply IH; [|exact Hr].
    apply Forall_app. split; [exact He|]. constructor; [apply eval_op_word; assumption | constructor].
Qed.

Theorem Words : Words_Statement.
Proof.
  unfold Words_Statement. intros p ins _ [_ Hin] Ho. apply run_words; assumption.
Qed.

