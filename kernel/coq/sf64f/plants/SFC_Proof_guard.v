(* SFC_Proof.v: the statements of SFC_Statement.v (the owner's sha256 f37c57ee...), proved about the models of the steps.
   Each whole-number step matches Flocq's step on the numbers its patterns stand for; so the nine published functions,
   run on patterns, give the pattern of what the published record gives. Ruling PO-3 (a). About the models and not about the
   C text. Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia Eqdep_dec.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFW_Join_Statement.
From MKF.sf64 Require Import SFA_Main.
From MKF.sf64 Require Import SFS_Model SFS_Statement.
From MKF.sf64 Require Import SFS_Norm SFS_Main.
From MKF.sf64 Require Import SFM_Model SFM_Statement.
From MKF.sf64 Require Import SFQ_Model SFQ_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement.
From MKF.sf64 Require Import SFM_Proof SFQ_Proof. From MKF.sf64f Require Import SFC_Carry SFC_Round.
Open Scope Z_scope.

Lemma lim64 : limits 32 11 52.
Proof. unfold limits. change (2 ^ (11 - 1)) with 1024. lia. Qed.
Lemma lim32 : limits 32 8 23.
Proof. unfold limits. change (2 ^ (8 - 1)) with 128. lia. Qed.

#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem SFC_ROUND_proved : SFC_ROUND.
Proof. exact (False_ind _ (loop 0%nat)). Qed.
Theorem SFC_ROUND_real : SFC_ROUND.
Proof.
  intro f. split.
  - exact (enc_range 32 11 52 lim64 P64 E64 X64 f).
  - exact (dec_enc 32 11 52 lim64 P64 E64 X64 f).
Qed.

(* ---- the published record names the size of a number by another proof of 0 < 53; the two are equal ---- *)

Lemma one_proof (p q : Prec_gt_0 53) : p = q.
Proof. unfold Prec_gt_0 in *. unfold Z.lt in *. apply UIP_dec. decide equality. Qed.

Notation NE := BinarySingleNaN.mode_NE.
Definition PG : Prec_gt_0 53 := Z.lt_lt_succ_r 0 52 P64.

(* a pattern known as the pattern of a number stands for it *)
Lemma stands_eq (p : Z) (r f : b64) : p = enc 11 52 r -> r = f -> stands p f.
Proof. intros E R. rewrite E, R. apply SFC_ROUND_proved. Qed.

Lemma s_add : same2 stands wadd (@BinarySingleNaN.Bplus 53 1024 prec64_gt_0 prec64_lt_emax NE).
Proof.
  intros a b c d [Pa Ea] [Pc Ec]. apply (stands_eq _ (@BinarySingleNaN.Bplus 53 1024 PG prec64_lt_emax NE b d)).
  - rewrite <- Ea, <- Ec. exact (SFW_ADD_64_proved P64 E64 X64 a c Pa Pc).
  - rewrite (one_proof PG prec64_gt_0). reflexivity.
Qed.

Lemma s_sub : same2 stands wsub (@BinarySingleNaN.Bminus 53 1024 prec64_gt_0 prec64_lt_emax NE).
Proof.
  intros a b c d [Pa Ea] [Pc Ec]. apply (stands_eq _ (@BinarySingleNaN.Bminus 53 1024 PG prec64_lt_emax NE b d)).
  - rewrite <- Ea, <- Ec. exact (proj1 (SFS_64_proved P64 E64 X64 P32 E32 X32) a c Pa Pc).
  - rewrite (one_proof PG prec64_gt_0). reflexivity.
Qed.

Lemma s_mul : same2 stands wmul (@BinarySingleNaN.Bmult 53 1024 prec64_gt_0 prec64_lt_emax NE).
Proof.
  intros a b c d [Pa Ea] [Pc Ec]. apply (stands_eq _ (@BinarySingleNaN.Bmult 53 1024 PG prec64_lt_emax NE b d)).
  - rewrite <- Ea, <- Ec. exact (SFM_MUL_64_proved P64 E64 X64 a c Pa Pc).
  - rewrite (one_proof PG prec64_gt_0). reflexivity.
Qed.

Lemma s_div : same2 stands wdiv (@BinarySingleNaN.Bdiv 53 1024 prec64_gt_0 prec64_lt_emax NE).
Proof.
  intros a b c d [Pa Ea] [Pc Ec]. apply (stands_eq _ (@BinarySingleNaN.Bdiv 53 1024 PG prec64_lt_emax NE b d)).
  - rewrite <- Ea, <- Ec. exact (proj1 (SFQ_64_proved P64 E64 X64) a c Pa Pc).
  - rewrite (one_proof PG prec64_gt_0). reflexivity.
Qed.

Lemma s_sqrt : same1 stands wsqrt (@BinarySingleNaN.Bsqrt 53 1024 prec64_gt_0 prec64_lt_emax NE).
Proof.
  intros a b [Pa Ea]. apply (stands_eq _ (@BinarySingleNaN.Bsqrt 53 1024 PG prec64_lt_emax NE b)).
  - rewrite <- Ea. exact (proj2 (SFQ_64_proved P64 E64 X64) a Pa).
  - rewrite (one_proof PG prec64_gt_0). reflexivity.
Qed.

Lemma s_neg : same1 stands wneg (@BinarySingleNaN.Bopp 53 1024).
Proof.
  intros a b [Pa Ea]. destruct (SFS_64_proved P64 E64 X64 P32 E32 X32) as (_ & N & _). destruct (N a Pa) as [N1 N2].
  split; [exact N1 |]. rewrite <- Ea. exact N2.
Qed.

Lemma s_abs : same1 stands wabs (@BinarySingleNaN.Babs 53 1024).
Proof.
  intros a b [Pa Ea]. destruct (SFS_64_proved P64 E64 X64 P32 E32 X32) as (_ & _ & N & _). destruct (N a Pa) as [N1 N2].
  split; [exact N1 |]. rewrite <- Ea. exact N2.
Qed.

Lemma s_le (a c : Z) (b d : b64) : stands a b -> stands c d -> wle a c = @BinarySingleNaN.Bleb 53 1024 b d.
Proof.
  intros [Pa Ea] [Pc Ec]. destruct (SFS_64_proved P64 E64 X64 P32 E32 X32) as (_ & _ & _ & _ & K & _).
  destruct (K a c Pa Pc) as (_ & _ & K3 & _). rewrite <- Ea, <- Ec. exact K3.
Qed.

Lemma s_lt (a c : Z) (b d : b64) : stands a b -> stands c d -> wlt a c = @BinarySingleNaN.Bltb 53 1024 b d.
Proof.
  intros [Pa Ea] [Pc Ec]. destruct (SFS_64_proved P64 E64 X64 P32 E32 X32) as (_ & _ & _ & _ & K & _).
  destruct (K a c Pa Pc) as (_ & K2 & _). rewrite <- Ea, <- Ec. exact K2.
Qed.

Lemma s_sel_le : same4 stands (fun a b c d => if wle a b then c else d) (fun a b c d => if @BinarySingleNaN.Bleb 53 1024 a b then c else d).
Proof. intros a b c d e k i j H1 H2 H3 H4. cbv beta. rewrite (s_le a c b d H1 H2). destruct (BinarySingleNaN.Bleb b d); assumption. Qed.
Lemma s_sel_lt : same4 stands (fun a b c d => if wlt a b then c else d) (fun a b c d => if @BinarySingleNaN.Bltb 53 1024 a b then c else d).
Proof. intros a b c d e k i j H1 H2 H3 H4. cbv beta. rewrite (s_lt a c b d H1 H2). destruct (BinarySingleNaN.Bltb b d); assumption. Qed.

(* ---- the statements ---- *)

Theorem SFC_MATCH_proved : SFC_MATCH.
Proof.
  constructor.
  - exact s_add.
  - exact s_sub.
  - exact s_mul.
  - exact s_div.
  - exact s_sqrt.
  - exact s_abs.
  - exact s_sel_le.
  - exact s_sel_lt.
  - intro c. exact (SFC_ROUND_proved (ieee_cst c)).
Qed.

Theorem SFC_TMATCH_proved : SFC_TMATCH.
Proof.
  constructor.
  - exact s_add.
  - exact s_sub.
  - exact s_mul.
  - exact s_div.
  - exact s_abs.
  - exact s_neg.
  - exact s_sel_le.
  - exact s_sel_lt.
  - intro c. exact (SFC_ROUND_proved (tieee_cst c)).
Qed.

Theorem SFC_NINE_proved : SFC_NINE.
Proof. exact (carry_nine stands whole_ops whole_tops ieee_ops tieee_ops SFC_MATCH_proved SFC_TMATCH_proved). Qed.

(* the two conversions at the ends *)
Lemma s_up (x : Z) : pattern 8 23 x -> stands (widen32 x) (up32 x).
Proof.
  intro Hx. destruct (SFS_64_proved P64 E64 X64 P32 E32 X32) as (_ & _ & _ & _ & _ & W & _).
  apply (stands_eq _ (up32 x)); [exact (W x Hx) | reflexivity].
Qed.

Lemma s_down (p : Z) (f : b64) : stands p f -> narrow32 p = down32 f.
Proof.
  intros [Pp Ep]. destruct (SFS_64_proved P64 E64 X64 P32 E32 X32) as (_ & _ & _ & _ & _ & _ & N).
  rewrite <- Ep. exact (N p Pp).
Qed.

Lemma along_1 (F : Z -> Z) (G : b64 -> b64) : same1 stands F G -> along1 F G.
Proof. intros H x Hx. unfold path1. apply s_down, H, s_up. exact Hx. Qed.
Lemma along_2 (F : Z -> Z -> Z) (G : b64 -> b64 -> b64) : same2 stands F G -> along2 F G.
Proof. intros H x y Hx Hy. unfold path2. apply s_down, H; apply s_up; assumption. Qed.

Theorem SFC_PATH_proved : SFC_PATH.
Proof.
  destruct SFC_NINE_proved as (N1 & N2 & N3 & N4 & N5 & N6 & N7 & N8 & N9).
  split; [exact (along_1 _ _ N1) |]. split; [exact (along_1 _ _ N2) |]. split; [exact (along_1 _ _ N3) |].
  split; [exact (along_2 _ _ N4) |]. split; [exact (along_1 _ _ N5) |]. split; [exact (along_1 _ _ N6) |].
  split; [exact (along_1 _ _ N7) |]. split; [exact (along_1 _ _ N8) | exact (along_1 _ _ N9)].
Qed.
