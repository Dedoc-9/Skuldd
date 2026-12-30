(* EVERY32_Proof.v: the statement of record, EVERY32, from the other files: what comes out is always a word of 32 bits
   (EV_WORDS_proved), and if every input is clear the four raised functions are right on all of them
   (EV_ALL_RIGHT_proved). About the models of the texts and not about a C text. The assistant (Claude Opus 5.6),
   2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps RAISE32_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert Plain Raised.
Open Scope R_scope.

(* a word that a text gives on a finite pattern, on a NaN and on an infinity *)
Lemma by_kind (F : Z -> Z) (p q : Z) : ends F p q -> word32 p -> word32 q -> (forall u : Z, fin32 u -> word32 (F u)) ->
  stays F.
Proof.
  intros (N & P & M) Wp Wq H u W. destruct (kinds u W) as [E _ | -> _ | -> _ | _ Fi _ _ | a _ _ Fi _ _].
  - rewrite (N u W E). apply is_word. unfold QNAN32. lia.
  - rewrite P. exact Wp.
  - rewrite M. exact Wq.
  - apply H. exact (conj W Fi).
  - apply H. exact (conj W Fi).
Qed.

Lemma q_word : word32 QNAN32. Proof. apply is_word. unfold QNAN32. lia. Qed.
Lemma p_word : word32 PINF32. Proof. apply is_word. unfold PINF32. lia. Qed.
Lemma n_word : word32 NINF32. Proof. apply is_word. unfold NINF32. lia. Qed.
Lemma z_word : word32 0. Proof. apply is_word. lia. Qed.
Lemma beside_word (r : R) (q : Z) : beside32 r q -> word32 q.
Proof. intros [[W _] _]. exact W. Qed.
Lemma right_word (r : R) (s : bool) (q : Z) : right32 r s q -> word32 q.
Proof. intros [W _]. exact W. Qed.

Lemma exp_words : stays W_exp32d.
Proof.
  destruct EV_EXP_proved as [E R]. apply (by_kind _ _ _ E p_word z_word). intros u F. destruct (R u F I) as [B C].
  destruct (exp_or_not (real32 u) (proj1 (real_in u))) as [D | D]; [exact (beside_word _ _ (B D)) |].
  apply (right_word _ _ _ (C (fun H => False_ind _ (D H)))).
Qed.
Lemma log_words : stays W_log32c.
Proof.
  destruct EV_LOG_proved as (E & N & Z1 & Z2 & R). apply (by_kind _ _ _ E p_word q_word). intros u F.
  destruct (Rtotal_order (real32 u) 0) as [L | [L | L]].
  - rewrite (N u F L). exact q_word.
  - destruct (zeros u F L) as [-> | ->]; [rewrite Z1 | rewrite Z2]; exact n_word.
  - destruct (R u F L) as [B _]. apply (beside_word _ _ (B (ln_in u L))).
Qed.
Lemma sin_words : stays W_sin32c.
Proof.
  destruct EV_SIN_proved as (E & O & S & R). apply (by_kind _ _ _ E q_word q_word). intros u F.
  destruct (Rle_or_lt (Rabs (real32 u)) (bpow radix2 (-12))) as [L | L]; [rewrite (S u F L); exact (proj1 F) |].
  destruct (sin_or_not _ (proj1 (real_in u))) as [D | D]; [| rewrite (O u F D); exact q_word].
  destruct (R u F D) as [B _]. exact (beside_word _ _ (B (conj D L))).
Qed.
Lemma cos_words : stays W_cos32c.
Proof.
  destruct EV_COS_proved as (E & O & R). apply (by_kind _ _ _ E q_word q_word). intros u F.
  destruct (cos_or_not _ (proj1 (real_in u))) as [D | D]; [| rewrite (O u F D); exact q_word].
  destruct (R u F D) as [B _]. exact (beside_word _ _ (B D)).
Qed.

Theorem EV_WORDS_proved : EV_WORDS.
Proof.
  destruct plain_words as (A & B & C & D & E).
  exact (conj A (conj B (conj C (conj D (conj exp_words (conj log_words (conj sin_words (conj cos_words E)))))))).
Qed.

Theorem EV_ALL_RIGHT_proved : EV_ALL_RIGHT.
Proof.
  intros (CE & CL & CS & CC). split; [| split; [| split]]; intros u F D.
  - exact (proj2 (proj2 EV_EXP_proved u F D) (fun H => CE _ H)).
  - destruct EV_LOG_proved as (_ & _ & _ & _ & R). exact (proj2 (R u F D) (fun H => CL _ H)).
  - destruct EV_SIN_proved as (_ & _ & _ & R). exact (proj2 (R u F D) (fun H => CS _ (proj1 H))).
  - destruct EV_COS_proved as (_ & _ & R). exact (proj2 (R u F D) (fun H => CC _ H)).
Qed.

Theorem EVERY32_proved : EVERY32.
Proof.
  exact (conj EV_ONE_proved (conj EV_WORDS_proved (conj EV_FLOOR_proved (conj EV_CEIL_proved (conj EV_SQRT_proved
    (conj EV_RSQRT_proved (conj EV_HYPOT_proved (conj EV_EXP_proved (conj EV_LOG_proved (conj EV_SIN_proved
    (conj EV_COS_proved EV_ALL_RIGHT_proved))))))))))).
Qed.
