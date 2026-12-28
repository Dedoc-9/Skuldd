(* SFX_Sum.v: the printed add, subtract, sign, compare and convert, beside the model's (SFX_Statement.v, the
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

Lemma add_ok (eb fb ah al bh bl : Z) : wd eb -> wd fb -> wd ah -> wd al -> wd bh -> wd bl ->
  makes P13 "sfx_add" [ah; al; bh; bl; fb; eb] q2 J2 (add_words honest32 32 eb fb ah al bh bl).
Proof.
  intros H1 H2 H3 H4 H5 H6. into add_c. unfold add_words, add_fin, below, align, pack, top. fair. cbv iota. lock; fin.
Qed.

(* ---- sign, subtract, compare, convert ---- *)

Lemma flip_ok (eb fb hi lo : Z) : wd eb -> wd fb -> wd hi -> wd lo ->
  makes P14 "sfx_flip" [hi; lo; fb; eb] q2 J2 (flip 32 eb fb hi lo).
Proof. intros H1 H2 H3 H4. into flip_c. unfold flip. lock; fin. Qed.
Lemma mag_ok (eb fb hi lo : Z) : wd eb -> wd fb -> wd hi -> wd lo ->
  makes P15 "sfx_mag" [hi; lo; fb; eb] q2 J2 (mag_words 32 eb fb hi lo).
Proof. intros H1 H2 H3 H4. into mag_c. unfold mag_words. lock; fin. Qed.
Lemma sign_ok (eb fb hi lo : Z) : wd eb -> wd fb -> wd hi -> wd lo ->
  makes P16 "sfx_sign" [hi; lo; fb; eb] (fun s => [s]) wd (sign_word 32 eb fb hi lo).
Proof. intros H1 H2 H3 H4. into sign_c. unfold sign_word. lock; fin. Qed.

Ltac more ::= lazymatch goal with
  | |- hold (bind (flip 32 _ _ _ _) _) _ => use flip_ok; open2
  | |- hold (bind (mag_words 32 _ _ _ _) _) _ => use mag_ok; open2
  | |- hold (bind (sign_word 32 _ _ _ _) _) _ => use sign_ok; let s := fresh "s" in intros s (? & ?); cbv beta in *
  | |- hold (bind (add_words honest32 32 _ _ _ _ _ _) _) _ => use add_ok; open2
  | |- hold (add_words honest32 32 _ _ _ _ _ _) _ => apply hold_tail
  | |- hold (if negb ?b then _ else _) _ => cut b
  | |- hold (ret (if ?b then _ else _)) _ => cut b
  end.

Lemma sub_ok (eb fb ah al bh bl : Z) : wd eb -> wd fb -> wd ah -> wd al -> wd bh -> wd bl ->
  makes P17 "sfx_sub" [ah; al; bh; bl; fb; eb] q2 J2 (sub_words honest32 32 eb fb ah al bh bl).
Proof. intros H1 H2 H3 H4 H5 H6. into sub_c. unfold sub_words. lock; fin. Qed.

Lemma cmp3_ok (eb fb ah al bh bl : Z) : wd eb -> wd fb -> wd ah -> wd al -> wd bh -> wd bl ->
  makes P18 "sfx_cmp3" [ah; al; bh; bl; fb; eb] (fun c => [c]) wd (cmp3 32 eb fb ah al bh bl).
Proof.
  intros H1 H2 H3 H4 H5 H6. into cmp3_c. unfold cmp3, above, under, above_c, under_c. lock; fin.
Qed.

Lemma conv_ok (eb fb eb2 fb2 hi lo : Z) : wd eb -> wd fb -> wd eb2 -> wd fb2 -> wd hi -> wd lo ->
  makes P19 "sfx_conv" [hi; lo; fb; eb; fb2; eb2] q2 J2 (conv_words honest32 32 eb fb eb2 fb2 hi lo).
Proof. intros H1 H2 H3 H4 H5 H6. into conv_c. unfold conv_words. lock; fin. Qed.
