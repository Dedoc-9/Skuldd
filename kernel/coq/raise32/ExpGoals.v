(* ExpGoals.v: what is proved about exp32d on the way to RAISE32_Statement.v: its number before the last rounding is
   within 1.25 units (of 2^-53) of e^x, what follows from that for the rounding, and the two ends of the range. The
   formula is read on real numbers here, where nothing overflows; Link.v ties it to the operations of IEEE 754.
   Definitions only; each proposition is proved in ExpBound.v or ExpProof.v. *)
From Coq Require Import Reals ZArith.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.raise32 Require Import Steps.
Open Scope R_scope.

(* the inputs of the statement; the expression holds no range test, and nothing is said here about others *)
Definition ex_low : R := - (13627828 * bpow radix2 (-17)).
Definition ex_top : R := 11629079 * bpow radix2 (-17).
Definition ex_dom (x : R) : Prop := format32 x /\ ex_low <= x <= ex_top.

(* 1.25 units *)
Definition ex_err : R := 5 * bpow radix2 (-55).
Definition EXP32D_BOUND : Prop := forall x : R, ex_dom x -> Rabs (ex_core model_steps x - exp x) <= ex_err * exp x.

(* the test, and what it gives *)
Definition tested (x : R) : Prop := RN32 (exp x - ex_err * exp x) = RN32 (exp x + ex_err * exp x).
Definition EXP32D_TEST : Prop := T32 -> forall x : R, ex_dom x -> tested x -> g_exp32d x = RN32 (exp x).

(* never worse than the neighbour *)
Definition EXP32D_FAITHFUL : Prop := T32 -> F32_REL -> forall x : R, ex_dom x -> faithful32 (exp x) (g_exp32d x).

(* the two ends *)
Definition EXP32D_ENDS : Prop :=
  (forall x : R, format32 x -> ex_top < x -> bpow radix2 128 - bpow radix2 103 < exp x) /\
  (forall x : R, format32 x -> x < ex_low -> exp x < bpow radix2 (-150)).

Definition EXP32D_ALL : Prop := EXP32D_BOUND /\ EXP32D_TEST /\ EXP32D_FAITHFUL /\ EXP32D_ENDS.
