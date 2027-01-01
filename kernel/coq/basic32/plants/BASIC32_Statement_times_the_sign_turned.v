(* BASIC32_Statement.v: plus, minus, times, divide, square root, comparison, sign, size and the steps between 32 and 64
   bits, on every pattern. Definitions only, no proof. Written by the assistant (Claude Opus 5.6) on 2026-12-31, before
   any proof about these patterns, as SV-31 (a) and SV-32 (a) order. The equations under PAIR were proved before, in
   scratch, for real numbers without overflow. A proof is written against this file only after the owner has given its
   sha256.

   WHY. The theorems of sf64 are stated for every format within its limits and speak of Flocq's operations. A caller
   holds 32 bits and asks: which 32 bits come back? This file says it for the basic operations as EVERY32 does for the
   functions.

   THE OPERATIONS are the whole-number steps of sf64, with 32-bit words, at the 32-bit format (8 bits of exponent, 23
   of fraction). The two steps between the widths are those of sf64f. No new text is introduced.

   IN WORDS. RIGHT for a real number r means what it means in EVERY32: r rounded once to a binary32 number, to nearest,
   ties to even; from 2^128 - 2^103 on in size the infinity with the sign of r; where the result is a zero, the zero
   with the sign that is named. EV_ONE says that at most one pattern is right.
   PLUS, MINUS, TIMES, DIVIDE: right for the true value of any two finite numbers, the divisor not zero.
   ROOT:     right for every finite number that is not below 0, and the same 32 bits as sqrt32 of EVERY32 on every
             pattern.
   ZERO:     where a result is zero, plus gives -0 only for -0 + -0, and minus only for -0 - +0; times and divide give
             the zero with the sign of the two signs together (minus if they differ); the root and TO 32 keep the sign.
   INFINITY: with a finite number added to it or taken from it, it stays; a finite number minus an infinity is the
             infinity of the other sign. Two like ones added, and two unlike ones subtracted, give the first one. Times
             a number that is not zero, and over any finite number, zero too, it is the infinity of the two signs
             together; so is a number that is not zero over a zero. A finite number over an infinity is the zero of the
             two signs together. The root of +infinity and the steps between the widths keep it.
   COMPARE:  0 if a is before b, 1 if they are level, 2 if a is after b, 3 if one of them is a NaN. The two zeros are
             level, and each infinity with itself; -infinity is before and +infinity after every other number.
   SIGN:     the top bit turned over. SIZE: the top bit cleared. Every other bit is kept, also of a NaN.
   TO 64:    the same number, exactly, with its sign.
   TO 32:    right for the 64-bit number. BACK: to 64 bits and back gives the same pattern, if it is no NaN.
   NAN:      apart from COMPARE, SIGN and SIZE, each NaN that goes in, and each case without an answer, gives the one
             NaN, 7FC00000 or, in 64 bits, 7FF8000000000000. Without an answer are: two unlike infinities added or two
             like ones subtracted, zero times an infinity, zero over zero, an infinity over an infinity, the root of a
             number below zero or of -infinity.
   PAIR:     an exact equation, with nothing rounded in it, between the numbers that go in, the answer and a rest. The
             rest is one more finite binary32 number:
               plus, minus, times   true value = answer + rest
               divide               a = answer * b + rest
               root                 a = answer * answer + rest
             Only for the first three do answer and rest together make up the true value. It is said where the numbers
             that go in and the answer are finite, the divisor is not zero and the number under the root is not below
             zero; for times where the product, for divide where a, and for the root where the number itself is zero or
             at least 2^-102 in size.

   WHAT IS NOT STATED. How the rest is computed: the rest is a number that exists, not a text that gives it. That the
   border 2^-102 cannot be lower. The sign of a rest that is zero. That a C text, a compiler, a processor or a graphics
   card does what the steps do. Exception flags; NaN payloads other than under SIGN and SIZE; signalling NaNs; another
   rounding mode. That this is IEEE 754 is a reading. a * b + c in one rounding. Anything about time. *)
From Coq Require Import Reals ZArith Bool.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.sf64 Require Import SFW_Model SFS_Model SFM_Model SFQ_Model SFW_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement.
From MKF.every32 Require Import EV_Model EVERY32_Statement.
Open Scope R_scope.

(* ---- the operations ---- *)

Definition W_add32 (a b : Z) : Z := add_pat honest32 32 8 23 a b.
Definition W_sub32 (a b : Z) : Z := fst (sub_run honest32 32 8 23 a b).
Definition W_mul32 (a b : Z) : Z := fst (mul_run honest32 fair_mul 32 8 23 a b).
Definition W_div32 (a b : Z) : Z := fst (div_run honest32 fair_q 32 8 23 a b).
Definition W_root32 (a : Z) : Z := fst (root_run honest32 fair_q 32 8 23 a).
Definition W_cmp32 (a b : Z) : Z := fst (cmp_run 32 8 23 a b).
Definition W_neg32 (a : Z) : Z := fst (neg_run 32 8 23 a).
Definition W_abs32 (a : Z) : Z := fst (abs_run 32 8 23 a).
Definition W_to64 : Z -> Z := widen32.
Definition W_to32 : Z -> Z := narrow32.

