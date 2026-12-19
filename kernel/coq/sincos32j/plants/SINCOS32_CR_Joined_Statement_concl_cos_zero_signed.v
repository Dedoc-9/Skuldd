(* SINCOS32_CR_Joined_Statement.v, version 1. Written by the assistant, 2026-12-18 (UTC). It is a statement only
   under the owner's sha256 of this file (R1); a copy without that record is a draft. Nothing is proved here.

   WHY IT EXISTS. SINCOS32_CR_Statement.v (version 2) speaks of the integer turns kernel crq on 32-bit patterns, in
   words of its own, and CRQ_Value_Statement.v (sha256
   5afda6fdeeee6f278d94c88cd179915c36907407ac5c66acfd9bc5818d0db377) says that its reading of a finite pattern's
   value is Flocq's. A consumer that works with values has to read both. This file joins them: it states the
   kernel's results on Flocq's binary32 floats, as values, so that it can be cited without reading bit patterns.
   It is item HT-2, option (a), of the sheet of 2026-12-14 (sha256
   9a4b232eaed1942f1da89a314698d5c3c778565728a876f6cf0bb4a7b3f706be), which puts the raise of the turns kernels to
   the nearest binary32 number ahead of the other raises. The kernel it speaks of is crq; the faithful kernel of
   the folder sincos32 is not raised. It changes no byte of any other file.

   THE FILES THIS STATEMENT IS ABOUT, each by its sha256, so that this file's own hash fixes all five:
     sincos32c/SINCOS32_CR_Statement.v   42f909c6a2c510fcfa833e44afb1ba4fc4581c7e2750b2e7413c857e4e783bd5
                                         crq_sin and crq_cos
     sincos32c/CRQ_Kernel.v   fc95f005faae6da25c988b7b5261950aa72d2a72319dded3baee24d72630cce4   the kernel crq
     sincos32c/CRQ_Consts.v   3144f95ebfac66d557981de721e2c79c9b7f6bd95e5042e7c662ce2eb54d9842   the 29 constants
     sincos32c/CRQ_Clear.v    11b0050517d1fdc839c9057ba8c275284e606e9be22ce17e55f2bec1483d57fd   CRQ_CLEAR
     f32/F32_Statement.v      098937171e5e6971ac673994cefaf10a0c8b678984a2c954934f6afe5580cc73   RN32

   WHAT IS STATED. SINCOS32_CR_JOINED_OF_CLEAR: if CRQ_CLEAR holds, then SINCOS32_CR_JOINED holds.
   CRQ_CLEAR (CRQ_Clear.v) is a finite check. This file does not say that it holds.
   The kernel is read as two functions on Flocq's binary32 floats. sinturn_cr x is the float that Flocq's
   Bits.b32_of_bits decodes from crq_sin of the pattern that Flocq's Bits.bits_of_b32 gives x; costurn_cr x is the
   same with crq_cos. A float here is any member of Flocq's Bits.binary32: a finite number, an infinity or a NaN.
   SINCOS32_CR_JOINED is three clauses:
     J_VALUE      at every finite x both results are finite, and their values are RN32 (sin (2 pi v)) and
                  RN32 (cos (2 pi v)), v being the value Flocq's Binary.B2R gives x.
     J_ZERO       at every finite x, a sine result whose value is 0 is the zero with the sign of x, and a cosine
                  result whose value is 0 is +0.
     J_NONFINITE  at every x that is not finite, which is every infinity and every NaN, both results are the
                  float that Flocq decodes from the pattern 7FC00000, which is 2143289344. That pattern is the
                  one the ruling quoted under CRQ_NONFINITE in SINCOS32_CR_Statement.v names.

   HOW RN32 IS READ. RN32 is the notation of F32_Statement.v: Flocq's round at radix 2, with the exponent function
   FLT_exp (-149) 24 and ties to even. It is a function from the real numbers to the real numbers, defined at
   every real number. It has no upper exponent bound, no infinity and no NaN, and the real numbers have one zero.
   J_VALUE states apart from its equations that each result is a finite float.

   WHAT IS NOT STATED.
   - That CRQ_CLEAR holds, and so that SINCOS32_CR_JOINED holds.
   - That an exact value is never halfway between two binary32 numbers. J_VALUE is an equation with RN32 and says
     nothing of ties. The strict form is the clause CRQ_NEAREST of SINCOS32_CR_Statement.v, on patterns.
   - When a result's value is 0. J_ZERO speaks of the sign of a result whose value is 0, whichever inputs give one.
   - Anything of a NaN beyond J_NONFINITE: the float it names has the sign and the payload Flocq decodes from
     7FC00000. The words quiet and signalling are not used, and nothing is said of exception flags.
   - The four clauses of SINCOS32_CR on patterns. They stay where they are; this file does not restate them, and it
     does not say that every pattern is some float's pattern.
   - Any relation to the faithful turns kernel of the folder sincos32: crq is another function, and nothing here
     says where the two agree.
   - Anything about an argument in radians: x is a number of turns.
   - Anything about a C, HLSL or Orlog program, a compiler or a host. Speed.
   WHAT IT TRUSTS. That Flocq's Bits.bits_of_b32 and Bits.b32_of_bits are IEEE 754's encoding and decoding of the
   binary32 interchange format, and that Flocq's Binary.B2R, Binary.is_finite and Binary.Bsign are the value, the
   finiteness and the sign IEEE 754 gives a binary32 datum. That Flocq's round with ZnearestE is rounding to
   nearest with ties to even. That Coq's sin, cos and PI are the real sine, cosine and pi, and that Coq's real
   numbers are the real numbers. *)
