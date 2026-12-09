(* CRQ_Value_Statement.v, version 1. Written by the assistant, 2026-11-29 (UTC). It is a statement only under the
   owner's sha256 of this file (R1); a copy without that record is a draft. Nothing is proved here.

   WHY IT EXISTS. SINCOS32_CR_Statement.v (version 2) reads a 32-bit pattern in words of its own and lists under WHAT
   IT TRUSTS that this reading is the one IEEE 754 gives the binary32 interchange format. This file states that the
   reading is Flocq's: the value it gives a finite pattern is the value Flocq's formalisation of IEEE 754 gives the
   same pattern. It is item V2-1, option (a), of the Turn 306 sheet of 2026-11-29 (sha256
   8f51585ba9e869a86710978771febeb66030545f70002291e6734cd2605e3a9a). It changes no byte of version 2.

   THE FILE THIS STATEMENT IS ABOUT, by its sha256, so that this file's own hash fixes it and the files it names:
     sincos32c/SINCOS32_CR_Statement.v   42f909c6a2c510fcfa833e44afb1ba4fc4581c7e2750b2e7413c857e4e783bd5

   WHAT IS STATED. CRQ_VALUE_FLOCQ: for every finite pattern p, value32 p is the real number Flocq's Binary.B2R, at
   precision 24 and exponent bound 128, gives the float that Flocq's Bits.b32_of_bits decodes from p. They are the
   two library functions through which the tier's bits32 statement reads a pattern (its dec32 and val32).

   WHAT IS NOT STATED.
   - Anything at a pattern that is not finite. There B2R gives 0 and value32 gives another number; no clause of
     version 2 uses value32 there.
   - Anything at an integer outside [0, 2^32).
   - That the sign bit, the infinities or the NaNs are read as Flocq reads them: only the value of a finite pattern.
   - Anything about the kernel crq: this is a statement about the reading of patterns alone.
   WHAT IT TRUSTS. That Flocq's Bits.b32_of_bits and Binary.B2R are IEEE 754's decoding and value of a binary32
   pattern, and that Coq's real numbers are the real numbers. *)
From Coq Require Import ZArith Reals.
From Flocq Require Binary Bits.
From MKF.sincos32c Require Import SINCOS32_CR_Statement.

(* CRQ_VALUE_FLOCQ: at every finite pattern, the value version 2 reads is the value Flocq reads *)
Definition CRQ_VALUE_FLOCQ : Prop :=
  forall p : Z, finite_pattern32 p -> value32 p = Rdefinitions.Ropp (@Binary.B2R 24 128 (Bits.b32_of_bits p)).
