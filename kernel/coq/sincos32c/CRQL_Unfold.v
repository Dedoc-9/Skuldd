(* CRQL_Unfold.v: the one-step unfoldings of the eight recursions that version 2 of the statement CRQL_LIMB
   (CRQL_Limb_Statement.v) writes with the standard library's recursor list_rect: addat, carry_of, limbs_of,
   mul_row, mul_cols, sub_l, mul24_cols and horner_l, each at an empty list and at a list with a first element
   (addat also by its index, sub_l also by its second list, horner_l also at a list of one constant). Each
   equation is proved alone, by conversion: both sides are the same term once list_rect has taken one step. The
   right-hand sides are the cases of version 1's recursive definitions, so these nineteen equations also say that
   the list_rect forms compute as version 1's texts did, one step at a time. The proofs written for version 1 used
   "cbn [f]" where these equations are rewritten now.
   Nothing here is assumed. Written by the assistant, 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQL_Limb_Statement.
Import ListNotations.
Local Open Scope Z_scope.

(* ---- addat: col[j] += v ---- *)

Lemma addat_nil : forall (j : nat) (v : Z), addat j v [] = None.
Proof. intros j v. reflexivity. Qed.

Lemma addat_cons_O : forall (v c : Z) (rest : list Z),
  addat O v (c :: rest) = bind (add32 c v) (fun s => Some (s :: rest)).
Proof. intros v c rest. reflexivity. Qed.

Lemma addat_cons_S : forall (j : nat) (v c : Z) (rest : list Z),
  addat (S j) v (c :: rest) = bind (addat j v rest) (fun r => Some (c :: r)).
Proof. intros j v c rest. reflexivity. Qed.

(* ---- carry_of and limbs_of ---- *)

Lemma carry_of_nil : forall cy : Z, carry_of [] cy = Some cy.
Proof. intro cy. reflexivity. Qed.

Lemma carry_of_cons : forall (c : Z) (rest : list Z) (cy : Z),
  carry_of (c :: rest) cy = bind (add32 c cy) (fun s => carry_of rest (Z.shiftr s 16)).
Proof. intros c rest cy. reflexivity. Qed.

Lemma limbs_of_nil : forall cy : Z, limbs_of [] cy = Some [].
Proof. intro cy. reflexivity. Qed.

Lemma limbs_of_cons : forall (c : Z) (rest : list Z) (cy : Z),
  limbs_of (c :: rest) cy =
  bind (add32 c cy) (fun s => bind (limbs_of rest (Z.shiftr s 16)) (fun r => Some (Z.land s 65535 :: r))).
Proof. intros c rest cy. reflexivity. Qed.

(* ---- mul_row and mul_cols ---- *)

Lemma mul_row_nil : forall (ai : Z) (j : nat) (col : list Z), mul_row ai [] j col = Some col.
Proof. intros ai j col. reflexivity. Qed.

Lemma mul_row_cons : forall (ai bk : Z) (rest : list Z) (j : nat) (col : list Z),
  mul_row ai (bk :: rest) j col = bind (mul_step ai bk j col) (fun c => mul_row ai rest (S j) c).
Proof. intros ai bk rest j col. reflexivity. Qed.

Lemma mul_cols_nil : forall (bs : list Z) (i : nat) (col : list Z), mul_cols [] bs i col = Some col.
Proof. intros bs i col. reflexivity. Qed.

Lemma mul_cols_cons : forall (ai : Z) (rest bs : list Z) (i : nat) (col : list Z),
  mul_cols (ai :: rest) bs i col = bind (mul_row ai bs i col) (fun c => mul_cols rest bs (S i) c).
Proof. intros ai rest bs i col. reflexivity. Qed.

(* ---- sub_l ---- *)

Lemma sub_l_nil : forall (b : list Z) (bo : Z), sub_l [] b bo = Some [].
Proof. intros b bo. reflexivity. Qed.

Lemma sub_l_cons_nil : forall (x : Z) (a : list Z) (bo : Z), sub_l (x :: a) [] bo = Some [].
Proof. intros x a bo. reflexivity. Qed.

Lemma sub_l_cons : forall (x y : Z) (a b : list Z) (bo : Z),
  sub_l (x :: a) (y :: b) bo =
  bind (add32 x 65536) (fun t => bind (sub32 t y) (fun u => bind (sub32 u bo) (fun d =>
  bind (sub32 1 (Z.shiftr d 16)) (fun bo' => bind (sub_l a b bo') (fun r => Some (Z.land d 65535 :: r)))))).
Proof. intros x y a b bo. reflexivity. Qed.

(* ---- mul24_cols ---- *)

Lemma mul24_cols_nil : forall (u0 u1 : Z) (j : nat) (col : list Z), mul24_cols u0 u1 [] j col = Some col.
Proof. intros u0 u1 j col. reflexivity. Qed.

Lemma mul24_cols_cons : forall (u0 u1 tj : Z) (rest : list Z) (j : nat) (col : list Z),
  mul24_cols u0 u1 (tj :: rest) j col =
  bind (mul24_step u0 u1 tj j col) (fun c => mul24_cols u0 u1 rest (S j) c).
Proof. intros u0 u1 tj rest j col. reflexivity. Qed.

(* ---- horner_l ---- *)

Lemma horner_l_nil : forall W : list Z, horner_l [] W = None.
Proof. intro W. reflexivity. Qed.

Lemma horner_l_one : forall (c : Z) (W : list Z), horner_l [c] W = Some (limbs8 c).
Proof. intros c W. reflexivity. Qed.

Lemma horner_l_cons : forall (c c2 : Z) (rest W : list Z), horner_l (c :: c2 :: rest) W =
  bind (horner_l (c2 :: rest) W) (fun g => bind (mulhi_l g W) (fun t => sub_l (limbs8 c) t 0)).
Proof. intros c c2 rest W. reflexivity. Qed.
