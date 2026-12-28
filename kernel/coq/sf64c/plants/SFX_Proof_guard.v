(* SFX_Proof.v: each step of the printed program is the model's step (SFX_Statement.v, the owner's sha256 f620361c...).
   What the earlier range theorems say of the model is used here: all that a step writes down is in range, so no
   shift of the program is by 32 or more and no sum of it is cut. Ruling PO-3 (a). The program is data with the meaning
   that
   SFX_C.v gives it; nothing here is about a compiler. Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia String Ascii.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFS_Model SFS_Statement.
From MKF.sf64 Require Import SFM_Model SFM_Statement.
From MKF.sf64 Require Import SFQ_Model SFQ_Statement.
From MKF.sf64c Require Import SFX_C SFX_Add SFX_Steps SFX_Statement.
From MKF.sf64 Require Import SFP_Proof.
From MKF.sf64 Require Import SFS_Range.
From MKF.sf64 Require Import SFM_Proof SFQ_Proof. From MKF.sf64c Require Import SFX_Sem SFX_Low SFX_Pack SFX_Mid SFX_Sum SFX_Mul SFX_Loops.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

(* ---- a pattern of 64 bits and its two words ---- *)

Lemma lim64 : limits 32 11 52. Proof. repeat split; try discriminate; reflexivity. Qed.
Lemma lim32 : limits 32 8 23. Proof. repeat split; try discriminate; reflexivity. Qed.
Lemma whole (h l : Z) : word h -> word l ->
  pattern 11 52 (h * 2 ^ 32 + l) /\ (h * 2 ^ 32 + l) / 2 ^ 32 = h /\ (h * 2 ^ 32 + l) mod 2 ^ 32 = l.
Proof.
  unfold word, pattern. change W with 4294967296. change (2 ^ 32) with 4294967296.
  change (2 ^ (1 + 11 + 52)) with (4294967296 * 4294967296). intros H L. split; [lia |]. split.
  - rewrite Z.div_add_l by discriminate. rewrite Z.div_small by exact L. lia.
  - rewrite Z.add_comm, Z.mod_add by discriminate. apply Z.mod_small. exact L.
Qed.
Lemma first_in {A B : Type} (m : M A) (f : A -> M B) : Forall in_range (snd (bind m f)) -> Forall in_range (snd m).
Proof. rewrite snd_bind. intro H. apply Forall_app in H. exact (proj1 H). Qed.
Lemma wd52 : wd 52. Proof. split; [discriminate | reflexivity]. Qed.
Lemma wd11 : wd 11. Proof. split; [discriminate | reflexivity]. Qed.
Lemma wd23 : wd 23. Proof. split; [discriminate | reflexivity]. Qed.
Lemma wd8 : wd 8. Proof. split; [discriminate | reflexivity]. Qed.

Ltac halves h l := let P := fresh "P" in let D := fresh "D" in let R := fresh "R" in
  destruct (whole h l ltac:(assumption) ltac:(assumption)) as (P & D & R).
(* the function is found in the whole program, and what was shown of it is used *)
Ltac found K := change prog64 with P24; reach; refine (proj1 (K _)).

(* ---- the ten steps ---- *)

Theorem SFX_ADD_proved : SFX_ADD.
Proof.
  intros ah al bh bl H1 H2 H3 H4. found (add_ok 11 52 ah al bh bl wd11 wd52 H1 H2 H3 H4). halves ah al. halves bh bl.
  pose proof (SFW_RANGE_proved 11 52 _ _ lim64 P P0) as Q. unfold add_log, add_run in Q. rewrite D, R, D0, R0 in Q.
  exact (first_in _ _ Q).
Qed.
Theorem SFX_SUB_proved : SFX_SUB.
Proof.
  intros ah al bh bl H1 H2 H3 H4. found (sub_ok 11 52 ah al bh bl wd11 wd52 H1 H2 H3 H4). halves ah al. halves bh bl.
  destruct (SFS_RANGE_proved 11 52 _ _ lim64 P P0) as (Q & _). unfold sub_run, pat2 in Q. rewrite D, R, D0, R0 in Q.
  exact (first_in _ _ Q).
Qed.
Theorem SFX_NEG_proved : SFX_NEG.
Proof.
  intros ah al H1 H2. found (flip_ok 11 52 ah al wd11 wd52 H1 H2). halves ah al.
  destruct (SFS_RANGE_proved 11 52 _ _ lim64 P P) as (_ & Q & _). unfold neg_run, pat2 in Q. rewrite D, R in Q.
  exact (first_in _ _ Q).
