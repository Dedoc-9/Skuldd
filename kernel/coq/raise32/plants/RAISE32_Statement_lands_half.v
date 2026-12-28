(* The RAISE32 statement, version 2 (2026-12-24): exp32d, log32c, sin32c and cos32c, the corrected forms of exp32,
   log32, sin32 and cos32. Author: the assistant. Definitions only: no proof script, nothing assumed. The functions are
   the expressions of Steps.v, computed here with the operations of IEEE 754 binary64, rounding to nearest, ties to
   even, as Flocq defines them.

   HISTORY. The error bounds were proved in scratch on 2026-12-23, for the same expressions on real numbers. Version 1
   of this file was written on 2026-12-24, before any proof was moved to it, and proved that day. Version 2 was written
   after that proof: sections 1 to 5 below are version 1's; sections 6 and 7 (LANDS and CR_OF_CLEAR) are new and were
   written before their proofs; the comment on the measurement is corrected.

   IN WORDS. A unit is 2^-53 of the true value v. For every finite binary64 number b that is a binary32 number of the
   function's range:
   - the result is a finite binary64 number, and it is one of the two binary32 numbers beside v, or v itself where v is
     a binary32 number (faithful32);
   - if v is clear, it is the binary32 number nearest to v, ties to even. Clear means that everything within e |v| of v
     rounds to one binary32 number: no point halfway between two neighbouring ones is that close;
   - LANDS: it is a finite binary32 number: in the format, and at most the largest one in size.
   e is 5/4 of a unit for exp, 73/2048 (below 0.0357) for ln, and 9/64 (below 0.1407) for sine and cosine.
   SMALL: for |x| at most 2^-12 the sine's result is the nearest number, with no condition; it is x itself.
   ENDS: above exp's range e^x is past 2^128 - 2^103, so an infinity is the nearest answer; below it e^x is under half
   of the smallest binary32 number, so 0 is.
   CR_OF_CLEAR: if every input of the four ranges is clear (CLEAR), then on every one of them the result is the binary32
   number nearest to v.

   MEASURED, NOT PROVED: that CLEAR holds. On 2026-12-23 two integer programs of different construction measured how far
   v lies from the nearest halfway point, on every input of the ranges but |x| < 2^-64 (exp), |x| < 2^-12 (sine and
   cosine) and x = 1 (ln). There it is at least 33 units, by an argument, and ln 1 is 0. The closest inputs, measured
   once more with 80 digits, figures cut off: exp 1.2791 units at -14.56709 (bits C16912CD), ln 0.03647 at 1.27837837e23
   (bits 65D890D3), sine 2.6319 at 0.475609273 (bits 3EF3830F), cosine 0.9095 at 0.00881955586 (bits 3C107FE6). Each is
   more than its e. This file names CLEAR and does not say that it holds.

   WHAT THIS DOES NOT SAY. Nothing about inputs outside the ranges (the expressions hold no range test, and there the
   result can be wrong), infinities, NaN, the sign of a zero result, exception flags or another rounding mode, nor about
   a compiler, a processor or a program that computes the expressions. *)
From Coq Require Import Reals ZArith.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps.
Open Scope R_scope.

