(* The SQRT32CR statement, written before its proof (2026-12-05). Author: the assistant. The model is p32's: Flocq's
   FLT formats, binary64 as FLT(-1074, 53) and binary32 as FLT(-149, 24), both without an upper exponent bound, so no
   overflow, and the sign of a zero is not seen.

   SQRT32_CR: on every binary32 input x with 0 <= x, the sqrt32 graph of p32 (Graphs.v, g_sqrt32) returns the binary32
   round-to-nearest-even of the exact square root of x: it is correctly rounded. SQRT32 (p32) states the weaker
   faithful rounding of the same graph on the same inputs and stays as it is. Nothing is claimed for x < 0, where
   Coq's square root is 0 and a machine's square root returns NaN. *)
From Coq Require Import Reals.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
Open Scope R_scope.

Definition SQRT32_CR : Prop :=
  forall x : R, format32 x -> 0 <= x -> g_sqrt32 x = RN32 (sqrt x).
