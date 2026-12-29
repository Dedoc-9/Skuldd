(* SFQ_Model.v: a model of the division and the square root of tools/sf64/sf64.h, at any word size and any format.
   Ruling PO-3 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only: no proof
   is here,
   and nothing about sf64.h is proved by this file.

   It goes on from SFW_Model.v (sha256 58f53a2c8f9f8da72a3a7a7090d95ed8e8ba0e2c66c394bb80312088b5e1d4eb) and keeps its
   rules: words are cut where C cuts them; exponents and counts are whole numbers that are not cut; each such expression
   and each shift is written down with its line number in sf64.h (sha256
   c71b95c4b1d287981cf38c7a59a871cac10041efdf56406e43ee6bc8c51f77d5).

   WHERE EACH STEP STANDS IN sf64.h.
     div_step, div_fin, div_words    sf64_div, lines 642 to 689: one bit of the quotient a turn, fb + 3 turns.
     root_step, root_fin, root_words sf64_sqrt, lines 699 to 736: one bit of the root a turn, fb + 2 turns.
   A loop is written as turns: turns N I STEP S does STEP I, STEP (I + 1), ... N times from the state S. *)
From Coq Require Import ZArith List Bool.
From MKF.sf64 Require Import SFW_Model.
Import ListNotations.
Open Scope Z_scope.

(* turns, by nat_rect on n: the state itself for 0; at S n', go j t stands for turns n' j step t *)
Definition turns {A : Type} (n : nat) (i : Z) (step : Z -> A -> M A) (s : A) : M A :=
  nat_rect (fun _ : nat => Z -> A -> M A)
    (fun _ s => ret s)
    (fun _ go i s => let! s' := step i s in go (i + 1) s') n i s.

(* two words shifted left by one *)
Definition twice (w l1 l2 h l : Z) : M (Z * Z) :=
  let! a := shl w l1 h 1 in
  let! b := shr l1 l (w - 1) in
  let! c := shl w l2 l 1 in
  ret (Z.lor a b, c).

(* what a wrong version changes: the last remainder is not looked at (PLANT 8 of sf64.h); one turn is left out *)
Record qcfg : Type := Qcfg { rem_off : bool; one_less : bool }.
Definition fair_q : qcfg := Qcfg false false.
Definition count (c : qcfg) (n : Z) : nat := Z.to_nat (if one_less c then n - 1 else n).
Definition stick (c : qcfg) (lo h l : Z) : Z := if rem_off c then lo else Z.lor lo (b2z (negb (Z.lor h l =? 0))).

(* ---- division ---- *)

(* the state is (rh, rl, qh, ql): the remainder and the quotient so far *)
Definition div_step (w dh dl i : Z) (s : Z * Z * Z * Z) : M (Z * Z * Z * Z) :=
  let '(rh, rl, qh, ql) := s in
  let (th, tl) := sub64 w rh rl dh dl in
  let! (rh, rl, qh, ql) :=
    (if th <? 2 ^ (w - 1) then
       if i <? w then let! t := shr 672 (2 ^ (w - 1)) i in ret (th, tl, Z.lor qh t, ql)
       else
         let! n := ex 672 (i - w) in
         let! t := shr 672 (2 ^ (w - 1)) n in
         ret (th, tl, qh, Z.lor ql t)
     else ret (rh, rl, qh, ql)) in
  let! (rh, rl) := twice w 674 675 rh rl in
  ret (rh, rl, qh, ql).

Definition div_fin (g : cfg) (c : qcfg) (w eb fb sg : Z) (ua ub : unp) : M (Z * Z) :=
  let! rh := shr 660 (u_hi ua) 2 in
  let! a := shr 661 (u_lo ua) 2 in
  let! b := shl w 661 (u_hi ua) (w - 2) in
  let! dh := shr 662 (u_hi ub) 2 in
  let! a' := shr 663 (u_lo ub) 2 in
  let! b' := shl w 663 (u_hi ub) (w - 2) in
  let! n := ex 666 (fb + 3) in
  let! (rh, rl, qh, ql) := turns (count c n) 0 (div_step w dh (Z.lor a' b')) (rh, Z.lor a b, 0, 0) in
  let! s := ex 677 (u_xe ua + xoff g) in
  let! xe := ex 677 (s - u_xe ub) in
  let! (xe, qh, ql) :=
    (if qh <? 2 ^ (w - 1) then
       let! (qh, ql) := twice w 679 680 qh ql in
       let! xe := ex 681 (xe - 1) in
       ret (xe, qh, ql)
     else ret (xe, qh, ql)) in
  round_pack g w eb fb sg xe qh (stick c ql rh rl).

