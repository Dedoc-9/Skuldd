(* SFW_Statement.v: three statements about the model of sf64.h's addition, written before any proof of them. Ruling
   ZS-4 (a) of 2026-12-22. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only.

   NOTHING HERE IS PROVED. Each statement is a proposition with a name. What has been computed about them, on finitely
   many cases, is in SFW_WorldA.v, SFW_WorldB.v, SFW_Vec.v, SFW_More.v and SFW_Plants.v.

   STATEMENT 1, SFW_ADD. At every word size and format within the limits, and for every pair of patterns, the model
   gives the pattern of the sum that Flocq's Bplus gives, rounded to nearest with ties to even, and the one quiet NaN
   of sf64.h (sign 0, exponent field all ones, fraction 2^(fb-1)) where that sum is not a number. The case w = 32,
   eb = 11, fb = 52 is the 64-bit addition.
   STATEMENT 2, SFW_CLZ. The five-step count of sf64.h gives the number of leading zeros of every nonzero 32-bit word:
   the number c with 2^(31-c) <= x < 2^(32-c).
   STATEMENT 3, SFW_RANGE. With 32-bit words, in every format within the limits and for every pair of patterns, each
   exponent or count expression that the addition reaches has a value from 0 to 2^32 - 1, and each shift that it reaches
   moves a word by 0 to 31 places. The model used is the one with the five-step count.

   WHAT THEY DO NOT SAY. Nothing about the C text itself: that sf64.h does what the model does is a checked reading
   (TABLE-SFW.tsv) and tests. Nothing about subtraction or any other operation, a compiler, a processor or a GPU. *)
From Coq Require Import ZArith List Bool.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model.
Open Scope Z_scope.

(* the word sizes and formats spoken of *)
Definition limits (w eb fb : Z) : Prop :=
  2 <= fb <= 2 * w - 6 /\ eb <= 13 /\ eb + 1 <= w /\ 1 + eb + fb <= 2 * w /\ fb + 1 < 2 ^ (eb - 1).

Definition pattern (eb fb x : Z) : Prop := 0 <= x < 2 ^ (1 + eb + fb).

(* ---- Flocq's side ---- *)

(* the number that a pattern stands for, by Flocq's own reading of patterns; every NaN is the same *)
Definition dec (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x : Z)
  : BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)) :=
  Binary.B2BSN (fb + 1) (2 ^ (eb - 1)) (Bits.binary_float_of_bits fb eb Hfb Heb Hmax x).

(* the pattern of a number, field by field as Flocq's bits_of_binary_float does it; NaN is the one of sf64.h *)
Definition enc (eb fb : Z) (x : BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1))) : Z :=
  match x with
  | BinarySingleNaN.B754_zero s => Bits.join_bits fb eb s 0 0
  | BinarySingleNaN.B754_infinity s => Bits.join_bits fb eb s 0 (2 ^ eb - 1)
  | BinarySingleNaN.B754_nan => Bits.join_bits fb eb false (2 ^ (fb - 1)) (2 ^ eb - 1)
  | BinarySingleNaN.B754_finite s m e _ =>
      if 2 ^ fb <=? Z.pos m
      then Bits.join_bits fb eb s (Z.pos m - 2 ^ fb) (e - (3 - 2 ^ (eb - 1) - (fb + 1)) + 1)
      else Bits.join_bits fb eb s (Z.pos m) 0
  end.

Definition flocq_add (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (a b : Z) : Z :=
  enc eb fb (@BinarySingleNaN.Bplus (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NA
               (dec eb fb Hfb Heb Hmax a) (dec eb fb Hfb Heb Hmax b)).

(* ---- statement 1 ---- *)

Definition SFW_ADD_AT (w eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) : Prop :=
  forall a b : Z, pattern eb fb a -> pattern eb fb b ->
  add_pat (honest w) w eb fb a b = flocq_add eb fb Hfb Heb Hmax a b.

Definition SFW_ADD : Prop :=
  forall (w eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)),
  limits w eb fb -> SFW_ADD_AT w eb fb Hfb Heb Hmax.

(* ---- statement 2 ---- *)

Definition leading_zeros_32 (x c : Z) : Prop := 0 <= c <= 31 /\ 2 ^ (31 - c) <= x < 2 ^ (32 - c).

Definition SFW_CLZ_OF (count : Z -> Z) : Prop := forall x : Z, 0 < x < 2 ^ 32 -> leading_zeros_32 x (count x).

Definition SFW_CLZ : Prop := SFW_CLZ_OF (fun x => fst (clz_steps 16777216 x)).

(* ---- statement 3 ---- *)

Definition in_range (e : ev) : Prop :=
  match e with
  | Ex _ v => 0 <= v < 2 ^ 32
  | Sh _ n => 0 <= n <= 31
  end.

Definition SFW_RANGE_OF (g : cfg) : Prop :=
  forall eb fb a b : Z, limits 32 eb fb -> pattern eb fb a -> pattern eb fb b ->
  Forall in_range (add_log g 32 eb fb a b).

Definition SFW_RANGE : Prop := SFW_RANGE_OF honest32.
