(* EVERY32_Statement.v: what each function of this kernel gives on every 32-bit pattern. Definitions only, no proof.
   Written by the assistant (Claude Opus 5.6) on 2026-12-29, before any proof of it. A proof is written against this
   file and EV_Model.v only after the owner has given the sha256 of both.

   WHY. The published statements speak of real numbers, or of 64-bit numbers inside a stated range. None says what comes
   out for a minus sign, a zero, an infinity, a NaN or an input past the end of exp. A caller holds 32 bits and needs 32
   bits back, always the same. The texts W_... of EV_Model.v are such functions, in steps on 32-bit whole numbers alone.

   IN WORDS. A result is RIGHT for a real number r when it is r rounded once to a binary32 number, to nearest, ties to
   even: from 2^128 - 2^103 on an infinity with the sign of r; and where it is a zero, the zero with the sign that is
   named. ONE says that at most one pattern is right for r. So any other text that is right too, on any machine, gives
   the same 32 bits.
   EXACT:   floor32, ceil32: the whole number itself, not rounded, with the sign of the input; an infinity as it is.
   RIGHT:   sqrt32, rsqrt32, hypot32c: right on every pattern, without a condition.
   CLEAR:   exp32d, log32c, and sin32c and cos32c in their ranges: right wherever the true value is clear of the point
            halfway between two binary32 numbers (clear32 of raise32's statement). It was measured there on every input,
            and is not proved, that each is clear. If all are clear (RAISE32_CLEAR), they are right on all of them.
   BESIDE:  the same four, with no condition: a finite binary32 number, one of the two beside the true value; and
            where the true value is a binary32 number, that number itself. So nothing exact is ever missed.
   SPECIAL: each NaN gives 7FC00000. The other special cases follow IEEE 754-2019, clause 9.2.1:
              sqrt32   -0 gives -0, a number below 0 the NaN, +infinity itself
              rsqrt32  +0 and -0 give +infinity and -infinity, a number below 0 the NaN, +infinity gives +0
              exp32d   -infinity gives +0, +infinity itself
              log32c   +0 and -0 give -infinity, a number below 0 the NaN, +infinity itself
              sin32c, cos32c   an infinity gives the NaN; so does each number outside the range: they refuse
              hypot32c an infinity beside anything, also a NaN, gives +infinity
   The ranges in radians: sin32c up to 13176795 / 2^23 in size, the first binary32 number above pi/2; cos32c up to
   13176794 / 2^22, the last one below pi.

   WHAT IS NOT STATED. That every input is clear. That a C text, a compiler, a processor or a graphics card does what
   the models do. Exception flags; NaN payloads; signalling NaNs; another rounding mode. That IEEE 754 says what SPECIAL
   says is a reading. The sine and cosine in turns, which other folders cover. Anything about time. *)
From Coq Require Import Reals ZArith.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import RAISE32_Statement.
From MKF.sf64 Require Import SFW_Statement.
From MKF.sf64f Require Import SFC_Statement.
From MKF.every32 Require Import EV_Model.
Open Scope R_scope.

(* the number of a 32-bit pattern, by Flocq's own reading of patterns; its sign bit; its real value *)
Definition num32 (u : Z) : binary_float 24 128 := dec 8 23 P32 E32 X32 u.
Definition neg32 (u : Z) : bool := Bsign (num32 u).
Definition real32 (u : Z) : R := B2R (num32 u).
Definition word32 (u : Z) : Prop := pattern 8 23 u.
Definition fin32 (u : Z) : Prop := word32 u /\ is_finite (num32 u) = true.

(* the pattern q is right for r; s is the sign of a zero *)
Definition right32 (r : R) (s : bool) (q : Z) : Prop :=
  word32 q /\
  (Rabs r < OVF32 -> is_finite (num32 q) = true /\ real32 q = RN32 r /\ (RN32 r = 0 -> neg32 q = s)) /\
  (OVF32 <= Rabs r -> num32 q = B754_infinity (Rlt_bool r 0)).

(* the pattern q is one of the two beside r, and r itself where r is a binary32 number *)
Definition beside32 (r : R) (q : Z) : Prop :=
  fin32 q /\ faithful32 r (real32 q) /\ (format32 r -> real32 q = r).

Definition EV_ONE : Prop := forall (r : R) (s : bool) (p q : Z), right32 r s p -> right32 r s q -> p = q.

(* ---- each NaN gives the one NaN; what the infinities give ---- *)

Definition ends (F : Z -> Z) (at_plus at_minus : Z) : Prop :=
  (forall u : Z, word32 u -> num32 u = B754_nan -> F u = QNAN32) /\ F PINF32 = at_plus /\ F NINF32 = at_minus.
(* a number below zero gives the one NaN *)
Definition refuses_below (F : Z -> Z) : Prop := forall u : Z, fin32 u -> real32 u < 0 -> F u = QNAN32.
Definition MZERO32 : Z := 2147483648.   (* 80000000, minus zero *)

(* ---- exact ---- *)

Definition EV_FLOOR : Prop := ends W_floor32 PINF32 NINF32 /\ forall u : Z, fin32 u ->
  fin32 (W_floor32 u) /\ real32 (W_floor32 u) = IZR (Zfloor (real32 u)) /\ neg32 (W_floor32 u) = neg32 u.
Definition EV_CEIL : Prop := ends W_ceil32 PINF32 NINF32 /\ forall u : Z, fin32 u ->
  fin32 (W_ceil32 u) /\ real32 (W_ceil32 u) = IZR (Zceil (real32 u)) /\ neg32 (W_ceil32 u) = neg32 u.

(* ---- right, without a condition ---- *)

Definition EV_SQRT : Prop := ends W_sqrt32 PINF32 QNAN32 /\ refuses_below W_sqrt32 /\
  forall u : Z, fin32 u -> 0 <= real32 u -> right32 (sqrt (real32 u)) (neg32 u) (W_sqrt32 u).
Definition EV_RSQRT : Prop := ends W_rsqrt32 0%Z QNAN32 /\ refuses_below W_rsqrt32 /\
  W_rsqrt32 0 = PINF32 /\ W_rsqrt32 MZERO32 = NINF32 /\
  forall u : Z, fin32 u -> 0 < real32 u -> right32 (/ sqrt (real32 u)) false (W_rsqrt32 u).
Definition infinite32 (u : Z) : Prop := u = PINF32 \/ u = NINF32.
Definition EV_HYPOT : Prop := forall u v : Z, word32 u -> word32 v ->
  (infinite32 u \/ infinite32 v -> W_hypot32c u v = PINF32) /\
  (~ infinite32 u -> ~ infinite32 v -> num32 u = B754_nan \/ num32 v = B754_nan -> W_hypot32c u v = QNAN32) /\
  (fin32 u -> fin32 v ->
   right32 (sqrt (real32 u * real32 u + real32 v * real32 v)) false (W_hypot32c u v)).

(* ---- right where clear ---- *)

(* f on the patterns whose number is in dom: beside it always; right if in the range of raise32 it is clear within e *)
Definition clear_right (dom range : R -> Prop) (e : R) (f : R -> R) (s : Z -> bool) (F : Z -> Z) : Prop :=
  forall u : Z, fin32 u -> dom (real32 u) ->
  (range (real32 u) -> beside32 (f (real32 u)) (F u)) /\
  ((range (real32 u) -> clear32 e (f (real32 u))) -> right32 (f (real32 u)) (s u) (F u)).

Definition plus_zero (u : Z) : bool := false.
Definition exp_clear : R := 5 * bpow radix2 (-55).
Definition log_clear : R := 73 * bpow radix2 (-64).
Definition wave_clear : R := 9 * bpow radix2 (-59).

(* exp: every number; past the two ends of the range there is no condition *)
Definition EV_EXP : Prop := ends W_exp32d PINF32 0%Z /\
  clear_right (fun _ => True) exp_range exp_clear exp plus_zero W_exp32d.
Definition EV_LOG : Prop := ends W_log32c PINF32 QNAN32 /\ refuses_below W_log32c /\
  W_log32c 0 = NINF32 /\ W_log32c MZERO32 = NINF32 /\
  clear_right (fun x => 0 < x) ln_range log_clear ln plus_zero W_log32c.
(* the sine of a small number is right without a condition *)
Definition small_free (x : R) : Prop := sine_range x /\ bpow radix2 (-12) < Rabs x.
Definition EV_SIN : Prop := ends W_sin32c QNAN32 QNAN32 /\
  (forall u : Z, fin32 u -> ~ sine_range (real32 u) -> W_sin32c u = QNAN32) /\
  (forall u : Z, fin32 u -> Rabs (real32 u) <= bpow radix2 (-12) -> W_sin32c u = u) /\
  clear_right sine_range small_free wave_clear sin neg32 W_sin32c.
Definition EV_COS : Prop := ends W_cos32c QNAN32 QNAN32 /\
  (forall u : Z, fin32 u -> ~ cosine_range (real32 u) -> W_cos32c u = QNAN32) /\
  clear_right cosine_range cosine_range wave_clear cos plus_zero W_cos32c.

(* ---- if every input is clear, the four are right on all of them ---- *)

Definition right_on (dom : R -> Prop) (f : R -> R) (s : Z -> bool) (F : Z -> Z) : Prop :=
  forall u : Z, fin32 u -> dom (real32 u) -> right32 (f (real32 u)) (s u) (F u).
Definition EV_ALL_RIGHT : Prop := RAISE32_CLEAR ->
  right_on (fun _ => True) exp plus_zero W_exp32d /\ right_on (fun x => 0 < x) ln plus_zero W_log32c /\
  right_on sine_range sin neg32 W_sin32c /\ right_on cosine_range cos plus_zero W_cos32c.

(* what comes out is a pattern of 32 bits, whatever goes in *)
Definition stays (F : Z -> Z) : Prop := forall u : Z, word32 u -> word32 (F u).
Definition EV_WORDS : Prop :=
  stays W_floor32 /\ stays W_ceil32 /\ stays W_sqrt32 /\ stays W_rsqrt32 /\ stays W_exp32d /\ stays W_log32c /\
  stays W_sin32c /\ stays W_cos32c /\ forall u v : Z, word32 u -> word32 v -> word32 (W_hypot32c u v).

Definition EVERY32 : Prop :=
  EV_ONE /\ EV_WORDS /\ EV_FLOOR /\ EV_CEIL /\ EV_SQRT /\ EV_RSQRT /\ EV_HYPOT /\ EV_EXP /\ EV_LOG /\
  EV_SIN /\ EV_COS /\ EV_ALL_RIGHT.
