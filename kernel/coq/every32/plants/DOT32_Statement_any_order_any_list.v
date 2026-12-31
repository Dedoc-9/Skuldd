(* DOT32_Statement.v: what dot32 gives. Definitions only, no proof. Written by the assistant (Claude Opus 5.6) on
   2026-12-29, before any proof of it. A proof is written against this file, DOT_Model.v, EV_Model.v and
   EVERY32_Statement.v only after the owner has given the sha256 of each.

   IN WORDS. For any list of at most 65,535 pairs of 32-bit patterns:
   RIGHT:  if every number is finite, the result is the exact sum of the exact products, rounded once to the nearest
           binary32 number, ties to even; from 2^128 - 2^103 on in size the infinity of its sign; an exact zero gives
           +0, and a sum that is not zero but rounds to zero keeps its sign.
   BAD:    if any number is an infinity or a NaN, also one that is multiplied by zero, the result is 7FC00000. This is
           not how IEEE 754 treats an infinity.
   ORDER:  the 75 words, and so the result, do not depend on the order of the terms.
   SPLIT:  a sum may be split in two parts anywhere; the joined words of the parts are the words of the whole. By using
           it again, any split over any number of threads gives the same 32 bits.
   NOWRAP: no word is ever cut: each of the 75 words is the plain sum of what the terms gave to it, below 2^32.

   The number of terms counts the whole sum, all parts together.

   WHAT IS NOT STATED. That dot32.h, a compiler, a processor or a graphics card does what the model does. More than
   65,535 terms. Another rounding mode. Anything about time. *)
From Coq Require Import Reals ZArith List Permutation.
From Flocq Require Import Core.
From MKF.every32 Require Import EV_Model EVERY32_Statement DOT_Model.
Import ListNotations.
Open Scope R_scope.

Definition terms : Set := list (Z * Z).
Definition words32 (l : terms) : Prop := Forall (fun p => word32 (fst p) /\ word32 (snd p)) l.
Definition all_finite (l : terms) : Prop := Forall (fun p => fin32 (fst p) /\ fin32 (snd p)) l.
Definition short (l : terms) : Prop := (Z.of_nat (length l) <= 65535)%Z.

(* the exact sum of the exact products, a real number *)
Definition exact_dot (l : terms) : R := fold_right (fun p r => real32 (fst p) * real32 (snd p) + r) 0 l.
Definition below_zero (r : R) : bool := Rlt_bool r 0.

Definition DOT_RIGHT : Prop := forall l : terms, all_finite l -> short l ->
  right32 (exact_dot l) (below_zero (exact_dot l)) (W_dot32 l).
Definition DOT_BAD : Prop := forall l : terms, words32 l -> short l -> ~ all_finite l -> W_dot32 l = QNAN32.
Definition DOT_ORDER : Prop := forall l k : terms, length l = length k -> d32_sum l = d32_sum k.
Definition DOT_SPLIT : Prop := forall l k : terms, d32_sum (l ++ k) = d32_join (d32_sum l) (d32_sum k).
Definition DOT_NOWRAP : Prop := forall (l : terms) (i : Z), words32 l -> short l -> (0 <= i < 75)%Z ->
  let plain := fold_right (fun p z => d32_gives (d32_term (fst p) (snd p)) i + z)%Z 0%Z l in
  at_word (d32_sum l) i = plain /\ (0 <= plain < 2 ^ 32)%Z.

Definition DOT32 : Prop := DOT_RIGHT /\ DOT_BAD /\ DOT_ORDER /\ DOT_SPLIT /\ DOT_NOWRAP.
