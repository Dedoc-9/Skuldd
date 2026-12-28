(* SinGoals.v: what is proved about sin32c on the way to RAISE32_Statement.v: above 2^-12 in size it keeps sin x as a
   pair that is rounded once (LOG32C_ROUND) and is within 2^-56 of sin x, relative; up to 2^-12 it returns x.
   Definitions only; each proposition is proved in SinProof.v. *)
From Coq Require Import Reals ZArith.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.raise32 Require Import Steps LogGoals.
Open Scope R_scope.

(* the published range, above 2^-12 *)
Definition sin_range (x : R) : Prop := format32 x /\ bpow radix2 (-12) < Rabs x <= 13176795 * bpow radix2 (-23).
(* the sum that the text keeps in two parts *)
Definition sin_sum (x : R) : R := let (a, b) := sin_parts model_steps x in a + b.

(* the two parts are a pair that is rounded once (LOG32C_ROUND) *)
Definition SIN32C_PAIR : Prop := forall x : R, sin_range x -> let (a, b) := sin_parts model_steps x in pair64 a b.

(* the error, relative *)
Definition sn_err : R := bpow radix2 (-56).
Definition SIN32C_BOUND : Prop := forall x : R, sin_range x -> Rabs (sin_sum x - sin x) <= sn_err * Rabs (sin_sum x).

(* the test, and what it gives *)
Definition sn_tested (x : R) : Prop :=
  RN32 (sin_sum x - sn_err * Rabs (sin_sum x)) = RN32 (sin_sum x + sn_err * Rabs (sin_sum x)).
Definition SIN32C_TEST : Prop := T32 -> forall x : R, sin_range x -> sn_tested x -> g_sin32c x = RN32 (sin x).

(* never worse than the neighbour *)
Definition SIN32C_FAITHFUL : Prop := T32 -> F32_REL -> forall x : R, sin_range x -> faithful32 (sin x) (g_sin32c x).

(* up to 2^-12 the answer is x, and x is the nearest *)
Definition SIN32C_TINY : Prop := forall x : R, format32 x -> Rabs x <= bpow radix2 (-12) ->
  g_sin32c x = x /\ RN32 (sin x) = x.

Definition SIN32C_ALL : Prop := SIN32C_PAIR /\ SIN32C_BOUND /\ SIN32C_TEST /\ SIN32C_FAITHFUL /\ SIN32C_TINY.
