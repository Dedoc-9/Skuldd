(* SFX_Mid.v: the printed functions unpack, and round and pack, beside
   the model's (SFX_Statement.v, the owner's sha256 f620361c...). Ruling PO-3 (a). Scratch, private; the lead (Claude
   Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia String Ascii.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFS_Model.
From MKF.sf64 Require Import SFM_Model.
From MKF.sf64c Require Import SFX_C SFX_Add SFX_Steps.
From MKF.sf64c Require Import SFX_Sem SFX_Low SFX_Pack.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

Notation P11 := (unpack_c :: P10).
Notation P12 := (round_c :: P11).
Notation P13 := (add_c :: P12).
Notation P14 := (flip_c :: P13).
Notation P15 := (mag_c :: P14).
Notation P16 := (sign_c :: P15).
Notation P17 := (sub_c :: P16).
Notation P18 := (cmp3_c :: P17).
Notation P19 := (conv_c :: P18).
Notation P20 := (mul32_c :: P19).
Notation P21 := (mul64_c :: P20).
Notation P22 := (mul_c 52 11 :: P21).

Definition code (k : kind) : Z := match k with KZero => 0 | KFin => 1 | KInf => 2 | KNan => 3 end.
Definition q5 (u : unp) : list Z := [u_sg u; code (u_k u); u_xe u; u_hi u; u_lo u].
Definition J5 (u : unp) : Prop := wd (u_sg u) /\ wd (u_xe u) /\ wd (u_hi u) /\ wd (u_lo u).

(* a function whose format is written into its text *)
Ltac enter_format F := eapply (enter F); [vm_compute; reflexivity | reflexivity |].
(* the settings of the honest version *)
Ltac fair := change (xoff honest32) with 16384; change (tie_away honest32) with false;
  change (sticky_off honest32) with false; change (mark_off honest32) with false; change b2z with b01;
  change (2 ^ 32) with 4294967296; repeat closed.
Ltac fields := cbn [u_sg u_k u_xe u_hi u_lo].
Ltac cut b := lazymatch b with negb ?c => cut c | _ => destruct b eqn:? end; cbn [negb].
Ltac open5 := let s := fresh "s" in let k := fresh "k" in let x := fresh "x" in let h := fresh "h" in
  let l := fresh "l" in let E := fresh "E" in let H1 := fresh "H" in let H2 := fresh "H" in
  let H3 := fresh "H" in let H4 := fresh "H" in
  intros [s k x h l] (E & H1 & H2 & H3 & H4); unfold q5 in E;
  cbn [u_sg u_k u_xe u_hi u_lo] in E, H1, H2, H3, H4; fields.
Ltac pure2 L t := let T := fresh "T" in let h := fresh "h" in let l := fresh "l" in let E := fresh "E" in
  let H1 := fresh "H" in let H2 := fresh "H" in
  pose proof (hold_pure _ _ L) as T; destruct t as [h l]; destruct T as (E & H1 & H2); unfold q2 in E;
  cbn [fst snd] in E, H1, H2.

Ltac known ::= lazymatch goal with
  | |- hold (bind (shl64 32 _ _ _) _) _ => use shl64_ok; open2
  | |- hold (bind (shr64 32 _ _ _) _) _ => use shr64_ok; open2
  | |- hold (bind (shr64_jam honest32 32 _ _ _) _) _ => use jam_ok; open2
  | |- hold (bind (norm64 honest32 32 _ _) _) _ => use norm_ok; open3
  | |- hold (bind (pack_zero 32 _ _ _) _) _ => use zero_ok; open2
  | |- hold (bind (pack_inf 32 _ _ _) _) _ => use inf_ok; open2
  | |- hold (bind (pack_qnan 32 _ _) _) _ => use qnan_ok; open2
  | |- hold (bind (ret (add64 32 _ _ _ _)) _) _ => use add64_ok; open2
  | |- hold (match add64 32 ?a ?b ?c ?d with _ => _ end) _ => pure2 (add64_ok a b c d) (add64 32 a b c d)
  | |- hold (match sub64 32 ?a ?b ?c ?d with _ => _ end) _ => pure2 (sub64_ok a b c d) (sub64 32 a b c d)
  | |- hold (shl64 32 _ _ _) _ => apply hold_tail
  | |- hold (pack_zero 32 _ _ _) _ => apply hold_tail
  | |- hold (pack_inf 32 _ _ _) _ => apply hold_tail
  | |- hold (pack_qnan 32 _ _) _ => apply hold_tail
  | |- hold (ret (add64 32 _ _ _ _)) _ => apply hold_tail
  end.

Lemma unpack_ok (eb fb hi lo : Z) : wd eb -> wd fb -> wd hi -> wd lo ->
  makes P11 "sfx_unpack" [hi; lo; fb; eb] q5 J5 (unpack honest32 32 eb fb hi lo).
Proof.
  intros H1 H2 H3 H4. into unpack_c. unfold unpack, top. fair. lock;
  try match goal with |- context [if ?b then KInf else KNan] => destruct b eqn:?; settle end;
  apply hold_end; settle; (split; [reflexivity | unfold J5; parts; cbn [u_sg u_k u_xe u_hi u_lo]; wds]).
Qed.

Lemma round_ok (eb fb sg xe hi lo : Z) : wd eb -> wd fb -> wd sg -> wd xe -> wd hi -> wd lo ->
  makes P12 "sfx_round_pack" [sg; xe; hi; lo; fb; eb] q2 J2 (round_pack honest32 32 eb fb sg xe hi lo).
Proof. intros H1 H2 H3 H4 H5 H6. into round_c. unfold round_pack. fair. lock; fin. Qed.

Ltac more := fail.
Ltac known ::= first [ more | lazymatch goal with
  | |- hold (bind (shl64 32 _ _ _) _) _ => use shl64_ok; open2
  | |- hold (bind (shr64 32 _ _ _) _) _ => use shr64_ok; open2
  | |- hold (bind (shr64_jam honest32 32 _ _ _) _) _ => use jam_ok; open2
  | |- hold (bind (norm64 honest32 32 _ _) _) _ => use norm_ok; open3
  | |- hold (bind (pack_zero 32 _ _ _) _) _ => use zero_ok; open2
  | |- hold (bind (pack_inf 32 _ _ _) _) _ => use inf_ok; open2
  | |- hold (bind (pack_qnan 32 _ _) _) _ => use qnan_ok; open2
  | |- hold (bind (unpack honest32 32 _ _ _ _) _) _ => use unpack_ok; open5
  | |- hold (bind (round_pack honest32 32 _ _ _ _ _ _) _) _ => use round_ok; open2
  | |- hold (match add64 32 ?a ?b ?c ?d with _ => _ end) _ => pure2 (add64_ok a b c d) (add64 32 a b c d)
  | |- hold (match sub64 32 ?a ?b ?c ?d with _ => _ end) _ => pure2 (sub64_ok a b c d) (sub64 32 a b c d)
  | |- hold (match ?k with KZero => _ | KFin => _ | KInf => _ | KNan => _ end) _ => destruct k; cbn [code]
  | |- hold (match (if ?b then _ else _) with _ => _ end) _ => destruct b eqn:?; fields
  | |- hold (pack_zero 32 _ _ _) _ => apply hold_tail
  | |- hold (pack_inf 32 _ _ _) _ => apply hold_tail
  | |- hold (pack_qnan 32 _ _) _ => apply hold_tail
  | |- hold (round_pack honest32 32 _ _ _ _ _ _) _ => apply hold_tail
  end ].