From Coq Require Import ZArith Reals.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.f32 Require Import F32_Statement.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement.
Local Open Scope R_scope.

(* 1. The kernel as two functions on Flocq's binary32 floats: encode, run crq, decode. *)
Definition sinturn_cr (x : Bits.binary32) : Bits.binary32 :=
  Bits.b32_of_bits (crq_sin (Bits.bits_of_b32 x)).
Definition costurn_cr (x : Bits.binary32) : Bits.binary32 :=
  Bits.b32_of_bits (crq_cos (Bits.bits_of_b32 x)).

(* 2. The clauses. *)

(* J_VALUE: finite in, finite out, and the values are the rounded exact values *)
Definition J_VALUE : Prop :=
  forall x : Bits.binary32, @Binary.is_finite 24 128 x = true ->
    @Binary.is_finite 24 128 (sinturn_cr x) = true /\
    @Binary.B2R 24 128 (sinturn_cr x) = RN32 (sin (2 * PI * @Binary.B2R 24 128 x)) /\
    @Binary.is_finite 24 128 (costurn_cr x) = true /\
    @Binary.B2R 24 128 (costurn_cr x) = RN32 (cos (2 * PI * @Binary.B2R 24 128 x)).

(* J_ZERO: a sine result of value 0 is the zero with the input's sign; a cosine result of value 0 is +0 *)
Definition J_ZERO : Prop :=
  forall x : Bits.binary32, @Binary.is_finite 24 128 x = true ->
    (@Binary.B2R 24 128 (sinturn_cr x) = 0 ->
       sinturn_cr x = @Binary.B754_zero 24 128 (@Binary.Bsign 24 128 x)) /\
    (@Binary.B2R 24 128 (costurn_cr x) = 0 ->
       costurn_cr x = @Binary.B754_zero 24 128 (@Binary.Bsign 24 128 x)).

(* J_NONFINITE: every infinity and every NaN gives the float of the pattern 7FC00000, which is 2143289344 *)
Definition J_NONFINITE : Prop :=
  forall x : Bits.binary32, @Binary.is_finite 24 128 x = false ->
    sinturn_cr x = Bits.b32_of_bits 2143289344%Z /\ costurn_cr x = Bits.b32_of_bits 2143289344%Z.

(* SINCOS32_CR_JOINED: the three clauses *)
Definition SINCOS32_CR_JOINED : Prop := J_VALUE /\ J_ZERO /\ J_NONFINITE.

(* SINCOS32_CR_JOINED_OF_CLEAR, the statement of this file: the finite check gives the three clauses *)
Definition SINCOS32_CR_JOINED_OF_CLEAR : Prop := CRQ_CLEAR -> SINCOS32_CR_JOINED.
