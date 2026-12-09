(* SINCOS32_CR_Statement.v, version 2. Written by the assistant: drafted 2026-11-28, completed 2026-11-29 (UTC). It
   is a statement only under the owner's sha256 of this file (R1); a copy without that record is a draft. Nothing is
   proved here.

   WHAT IT SUCCEEDS. Version 1 of this file (sha256
   9bfe72c29fb7ccd6a9495a076aa0c48b4737bc0cdabc5bce5973ada17334051e, written 2026-11-27), whose statement was
   SINCOS32_CR. Version 1 and the proof files written for it stay as they are.
   WHAT CHANGED, by items CR-L1 to CR-L4, option (a) of each, of the Turn 305 sheet of 2026-11-28 (sha256
   c1d0307b75ec672f40e51e016003cb19f681997cd1a4c1e64b83a53d925f4ed7):
   - The statement of this file is SINCOS32_CR_OF_CLEAR: CRQ_CLEAR implies SINCOS32_CR (CR-L2, CR-L4). Version 1
     stated SINCOS32_CR with no premise. CRQ_CLEAR is defined in CRQ_Clear.v, named below by sha256.
   - Nothing written by the outside reviewer is imported or used (CR-L3). Version 1 imported the outside reviewer's
     file (sha256 252d947f415517bbd081a32bac13b0119605ba2547fa38936579e795a1d446a6) and took from it the required
     convention as one proposition of four parts, and its words for a pattern, a finite pattern and a pattern's
     value. Sections 2 and 3 below say all of that in this file's own words. The four parts map so:
       part (a), every pattern gives two patterns     CRQ_RANGE.
       the faithful half of part (b), the rounding    no clause of its own; CRQ_NEAREST gives it. Where a result's
                                                      value is strictly nearer to the exact number than the value
                                                      of every finite pattern of a different value, no finite
                                                      pattern's value lies strictly between the two. That step is
                                                      not written out as a clause.
       part (c), the sign of a zero                   CRQ_ZERO, in a form of its own: for either sign s, a sine
                                                      that is the zero of sign s makes s the input's sign bit, and
                                                      a cosine that is the zero of sign s makes s the plus sign.
       part (d), every infinity and every NaN         CRQ_NONFINITE.
     Version 1's second clause, CRQ_NEAREST, keeps its name and its form, in this file's words.
   - A pattern's value is written as sign times mantissa times a power of two (value32). That it is the number
     version 1's word for the value denoted is not stated here.
   - The kernel file is version 2 (CR-L1): horner there has no recursive definition of its own.

   THE FILES THIS STATEMENT IS ABOUT, each by its sha256, so that this file's own hash fixes all three:
     sincos32c/CRQ_Consts.v   3144f95ebfac66d557981de721e2c79c9b7f6bd95e5042e7c662ce2eb54d9842   the 29 constants
     sincos32c/CRQ_Kernel.v   fc95f005faae6da25c988b7b5261950aa72d2a72319dded3baee24d72630cce4   the kernel crq
     sincos32c/CRQ_Clear.v    11b0050517d1fdc839c9057ba8c275284e606e9be22ce17e55f2bec1483d57fd   CRQ_CLEAR

   WHAT IS STATED. SINCOS32_CR_OF_CLEAR: if CRQ_CLEAR holds, then SINCOS32_CR holds.
   CRQ_CLEAR (CRQ_Clear.v) says that for every folded argument un / 2^k of a turn in three stated ranges, the true
   sine and the true cosine each lie strictly between the two ties around one binary32 value, with a stated margin
   to spare. It is a finite check. This file does not say that it holds.
   SINCOS32_CR is four clauses about the integer turns kernel crq, read as two functions on 32-bit patterns:
     CRQ_RANGE      every pattern gives two patterns.
     CRQ_NEAREST    at every finite input each result is a finite pattern whose value is strictly nearer to
                    sin(2 pi x), or to cos(2 pi x), than the value of every finite pattern of a different value,
                    x being the input's value.
     CRQ_ZERO       at every pattern, a sine result that is a zero has the input's sign bit, and a cosine result
                    that is a zero is +0.
     CRQ_NONFINITE  every infinity and every NaN gives the pattern 7FC00000 twice. Ruling Q1, the owner's words:
                    "I rule: any infinite or NaN input returns the pattern 0x7FC00000, set on the integer bits."
   CRQ_NEAREST is what makes a result exact where the exact value is a binary32 number, and its value unique
   everywhere. It does not fix the sign of a zero; CRQ_ZERO does.
   The special values stand in the clauses as whole numbers of their own (0, 2147483648 and 2143289344), not as
   the kernel's constants: a clause does not follow a constant of the file it is about.

   HOW A PATTERN IS READ (section 2). A pattern is a whole number p with 0 <= p < 2^32. Its sign bit is bit 31, its
   biased exponent is bits 23 to 30, and its trailing field is bits 0 to 22. It is finite when its biased exponent
   is not 255; 255 marks the infinities and the NaNs. Its value is its sign times its mantissa times 2 to the power
   of its exponent. Where the biased exponent is 0 (a zero or a subnormal number) the mantissa is the trailing
   field and the exponent is -149; elsewhere the mantissa is the trailing field plus 2^23 and the exponent is the
   biased exponent minus 150. value32 is defined on every integer; the clauses use it on finite patterns only.

   WHAT IS NOT STATED.
   - That CRQ_CLEAR holds, and so that SINCOS32_CR holds.
   - That crq meets the outside reviewer's statement of the convention. Under item CR-L3, option (a), that is for a
     later theorem of its own; this file imports nothing of that text. Version 1 stated the special values and the
     value of a pattern in words written without sight of the kernel; here they are the words of the kernel's
     author. That second, independent reading is not in this file.
   - That value32 is the value IEEE 754 gives a binary32 pattern: it is to be read. No link to Flocq's binary32
     encoding is stated.
   - That version 2's kernel returns what version 1's returned.
   - The convention's frozen stepped shape and its clause (e), as in version 1.
   - Any relation to the turns law's kernel: crq is a new function beside it, and nothing here says where the two
     agree.
   - Anything at an integer outside [0, 2^32).
   - Exception flags. Speed.
   - Anything about a C, HLSL or Orlog program. crq is defined on Coq's unbounded integers; that a program with
     128-bit words, or with 32-bit words, computes the same values is what the statements CRQ_NOWRAP and CRQL_LIMB
     say of two transcriptions, beside this file. A compiled program's agreement with crq is a measurement for
     that binary, not a clause.
   WHAT IT TRUSTS. That section 2 reads a pattern as IEEE 754's binary32 interchange format does. That Flocq's
   bpow radix2 e is 2 to the power e, and that Coq's sin, cos and PI are the real sine, cosine and pi. *)
From Coq Require Import ZArith Reals.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Clear.
Local Open Scope Z_scope.

(* 1. The kernel as two functions on patterns. *)

(* crq_sin: the sine's pattern for the input pattern p *)
Definition crq_sin (p : Z) : Z := fst (crq p).
(* crq_cos: the cosine's pattern for the input pattern p *)
Definition crq_cos (p : Z) : Z := snd (crq p).

(* 2. How a pattern is read. *)

(* pattern32: a 32-bit pattern, a whole number from 0 to 2^32 - 1 *)
Definition pattern32 (p : Z) : Prop := 0 <= p < 4294967296.
(* negative32: the sign bit, bit 31 *)
Definition negative32 (p : Z) : bool := Z.testbit p 31.
(* biased32: the biased exponent, bits 23 to 30 (8388608 is 2^23 and 256 is 2^8) *)
Definition biased32 (p : Z) : Z := (p / 8388608) mod 256.
(* trailing32: the trailing field, bits 0 to 22 *)
Definition trailing32 (p : Z) : Z := p mod 8388608.
(* finite_pattern32: a pattern that is neither an infinity nor a NaN *)
Definition finite_pattern32 (p : Z) : Prop := pattern32 p /\ biased32 p <> 255.
(* mant32: the mantissa, with its leading bit 2^23 unless the biased exponent is 0 *)
Definition mant32 (p : Z) : Z :=
  if Z.eqb (biased32 p) 0 then trailing32 p else (trailing32 p + 8388608)%Z.
(* expo32: the exponent of the mantissa's last bit *)
Definition expo32 (p : Z) : Z :=
  if Z.eqb (biased32 p) 0 then (-148)%Z else (biased32 p - 150)%Z.
(* value32: the real number a finite pattern denotes: sign times mantissa times 2^exponent *)
Definition value32 (p : Z) : R :=
  ((if negative32 p then -1 else 1) * (IZR (mant32 p) * bpow radix2 (expo32 p)))%R.
(* zero32 s: the zero of sign s: +0 is the pattern 00000000, and -0 is the pattern 80000000, which is 2147483648 *)
Definition zero32 (s : bool) : Z := if s then 2147483648 else 0.

(* 3. The clauses. *)

(* nearest_rounding32: out is a finite pattern whose value is strictly nearer to exact than the value of every
   finite pattern of a different value *)
Definition nearest_rounding32 (out : Z) (exact : R) : Prop :=
  finite_pattern32 out /\
  forall q : Z, finite_pattern32 q -> (value32 q <> value32 out)%R ->
    (Rabs (value32 out - exact) < Rabs (value32 q - exact))%R.

(* CRQ_RANGE: every pattern gives two patterns *)
Definition CRQ_RANGE : Prop :=
  forall p : Z, pattern32 p -> pattern32 (crq_sin p) /\ pattern32 (crq_cos p).

(* CRQ_NEAREST: at a finite input both results are the nearest patterns, strictly *)
Definition CRQ_NEAREST : Prop :=
  forall p : Z, finite_pattern32 p ->
    nearest_rounding32 (crq_sin p) (sin (2 * PI * value32 p))%R /\
    nearest_rounding32 (crq_cos p) (cos (2 * PI * value32 p))%R.

(* CRQ_ZERO: a sine that is the zero of sign s has s the input's sign bit; a cosine that is the zero of sign s has
   s false, so it is +0 *)
Definition CRQ_ZERO : Prop :=
  forall (p : Z) (s : bool), pattern32 p ->
    (crq_sin p = zero32 s -> s = negative32 p) /\ (crq_cos p = zero32 s -> s = false).

(* CRQ_NONFINITE: every infinity and every NaN gives 7FC00000, which is 2143289344, twice *)
Definition CRQ_NONFINITE : Prop :=
  forall p : Z, pattern32 p -> biased32 p = 255 -> crq_sin p = 2143289344 /\ crq_cos p = 2143289344.

(* SINCOS32_CR: the four clauses *)
Definition SINCOS32_CR : Prop := CRQ_RANGE /\ CRQ_NEAREST /\ CRQ_ZERO /\ CRQ_NONFINITE.

(* SINCOS32_CR_OF_CLEAR, the statement of this file: the finite check gives the four clauses *)
Definition SINCOS32_CR_OF_CLEAR : Prop := CRQ_CLEAR -> SINCOS32_CR.
