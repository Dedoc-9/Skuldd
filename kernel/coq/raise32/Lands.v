(* Lands.v: sections 6 and 7 of the statement, from the four functions' theorems. LANDS: a faithful rounding of a value
   within binary32's finite range is a finite binary32 number (p32r), and the four true functions stay within it: e^x at
   the upper end of its range is below the largest binary32 number (exp32r, twelve squarings), ln x lies between -149
   and 128, sine and cosine within 1. CR_OF_CLEAR: the third part of each function's theorem, on every input. *)
From Coq Require Import Reals Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.exp32r Require Chain.
From MKF.log32 Require Log32.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps RAISE32_Statement.
Open Scope R_scope.

Lemma by_faith (range : R -> Prop) (e : R) (f : R -> R) (G : b64 -> b64) : raised range e f G ->
  (forall x : R, range x -> Rabs (f x) <= FMAX32) -> lands range G.
Proof. intros A B b Fb Hb. destruct (A b Fb Hb) as [_ [F _]]. exact (faithful_finite _ _ (B _ Hb) F). Qed.

Lemma small_fits (v : R) : Rabs v <= 149 -> Rabs v <= FMAX32.
Proof. intro H. apply Rle_trans with (1 := H). unfold FMAX32. cbn. lra. Qed.

Lemma exp_fits (x : R) : exp_range x -> Rabs (exp x) <= FMAX32.
Proof.
  intros [_ [_ H]]. rewrite Rabs_pos_eq by (left; apply exp_pos).
  assert (E : exp (11629079 / 131072) <= FMAX32).
  { left. apply Rlt_le_trans with (1 := Chain.chain_hi). unfold FMAX32. cbn. lra. }
  apply Rle_trans with (2 := E). replace (11629079 * bpow radix2 (-17)) with (11629079 / 131072) in H by (cbn; lra).
  destruct H as [H | ->]; [left; apply exp_increasing; exact H | apply Rle_refl].
Qed.

Theorem lands_of : RAISE32_EXP -> RAISE32_LOG -> RAISE32_SIN -> RAISE32_COS -> RAISE32_LANDS.
Proof.
  intros E L S C. split; [| split; [| split]].
  - exact (by_faith _ (5 * bpow radix2 (-55)) _ _ E exp_fits).
  - apply (by_faith _ (73 * bpow radix2 (-64)) _ _ L). intros x [F [H0 H1]]. apply small_fits.
    pose proof (Log32.ln_range x F H0 H1) as B. apply Rabs_le. lra.
  - apply (by_faith _ (9 * bpow radix2 (-59)) _ _ S). intros x _. apply small_fits. apply Rabs_le.
    pose proof (SIN_bound x). lra.
  - apply (by_faith _ (9 * bpow radix2 (-59)) _ _ C). intros x _. apply small_fits. apply Rabs_le.
    pose proof (COS_bound x). lra.
Qed.

Lemma by_clear (range : R -> Prop) (e : R) (f : R -> R) (G : b64 -> b64) : raised range e f G -> all_clear range e f ->
  nearest range f G.
Proof. intros A C b Fb Hb. destruct (A b Fb Hb) as [_ [_ N]]. exact (N (C _ Hb)). Qed.

Theorem cr_of_clear : RAISE32_EXP -> RAISE32_LOG -> RAISE32_SIN -> RAISE32_COS -> RAISE32_CR_OF_CLEAR.
Proof.
  intros E L S C [CE [CL [CS CC]]].
  exact (conj (by_clear _ _ _ _ E CE) (conj (by_clear _ _ _ _ L CL) (conj (by_clear _ _ _ _ S CS)
    (by_clear _ _ _ _ C CC)))).
Qed.
