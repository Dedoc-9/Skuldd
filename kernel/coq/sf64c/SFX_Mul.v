(* SFX_Mul.v: the printed multiplication, beside the model's (SFX_Statement.v, the
   owner's sha256 f620361c...). Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia String Ascii.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFS_Model.
From MKF.sf64 Require Import SFM_Model.
From MKF.sf64c Require Import SFX_C SFX_Add SFX_Steps.
From MKF.sf64c Require Import SFX_Sem SFX_Low SFX_Pack SFX_Mid.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

(* ---- multiply ---- *)

Definition q4 (p : Z * Z * Z * Z) : list Z := [fst (fst (fst p)); snd (fst (fst p)); snd (fst p); snd p].
Definition J4 (p : Z * Z * Z * Z) : Prop :=
  wd (fst (fst (fst p))) /\ wd (snd (fst (fst p))) /\ wd (snd (fst p)) /\ wd (snd p).

Lemma mul32_ok (a b : Z) : wd a -> wd b -> makes P20 "sfx_mul32" [a; b] q2 J2 (mul32 32 a b).
Proof. intros H1 H2. into mul32_c. unfold mul32, wadd, wmul. fair. lock; fin. Qed.

Lemma mul64_ok (ah al bh bl : Z) : wd ah -> wd al -> wd bh -> wd bl ->
  makes P21 "sfx_mul64" [ah; al; bh; bl] q4 J4 (mul64 fair_mul 32 ah al bh bl).
Proof.
  intros H1 H2 H3 H4. into mul64_c. unfold mul64, wadd. change (no_carry fair_mul) with false. fair.
  do 4 (repeat cstep; cbv beta iota zeta; use mul32_ok; open2). lock.
  apply hold_end. split; [reflexivity | unfold J4; parts; cbn [fst snd]; wds].
Qed.

Ltac more ::= lazymatch goal with
  | |- hold (bind (mul64 fair_mul 32 _ _ _ _) _) _ => use mul64_ok;
      let a := fresh "a" in let b := fresh "b" in let c := fresh "c" in let d := fresh "d" in let E := fresh "E" in
      intros [[[a b] c] d] (E & ? & ? & ? & ?); unfold q4 in E; cbn [fst snd] in *
  end.

Lemma mul_ok (ah al bh bl : Z) : wd ah -> wd al -> wd bh -> wd bl ->
  makes P22 "sfx_mul" [ah; al; bh; bl] q2 J2 (mul_words honest32 fair_mul 32 11 52 ah al bh bl).
Proof.
  intros H1 H2 H3 H4. enter_format (mul_c 52 11). unfold mul_c. cbn [f_body].
  unfold mul_words, mul_fin, both, isk, qnan_r, inf_r, zero_r, top.
  change (low_off fair_mul) with false. fair. lock; fin.
Qed.
