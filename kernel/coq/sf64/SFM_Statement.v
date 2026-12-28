(* SFM_Statement.v: what is claimed of the model's multiplication, written before any proof of it. Ruling PO-3 (a) of
   2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only.

   NOTHING HERE IS PROVED. Each statement is a proposition with a name. It is a statement only under the owner's sha256
   of this file and of SFM_Model.v; without that it is a draft.

   WHAT IS STATED.
     SFM_MUL32    at every even word size from 2 up, the pair that mul32 gives is the exact product of two words.
     SFM_MUL64    at every even word size from 2 up, the four words that mul64 gives are the exact product of two pairs.
     SFM_MUL      at every even word size and format within the limits of SFW_Statement.v, for every pair of patterns:
                  the pattern of the product that Flocq's Bmult gives, rounded to nearest with ties to even, and the one
                  quiet NaN of sf64.h where there is no such number.
     SFM_MUL_64   the same at 32-bit words, the five-step count and the 64-bit format.
     SFM_RANGE    with 32-bit words, each exponent or count expression that the multiplication reaches has a value from
                  0 to 2^32 - 1, and each shift that it reaches moves a word by 0 to 31 places.

   WHAT IS NOT STATED. Nothing about the C text itself: that sf64.h does what the model does is a reading and tests.
   Odd word sizes: the half-words of mul32 need an even one. Nothing about another step, a compiler, a processor or a
   GPU. *)
From Coq Require Import ZArith List Bool.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFM_Model.
Open Scope Z_scope.

Definition a_word (w x : Z) : Prop := 0 <= x < 2 ^ w.
Definition even_word (w : Z) : Prop := 2 <= w /\ Z.even w = true.

Definition SFM_MUL32 : Prop := forall w a b : Z, even_word w -> a_word w a -> a_word w b ->
  let r := fst (mul32 w a b) in
  a_word w (fst r) /\ a_word w (snd r) /\ fst r * 2 ^ w + snd r = a * b.

Definition SFM_MUL64 : Prop := forall w ah al bh bl : Z, even_word w ->
  a_word w ah -> a_word w al -> a_word w bh -> a_word w bl ->
  let '(w3, w2, w1, w0) := fst (mul64 fair_mul w ah al bh bl) in
  a_word w w3 /\ a_word w w2 /\ a_word w w1 /\ a_word w w0 /\
  ((w3 * 2 ^ w + w2) * 2 ^ w + w1) * 2 ^ w + w0 = (ah * 2 ^ w + al) * (bh * 2 ^ w + bl).

Definition flocq_mul (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (a b : Z) : Z :=
  enc eb fb (@BinarySingleNaN.Bmult (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE
               (dec eb fb Hfb Heb Hmax a) (dec eb fb Hfb Heb Hmax b)).

Definition MUL_AT (g : cfg) (w eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) : Prop :=
  forall a b : Z, pattern eb fb a -> pattern eb fb b ->
  fst (mul_run g fair_mul w eb fb a b) = flocq_mul eb fb Hfb Heb Hmax a b.

Definition SFM_MUL : Prop :=
  forall (w eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)),
  limits w eb fb -> even_word w -> MUL_AT (honest w) w eb fb Hfb Heb Hmax.

Definition SFM_MUL_64 : Prop :=
  forall (Hfb : 0 < 52) (Heb : 0 < 11) (Hmax : 52 + 1 < 2 ^ (11 - 1)), MUL_AT honest32 32 11 52 Hfb Heb Hmax.

Definition SFM_RANGE : Prop :=
  forall eb fb a b : Z, limits 32 eb fb -> pattern eb fb a -> pattern eb fb b ->
  Forall in_range (snd (mul_run honest32 fair_mul 32 eb fb a b)).
