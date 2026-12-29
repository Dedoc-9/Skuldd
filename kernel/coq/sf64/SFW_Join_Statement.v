(* SFW_Join_Statement.v: two more statements about the model of sf64.h's addition, written before any proof of them.
   Scratch, private. Written by the lead (Claude Opus 5.6), 2026-12-23 (UTC). Definitions only.

   NOTHING HERE IS PROVED. SFW_Model.v and SFW_Statement.v are imported unchanged.

   WHY. Statement 1 (SFW_ADD) speaks of the model that counts leading zeros by their meaning. sf64.h counts them in five
   steps, and statement 2 (SFW_CLZ) speaks of that count alone. No statement in SFW_Statement.v says that the model WITH
   the five steps gives the right sum. These two say it.

   STATEMENT 4, SFW_ADD_32. With 32-bit words and the five-step count, in every format within the limits and for every
   pair of patterns, the model gives the pattern of the sum that Flocq's Bplus gives (to nearest, ties to even; the one
   quiet NaN of sf64.h where that sum is not a number).
   STATEMENT 5, SFW_ADD_64. The same for the 64-bit numbers alone: 11 exponent bits, 52 fraction bits, all pairs of
   64-bit patterns. It is a case of statement 4, written out because it is the one a reader asks for.

   WHAT THEY DO NOT SAY. Nothing about the C text itself, about any other operation, a compiler, a processor or a GPU. *)
From Coq Require Import ZArith.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
Open Scope Z_scope.

Definition SFW_ADD_32 : Prop :=
  forall (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)),
  limits 32 eb fb ->
  forall a b : Z, pattern eb fb a -> pattern eb fb b ->
  add_pat honest32 32 eb fb a b = flocq_add eb fb Hfb Heb Hmax a b.

Definition SFW_ADD_64 : Prop :=
  forall (Hfb : 0 < 52) (Heb : 0 < 11) (Hmax : 52 + 1 < 2 ^ (11 - 1)),
  forall a b : Z, 0 <= a < 2 ^ 64 -> 0 <= b < 2 ^ 64 ->
  add_pat honest32 32 11 52 a b = flocq_add 11 52 Hfb Heb Hmax a b.
