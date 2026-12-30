(* A copy of kernel/longgate/sincos32c/CRQ_NDefs.v (sha256
   28ff8bdac75089244eaa535d28664131a746b92e21cc8f2d4d1e6764cb859515): only this comment is new. *)
(* CRQ_NDefs.v, for version 2 of the statements (folder sincos32c_clear, logical path MKF.sincos32c_clear, a
   working name): definitions only, on whole numbers, for the all-classes check of CRQ_CLEAR as the owner ruled it
   (LG-1 a): a 48-bit evaluator in front and the kernel's own check (chk) for the classes it cannot clear. This file
   imports no real numbers, so that a slice of the long run loads little. The first block repeats, under e_ names,
   definitions that live in files importing the reals (CRQ_KErr.kernW, CRQ_Check.chk and its parts, and
   CRQ_Horner.hornerG as hornerE); CRQ_Narrow.v proves each equal to its original. Nothing is proved here.
   Ported from version 1's CRQ_NDefs.v (sha256 11986ac9fdac01056ff1bb04e5e4672ed3b1deee887be333deadfca353fc1574).
   What changed: no recursive definition of its own. hornerE was a Fixpoint on the list of constants; here it is
   the standard library's recursor list_rect with the same cases, written as CRQ_Horner.v writes hornerG. all_range
   and count_no were Fixpoints on the depth; here each is the recursor nat_rect, whose value at a depth is a
   function of the low end lo, with the same two cases. Their one-step unfolding equations are lemmas of
   CRQ_Narrow.v. The import line names the statement folder; every other line is version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel.
Import ListNotations.
Local Open Scope Z_scope.

(* ---- copies of the kernel's check ---- *)

Definition e_kernW (un k : Z) : Z :=
  if k <=? 128 then mulhi (Z.shiftl un (128 - k)) (Z.shiftl un (128 - k)) else 0.

Definition e_norm32b (N e : Z) : bool :=
  ((8388608 <=? N) && (N <? 16777216) && (-149 <=? e) && (e <=? 104)) ||
  ((0 <? N) && (N <? 8388608) && (e =? -149)).

Definition e_thi (N e Q : Z) : Z := Z.shiftl (2 * N + 1) (e - 1 - Q).
Definition e_tlo (N e Q : Z) : Z :=
  if andb (Z.eqb N 8388608) (Z.ltb (-149) e)
  then Z.shiftl (4 * N - 1) (e - 2 - Q) else Z.shiftl (2 * N - 1) (e - 1 - Q).

Definition e_cand (P Q : Z) : Z * Z :=
  let L := Z.log2 P in
  if L + Q >=? -126 then
    let N0 := cut P (L - 23) in
    if N0 =? 16777216 then (8388608, L - 22 + Q) else (N0, L - 23 + Q)
  else (cut P (-149 - Q), -149).

Definition e_chk (P Q E : Z) : bool :=
  let c := e_cand P Q in
  let N := fst c in
  let e := snd c in
  e_norm32b N e && (Q <=? e - 2) && (e_tlo N e Q + E <? P) && (P + E <? e_thi N e Q).

Definition e_chk_sin (un k : Z) : bool :=
  e_chk (un * Z.shiftr (horner CRQ_A (e_kernW un k)) 24) (-96 - k) (2 * (2 * un)).
Definition e_chk_cos (un k : Z) : bool := e_chk (horner CRQ_B (e_kernW un k)) (-120) (2 * 16384).

(* by list_rect, as CRQ_Horner.v writes hornerG: 0 for an empty list; at c :: rest, g stands for the value on
   rest and is used only where rest is not empty *)
Definition hornerE (wb : Z) (cs : list Z) (W : Z) : Z :=
  @list_rect Z (fun _ : list Z => Z) 0
    (fun (c : Z) (rest : list Z) (g : Z) =>
       match rest with [] => c | _ => c - Z.shiftr (g * W) wb end) cs.

(* ---- the 48-bit evaluator ---- *)

(* the kernel's constants cut to whole numbers of 2^-48 *)
Definition A48 : list Z := Eval vm_compute in map (fun c => Z.shiftr c 72) CRQ_A.
Definition B48 : list Z := Eval vm_compute in map (fun c => Z.shiftr c 72) CRQ_B.

(* the square of the turn fraction un / 2^k as a whole number of 2^-48, cut down *)
Definition w48 (un k : Z) : Z := Z.shiftr (un * un) (2 * k - 48).

(* an allowance, in units of 2^-48, for the series cut after its first n terms when w <= 2^-(6 + 2 j) *)
Definition rem48 (cs : list Z) (n : nat) (j : Z) : Z :=
  Z.shiftr (hd 0 (skipn n cs) + 2) ((6 + 2 * j) * Z.of_nat n) + 1.

(* the first n terms of each series on 48-bit numbers, for un <= 2^(k - 3 - j), judged by the kernel's check with
   an allowance of 525 + rem48 units *)
Definition nsin (n : nat) (j un k : Z) : bool :=
  (0 <=? j) && (0 <=? k - 3 - j) && (un <=? Z.shiftl 1 (k - 3 - j)) &&
  e_chk (un * hornerE 48 (firstn n A48) (w48 un k)) (-48 - k) (2 * (un * (525 + rem48 A48 n j))).

Definition ncos (n : nat) (j un k : Z) : bool :=
  (0 <=? j) && (0 <=? k - 3 - j) && (un <=? Z.shiftl 1 (k - 3 - j)) &&
  e_chk (hornerE 48 (firstn n B48) (w48 un k)) (-48) (2 * (525 + rem48 B48 n j)).

(* the evaluator in front, the kernel's own check where it does not say yes *)
Definition sin_ok (n : nat) (j k un : Z) : bool := if nsin n j un k then true else e_chk_sin un k.
Definition cos_ok (n : nat) (j k un : Z) : bool := if ncos n j un k then true else e_chk_cos un k.
Definition both_ok (ns nc : nat) (j k un : Z) : bool := if sin_ok ns j k un then cos_ok nc j k un else false.

(* one check a mantissa for the exponents 44 to 149: the sine by its first term alone, whose check does not
   depend on the exponent; where that does not say yes, the kernel's own check at each of the 106 exponents *)
Definition kgrp : list Z := Eval vm_compute in map Z.of_nat (seq 44 106).
Definition grp (un : Z) : bool := if nsin 1 17 un 44 then true else forallb (e_chk_sin un) kgrp.

(* f at every whole number from lo to lo + 2^d - 1, without building the list: by nat_rect on the depth d, the
   value at a depth being a function of the low end; at depth 0, f lo; at depth d' + 1, the run of depth d' from
   lo and, if it said yes, the run of depth d' from lo + 2^d' *)
Definition all_range (f : Z -> bool) (d : nat) (lo : Z) : bool :=
  @nat_rect (fun _ : nat => Z -> bool) (fun lo0 : Z => f lo0)
    (fun (d' : nat) (run : Z -> bool) (lo0 : Z) =>
       if run lo0 then run (lo0 + Z.shiftl 1 (Z.of_nat d')) else false) d lo.

(* how many of them f answers no to: for records, not used by any proof; by nat_rect as all_range *)
Definition count_no (f : Z -> bool) (d : nat) (lo : Z) : Z :=
  @nat_rect (fun _ : nat => Z -> Z) (fun lo0 : Z => if f lo0 then 0 else 1)
    (fun (d' : nat) (cnt : Z -> Z) (lo0 : Z) => cnt lo0 + cnt (lo0 + Z.shiftl 1 (Z.of_nat d'))) d lo.
