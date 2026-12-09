(* CRQ_Unfold.v: the one-step unfoldings of the two recursions that version 2 of the statements writes with the
   standard library's recursor list_rect in CRQ_Kernel.v (horner) and CRQ_NoWrap_Statement.v (horner_c): each at
   an empty list, at a list of one constant and at a list of two or more. Each equation is proved alone, by
   conversion: both sides are the same term once list_rect has taken one step. The proofs written for version 1
   used "cbn [horner_c horner]" and two lemmas closed by reflexivity where these equations are used now.
   Nothing here is assumed. Written by the assistant, 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_NoWrap_Statement.
Import ListNotations.
Local Open Scope Z_scope.

(* ---- horner (CRQ_Kernel.v) ---- *)

Lemma horner_nil : forall W : Z, horner [] W = 0.
Proof. intro W. reflexivity. Qed.

Lemma horner_one : forall c W : Z, horner [c] W = c.
Proof. intros c W. reflexivity. Qed.

Lemma horner_cons : forall (c d : Z) (r : list Z) (W : Z),
  horner (c :: d :: r) W = c - mulhi (horner (d :: r) W) W.
Proof. intros c d r W. reflexivity. Qed.

(* ---- horner_c (CRQ_NoWrap_Statement.v) ---- *)

Lemma horner_c_nil : forall W : Z, horner_c [] W = Some 0.
Proof. intro W. reflexivity. Qed.

Lemma horner_c_one : forall c W : Z, horner_c [c] W = word 128 c.
Proof. intros c W. reflexivity. Qed.

Lemma horner_c_cons : forall (c c2 : Z) (rest : list Z) (W : Z), horner_c (c :: c2 :: rest) W =
  bind (horner_c (c2 :: rest) W) (fun g => bind (mulhi_c g W) (fun t => sub 128 c t)).
Proof. intros c c2 rest W. reflexivity. Qed.