(* ---- names for patterns ---- *)

Definition nan32 (u : Z) : Prop := num32 u = B754_nan.
Definition inf_of (s : bool) : Z := if s then NINF32 else PINF32.
Definition zero_of (s : bool) : Z := if s then MZERO32 else 0%Z.
Definition unlike (a b : Z) : bool := xorb (neg32 a) (neg32 b).

(* the same names for 64-bit patterns; num64 is that of sf64f *)
Definition word64 (p : Z) : Prop := pattern 11 52 p.
Definition neg64 (p : Z) : bool := Bsign (num64 p).
Definition real64 (p : Z) : R := B2R (num64 p).
Definition fin64 (p : Z) : Prop := word64 p /\ is_finite (num64 p) = true.
Definition QNAN64 : Z := 9221120237041090560.    (* 7FF8000000000000 *)
Definition PINF64 : Z := 9218868437227405312.    (* 7FF0000000000000 *)
Definition NINF64 : Z := 18442240474082181120.   (* FFF0000000000000 *)

(* ---- the four operations with two numbers: a NaN, two infinities, one infinity, two finite numbers ---- *)

Definition BA_PLUS : Prop := forall a b : Z, word32 a -> word32 b ->
  (nan32 a \/ nan32 b -> W_add32 a b = QNAN32) /\
  (infinite32 a -> infinite32 b -> W_add32 a b = if (a =? b)%Z then a else QNAN32) /\
  (infinite32 a -> fin32 b -> W_add32 a b = a) /\
  (fin32 a -> infinite32 b -> W_add32 a b = b) /\
  (fin32 a -> fin32 b -> right32 (real32 a + real32 b) (neg32 a && neg32 b) (W_add32 a b)).

Definition BA_MINUS : Prop := forall a b : Z, word32 a -> word32 b ->
  (nan32 a \/ nan32 b -> W_sub32 a b = QNAN32) /\
  (infinite32 a -> infinite32 b -> W_sub32 a b = if (a =? b)%Z then QNAN32 else a) /\
  (infinite32 a -> fin32 b -> W_sub32 a b = a) /\
  (fin32 a -> infinite32 b -> W_sub32 a b = inf_of (negb (neg32 b))) /\
  (fin32 a -> fin32 b -> right32 (real32 a - real32 b) (neg32 a && negb (neg32 b)) (W_sub32 a b)).

Definition BA_TIMES : Prop := forall a b : Z, word32 a -> word32 b ->
  (nan32 a \/ nan32 b -> W_mul32 a b = QNAN32) /\
  (infinite32 a -> infinite32 b -> W_mul32 a b = inf_of (unlike a b)) /\
  (infinite32 a -> fin32 b -> W_mul32 a b = if Req_bool (real32 b) 0 then QNAN32 else inf_of (unlike a b)) /\
  (fin32 a -> infinite32 b -> W_mul32 a b = if Req_bool (real32 a) 0 then QNAN32 else inf_of (unlike a b)) /\
  (fin32 a -> fin32 b -> right32 (real32 a * real32 b) (negb (unlike a b)) (W_mul32 a b)).

Definition BA_DIVIDE : Prop := forall a b : Z, word32 a -> word32 b ->
  (nan32 a \/ nan32 b -> W_div32 a b = QNAN32) /\
  (infinite32 a -> infinite32 b -> W_div32 a b = QNAN32) /\
  (infinite32 a -> fin32 b -> W_div32 a b = inf_of (unlike a b)) /\
  (fin32 a -> infinite32 b -> W_div32 a b = zero_of (unlike a b)) /\
  (fin32 a -> fin32 b -> real32 b = 0 ->
   W_div32 a b = if Req_bool (real32 a) 0 then QNAN32 else inf_of (unlike a b)) /\
  (fin32 a -> fin32 b -> real32 b <> 0 -> right32 (real32 a / real32 b) (unlike a b) (W_div32 a b)).

(* ---- the root ---- *)

Definition BA_ROOT : Prop := ends W_root32 PINF32 QNAN32 /\ refuses_below W_root32 /\
  (forall u : Z, fin32 u -> 0 <= real32 u -> right32 (sqrt (real32 u)) (neg32 u) (W_root32 u)) /\
  (forall u : Z, word32 u -> W_root32 u = W_sqrt32 u).

(* ---- the comparison ---- *)

Definition before32 (a b : Z) : Prop :=
  (fin32 a /\ fin32 b /\ real32 a < real32 b) \/ (a = NINF32 /\ (fin32 b \/ b = PINF32)) \/ (fin32 a /\ b = PINF32).
