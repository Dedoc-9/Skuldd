(* DXSQRT32_Kernel.v. The model of the Direct3D sqrt32 kernels K1b and K2b on 32-bit unsigned words, for the folder
   dxsqrt32. Definitions only: no proof script, nothing assumed. A draft (2026-11-28, the assistant; its header
   revised on 2026-11-29 after one in-family review and its follow-up looks): it is part of a statement only under
   the owner's sha256 of DXSQRT32_Statement.v, whose header names this file's sha256 (R1).

   WHAT IT IS. A model of the functions of the kernels' core header: the K1b and K2b text of the study's core3.h,
   with s1_is_core and s1_policy of its core.h; this file pins neither. is_core, policy, norm3, k1b_q, k1b_core,
   canon, k2b_decide, k2b_core, sqrt32_k1b and sqrt32_k2b follow s1_is_core, s1_policy, s1_norm3, s1_k1b_q,
   s1_k1b_core, s1_canon, s1_k2b_decide, s1_k2b_core, s1_sqrt32_k1b and s1_sqrt32_k2b; step follows the macro
   S1_STEP; pairs_of is the list of the operands of s1_k1b_q's two loops. A word is an integer in [0, 2^32). The
   operations, in the order of their definitions below, as they act on words:
     u32 z            z modulo 2^32;
     add, sub, mul    the sum, the difference and the product modulo 2^32;
     shl a s          a shifted left by s modulo 32, the low 32 bits kept;
     shr a s          a shifted right by s modulo 32;
     band, bor        bitwise AND and OR;
     ltu, geu, eqw    an unsigned comparison (below, not below, equal) as the word 1 or 0;
     sel c a b        a when c is not 0, b when c is 0;
     fbh v            the index of the highest set bit of v, and 2^32 - 1 when v is 0.
   They are defined on every integer. The results of u32, add, sub, mul and shl are reduced modulo 2^32; no
   argument is reduced before it is used, except a shift amount, which is taken modulo 32. Outside the words they
   are whatever their definitions give.
   How the source is written here. Its +, -, *, <<, >>, & and | are add, sub, mul, shl, shr, band and bor; its SEL
   (select under HLSL, ?: under C) is sel and its firstbithigh is fbh; its uint2, MK2, .x and .y are Coq pairs,
   built with ( , ) and taken apart with a pair let. A comparison that the source turns into the word 1 or 0,
   passes to SEL, or returns from s1_is_core is ltu, geu or eqw (a > b is ltu b a). Written with Coq's own if, =?
   and orb instead: the source's != ; the ==, || and ?: of s1_policy; the ?: of the two kernels and the branch of
   s1_k2b_core, which in this model test a word against 0 (in the source the kernels' ?: tests s1_is_core's truth
   value and has its arms in the other order). The two loops of s1_k1b_q are fold_left over pairs_of.
   What each function is for: is_core and policy (which inputs the core takes, and the output on every other
   input); norm3 (a core input as the pair P, E); step, pairs_of and k1b_q (K1b's restoring square root,
   twenty-four steps); k1b_core; canon (the pattern whose square root the proposal is; no function of this model
   calls it); k2b_decide (the integer test of a proposal h) and k2b_core; sqrt32_k1b and sqrt32_k2b, the two
   kernels.
   K2b's one 32-bit floating-point operation is not modelled. Its result is the argument h of k2b_decide,
   k2b_core and sqrt32_k2b, with no property at all: the source applies the device's square root to the pattern
   canon P and passes the result where this model takes h.

   WHERE ITS TEXT COMES FROM. The definitions are those of S2_Kernel.v (sha256
   86b4c9e62e83601590654f0469930d916f57662faf67c531d2a20e3f50ad7448), token for token outside comments; that file
   stays as it is. The owner's ruling S280-16 (a) asks that this file and the kernels' HLSL and C core header be
   two renderings of one description, compared byte for byte by a gate. Whether they are is that gate's row;
   this file does not say it.

   WHAT IT DOES NOT SHOW. That the core header's text has these meanings. For the study's core3.h, which was
   assembled by hand, that rests on reading the two texts side by side; for the header the ruling asks for, on
   the rendering table of its generator, which is read and not proved; in both cases also on comparisons of the
   compiled header with this model on chosen inputs, which are measurements. That a shader compiler, a C
   compiler, a driver or a device runs the header as written. The model gives a value where the source languages
   may leave one open (a shift amount is taken modulo 32; fbh 0 is 2^32 - 1). DXSQRT32_Statement.v states, for
   core inputs only, of the words that stand for the argument of fbh and for the three shift amounts that depend
   on the input: the first is not 0 and the others are below 32. That those words are that argument and those
   amounts is read by comparing this text with the statement's; that every other shift amount is below 32 is read
   in this text; neither is stated anywhere. Eighteen amounts are numbers written here, and the twelve of
   pairs_of are 2 i - 24 for i from 23 down to 12. *)
