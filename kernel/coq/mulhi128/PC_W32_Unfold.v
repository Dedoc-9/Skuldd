(* PC_W32_Unfold.v: the unfolding equations of the contract's version 2 (ruling PF-1 (a)). Version 2 writes run,
   scoped, obligations, ser_body and uint_bytes with standard library recursors; each equation below is the step
   version 1's own definition took, and each holds by reflexivity. Proofs over version 2 rewrite with these instead
   of unfolding by cbn, so no proof term shows a recursor's body. Written by the assistant (Opus 5.5) on
   2026-12-09. Scratch. *)
From Coq Require Import ZArith NArith List.
From MKF.mulhi128 Require Import PC_W32_Contract.
Import ListNotations.
Open Scope Z_scope.

Lemma run_nil : forall env, run env [] = env.
Proof. reflexivity. Qed.

Lemma run_cons : forall env o r, run env (o :: r) = run (app env [eval_op env o]) r.
Proof. reflexivity. Qed.

Lemma scoped_nil : forall n, scoped n [] = True.
Proof. reflexivity. Qed.

Lemma scoped_cons : forall n o r,
  scoped n (o :: r) = (Forall (fun i => (i < n)%nat) (operands o) /\ scoped (S n) r).
Proof. reflexivity. Qed.

Lemma obligations_nil : forall env, obligations env [] = True.
Proof. reflexivity. Qed.

Lemma obligations_cons : forall env o r,
  obligations env (o :: r) = (op_ok env o /\ obligations (app env [eval_op env o]) r).
Proof. reflexivity. Qed.

Lemma uint_bytes_nil : uint_bytes Decimal.Nil = [].
Proof. reflexivity. Qed.

Lemma uint_bytes_D0 : forall r, uint_bytes (Decimal.D0 r) = Byte.x30 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D1 : forall r, uint_bytes (Decimal.D1 r) = Byte.x31 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D2 : forall r, uint_bytes (Decimal.D2 r) = Byte.x32 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D3 : forall r, uint_bytes (Decimal.D3 r) = Byte.x33 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D4 : forall r, uint_bytes (Decimal.D4 r) = Byte.x34 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D5 : forall r, uint_bytes (Decimal.D5 r) = Byte.x35 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D6 : forall r, uint_bytes (Decimal.D6 r) = Byte.x36 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D7 : forall r, uint_bytes (Decimal.D7 r) = Byte.x37 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D8 : forall r, uint_bytes (Decimal.D8 r) = Byte.x38 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma uint_bytes_D9 : forall r, uint_bytes (Decimal.D9 r) = Byte.x39 :: uint_bytes r.
Proof. reflexivity. Qed.

Lemma ser_body_nil : forall i, ser_body i [] = [].
Proof. reflexivity. Qed.

Lemma ser_body_cons : forall i o r,
  ser_body i (o :: r) =
  app (var i) (app (to_lb " = "%bytes) (app (op_name o) (app (op_rest o) (app NL (ser_body (S i) r))))).
Proof. reflexivity. Qed.
