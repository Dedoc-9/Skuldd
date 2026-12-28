(* The RSQRT32CR statement, written before its proof in this folder (2026-12-24). Author: the assistant. The model is
   p32's: Flocq's FLT formats, binary64 as FLT(-1074, 53) and binary32 as FLT(-149, 24), both without an upper exponent
   bound, so no overflow, and the sign of a zero is not seen.

   RSQRT32_CR: on every binary32 input x with 0 < x < 2^128, the rsqrt32 graph of p32 (Graphs.v, g_rsqrt32) returns the
   binary32 round-to-nearest-even of the exact 1 / sqrt x: it is correctly rounded. RSQRT32 (p32) states the weaker
   faithful rounding of the same graph and stays as it is.
   RSQRT32_BASE: the same on the binary32 numbers of [1, 4) alone; there are 2^24 of them.
   RSQRT32_SPLIT: the second gives the first. Every positive binary32 number is a number of [1, 4) times a power of
   four, and the graph and the exact answer both scale by powers of two.

   Which of the three a gate proves, and how, is said beside that gate and not here. Nothing is claimed for x = 0, for
   x < 0, or for infinities and NaN. *)
From Coq Require Import Reals.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
Open Scope R_scope.

Definition RSQRT32_CR : Prop :=
  forall x : R, format32 x -> 0 < x < bpow radix2 128 -> g_rsqrt32 x = RD32 (/ sqrt x).

Definition RSQRT32_BASE : Prop :=
  forall r : R, format32 r -> 1 <= r < 4 -> g_rsqrt32 r = RN32 (/ sqrt r).

Definition RSQRT32_SPLIT : Prop := RSQRT32_BASE -> RSQRT32_CR.