Definition level32 (a b : Z) : Prop := (fin32 a /\ fin32 b /\ real32 a = real32 b) \/ (infinite32 a /\ b = a).
Definition BA_COMPARE : Prop := forall a b : Z, word32 a -> word32 b ->
  (0 <= W_cmp32 a b <= 3)%Z /\
  (W_cmp32 a b = 0%Z <-> before32 a b) /\ (W_cmp32 a b = 1%Z <-> level32 a b) /\
  (W_cmp32 a b = 2%Z <-> before32 b a) /\ (W_cmp32 a b = 3%Z <-> nan32 a \/ nan32 b).

(* ---- sign and size: the bits, and what they mean ---- *)

Definition BA_SIGN : Prop := forall u : Z, word32 u ->
  W_neg32 u = Z.lxor u 2147483648 /\ (nan32 u -> nan32 (W_neg32 u)) /\   (* 80000000 *)
  (fin32 u -> fin32 (W_neg32 u) /\ real32 (W_neg32 u) = - real32 u /\ neg32 (W_neg32 u) = negb (neg32 u)).
Definition BA_SIZE : Prop := forall u : Z, word32 u ->
  W_abs32 u = Z.land u 2147483647 /\ (nan32 u -> nan32 (W_abs32 u)) /\   (* 7FFFFFFF *)
  (fin32 u -> fin32 (W_abs32 u) /\ real32 (W_abs32 u) = Rabs (real32 u) /\ neg32 (W_abs32 u) = false).

(* ---- the steps between the widths ---- *)

Definition BA_TO64 : Prop :=
  (forall u : Z, word32 u -> nan32 u -> W_to64 u = QNAN64) /\ W_to64 PINF32 = PINF64 /\ W_to64 NINF32 = NINF64 /\
  forall u : Z, fin32 u -> fin64 (W_to64 u) /\ real64 (W_to64 u) = real32 u /\ neg64 (W_to64 u) = neg32 u.
Definition BA_TO32 : Prop :=
  (forall p : Z, word64 p -> num64 p = B754_nan -> W_to32 p = QNAN32) /\
  W_to32 PINF64 = PINF32 /\ W_to32 NINF64 = NINF32 /\
  forall p : Z, fin64 p -> right32 (real64 p) (neg64 p) (W_to32 p).
Definition BA_BACK : Prop := forall u : Z, word32 u -> ~ nan32 u -> W_to32 (W_to64 u) = u.

(* ---- the answer together with the rest ---- *)

Definition low_free (x : R) : Prop := x = 0 \/ bpow radix2 (-102) <= Rabs x.
(* r is g plus a finite binary32 number, exactly *)
Definition rest32 (r g : R) : Prop := exists t : Z, fin32 t /\ r = g + real32 t.

Definition BA_PAIR : Prop :=
  (forall a b : Z, fin32 a -> fin32 b -> fin32 (W_add32 a b) ->
   rest32 (real32 a + real32 b) (real32 (W_add32 a b))) /\
  (forall a b : Z, fin32 a -> fin32 b -> fin32 (W_sub32 a b) ->
   rest32 (real32 a - real32 b) (real32 (W_sub32 a b))) /\
  (forall a b : Z, fin32 a -> fin32 b -> fin32 (W_mul32 a b) -> low_free (real32 a * real32 b) ->
   rest32 (real32 a * real32 b) (real32 (W_mul32 a b))) /\
  (forall a b : Z, fin32 a -> fin32 b -> real32 b <> 0 -> fin32 (W_div32 a b) -> low_free (real32 a) ->
   rest32 (real32 a) (real32 (W_div32 a b) * real32 b)) /\
  (forall a : Z, fin32 a -> 0 <= real32 a -> low_free (real32 a) ->
   rest32 (real32 a) (real32 (W_root32 a) * real32 (W_root32 a))).

(* ---- what comes out is a pattern of the right width, whatever goes in ---- *)

Definition stays2 (F : Z -> Z -> Z) : Prop := forall a b : Z, word32 a -> word32 b -> word32 (F a b).
Definition BA_WORDS : Prop :=
  stays2 W_add32 /\ stays2 W_sub32 /\ stays2 W_mul32 /\ stays2 W_div32 /\ stays W_root32 /\ stays W_neg32 /\
  stays W_abs32 /\ (forall u : Z, word32 u -> word64 (W_to64 u)) /\ (forall p : Z, word64 p -> word32 (W_to32 p)).

Definition BASIC32 : Prop :=
  BA_WORDS /\ BA_PLUS /\ BA_MINUS /\ BA_TIMES /\ BA_DIVIDE /\ BA_ROOT /\ BA_COMPARE /\ BA_SIGN /\ BA_SIZE /\
  BA_TO64 /\ BA_TO32 /\ BA_BACK /\ BA_PAIR.
