(* CRQ_NoWrap_Statement.v, version 2. Written by the assistant: drafted 2026-11-28, completed 2026-11-29 (UTC). It
   is a statement only under the owner's sha256 of this file (R1); a copy without that record is a draft. Nothing is
   proved here.

   WHAT IT SUCCEEDS. Version 1 of this file (sha256
   6d26d369f56a9d4c5494d2fc11d5e5291ffe2536dc7c5523b2ab998d48242185, written 2026-11-27), whose statement had the
   same name, CRQ_NOWRAP. Version 1 and the proof files written for it stay as they are.
   WHAT CHANGED, by item CR-L1, option (a), of the Turn 305 sheet of 2026-11-28 (sha256
   c1d0307b75ec672f40e51e016003cb19f681997cd1a4c1e64b83a53d925f4ed7):
   - horner_c was a recursive definition of its own (a Fixpoint). The tier's feature rows refuse every such
     definition in a tier source (ruling Q4). Here its recursion is the standard library's recursor list_rect, with
     the same cases and the same step.
   - word, count, bind, shl, shr and sub, and the notation  do x <- o ; f , are no longer defined here. They stand
     in CRQ_Guard.v with the bodies they had, and this file imports it.
   - The kernel file is version 2: horner changed there as horner_c did here.
   Every other definition, and the statement CRQ_NOWRAP, is version 1's, byte for byte. Comment lines were added so
   that each definition has its own.

   THE FILES THIS STATEMENT IS ABOUT, each by its sha256, so that this file's own hash fixes all three:
     sincos32c/CRQ_Consts.v   3144f95ebfac66d557981de721e2c79c9b7f6bd95e5042e7c662ce2eb54d9842   the 29 constants
     sincos32c/CRQ_Kernel.v   fc95f005faae6da25c988b7b5261950aa72d2a72319dded3baee24d72630cce4   the kernel crq
     sincos32c/CRQ_Guard.v    272186c7c3b278ead2c2f82fc92f51d62dbf92b2e5fbfcfc9f262a7a808414fc   the guards
   The first two are files the statement SINCOS32_CR_OF_CLEAR names too; this file stands beside that statement and
   changes nothing in it.

   WHAT IS STATED. The kernel crq is written over Coq's unbounded integers. The C prototype crq.h does the same
   operations in machine words: 32 bits for the fold and the results, 128 bits for the series, 64-bit halves
   inside the high product. crqc below is crq with a guard at every such step (the guards are CRQ_Guard.v's):
     word w x    the value x fits a word of w bits: 0 <= x < 2^w. A sum or product that passes 2^w, or a
                 difference that goes below zero, has no value here.
     count w s   s is a shift count C defines for a word of w bits: 0 <= s < w.
   One failed guard makes the whole result None. CRQ_NOWRAP says that at every 32-bit pattern no guard fails and
   the guarded kernel returns crq's pair. Where crq.h joins bit fields with OR and a mask (F | 0x800000, the
   exponent and mantissa fields, the sign bit), crqc uses OR and the mask and crq uses a sum, so CRQ_NOWRAP also
   says the two forms agree.

   HOW THE RECURSION IS WRITTEN.  @list_rect Z (fun _ => T) a (fun c rest r => b) cs  is the value, of type T, by
   recursion on the list cs: a when cs is empty, and b when cs is c :: rest, where r stands for the value of the
   same recursion on rest.

   WHAT IS NOT STATED.
   - Anything about the text of crq.h, a compiler or a machine. crqc is the assistant's transcription of crq.h
     into Coq; that it follows crq.h line by line is to be read, not proved. A binary is tied to crq by its table
     hash, as before.
   - The count of leading zeros: bitlen is taken as the number of bits of its argument, 0 for 0.
   - Signed arithmetic on the small exponents (int in crq.h) is not guarded, except where one is turned into an
     unsigned word or used as a shift count.
   - A sum of several non-negative terms is guarded once, at the whole sum; every partial sum is below it.
   - Nothing here is about the 32-bit-limb build, HLSL or Orlog.
   - That horner_c in this form is version 1's function. The cases and the step are version 1's, written out again;
     that both forms return the same value on every list is for the proof that follows the owner's hash to show.
   - Anything separate about a list of no constants, kept from version 1 as it was: horner_c of an empty list is
     Some 0, as crq's horner of one is 0, and no guard fails there. CRQ_NOWRAP speaks of crqc at a pattern only. *)
From Coq Require Import ZArith Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard.
Import ListNotations.
Local Open Scope Z_scope.

(* crq_mulhi: floor(a * b / 2^128) from four products of 64-bit halves *)
(* lo64: the low 64 bits of a word *)
Definition lo64 (x : Z) : Z := Z.land x (Z.ones 64).
(* hi64: the bits of a word above its low 64 *)
Definition hi64 (x : Z) : Z := Z.shiftr x 64.
(* mulhi_c: crq_mulhi with a guard at each of its four products and at its two sums *)
Definition mulhi_c (a b : Z) : option Z :=
  let a0 := lo64 a in
  let a1 := hi64 a in
  let b0 := lo64 b in
  let b1 := hi64 b in
  do p00 <- word 128 (a0 * b0);
  do p01 <- word 128 (a0 * b1);
  do p10 <- word 128 (a1 * b0);
  do p11 <- word 128 (a1 * b1);
  do mid <- word 128 (hi64 p00 + lo64 p01 + lo64 p10);
  word 128 (p11 + hi64 p01 + hi64 p10 + hi64 mid).

(* the two Horner loops: g = c - mulhi(g, W), from the last constant down *)
(* horner_c, by list_rect: Some 0 for an empty list; at c :: rest, r stands for horner_c rest W and is used only
   where rest is not empty *)
Definition horner_c (cs : list Z) (W : Z) : option Z :=
  @list_rect Z (fun _ : list Z => option Z) (Some 0)
    (fun (c : Z) (rest : list Z) (r : option Z) =>
       match rest with
       | [] => word 128 c
       | _ => do g <- r; do t <- mulhi_c g W; sub 128 c t
       end) cs.

(* crq_cut: its shift counts sh and sh - 1 on 128-bit words, and the cast of the result to 32 bits *)
Definition cut_c (P sh : Z) : option Z :=
  do m <- shr 128 P sh;
  do t <- shl 128 1 sh;
  do t1 <- sub 128 t 1;
  do half <- shl 128 1 (sh - 1);
  word 32 (if Z.land P t1 >=? half then m + 1 else m).

(* bitlen: the number of bits of v, 0 for 0 *)
Definition bitlen (v : Z) : Z := if v =? 0 then 0 else Z.log2 v + 1.

(* crq_round: the exponent field as an unsigned word, shifted into place, joined to the mantissa field by OR *)
Definition round32_c (P Q : Z) : option Z :=
  let L := bitlen P in
  let e2 := L - 1 + Q in
  if e2 >=? -126 then
    do m <- cut_c P (L - 24);
    let m' := if m =? 16777216 then 8388608 else m in
    let e2' := if m =? 16777216 then e2 + 1 else e2 in
    do x <- word 32 (e2' + 127);
    do y <- shl 32 x 23;
    Some (Z.lor y (Z.land m' 8388607))
  else cut_c P (-149 - Q).

(* crq_sincos. signbit b stands for (b << 31) with b a word that is 0 or 1. *)
Definition crqc (p : Z) : option (Z * Z) :=
  let sgn := Z.shiftr p 31 in
  let E := Z.land (Z.shiftr p 23) 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then Some (NAN32, NAN32) else
  let m := if E =? 0 then F else Z.lor F 8388608 in
  let ex := if E =? 0 then -149 else E - 150 in
  if (m =? 0) || (ex >=? 0) then (do s <- shl 32 sgn 31; Some (s, ONE32)) else
  let k := - ex in
  do n <- (if k <? 24 then (do t <- shl 32 1 k; do t1 <- sub 32 t 1; Some (Z.land m t1)) else Some m);
  do qn <- (if k =? 1 then (do q <- word 32 (2 * n); Some (q, 0))
            else if k - 2 >=? 24 then Some (0, n)
            else (do q <- shr 32 n (k - 2); do t <- shl 32 1 (k - 2); do t1 <- sub 32 t 1;
                  Some (q, Z.land n t1)));
  let q := fst qn in
  let n1 := snd qn in
  do su <- (if (k >=? 3) && (k - 3 <? 24) then
              (do t3 <- shl 32 1 (k - 3);
               if n1 >? t3 then (do t2 <- shl 32 1 (k - 2); do u <- sub 32 t2 n1; Some (true, u))
               else Some (false, n1))
            else Some (false, n1));
  let sw := fst su in
  let un := snd su in
  let f := xorb sw (Z.odd q) in
  let sneg := xorb (sgn =? 1) (q >=? 2) in
  let cneg := (q =? 1) || (q =? 2) in
  if un =? 0 then
    (do s <- (if f then Some (Z.lor ONE32 (signbit sneg)) else shl 32 sgn 31);
     Some (s, (if f then 0 else Z.lor ONE32 (signbit cneg))))
  else
    (do W <- (if k <=? 128 then (do U <- shl 128 un (128 - k); mulhi_c U U) else Some 0);
     do g <- horner_c CRQ_A W;
     do h <- horner_c CRQ_B W;
     do Psin <- word 128 (un * Z.shiftr g 24);
     let Qsin := -96 - k in
     do smag <- (if f then round32_c h (-120) else round32_c Psin Qsin);
     do cmag <- (if f then round32_c Psin Qsin else round32_c h (-120));
     Some (Z.lor smag (signbit sneg), Z.lor cmag (signbit cneg))).

(* CRQ_NOWRAP: at every 32-bit pattern no guard fails and the guarded kernel returns crq's pair *)
Definition CRQ_NOWRAP : Prop := forall p : Z, 0 <= p < 4294967296 -> crqc p = Some (crq p).
