(* LogGoals.v: what is proved about log32c on the way to RAISE32_Statement.v. It keeps ln x as a sum of two binary64
   numbers, a exact and b small, that is not rounded. LOG32C_ROUND: the last step rounds such a sum once, for every
   pair, so the sine and the cosine use it too. LOG32C_BOUND: the sum is within 9 2^-61 of ln x, relative. Definitions
   only; each proposition is proved in OneRound.v or LogProof.v. *)
From Coq Require Import Reals ZArith.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.raise32 Require Import Steps.
Open Scope R_scope.

(* a positive finite binary32 number *)
Definition pos32 (x : R) : Prop := format32 x /\ 0 < x < bpow radix2 128.
(* the sum that the text keeps in two parts *)
Definition lg_sum (x : R) : R := let (a, b) := lg_parts model_steps x in a + b.

(* a pair whose second part is small and is zero or not tiny *)
Definition pair64 (a b : R) : Prop :=
  format64 a /\ format64 b /\ Rabs b <= Rabs a /\ (b = 0 \/ bpow radix2 (-700) <= Rabs b).

(* one rounding, for every pair *)
Definition LOG32C_ROUND : Prop := T32 -> forall a b : R, pair64 a b -> narrow2 model_steps a b = RN32 (a + b).

(* the two parts of log32c are such a pair *)
Definition LOG32C_PAIR : Prop := forall x : R, pos32 x -> let (a, b) := lg_parts model_steps x in pair64 a b.

(* the error, relative *)
Definition lg_err : R := 9 * bpow radix2 (-61).
Definition LOG32C_BOUND : Prop := forall x : R, pos32 x -> Rabs (lg_sum x - ln x) <= lg_err * Rabs (lg_sum x).

(* the test, and what it gives *)
Definition tested (x : R) : Prop :=
  RN32 (lg_sum x - lg_err * Rabs (lg_sum x)) = RN32 (lg_sum x + lg_err * Rabs (lg_sum x)).
Definition LOG32C_TEST : Prop := T32 -> forall x : R, pos32 x -> tested x -> g_log32c x = RN32 (ln x).

(* never worse than the neighbour *)
Definition LOG32C_FAITHFUL : Prop := T32 -> F32_REL -> forall x : R, pos32 x -> faithful32 (ln x) (g_log32c x).

Definition LOG32C_ALL : Prop := LOG32C_ROUND /\ LOG32C_PAIR /\ LOG32C_BOUND /\ LOG32C_TEST /\ LOG32C_FAITHFUL.