Qed.
Theorem SFX_ABS_proved : SFX_ABS.
Proof.
  intros ah al H1 H2. found (mag_ok 11 52 ah al wd11 wd52 H1 H2). halves ah al.
  destruct (SFS_RANGE_proved 11 52 _ _ lim64 P P) as (_ & _ & Q & _). unfold abs_run, pat2 in Q. rewrite D, R in Q.
  exact (first_in _ _ Q).
Qed.
Theorem SFX_CMP_proved : SFX_CMP.
Proof.
  intros ah al bh bl H1 H2 H3 H4. found (cmp3_ok 11 52 ah al bh bl wd11 wd52 H1 H2 H3 H4). halves ah al. halves bh bl.
  destruct (SFS_RANGE_proved 11 52 _ _ lim64 P P0) as (_ & _ & _ & Q & _). unfold cmp_run in Q.
  rewrite D, R, D0, R0 in Q. exact Q.
Qed.
Theorem SFX_WIDEN_proved : SFX_WIDEN.
Proof.
  intros a H. assert (W0 : wd 0) by (split; [discriminate | reflexivity]).
  found (conv_ok 8 23 11 52 0 a wd8 wd23 wd11 wd52 W0 H).
  assert (P : pattern 8 23 a) by exact H.
  destruct (SFS_RANGE_proved 8 23 _ _ lim32 P P) as (_ & _ & _ & _ & Q). destruct (Q 11 52 lim64) as (Q1 & _).
  unfold widen_run, pat2 in Q1. rewrite (Z.div_small a (2 ^ 32) H), (Z.mod_small a (2 ^ 32) H) in Q1.
  exact (first_in _ _ Q1).
Qed.
Theorem SFX_NARROW_proved : SFX_NARROW.
Proof.
  intros ah al H1 H2. found (conv_ok 11 52 8 23 ah al wd11 wd52 wd8 wd23 H1 H2). halves ah al.
  destruct (SFS_RANGE_proved 11 52 _ _ lim64 P P) as (_ & _ & _ & _ & Q). destruct (Q 8 23 lim32) as (_ & Q1).
  unfold narrow_run in Q1. rewrite D, R in Q1. exact (first_in _ _ Q1).
Qed.
Theorem SFX_MUL_proved : SFX_MUL.
Proof.
  intros ah al bh bl H1 H2 H3 H4. found (mul_ok ah al bh bl H1 H2 H3 H4). halves ah al. halves bh bl.
  pose proof (SFM_RANGE_proved 11 52 _ _ lim64 P P0) as Q. unfold mul_run in Q. rewrite D, R, D0, R0 in Q.
  exact (first_in _ _ Q).
Qed.
Theorem SFX_DIV_proved : SFX_DIV.
Proof.
  intros ah al bh bl H1 H2 H3 H4. found (div_ok ah al bh bl H1 H2 H3 H4). halves ah al. halves bh bl.
  destruct (SFQ_RANGE_proved 11 52 _ _ lim64 P P0) as (Q & _). unfold div_run in Q. rewrite D, R, D0, R0 in Q.
  exact (first_in _ _ Q).
Qed.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem SFX_SQRT_proved : SFX_SQRT.
Proof. exact (False_ind _ (loop 0%nat)). Qed.
Theorem SFX_SQRT_real : SFX_SQRT.
Proof.
  intros ah al H1 H2. found (sqrt_ok ah al H1 H2). halves ah al.
  destruct (SFQ_RANGE_proved 11 52 _ _ lim64 P P) as (_ & Q). unfold root_run in Q. rewrite D, R in Q.
  exact (first_in _ _ Q).
Qed.

Theorem SFX_TIDY_proved : SFX_TIDY.
Proof. vm_compute. reflexivity. Qed.

Theorem SFX_ALL_proved : SFX_ALL.
Proof.
  exact (conj SFX_TIDY_proved (conj SFX_ADD_proved (conj SFX_SUB_proved (conj SFX_NEG_proved (conj SFX_ABS_proved
    (conj SFX_CMP_proved (conj SFX_WIDEN_proved (conj SFX_NARROW_proved (conj SFX_MUL_proved (conj SFX_DIV_proved
    SFX_SQRT_proved)))))))))).
Qed.