From Coq Require Import ZArith List.
Import ListNotations.
Open Scope Z_scope.

Definition W : Z := 4294967296.
Definition u32 (z : Z) : Z := z mod W.
Definition add (a b : Z) : Z := u32 (a + b).
Definition sub (a b : Z) : Z := u32 (a - b).
Definition mul (a b : Z) : Z := u32 (a * b).
Definition shl (a s : Z) : Z := u32 (Z.shiftl a (s mod 32)).
Definition shr (a s : Z) : Z := Z.shiftr a (s mod 32).
Definition band (a b : Z) : Z := Z.land a b.
Definition bor (a b : Z) : Z := Z.lor a b.
Definition ltu (a b : Z) : Z := if a <? b then 1 else 0.
Definition geu (a b : Z) : Z := if b <=? a then 1 else 0.
Definition eqw (a b : Z) : Z := if a =? b then 1 else 0.
Definition sel (c a b : Z) : Z := if c =? 0 then b else a.
Definition fbh (v : Z) : Z := if v =? 0 then W - 1 else Z.log2 v.

(* which inputs the core takes; the output on every other input *)
Definition is_core (b : Z) : Z := ltu (sub b 1) 2139095039.
Definition policy (b : Z) : Z := if orb (band b 2147483647 =? 0) (b =? 2139095040) then b else 2143289345.

(* a core input as (P, E) *)
Definition norm3 (b : Z) : Z * Z :=
  let ex := band (shr b 23) 255 in
  let fr := band b 8388607 in
  let nz := if ex =? 0 then 0 else 1 in
  let m0 := bor fr (shl nz 23) in
  let z := sub 23 (fbh m0) in
  let M := shl m0 z in
  let Eb := sub (sub (add ex 151) nz) z in
  let par := band Eb 1 in
  (shl M (sub 2 par), add (sub (shr Eb 1) 13) par).

(* one restoring step on the state (Y, rem) *)
Definition step (st : Z * Z) (pair : Z) : Z * Z :=
  let '(Y, rem0) := st in
  let rem1 := bor (shl rem0 2) pair in
  let t := bor (shl Y 2) 1 in
  let ge := geu rem1 t in
  (bor (shl Y 1) ge, sub rem1 (band t (sub 0 ge))).

(* K1b: the pairs i = 23 .. 12 of P, then 12 zero pairs *)
Definition pairs_of (P : Z) : list Z :=
  map (fun i => band (shr P (sub (mul 2 i) 24)) 3) [23; 22; 21; 20; 19; 18; 17; 16; 15; 14; 13; 12]
  ++ [0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0].
Definition k1b_q (P : Z) : Z :=
  let '(Y, _) := fold_left step (pairs_of P) (1, sub (shr P 24) 1) in
  shr (add Y 1) 1.
Definition k1b_core (b : Z) : Z :=
  let '(P, E) := norm3 b in
  add (shl E 23) (k1b_q P).

(* the pattern whose square root the proposal is *)
Definition canon (P : Z) : Z :=
  let hi := shr P 25 in
  add (shr P (add 1 hi)) (shl (add 172 hi) 23).

(* the integer test of a proposal h: (the result, 1 when h is accepted and 0 when not) *)
Definition k2b_decide (P h : Z) : Z * Z :=
  let Qh := sub h 1249902592 in
  let Q := sel (ltu Qh 8388608) 8388608 (sel (ltu 16777215 Qh) 16777215 Qh) in
  let q0 := band Q 65535 in
  let q1 := shr Q 16 in
  let p00 := mul q0 q0 in
  let p01 := mul q0 q1 in
  let p11 := mul q1 q1 in
  let slo := add p00 (shl p01 17) in
  let shi := add (add p11 (shr p01 15)) (ltu slo p00) in
  let xlo := shl P 22 in
  let xhi := shr P 10 in
  let rlo := sub xlo slo in
  let rhi := sub (sub xhi shi) (ltu xlo slo) in
  let ulo := add rlo (sub (mul 3 Q) 3) in
  let uhi := add rhi (ltu ulo rlo) in
  let ok := band (eqw uhi 0) (ltu ulo (mul 6 Q)) in
  (sub (add Q (geu ulo (sub (mul 4 Q) 2))) (ltu ulo (sub (mul 2 Q) 2)), ok).

(* K2b on a core input: the proposal h is an argument *)
Definition k2b_core (b h : Z) : Z :=
  let '(P, E) := norm3 b in
  let '(q, ok) := k2b_decide P h in
  if ok =? 0 then add (shl E 23) (k1b_q P) else add (shl E 23) q.

(* the two kernels *)
Definition sqrt32_k1b (b : Z) : Z := if is_core b =? 0 then policy b else k1b_core b.
Definition sqrt32_k2b (b h : Z) : Z := if is_core b =? 0 then policy b else k2b_core b h.
