(* Probe7.v: version 2 of Rayline7.v (coq2/rayline7, recursors) defines the same five functions as version 1
   (pioneer1's, sha256 a590d63ae19b429924c7d8a5a82d32af31cfe8ec84f44080d27e7f317f5f38da). Outside the gated folders;
   compiled by tools/probe7.sh with version 1 as MKF.old7.Rayline7 and version 2 as MKF.rayline7.Rayline7, both
   over the one RAYLINE7_Statement.v. Each lemma says the two agree on every argument, by induction on the argument
   the recursion runs on. Scratch. Written by the builder (the assistant, Opus 5.5), 2026-12-14. *)
From MKF Require rayline7.RAYLINE7_Statement old7.Rayline7 rayline7.Rayline7.
Require Import Coq.Lists.List Coq.ZArith.ZArith.
Import ListNotations.

Notation O_row_of := MKF.old7.Rayline7.row_of.
Notation N_row_of := MKF.rayline7.Rayline7.row_of.
Notation O_cfg_of := MKF.old7.Rayline7.cfg_of.
Notation N_cfg_of := MKF.rayline7.Rayline7.cfg_of.
Notation O_all_rows := MKF.old7.Rayline7.all_rows.
Notation N_all_rows := MKF.rayline7.Rayline7.all_rows.
Notation O_step := MKF.old7.Rayline7.step.
Notation N_step := MKF.rayline7.Rayline7.step.
Notation O_level := MKF.old7.Rayline7.level.
Notation N_level := MKF.rayline7.Rayline7.level.
Notation O_ins := MKF.old7.Rayline7.ins.
Notation N_ins := MKF.rayline7.Rayline7.ins.
Notation O_perms := MKF.old7.Rayline7.perms.
Notation N_perms := MKF.rayline7.Rayline7.perms.

Lemma cfg_of_same : forall f k, O_cfg_of f k = N_cfg_of f k.
Proof.
  intros f k. induction k as [|k IH]; [reflexivity|].
  change (O_cfg_of f (S k)) with (O_cfg_of f k ++ [O_row_of f (k + 3)]).
  change (N_cfg_of f (S k)) with (N_cfg_of f k ++ [N_row_of f (k + 3)]).
  rewrite IH. reflexivity.
Qed.

Lemma all_rows_same : forall m, O_all_rows m = N_all_rows m.
Proof.
  induction m as [|m IH]; [reflexivity|].
  change (O_all_rows (S m)) with (flat_map (fun r => [MKF.rayline7.RAYLINE7_Statement.Rp :: r;
    MKF.rayline7.RAYLINE7_Statement.Rm :: r; MKF.rayline7.RAYLINE7_Statement.Rb :: r]) (O_all_rows m)).
  change (N_all_rows (S m)) with (flat_map (fun r => [MKF.rayline7.RAYLINE7_Statement.Rp :: r;
    MKF.rayline7.RAYLINE7_Statement.Rm :: r; MKF.rayline7.RAYLINE7_Statement.Rb :: r]) (N_all_rows m)).
  rewrite IH. reflexivity.
Qed.

Lemma level_same : forall k, O_level k = N_level k.
Proof.
  induction k as [|k IH]; [reflexivity|].
  change (O_level (S k)) with (O_step k (O_level k)).
  change (N_level (S k)) with (N_step k (N_level k)).
  rewrite IH. unfold MKF.old7.Rayline7.step, MKF.rayline7.Rayline7.step.
  rewrite all_rows_same. reflexivity.
Qed.

Lemma ins_same : forall x l, O_ins x l = N_ins x l.
Proof.
  intros x l. induction l as [|y t IH]; [reflexivity|].
  change (O_ins x (y :: t)) with ((x :: y :: t) :: map (cons y) (O_ins x t)).
  change (N_ins x (y :: t)) with ((x :: y :: t) :: map (cons y) (N_ins x t)).
  rewrite IH. reflexivity.
Qed.

Lemma perms_same : forall l, O_perms l = N_perms l.
Proof.
  induction l as [|x t IH]; [reflexivity|].
  change (O_perms (x :: t)) with (flat_map (O_ins x) (O_perms t)).
  change (N_perms (x :: t)) with (flat_map (N_ins x) (N_perms t)).
  rewrite IH. apply flat_map_ext. intros a. apply ins_same.
Qed.

Definition five_same :=
  conj cfg_of_same (conj all_rows_same (conj level_same (conj ins_same perms_same))).
Print Assumptions five_same.
