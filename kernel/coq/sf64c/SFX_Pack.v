(* SFX_Pack.v: the printed normalization and the packing of zeros, infinities and NaNs, beside the model's
   (SFX_Statement.v, the owner's sha256 f620361c...). Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6),
   2026-12-23. *)
From Coq Require Import ZArith List Bool Lia String Ascii.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64c Require Import SFX_C SFX_Add.
From MKF.sf64c Require Import SFX_Sem SFX_Low.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

Ltac known ::= lazymatch goal with
  | |- hold (bind (shl64 32 _ _ _) _) _ => use shl64_ok; open2
  | |- hold (bind (shr64 32 _ _ _) _) _ => use shr64_ok; open2
  | |- hold (bind (shr64_jam honest32 32 _ _ _) _) _ => use jam_ok; open2
  | |- hold (bind (clz honest32 _) _) _ => use clz_ok; let c := fresh "c" in intros c (? & ?); cbv beta in *
  | |- hold (shl64 32 _ _ _) _ => apply hold_tail
  end.

Lemma norm_ok (hi lo : Z) : wd hi -> wd lo -> makes P7 "sfx_norm64" [hi; lo] q3 J3 (norm64 honest32 32 hi lo).
Proof. intros H1 H2. into norm_c. unfold norm64. repeat closed. lock; fin. Qed.

Lemma zero_ok (eb fb sg : Z) : wd eb -> wd fb -> wd sg ->
  makes P8 "sfx_pack_zero" [sg; fb; eb] q2 J2 (pack_zero 32 eb fb sg).
Proof. intros H1 H2 H3. into zero_c. unfold pack_zero. lock; fin. Qed.

Lemma inf_ok (eb fb sg : Z) : wd eb -> wd fb -> wd sg ->
  makes P9 "sfx_pack_inf" [sg; fb; eb] q2 J2 (pack_inf 32 eb fb sg).
Proof. intros H1 H2 H3. into inf_c. unfold pack_inf. lock; fin. Qed.

Lemma qnan_ok (eb fb : Z) : wd eb -> wd fb -> makes P10 "sfx_pack_qnan" [fb; eb] q2 J2 (pack_qnan 32 eb fb).
Proof. intros H1 H2. into qnan_c. unfold pack_qnan. lock; fin. Qed.
