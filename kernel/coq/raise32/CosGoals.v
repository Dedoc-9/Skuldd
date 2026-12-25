(* CosGoals.v: what is proved about cos32c on the way to RAISE32_Statement.v: it keeps cos x as a pair that is rounded
   once (LOG32C_ROUND) and is within 2^-56 of cos x, relative; for a larger x it takes the sine of pi/2 - |x|, with
   pi/2 in two parts. Definitions only; each proposition is proved in CosProof.v. *)
From Coq Require Import Reals ZArith.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.raise32 Require Import Steps LogGoals.
Open Scope R_scope.

(* the published range *)
Definition cos_range (x : R) : Prop := format32 x /\ Rabs x <= 13176794 * bpow radix2 (-22).
(* the sum that the text keeps in two parts *)
Definition cos_sum (x : R) : R := let (a, b) := cos_parts model_steps x in a + b.

(* the two parts are a pair that is rounded once (LOG32C_ROUND) *)
Definition COS32C_PAIR : Prop := forall x : R, cos_range x -> let (a, b) := cos_parts model_steps x in pair64 a b.

(* the error, relative *)
Definition cs_err : R := bpow radix2 (-56).
Definition COS32C_BOUND : Prop := forall x : R, cos_range x -> Rabs (cos_sum x - cos x) <= cs_err * Rabs (cos_sum x).

(* the test, and what it gives *)
Definition cs_tested (x : R) : Prop :=
  RN32 (cos_sum x - cs_err * Rabs (cos_sum x)) = RN32 (cos_sum x + cs_err * Rabs (cos_sum x)).
Definition COS32C_TEST : Prop := T32 -> forall x : R, cos_range x -> cs_tested x -> g_cos32c x = RN32 (cos x).

(* never worse than the neighbour *)
Definition COS32C_FAITHFUL : Prop := T32 -> F32_REL -> forall x : R, cos_range x -> faithful32 (cos x) (g_cos32c x).

Definition COS32C_ALL : Prop := COS32C_PAIR /\ COS32C_BOUND /\ COS32C_TEST /\ COS32C_FAITHFUL.