(* 1. The ranges: binary32 numbers between two ends. The sine's end is the first binary32 number above pi/2; the
   cosine's is the last one below pi. *)
Definition exp_range (x : R) : Prop :=
  format32 x /\ - (13627828 * bpow radix2 (-17)) <= x <= 11629079 * bpow radix2 (-17).
Definition ln_range (x : R) : Prop := format32 x /\ 0 < x < bpow radix2 128.
Definition sine_range (x : R) : Prop := format32 x /\ Rabs x <= 13176795 * bpow radix2 (-23).
Definition cosine_range (x : R) : Prop := format32 x /\ Rabs x <= 13176794 * bpow radix2 (-22).

(* 2. A value is clear when everything within e |v| of it rounds to one binary32 number. *)
Definition clear32 (e v : R) : Prop := RN32 (v - e * Rabs v) = RN32 (v + e * Rabs v).

(* 3. What each function does: f is the true function, G the computed one. *)
Definition raised (range : R -> Prop) (e : R) (f : R -> R) (G : b64 -> b64) : Prop :=
  forall b : b64, is_finite b = true -> range (B2R b) ->
  is_finite (G b) = true /\ faithful32 (f (B2R b)) (B2R (G b)) /\
  (clear32 e (f (B2R b)) -> B2R (G b) = RN32 (f (B2R b))).

Definition RAISE32_EXP : Prop := raised exp_range (5 * bpow radix2 (-55)) exp (G_exp32d ieee_steps).
Definition RAISE32_LOG : Prop := raised ln_range (73 * bpow radix2 (-64)) ln (G_log32c ieee_steps).
Definition RAISE32_SIN : Prop := raised sine_range (9 * bpow radix2 (-59)) sin (G_sin32c ieee_steps).
Definition RAISE32_COS : Prop := raised cosine_range (9 * bpow radix2 (-59)) cos (G_cos32c ieee_steps).

(* 4. The small inputs of the sine, without the condition. *)
Definition RAISE32_SMALL : Prop :=
  forall b : b64, is_finite b = true -> format32 (B2R b) -> Rabs (B2R b) <= bpow radix2 (-12) ->
  B2R (G_sin32c ieee_steps b) = B2R b /\ RN32 (sin (B2R b)) = B2R b.

(* 5. The two ends of exp. *)
Definition RAISE32_ENDS : Prop :=
  (forall x : R, format32 x -> 11629079 * bpow radix2 (-17) < x -> bpow radix2 128 - bpow radix2 103 < exp x) /\
  (forall x : R, format32 x -> x < - (13627828 * bpow radix2 (-17)) -> exp x < bpow radix2 (-150)).

(* 6. The result is a finite binary32 number. *)
Definition lands (range : R -> Prop) (G : b64 -> b64) : Prop :=
  forall b : b64, is_finite b = true -> range (B2R b) -> finite32 (B2R (G b)) /\ Rabs (B2R (G b)) <= bpow radix2 127.
Definition RAISE32_LANDS : Prop :=
  lands exp_range (G_exp32d ieee_steps) /\ lands ln_range (G_log32c ieee_steps) /\
  lands sine_range (G_sin32c ieee_steps) /\ lands cosine_range (G_cos32c ieee_steps).

(* 7. The one fact that is measured, CLEAR, and what follows from it: the nearest number on every input. *)
Definition all_clear (range : R -> Prop) (e : R) (f : R -> R) : Prop := forall x : R, range x -> clear32 e (f x).
Definition RAISE32_CLEAR : Prop :=
  all_clear exp_range (5 * bpow radix2 (-55)) exp /\ all_clear ln_range (73 * bpow radix2 (-64)) ln /\
  all_clear sine_range (9 * bpow radix2 (-59)) sin /\ all_clear cosine_range (9 * bpow radix2 (-59)) cos.
Definition nearest (range : R -> Prop) (f : R -> R) (G : b64 -> b64) : Prop :=
  forall b : b64, is_finite b = true -> range (B2R b) -> B2R (G b) = RN32 (f (B2R b)).
Definition RAISE32_CR : Prop :=
  nearest exp_range exp (G_exp32d ieee_steps) /\ nearest ln_range ln (G_log32c ieee_steps) /\
  nearest sine_range sin (G_sin32c ieee_steps) /\ nearest cosine_range cos (G_cos32c ieee_steps).
Definition RAISE32_CR_OF_CLEAR : Prop := RAISE32_CLEAR -> RAISE32_CR.

Definition RAISE32 : Prop :=
  RAISE32_EXP /\ RAISE32_LOG /\ RAISE32_SIN /\ RAISE32_COS /\ RAISE32_SMALL /\ RAISE32_ENDS /\ RAISE32_LANDS /\
  RAISE32_CR_OF_CLEAR.
