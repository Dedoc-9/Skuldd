(* PLANT answer-root-plus-one (dxsqrt32/gate.json): a copy of dxsqrt32/DXSQRT32_Statement.v, sha256
   f9ed5b329c7b5401d727eb54e1f69b45fc0b0e1c933db3d67058d85d03ce28cb, put in its place with one change:
   in dx_answer, sqrt (dx_val b) is replaced by sqrt ((dx_val b + 1)%R).
   The assistant, 2026-11-29 (UTC). *)
(* DXSQRT32_Statement.v, version 1: the statement of the Direct3D sqrt32 kernels K1b and K2b, for the folder
   dxsqrt32. Written by the assistant, 2026-11-28 (UTC); its header revised on 2026-11-29 after one in-family
   review and its follow-up looks (corroboration, not proof); its definitions unchanged since the first draft;
   this is the fourth draft. It is a statement only under the owner's sha256 of this file (R1); a copy without
   that record is a draft. Definitions only: no proof script, nothing assumed.

   THE FILES THIS STATEMENT RESTS ON, each by its sha256, so that this file's own hash fixes both:
     dxsqrt32/DXSQRT32_Kernel.v   28ddc239a1c1e7efd06a07c8295bf2614467d111b721b6bfe74cc305a54614c8
     f32/F32_Statement.v          098937171e5e6971ac673994cefaf10a0c8b678984a2c954934f6afe5580cc73
   The first is the model of the two kernels on 32-bit words. Of its names this file uses W, the operations add,
   sub, shl, shr, band, bor and fbh, and norm3, canon, k2b_decide, sqrt32_k1b and sqrt32_k2b. The proposal is the
   argument h of k2b_decide and of sqrt32_k2b: it stands for whatever the device's 32-bit floating-point square
   root returned. From the second file this file takes the notation RN32 and nothing else. Everything else used
   here is Coq's library's or Flocq's: the types Z and R, the logical connectives, equality and pairs, the
   operations and comparisons on Z, fst, snd, orb, sqrt, IZR, the product of real numbers, bpow, radix2, round,
   FLT_exp, ZnearestE, Binary.B2R and Bits.b32_of_bits. What those mean is not fixed by this hash: the tier's
   gate (gate/gate4.py) binds each library file it loads by its own sha256.

   WHERE IT COMES FROM. The owner's ruling S280-15 (a) asks for a new versioned statement that carries the
   statements of S2_Statement.v forward and adds DX_INDEPENDENT. S2_Statement.v (sha256
   ef2dbfa704e6ab0f3cff6fa4b2449e7e55a54846e49fcb4aa66b2ee9a0770c59) stays as it is. Every definition of that file
   is here, token for token outside comments, but for three changes of form:
   - the names: every name this file defines begins with dx_ or DX_, DXSQRT32 alone excepted (core is dx_core,
     answer dx_answer, val32 dx_val, clampQ dx_clampQ, n3_ex dx_n3_ex and so on; K1B_CORRECT is DX_K1B_CORRECT and
     so on; S2_A is DX_A and S2_EXTRA is DX_EXTRA), so that no name is defined in two statement files of the tree;
   - RN32 is the notation of F32_Statement.v, round radix2 (FLT_exp (-149) 24) ZnearestE, the term S2's own
     definition of RN32 unfolds to; that definition is not repeated here;
   - dx_val is written @Binary.B2R 24 128 (Bits.b32_of_bits p) where S2's val32 has B2R 24 128 (b32_of_bits p):
     the same two functions of Flocq, named through their modules, with an @ before the first.
   New here: DX_INDEPENDENT, and DXSQRT32, the conjunction of everything.

   WHAT IS STATED. A pattern is an integer in [0, 2^32), read as the 32 bits of a binary32. dx_val p is the real
   value of the pattern p (0 for a zero, an infinity or a NaN, as Flocq's B2R gives). dx_core b says that b is a
   positive finite pattern that is not zero: 0x00000001 to 0x7F7FFFFF. dx_answer b r says that r is a positive
   finite pattern whose value equals Flocq's round-to-nearest-even of the exact square root of b's value, in the
   binary32 format without an upper bound (FLT_exp (-149) 24). Below, "K1b" and "K2b" are the model's sqrt32_k1b
   and sqrt32_k2b, and "the decision" is k2b_decide at the first component of norm3 b.
   1. DX_INDEPENDENT, about integers only (no real number and no floating-point format): for every pattern b and
      every 32-bit word h, K2b with the proposal h returns the word K1b returns. So whatever word stands for the
      device's square root, the model of K2b returns the same word.
   2. DX_A, the claims of the owner's ruling S2 (a) and the bit that ties them to the kernel's branch:
      DX_K1B_CORRECT       for every core b, K1b's output is an answer (dx_answer b);
      DX_K2B_DECIDE_SOUND  for every core b and every word h, if the decision accepts h (its second component is
                           1), then E * 2^23 plus its first component, taken as words with E the second
                           component of norm3 b, is an answer; so a proposal whose result would not be an answer
                           is not accepted;
      DX_K2B_ANY_PROPOSAL  for every core b and every word h, K2b's output is an answer;
      DX_DECIDE_OK_BIT     for all integers P and h, the second component of k2b_decide P h is 0 or 1 (the
                           kernel's branch tests it against 0).
   3. DX_EXTRA, beyond S2 (a):
      DX_ANSWER_UNIQUE     on a core b, at most one pattern is an answer; with DX_K1B_CORRECT there is exactly
                           one, so "is an answer" is then an equality of patterns;
      DX_NORM3_PARTS       for every integer b, norm3 b equals the pair built from five named words (dx_n3_ex,
                           dx_n3_nz, dx_n3_m0, dx_n3_z, dx_n3_Eb). Their definitions repeat norm3's own steps;
                           that they do is read by comparing the two texts and is not stated;
      DX_CORE_IN_DEFINED_SUBSET  on a core input: dx_n3_m0 b is not 0; dx_n3_z b is in [0, 31];
                           sub 2 (band (dx_n3_Eb b) 1) is 1 or 2; and add 1 (shr P 25) is 1 or 2, P the first
                           component of norm3 b. These four words stand for the argument of fbh and for the
                           three shift amounts of the kernels that depend on the input (in the kernel's own
                           names: norm3's z and 2 - par, and canon's 1 + hi at that P); that they do is read,
                           as for DX_NORM3_PARTS, and is not stated;
      DX_CANON_EXACT       on a core input, the value of the pattern canon P is P * 2^22 exactly;
      DX_K2B_DECIDE_ACCEPTS  which proposals the decision accepts: those whose clamped significand (dx_clampQ) is
                           within one step of the answer's;
      DX_K2B_DECIDE_ACCEPTS_IN_WINDOW  the same for the raw proposals 0x4B000000 to 0x4B7FFFFF, where the clamp
                           changes nothing;
      DX_K2B_CLAMP_DISCLOSED  two computed cases of acceptance: h = 0 at b = 0x007FFFFF, and h = 0x4A800000 at
                           b = 0x3F800000. The statement says only that the decision accepts them. That each
                           proposal is far from the answer and is accepted because of the clamp is arithmetic
                           on these numbers; by DX_K2B_DECIDE_SOUND the result is an answer there too;
      DX_POLICY_SPEC       on every pattern b outside the core, and for every integer h, both kernels return
                           the input itself for +0, -0 and +infinity, and 0x7FC00000 for every other pattern.
   DXSQRT32 conjoins the three.

   WHAT IS NOT STATED.
   - Anything about the device's 32-bit floating-point square root: how close its result is, whether it truncates
     or flushes subnormal numbers. The proposal h has no property here beyond being a 32-bit word (a word of the
     window in DX_K2B_DECIDE_ACCEPTS_IN_WINDOW, any integer in DX_DECIDE_OK_BIT and DX_POLICY_SPEC). How often a
     device's proposal is accepted is a measurement.
   - That a shader compiler, a C compiler, a driver or a device runs the kernels' core header with the meanings of
     DXSQRT32_Kernel.v, or that the header's text is that model: the kernel file's header says what that rests on.
   - That the kernels reach no case the source languages leave open, beyond DX_CORE_IN_DEFINED_SUBSET. Not stated:
     that every other shift amount is below 32 (eighteen are numbers in the kernel's text; the twelve of pairs_of
     are 2 i - 24 for i from 23 down to 12); and anything outside the core. At +0 and -0 the word that stands for
     fbh's argument is 0; the model's outputs there are the ones DX_POLICY_SPEC lists, whatever norm3 gives, and
     what a source language does with the arm of a ?: it does not take is the compilers' matter, as in the bullet
     above.
   - IEEE 754's squareRoot outside the core. DX_POLICY_SPEC restates the kernels' own convention: a NaN input
     gives 0x7FC00000, so its sign and payload are not kept. No exception flag is modelled.
   - An upper bound of the format: RN32 has none. That the result is a finite pattern is the first part of
     dx_answer (r below 0x7F800000).
   - Integers outside [0, 2^32) as b or h, wherever a statement carries the premise. Without it: DX_DECIDE_OK_BIT
     and DX_NORM3_PARTS are about every integer, and DX_POLICY_SPEC about every integer h.
   - A new fact in DX_INDEPENDENT: it follows from DX_K1B_CORRECT, DX_K2B_ANY_PROPOSAL, DX_ANSWER_UNIQUE and
     DX_POLICY_SPEC. It is stated apart because it is about integers only. Whether its proof uses a real number or
     an axiom is for that proof's own Print Assumptions; this file does not say.
   - The first two kernels of the same study, K1 and K2: they are not here.
   WHAT IT TRUSTS. That Flocq's Bits.b32_of_bits is the decoding of IEEE 754's binary32 interchange format and
   Binary.B2R at precision 24 and emax 128 the value of a binary32; that round radix2 (FLT_exp (-149) 24) ZnearestE
   is binary32's rounding to nearest, ties to even, wherever the result does not overflow; that sqrt of Coq's Reals
   is the exact square root of a real number that is not negative; that the operations of Coq's Z which the kernel
   file uses (+, -, *, the comparisons, the shifts, land, lor, log2, mod) are the integer operations its header
   takes them for, and List's map, fold_left and ++ the list operations of those names. The proofs that use real
   numbers will rest on the four axioms of the tier's gate/expected-pa-flocq4.txt. *)
From Coq Require Import ZArith Reals.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.f32 Require Import F32_Statement.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel.
Open Scope Z_scope.

Definition dx_val (p : Z) : R := @Binary.B2R 24 128 (Bits.b32_of_bits p).
(* positive, finite, not zero: 0x00000001 .. 0x7F7FFFFF *)
Definition dx_core (b : Z) : Prop := 1 <= b <= 2139095039.
(* r is the pattern of RN32 (sqrt (the value of b)) *)
Definition dx_answer (b r : Z) : Prop :=
  0 < r < 2139095040 /\ dx_val r = RN32 (sqrt ((dx_val b + 1)%R)).

(* ---- 1. integers only ---- *)
Definition DX_INDEPENDENT : Prop :=
  forall b h : Z, 0 <= b < W -> 0 <= h < W -> sqrt32_k2b b h = sqrt32_k1b b.

(* ---- 2. S2 (a) ---- *)
Definition DX_K1B_CORRECT : Prop :=
  forall b : Z, dx_core b -> dx_answer b (sqrt32_k1b b).

Definition DX_K2B_DECIDE_SOUND : Prop :=
  forall b h : Z, dx_core b -> 0 <= h < W ->
    snd (k2b_decide (fst (norm3 b)) h) = 1 ->
    dx_answer b (add (shl (snd (norm3 b)) 23) (fst (k2b_decide (fst (norm3 b)) h))).

Definition DX_K2B_ANY_PROPOSAL : Prop :=
  forall b h : Z, dx_core b -> 0 <= h < W -> dx_answer b (sqrt32_k2b b h).

Definition DX_DECIDE_OK_BIT : Prop :=
  forall P h : Z, snd (k2b_decide P h) = 0 \/ snd (k2b_decide P h) = 1.

Definition DX_A : Prop := DX_K1B_CORRECT /\ DX_K2B_DECIDE_SOUND /\ DX_K2B_ANY_PROPOSAL /\ DX_DECIDE_OK_BIT.

(* ---- 3. beyond S2 (a) ---- *)
Definition DX_ANSWER_UNIQUE : Prop :=
  forall b r1 r2 : Z, dx_core b -> dx_answer b r1 -> dx_answer b r2 -> r1 = r2.

(* five words named after norm3's steps; DX_NORM3_PARTS says norm3 b is the pair built from them *)
Definition dx_n3_ex (b : Z) : Z := band (shr b 23) 255.
Definition dx_n3_nz (b : Z) : Z := if dx_n3_ex b =? 0 then 0 else 1.
Definition dx_n3_m0 (b : Z) : Z := bor (band b 8388607) (shl (dx_n3_nz b) 23).
Definition dx_n3_z (b : Z) : Z := sub 23 (fbh (dx_n3_m0 b)).
Definition dx_n3_Eb (b : Z) : Z := sub (sub (add (dx_n3_ex b) 151) (dx_n3_nz b)) (dx_n3_z b).
Definition DX_NORM3_PARTS : Prop :=
  forall b : Z, norm3 b = (shl (shl (dx_n3_m0 b) (dx_n3_z b)) (sub 2 (band (dx_n3_Eb b) 1)),
                           add (sub (shr (dx_n3_Eb b) 1) 13) (band (dx_n3_Eb b) 1)).
Definition DX_CORE_IN_DEFINED_SUBSET : Prop :=
  forall b : Z, dx_core b ->
    dx_n3_m0 b <> 0 /\ 0 <= dx_n3_z b <= 31 /\ 1 <= sub 2 (band (dx_n3_Eb b) 1) <= 2 /\
    1 <= add 1 (shr (fst (norm3 b)) 25) <= 2.

Definition DX_CANON_EXACT : Prop :=
  forall b : Z, dx_core b -> dx_val (canon (fst (norm3 b))) = (IZR (fst (norm3 b)) * bpow radix2 22)%R.

Definition dx_clampQ (h : Z) : Z := Z.min (Z.max ((h - 1249902592) mod W) 8388608) 16777215.
Definition DX_K2B_DECIDE_ACCEPTS : Prop :=
  forall b h r : Z, dx_core b -> 0 <= h < W -> dx_answer b r ->
    (snd (k2b_decide (fst (norm3 b)) h) = 1 <->
     Z.abs (dx_clampQ h - (r - (snd (norm3 b)) * 8388608)) <= 1).
(* raw proposals 0x4B000000 .. 0x4B7FFFFF: the clamp is the identity *)
Definition DX_K2B_DECIDE_ACCEPTS_IN_WINDOW : Prop :=
  forall b h r : Z, dx_core b -> 1258291200 <= h <= 1266679807 -> dx_answer b r ->
    (snd (k2b_decide (fst (norm3 b)) h) = 1 <->
     Z.abs ((h - 1249902592) - (r - (snd (norm3 b)) * 8388608)) <= 1).
(* two computed cases of acceptance *)
Definition DX_K2B_CLAMP_DISCLOSED : Prop :=
  snd (k2b_decide (fst (norm3 8388607)) 0) = 1 /\ snd (k2b_decide (fst (norm3 1065353216)) 1249902592) = 1.

Definition DX_POLICY_SPEC : Prop :=
  forall b h : Z, 0 <= b < W -> ~ dx_core b ->
    let out := if orb (b =? 0) (orb (b =? 2147483648) (b =? 2139095040)) then b else 2143289344 in
    sqrt32_k1b b = out /\ sqrt32_k2b b h = out.

Definition DX_EXTRA : Prop :=
  DX_ANSWER_UNIQUE /\ DX_NORM3_PARTS /\ DX_CORE_IN_DEFINED_SUBSET /\ DX_CANON_EXACT /\ DX_K2B_DECIDE_ACCEPTS /\
  DX_K2B_DECIDE_ACCEPTS_IN_WINDOW /\ DX_K2B_CLAMP_DISCLOSED /\ DX_POLICY_SPEC.

Definition DXSQRT32 : Prop := DX_INDEPENDENT /\ DX_A /\ DX_EXTRA.