Definition div_words (g : cfg) (c : qcfg) (w eb fb ah al bh bl : Z) : M (Z * Z) :=
  let! ua := unpack g w eb fb ah al in
  let! ub := unpack g w eb fb bh bl in
  let sg := Z.lxor (u_sg ua) (u_sg ub) in
  match u_k ua, u_k ub with
  | KNan, _ | _, KNan => pack_qnan w eb fb
  | KInf, KInf => pack_qnan w eb fb
  | KInf, _ => pack_inf w eb fb sg
  | _, KInf => pack_zero w eb fb sg
  | KZero, KZero => pack_qnan w eb fb
  | _, KZero => pack_inf w eb fb sg
  | KZero, KFin => pack_zero w eb fb sg
  | KFin, KFin => div_fin g c w eb fb sg ua ub
  end.

(* ---- square root ---- *)

(* one bit set in a pair of words: the bit P is in the high word when P >= w *)
Definition set_bit (w line h l p : Z) : M (Z * Z) :=
  if w <=? p then
    let! n := ex line (p - w) in
    let! t := shl w line 1 n in
    ret (Z.lor h t, l)
  else
    let! t := shl w line 1 p in
    ret (h, Z.lor l t).

(* the state is (wh, wl, qh, ql): the remainder, and twice the root so far *)
Definition root_step (w fb i : Z) (s : Z * Z * Z * Z) : M (Z * Z * Z * Z) :=
  let '(wh, wl, qh, ql) := s in
  let! t := ex 715 (fb + 1) in
  let! pos := ex 715 (t - i) in
  let! (th, tl) := set_bit w 718 qh ql pos in
  let (dh, dl) := sub64 w wh wl th tl in
  let! (wh, wl, qh, ql) :=
    (if dh <? 2 ^ (w - 1) then
       let! (qh, ql) := set_bit w 724 qh ql (pos + 1) in
       ret (dh, dl, qh, ql)
     else ret (wh, wl, qh, ql)) in
  let! (wh, wl) := twice w 726 727 wh wl in
  ret (wh, wl, qh, ql).

Definition root_fin (g : cfg) (c : qcfg) (w eb fb : Z) (ua : unp) : M (Z * Z) :=
  let! n := ex 705 (2 * w - 2 - fb) in
  let! (wh, wl) := shr64 w (u_hi ua) (u_lo ua) n in
  let! (wh, wl) := (if Z.odd (u_xe ua) then twice w 709 710 wh wl else ret (wh, wl)) in
  let! n := ex 714 (fb + 2) in
  let! (wh, wl, qh, ql) := turns (count c n) 0 (root_step w fb) (wh, wl, 0, 0) in
  let! n := ex 729 (2 * w - 4 - fb) in
  let! (qh, ql) := shl64 w qh ql n in
  let! a := shr 735 (u_xe ua) 1 in
  let! b := shr 735 (xoff g) 1 in
  let! xe := ex 735 (a + b) in
  round_pack g w eb fb 0 xe qh (stick c ql wh wl).

Definition root_words (g : cfg) (c : qcfg) (w eb fb ah al : Z) : M (Z * Z) :=
  let! ua := unpack g w eb fb ah al in
  match u_k ua with
  | KNan => pack_qnan w eb fb
  | KZero => ret (ah, al)
  | KInf => if negb (u_sg ua =? 0) then pack_qnan w eb fb else ret (ah, al)
  | KFin => if negb (u_sg ua =? 0) then pack_qnan w eb fb else root_fin g c w eb fb ua
  end.

(* ---- on patterns: a pattern is held as its high and its low word ---- *)

Definition div_run (g : cfg) (c : qcfg) (w eb fb a b : Z) : M Z :=
  let! (rh, rl) := div_words g c w eb fb (a / 2 ^ w) (a mod 2 ^ w) (b / 2 ^ w) (b mod 2 ^ w) in
  ret (rh * 2 ^ w + rl).
Definition root_run (g : cfg) (c : qcfg) (w eb fb a : Z) : M Z :=
  let! (rh, rl) := root_words g c w eb fb (a / 2 ^ w) (a mod 2 ^ w) in ret (rh * 2 ^ w + rl).
