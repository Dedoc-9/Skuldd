(* SFX_Statement.v, draft 1: what it would mean that the printed C text of the 64-bit steps is the model of them.
   Written by the lead (Claude Opus 5.6) on 2026-12-23 (UTC), under ruling PO-3 (a). A DRAFT: propositions only, no
   proof, no axiom. It becomes a statement by the owner's sha256 of it, of SFX_C.v, of SFX_Add.v and of SFX_Steps.v.

   IN WORDS. Take any two (or one) patterns of the format, as pairs of 32-bit words. Run the function of the program
   by the meaning of SFX_C.v. Then it hands back exactly the words the model hands back. Since that meaning gives no
   value to a shift by 32 places or more, nor to a name without a value, the sentence also says that neither happens.
   The programs' text is what SFX_C.v's printer makes of the same data.

   WHAT IS NOT STATED. That a compiler's C is the meaning of SFX_C.v (that is what remains to be read and tested), and
   that the printer writes what the meaning reads. Nothing about tools/sf64/sf64.h, which was written by hand; the
   printed text is compared with it by tests. Nothing about speed.
   WHAT IT RESTS ON. The models SFW_Model.v, SFS_Model.v, SFM_Model.v and SFQ_Model.v, whose own statements say that
   they give the standard's results. *)
From Coq Require Import ZArith List Bool String.
From MKF.sf64 Require Import SFW_Model.
From MKF.sf64 Require Import SFS_Model.
From MKF.sf64 Require Import SFM_Model.
From MKF.sf64 Require Import SFQ_Model.
From MKF.sf64c Require Import SFX_C SFX_Add SFX_Steps.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

Definition word (x : Z) : Prop := 0 <= x < W.
Definition two (r : Z * Z) : option (list Z) := Some [fst r; snd r].

(* each step of the program of the 64-bit format is the model's step *)
Definition SFX_ADD : Prop := forall ah al bh bl : Z, word ah -> word al -> word bh -> word bl ->
  call prog64 "sfx_add" [ah; al; bh; bl; 52; 11] = two (fst (add_words honest32 32 11 52 ah al bh bl)).
Definition SFX_SUB : Prop := forall ah al bh bl : Z, word ah -> word al -> word bh -> word bl ->
  call prog64 "sfx_sub" [ah; al; bh; bl; 52; 11] = two (fst (sub_words honest32 32 11 52 ah al bh bl)).
Definition SFX_NEG : Prop := forall ah al : Z, word ah -> word al ->
  call prog64 "sfx_flip" [ah; al; 52; 11] = two (fst (flip 32 11 52 ah al)).
Definition SFX_ABS : Prop := forall ah al : Z, word ah -> word al ->
  call prog64 "sfx_mag" [ah; al; 52; 11] = two (fst (mag_words 32 11 52 ah al)).
Definition SFX_CMP : Prop := forall ah al bh bl : Z, word ah -> word al -> word bh -> word bl ->
  call prog64 "sfx_cmp3" [ah; al; bh; bl; 52; 11] = Some [fst (cmp3 32 11 52 ah al bh bl)].
Definition SFX_WIDEN : Prop := forall a : Z, word a ->
  call prog64 "sfx_conv" [0; a; 23; 8; 52; 11] = two (fst (conv_words honest32 32 8 23 11 52 0 a)).
Definition SFX_NARROW : Prop := forall ah al : Z, word ah -> word al ->
  call prog64 "sfx_conv" [ah; al; 52; 11; 23; 8] = two (fst (conv_words honest32 32 11 52 8 23 ah al)).
Definition SFX_MUL : Prop := forall ah al bh bl : Z, word ah -> word al -> word bh -> word bl ->
  call prog64 "sfx_mul" [ah; al; bh; bl] = two (fst (mul_words honest32 fair_mul 32 11 52 ah al bh bl)).
Definition SFX_DIV : Prop := forall ah al bh bl : Z, word ah -> word al -> word bh -> word bl ->
  call prog64 "sfx_div" [ah; al; bh; bl] = two (fst (div_words honest32 fair_q 32 11 52 ah al bh bl)).
Definition SFX_SQRT : Prop := forall ah al : Z, word ah -> word al ->
  call prog64 "sfx_sqrt" [ah; al] = two (fst (root_words honest32 fair_q 32 11 52 ah al)).

(* no name is declared twice in a function, and none is written that was not declared *)
Definition SFX_TIDY : Prop := all_tidy prog64 = true.

Definition SFX_ALL : Prop :=
  SFX_TIDY /\ SFX_ADD /\ SFX_SUB /\ SFX_NEG /\ SFX_ABS /\ SFX_CMP /\ SFX_WIDEN /\ SFX_NARROW /\ SFX_MUL /\ SFX_DIV /\
  SFX_SQRT.
