(* SFS_Model.v: a model of six small steps beside the addition of tools/sf64/sf64.h, at any word size and any format:
   subtract, change of sign, absolute value, compare, and the two conversions with 32 bits. Ruling PO-3 (a) of
   2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only: no proof is here, and nothing
   about sf64.h is proved by this file.

   It goes on from SFW_Model.v (sha256 58f53a2c8f9f8da72a3a7a7090d95ed8e8ba0e2c66c394bb80312088b5e1d4eb) and keeps its
   rules: words are cut where C cuts them; exponents and counts are whole numbers that are not cut; each such expression
   and each shift is written down with its line number in sf64.h (sha256
   c71b95c4b1d287981cf38c7a59a871cac10041efdf56406e43ee6bc8c51f77d5).

   WHERE EACH STEP STANDS IN sf64.h.
     sub_words    sf64_sub, lines 588 to 598: the second operand's sign bit is flipped, then the addition.
     mag_words    sf64_magbits, lines 820 to 830: the sign bit is cleared. It is used here as the absolute value.
     cmp3         sf64_cmp3, lines 844 to 864: 0 less, 1 equal, 2 greater, 3 when one of the two is not a number.
     conv_words   sf64_from_f32, lines 885 to 891, and sf64_to_f32, lines 894 on: unpack in one format, round in the
                  other. sf64_to_f32 hands back the low word only; narrow_run does so too.
   THE CHANGE OF SIGN HAS NO FUNCTION OF ITS OWN IN sf64.h. flip is the part of sf64_sub that flips the sign bit, lines
   590 to 596. That a program which needs a change of sign flips that bit is not said by this file. *)
From Coq Require Import ZArith List Bool.
From MKF.sf64 Require Import SFW_Model.
Import ListNotations.
Open Scope Z_scope.

(* ---- the sign bit: line 590 asks whether it stands in the high word ---- *)

Definition flip (w eb fb hi lo : Z) : M (Z * Z) :=
  let! s := ex 590 (fb + eb) in
  if w <=? s then
    let! n := ex 591 (s - w) in
    let! t := shl w 591 1 n in
    ret (Z.lxor hi t, lo)
  else
    let! t := shl w 595 1 s in
    ret (hi, Z.lxor lo t).

Definition mag_words (w eb fb hi lo : Z) : M (Z * Z) :=
  let! s := ex 822 (fb + eb) in
  if w <=? s then
    let! n := ex 823 (s - w) in
    let! t := shl w 823 1 n in
    let! t := ex 823 t in
    let! m := ex 823 (t - 1) in
    ret (Z.land hi m, lo)
  else
    let! t := shl w 827 1 s in
    let! t := ex 827 t in
    let! m := ex 827 (t - 1) in
    ret (hi, Z.land lo m).

Definition sign_word (w eb fb hi lo : Z) : M Z :=
  let! s := ex 834 (fb + eb) in
  if w <=? s then
    let! n := ex 835 (s - w) in
    let! t := shr 835 hi n in
    ret (Z.land t 1)
  else
    let! t := shr 837 lo s in
    ret (Z.land t 1).

(* ---- subtract ---- *)

Definition sub_words (g : cfg) (w eb fb ah al bh bl : Z) : M (Z * Z) :=
  let! (nh, nl) := flip w eb fb bh bl in
  add_words g w eb fb ah al nh nl.

(* ---- compare ---- *)

(* the pair (ah, al) is above, or below, the pair (bh, bl) *)
Definition above (ah al bh bl : Z) : bool := (bh <? ah) || ((ah =? bh) && (bl <? al)).
Definition under (ah al bh bl : Z) : bool := (ah <? bh) || ((ah =? bh) && (al <? bl)).

Definition cmp3 (w eb fb ah al bh bl : Z) : M Z :=
  let! (mah, mal) := mag_words w eb fb ah al in
  let! (mbh, mbl) := mag_words w eb fb bh bl in
  let! (ph, pl) := pack_inf w eb fb 0 in
  if above mah mal ph pl || above mbh mbl ph pl then ret 3
  else if negb (Z.lor (Z.lor (Z.lor mah mal) mbh) mbl =? 0) then
    let! sa := sign_word w eb fb ah al in
    let! sb := sign_word w eb fb bh bl in
    if negb (sa =? sb) then ret (if negb (sa =? 0) then 0 else 2)
    else if under mah mal mbh mbl then ret (if negb (sa =? 0) then 0 else 2)
    else if negb (mah =? mbh) || negb (mal =? mbl) then ret (if negb (sa =? 0) then 0 else 2)
    else ret 1
  else ret 1.

(* ---- the two conversions: from the format (eb1, fb1) to the format (eb2, fb2) ---- *)

Definition conv_words (g : cfg) (w eb1 fb1 eb2 fb2 hi lo : Z) : M (Z * Z) :=
  let! u := unpack g w eb1 fb1 hi lo in
  match u_k u with
  | KNan => pack_qnan w eb2 fb2
  | KInf => pack_inf w eb2 fb2 (u_sg u)
  | KZero => pack_zero w eb2 fb2 (u_sg u)
  | KFin => round_pack g w eb2 fb2 (u_sg u) (u_xe u) (u_hi u) (u_lo u)
  end.

(* ---- on patterns: a pattern is held as its high and its low word ---- *)

Definition pat2 (w : Z) (m : M (Z * Z)) : M Z := let! (h, l) := m in ret (h * 2 ^ w + l).

Definition sub_run (g : cfg) (w eb fb a b : Z) : M Z :=
  pat2 w (sub_words g w eb fb (a / 2 ^ w) (a mod 2 ^ w) (b / 2 ^ w) (b mod 2 ^ w)).
Definition neg_run (w eb fb a : Z) : M Z := pat2 w (flip w eb fb (a / 2 ^ w) (a mod 2 ^ w)).
Definition abs_run (w eb fb a : Z) : M Z := pat2 w (mag_words w eb fb (a / 2 ^ w) (a mod 2 ^ w)).
Definition cmp_run (w eb fb a b : Z) : M Z :=
  cmp3 w eb fb (a / 2 ^ w) (a mod 2 ^ w) (b / 2 ^ w) (b mod 2 ^ w).
(* both words are handed back, as sf64_from_f32 does; and the low word alone, as sf64_to_f32 does *)
Definition widen_run (g : cfg) (w eb1 fb1 eb2 fb2 a : Z) : M Z :=
  pat2 w (conv_words g w eb1 fb1 eb2 fb2 (a / 2 ^ w) (a mod 2 ^ w)).
Definition narrow_run (g : cfg) (w eb1 fb1 eb2 fb2 a : Z) : M Z :=
  let! (_, l) := conv_words g w eb1 fb1 eb2 fb2 (a / 2 ^ w) (a mod 2 ^ w) in ret l.

(* the four questions asked of a comparison: sf64_eq, sf64_lt, sf64_le, sf64_unord, lines 866 to 880 *)
Definition ask_eq (c : Z) : bool := c =? 1.
Definition ask_lt (c : Z) : bool := c =? 0.
Definition ask_le (c : Z) : bool := c <=? 1.
Definition ask_unord (c : Z) : bool := c =? 3.
