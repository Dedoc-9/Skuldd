(* SFX_IEEE_Statement.v: what the printed C text of the 64-bit steps computes, said in the standard's terms.
   Definitions only, no proof. Written by the assistant (Claude Opus 5.6) on 2026-12-28. A proof is written against
   this file only after the owner has given its sha256.

   WHY IT IS HERE. SFX_Statement.v says that the program prog64 does what the models of the steps do, and the statement
   files of the folder sf64 say that the models give the standard's results. This file joins the two, so that a reader
   need not know the models: 64-bit patterns go in as pairs of 32-bit words, and the standard's result comes out.

   IN WORDS.
   1. SFX_PRINTED. The file printed/sfx64.inc is what the printer of SFX_C.v writes for prog64, byte for byte.
   2. SFX_IEEE. Take any 64-bit patterns a and b, each handed over as its high and its low word, and run a function of
      prog64 by the meaning of SFX_C.v. Then it hands back the two words of
      - sfx_add, sfx_sub, sfx_mul, sfx_div, sfx_sqrt: the sum, the difference, the product, the quotient and the square
        root, as Flocq's Bplus, Bminus, Bmult, Bdiv and Bsqrt define them, rounded to nearest with ties to even; where
        the result is not a number, the one quiet NaN of the pattern 0x7FF8000000000000;
      - sfx_flip, sfx_mag: a pattern of the number with the other sign, and of its absolute value;
      - sfx_conv from 32 to 64 bits: the pattern of the same number;
      and sfx_cmp3 hands back 0, 1, 2 or 3 for less, equal, greater and "one of them is not a number"; and sfx_conv from
      64 to 32 bits hands back, in the second of its two words, the pattern of the number rounded to 32 bits.

   WHAT EACH PART RESTS ON, asked of Coq part by part with Print Assumptions on 2026-12-28.
   - SFX_ALL of SFX_Statement.v, with its proof: no axiom. It ties the printed program to the models of the folder sf64,
     which are steps on whole numbers and name neither Flocq nor a real number. SFX_PRINTED: no axiom.
   - SFX_IEEE: four axioms of Coq's library, sig_forall_dec, sig_not_dec, classic and functional_extensionality_dep. The
     statement itself brings them along, because Flocq's numbers are defined over Coq's real numbers; so do the theorems
     of the folder sf64 that it leans on.
   The gate of the folder looks at the closing theorem, which holds all parts together, and so it shows the four.

   WHAT IS NOT STATED. That a C compiler gives the text the meaning of SFX_C.v: that is to be read and tested. That the
   text parses as the program it was printed from. What the first word of the conversion to 32 bits holds. Which NaN
   sfx_flip and sfx_mag give for a NaN. Nothing about tools/sf64/sf64.h, which was written by hand. Nothing about
   exception flags or other roundings, and nothing about the time a step takes. *)
From Coq Require Import ZArith List Bool String.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.sf64 Require Import SFW_Statement SFS_Statement SFM_Statement SFQ_Statement.
From MKF.sf64c Require Import SFX_C SFX_Add SFX_Steps SFX_Statement SFX_File.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

(* ---- 1: the printed text ---- *)

Definition SFX_PRINTED : Prop := ptext prog64 = sfx64_file.

(* ---- 2: what the functions give ---- *)

(* a 64-bit pattern as its high and its low word *)
Definition halves (p : Z) : list Z := [p / 2 ^ 32; p mod 2 ^ 32].

(* the formats, by the widths of fraction and exponent, as the program's functions take them *)
Definition fmt64 : list Z := [52; 11].
Definition fmt32 : list Z := [23; 8].

(* the function f on the numbers vs hands back the two words of the pattern p *)
Definition hands (f : string) (vs : list Z) (p : Z) : Prop := call prog64 f vs = Some (halves p).

Definition SFX_IEEE : Prop :=
  forall (H1 : 0 < 52) (H2 : 0 < 11) (H3 : 52 + 1 < 2 ^ (11 - 1))
         (K1 : 0 < 23) (K2 : 0 < 8) (K3 : 23 + 1 < 2 ^ (8 - 1)),
  (forall a b : Z, pattern 11 52 a -> pattern 11 52 b ->
     hands "sfx_add" (halves a ++ halves b ++ fmt64) (flocq_add 11 52 H1 H2 H3 a b) /\
     hands "sfx_sub" (halves a ++ halves b ++ fmt64) (flocq_sub 11 52 H1 H2 H3 a b) /\
     hands "sfx_mul" (halves a ++ halves b) (flocq_mul 11 52 H1 H2 H3 a b) /\
     hands "sfx_div" (halves a ++ halves b) (flocq_div 11 52 H1 H2 H3 a b) /\
     call prog64 "sfx_cmp3" (halves a ++ halves b ++ fmt64) =
       Some [code (BinarySingleNaN.Bcompare (number 11 52 H1 H2 H3 a) (number 11 52 H1 H2 H3 b))]) /\
  (forall a : Z, pattern 11 52 a ->
     hands "sfx_sqrt" (halves a) (flocq_root 11 52 H1 H2 H3 a) /\
     (exists p : Z, pattern 11 52 p /\ hands "sfx_flip" (halves a ++ fmt64) p /\
        number 11 52 H1 H2 H3 p = BinarySingleNaN.Bopp (number 11 52 H1 H2 H3 a)) /\
     (exists p : Z, pattern 11 52 p /\ hands "sfx_mag" (halves a ++ fmt64) p /\
        number 11 52 H1 H2 H3 p = BinarySingleNaN.Babs (number 11 52 H1 H2 H3 a)) /\
     (exists h : Z, call prog64 "sfx_conv" (halves a ++ fmt64 ++ fmt32) =
        Some [h; enc 8 23 (rounded 8 23 K1 K3 _ _ (number 11 52 H1 H2 H3 a))])) /\
  (forall a : Z, pattern 8 23 a ->
     hands "sfx_conv" (halves a ++ fmt32 ++ fmt64) (enc 11 52 (rounded 11 52 H1 H3 _ _ (number 8 23 K1 K2 K3 a)))).
