(* SFQ_Statement.v: what is claimed of the model's division and square root, written before any proof of it. Ruling
   PO-3 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only.

   NOTHING HERE IS PROVED. Each statement is a proposition with a name. It is a statement only under the owner's sha256
   of this file and of SFQ_Model.v; without that it is a draft.

   WHAT IS STATED.
     SFQ_DIV      at every word size and format within the limits of SFW_Statement.v, for every pair of patterns: the
                  pattern of the quotient that Flocq's Bdiv gives, rounded to nearest with ties to even, and the one
                  quiet NaN of sf64.h where there is no such number. A number that is not zero over a zero is an
                  infinity with the sign of the two.
     SFQ_ROOT     the same for the square root and Flocq's Bsqrt. The root of a zero is that zero, sign and all; the
                  root of a number below zero is the quiet NaN.
     SFQ_64       both at 32-bit words, the five-step count and the 64-bit format.
     SFQ_RANGE    with 32-bit words, each exponent or count expression that the two reach has a value from 0 to
                  2^32 - 1, and each shift that they reach moves a word by 0 to 31 places.

   WHAT IS NOT STATED. Nothing about the C text itself: that sf64.h does what the model does is a reading and tests. How
   many turns the loops take is in the model's text and is not a statement; that fewer would not do is shown by a wrong
   version in the tests. Nothing about another step, a compiler, a processor or a GPU. *)
From Coq Require Import ZArith List Bool.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFQ_Model.
Open Scope Z_scope.

Definition flocq_div (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (a b : Z) : Z :=
  enc eb fb (@BinarySingleNaN.Bdiv (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE
               (dec eb fb Hfb Heb Hmax a) (dec eb fb Hfb Heb Hmax b)).

Definition flocq_root (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (a : Z) : Z :=
  enc eb fb (@BinarySingleNaN.Bsqrt (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE
               (dec eb fb Hfb Heb Hmax a)).

Definition DIV_AT (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (g : cfg) (w : Z) : Prop := forall a b : Z, pattern eb fb a -> pattern eb fb b ->
  fst (div_run g fair_q w eb fb a b) = flocq_div eb fb Hfb Heb Hmax a b.

Definition ROOT_AT (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (g : cfg) (w : Z) : Prop := forall a : Z, pattern eb fb a ->
  fst (root_run g fair_q w eb fb a) = flocq_root eb fb Hfb Heb Hmax a.

Definition SFQ_DIV : Prop :=
  forall (w eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)),
  limits w eb fb -> DIV_AT eb fb Hfb Heb Hmax (honest w) w.

Definition SFQ_ROOT : Prop :=
  forall (w eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)),
  limits w eb fb -> ROOT_AT eb fb Hfb Heb Hmax (honest w) w.

Definition SFQ_64 : Prop :=
  forall (Hfb : 0 < 52) (Heb : 0 < 11) (Hmax : 52 + 1 < 2 ^ (11 - 1)),
  DIV_AT 11 52 Hfb Heb Hmax honest32 32 /\ ROOT_AT 11 52 Hfb Heb Hmax honest32 32.

Definition SFQ_RANGE : Prop :=
  forall eb fb a b : Z, limits 32 eb fb -> pattern eb fb a -> pattern eb fb b ->
  Forall in_range (snd (div_run honest32 fair_q 32 eb fb a b)) /\
  Forall in_range (snd (root_run honest32 fair_q 32 eb fb a)).
