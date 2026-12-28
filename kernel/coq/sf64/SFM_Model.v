(* SFM_Model.v: a model of the multiplication of tools/sf64/sf64.h, at any even word size and any format.
   Ruling PO-3 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only: no proof
   is here, and nothing about sf64.h is proved by this file.

   It goes on from SFW_Model.v (sha256 58f53a2c8f9f8da72a3a7a7090d95ed8e8ba0e2c66c394bb80312088b5e1d4eb) and keeps its
   rules: words are cut where C cuts them; exponents and counts are whole numbers that are not cut; each such expression
   and each shift is written down with its line number in sf64.h (sha256
   c71b95c4b1d287981cf38c7a59a871cac10041efdf56406e43ee6bc8c51f77d5).

   WHERE EACH STEP STANDS IN sf64.h.
     mul32        sf64_mul32, lines 202 to 217: the product of two words as a pair, from four products of half-words.
                  16 is written w / 2, and 0xFFFF is 2^(w / 2) - 1. Every product and every sum of words is cut to a
                  word, also where the C text says that none is needed; the statement on the value shows the rest.
     mul64        sf64_mul64, lines 220 to 242: the product of two pairs as four words.
     mul_fin      sf64_mul_fin, lines 605 to 618.
     mul_words    sf64_mul, lines 621 to 634. *)
From Coq Require Import ZArith List Bool.
From MKF.sf64 Require Import SFW_Model.
Import ListNotations.
Open Scope Z_scope.

(* sums and products of words *)
Definition wadd (w a b : Z) : Z := (a + b) mod 2 ^ w.
Definition wmul (w a b : Z) : Z := (a * b) mod 2 ^ w.

(* what a wrong version changes, beside what cfg changes: the carry of one inner sum is left out, line 227; and the
   low half of the product is not looked at, line 616 *)
Record mcfg : Type := Mcfg { no_carry : bool; low_off : bool }.
Definition fair_mul : mcfg := Mcfg false false.

Definition mul32 (w a b : Z) : M (Z * Z) :=
  let half := w / 2 in
  let low := 2 ^ half - 1 in
  let a0 := Z.land a low in
  let! a1 := shr 205 a half in
  let b0 := Z.land b low in
  let! b1 := shr 207 b half in
  let p00 := wmul w a0 b0 in
  let p01 := wmul w a0 b1 in
  let p10 := wmul w a1 b0 in
  let p11 := wmul w a1 b1 in
  let! t := shr 212 p00 half in
  let m1 := wadd w p01 t in
  let m2 := wadd w p10 (Z.land m1 low) in
  let! t := shl w 214 m2 half in
  let lo := Z.lor t (Z.land p00 low) in
  let! t1 := shr 215 m1 half in
  let! t2 := shr 215 m2 half in
  ret (wadd w (wadd w p11 t1) t2, lo).

(* four words, the most significant first *)
Definition mul64 (c : mcfg) (w ah al bh bl : Z) : M (Z * Z * Z * Z) :=
  let! (llh, lll) := mul32 w al bl in
  let! (lhh, lhl) := mul32 w al bh in
  let! (hlh, hll) := mul32 w ah bl in
  let! (hhh, hhl) := mul32 w ah bh in
  let t1 := wadd w llh lhl in
  let c1 := if no_carry c then 0 else b2z (t1 <? lhl) in
  let u1 := wadd w t1 hll in
  let c2 := b2z (u1 <? hll) in
  let t2 := wadd w lhh hlh in
  let c3 := b2z (t2 <? hlh) in
  let u2 := wadd w t2 hhl in
  let c4 := b2z (u2 <? hhl) in
  let cc := wadd w c1 c2 in
  let v2 := wadd w u2 cc in
  let c5 := b2z (v2 <? cc) in
  ret (wadd w (wadd w (wadd w hhh c3) c4) c5, v2, u1, lll).

Definition mul_fin (g : cfg) (c : mcfg) (w eb fb sg : Z) (ua ub : unp) : M (Z * Z) :=
  let! (w3, w2, w1, w0) := mul64 c w (u_hi ua) (u_lo ua) (u_hi ub) (u_lo ub) in
  let! s := ex 607 (u_xe ua + u_xe ub) in
  let! xe := ex 607 (s - xoff g) in
  let! (xe, hi, lo) :=
    (if 2 ^ (w - 1) <=? w3 then let! xe := ex 611 (xe + 1) in ret (xe, w3, w2)
     else
       let! a := shl w 613 w3 1 in
       let! b := shr 613 w2 (w - 1) in
       let! l := shl w 614 w2 1 in
       ret (xe, Z.lor a b, l)) in
  let lo := if low_off c then lo else Z.lor lo (b2z (negb (Z.lor w1 w0 =? 0))) in
  round_pack g w eb fb sg xe hi lo.

Definition mul_words (g : cfg) (c : mcfg) (w eb fb ah al bh bl : Z) : M (Z * Z) :=
  let! ua := unpack g w eb fb ah al in
  let! ub := unpack g w eb fb bh bl in
  let sg := Z.lxor (u_sg ua) (u_sg ub) in
  match u_k ua, u_k ub with
  | KNan, _ | _, KNan => pack_qnan w eb fb
  | KInf, KZero | KZero, KInf => pack_qnan w eb fb
  | KInf, _ | _, KInf => pack_inf w eb fb sg
  | KZero, _ | _, KZero => pack_zero w eb fb sg
  | KFin, KFin => mul_fin g c w eb fb sg ua ub
  end.

(* on patterns: a pattern is held as its high and its low word *)
Definition mul_run (g : cfg) (c : mcfg) (w eb fb a b : Z) : M Z :=
  let! (rh, rl) := mul_words g c w eb fb (a / 2 ^ w) (a mod 2 ^ w) (b / 2 ^ w) (b mod 2 ^ w) in
  ret (rh * 2 ^ w + rl).
