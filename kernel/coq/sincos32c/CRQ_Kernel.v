(* CRQ_Kernel.v, version 2: the integer turns kernel crq over Coq's integers. It is part of the statements
   SINCOS32_CR_OF_CLEAR, CRQ_NOWRAP and CRQL_LIMB, whose files name this one by sha256. A pattern is an integer in
   [0, 2^32); crq p is the pair of the sine's and the cosine's patterns for the input pattern p. Nothing is proved in
   this file. The C prototype crq.h computes the same operations in unsigned 128-bit words; that none of its steps
   passes 2^128 or goes below zero is not stated here.
   Version 2 was written by the assistant: drafted 2026-11-28, completed 2026-11-29 (UTC). It succeeds version 1 of
   this file (sha256 32ed6dd76be6f61610cb32faee7ffaf7c5517290332d9650137d3da9e08413bc, written 2026-11-27), which
   stays as it is.
   WHAT CHANGED: one definition. horner was a recursive definition of its own (a Fixpoint). The tier's feature rows
   refuse every such definition in a tier source (ruling Q4), so here the recursion on the list of constants is the
   standard library's recursor list_rect, with the same cases and the same step: 0 for no constant; for a constant c
   with the list rest after it, c when rest is empty and c - mulhi g W otherwise, g being horner of rest. This
   comment and the second comment above horner are new. Every other line, from the first import to the end, is
   version 1's, byte for byte.
   THE DEFINITIONS, one line each:
     mulhi a b     a * b / 2^128, rounded down.
     horner cs W   c0 - W (c1 - W (c2 - ...)) over the constants cs, every product through mulhi.
     cut P sh      P / 2^sh to the nearest whole number; an exact half goes up.
     round32 P Q   the binary32 pattern, sign bit clear, nearest to P * 2^Q.
     signbit b     80000000 if b, 0 if not.
     NAN32, ONE32  7FC00000, and 3F800000, the pattern of 1.
     crq p         the kernel: the fields of p, the whole turns dropped, the quadrant, the swap about one eighth of
                   a turn, the two series (horner on CRQ_A and on CRQ_B), the two roundings and the two signs.
   WHAT IS NOT STATED: that the two forms of horner are the same function; that is for the proofs that follow the
   owner's hash to show. A comparison of the two forms outside Coq is a record of the project, not a clause. Kept
   from version 1 as it was, and nowhere stated to be met or not met by crq: horner of an empty list is 0.
   The three statement files fix this file by its sha256, and each of them is a statement only under the owner's
   sha256 of it (R1). *)
From Coq Require Import ZArith Bool List.
From MKF.sincos32c Require Import CRQ_Consts.
Import ListNotations.
Local Open Scope Z_scope.

Definition mulhi (a b : Z) : Z := Z.shiftr (a * b) 128.

(* c0 - w (c1 - w (c2 - ...)), every product cut down to a whole number of 2^-120 *)
(* horner, by list_rect: 0 for an empty list; at c :: rest, g stands for horner rest W and is used only where rest
   is not empty *)
Definition horner (cs : list Z) (W : Z) : Z :=
  @list_rect Z (fun _ : list Z => Z) 0
    (fun (c : Z) (rest : list Z) (g : Z) => match rest with [] => c | _ => c - mulhi g W end) cs.

(* P / 2^sh to the nearest whole number; the kernel never meets a tie *)
Definition cut (P sh : Z) : Z :=
  let m := Z.shiftr P sh in
  if Z.land P (Z.ones sh) >=? Z.shiftl 1 (sh - 1) then m + 1 else m.

(* the binary32 pattern, sign bit clear, nearest to P * 2^Q *)
Definition round32 (P Q : Z) : Z :=
  let L := Z.log2 P + 1 in
  let e2 := L - 1 + Q in
  if e2 >=? -126 then
    let m := cut P (L - 24) in
    if m =? 16777216 then Z.shiftl (e2 + 128) 23 else Z.shiftl (e2 + 127) 23 + (m - 8388608)
  else cut P (-149 - Q).

Definition signbit (b : bool) : Z := if b then 2147483648 else 0.
Definition NAN32 : Z := 2143289344.              (* 7FC00000 *)
Definition ONE32 : Z := 1065353216.              (* 3F800000 *)

Definition crq (p : Z) : Z * Z :=
  let sgn := Z.shiftr p 31 in
  let E := Z.land (Z.shiftr p 23) 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then (NAN32, NAN32) else
  let m := if E =? 0 then F else F + 8388608 in
  let ex := if E =? 0 then -149 else E - 150 in
  if (m =? 0) || (ex >=? 0) then (Z.shiftl sgn 31, ONE32) else
  let k := - ex in
  let n := if k <? 24 then Z.land m (Z.ones k) else m in
  let qn := if k =? 1 then (2 * n, 0)
            else if k - 2 >=? 24 then (0, n)
            else (Z.shiftr n (k - 2), Z.land n (Z.ones (k - 2))) in
  let q := fst qn in
  let n1 := snd qn in
  let sw := (k >=? 3) && (k - 3 <? 24) && (n1 >? Z.shiftl 1 (k - 3)) in
  let un := if sw then Z.shiftl 1 (k - 2) - n1 else n1 in
  let f := xorb sw (Z.odd q) in
  let sneg := xorb (sgn =? 1) (q >=? 2) in
  let cneg := (q =? 1) || (q =? 2) in
  if un =? 0 then
    ((if f then ONE32 + signbit sneg else Z.shiftl sgn 31), (if f then 0 else ONE32 + signbit cneg))
  else
    let W := if k <=? 128 then let U := Z.shiftl un (128 - k) in mulhi U U else 0 in
    let g := horner CRQ_A W in
    let h := horner CRQ_B W in
    let Psin := un * Z.shiftr g 24 in
    let Qsin := -96 - k in
    let smag := if f then round32 h (-120) else round32 Psin Qsin in
    let cmag := if f then round32 Psin Qsin else round32 h (-120) in
    (smag + signbit sneg, cmag + signbit cneg).
