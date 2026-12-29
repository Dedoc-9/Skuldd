(* SFW_Model.v: a model of the addition of tools/sf64/sf64.h at any word size and any format. Ruling ZS-4 (a) of
   2026-12-22. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only: no proof is here, and nothing
   about sf64.h is proved by this file.

   WHAT IT IS. sf64.h (sha256 c71b95c4b1d287981cf38c7a59a871cac10041efdf56406e43ee6bc8c51f77d5) adds two numbers held as
   pairs of 32-bit words. Here the word size w, the exponent bits eb and the fraction bits fb are variables; the C text
   is the case w = 32. A word is a whole number from 0 to 2^w - 1 and is cut to w bits where C cuts it.

   WHAT DIFFERS FROM THE C TEXT, on purpose.
   - Exponents, counts and the expressions made of them are whole numbers (Z). They are NOT cut to a word, so one that C
     would wrap shows here as a value below 0 or above 2^32 - 1.
   - A shift by any count has a value here. C leaves a shift of a 32-bit word by 32 or more undefined.
   - Therefore every such expression and every shift count is written down as it is reached, with its line number in
     sf64.h: Ex LINE VALUE for an exponent or count expression, Sh LINE COUNT for a shift. Statement 3 speaks of these.
   - The constants that follow the word size are written with w: 32 is w, 63 is 2w - 1, 64 is 2w, 61 is 2w - 3, 31 is
     w - 1, 0x80000000 is 2^(w-1), 0x40000000 is 2^(w-2). The exponent offset 0x4000 stays 16384 at every w.
   - The count of leading zeros is a parameter: by its meaning at any w (clz_mean), or by the five steps of sf64.h,
     which only make sense at w = 32 (clz_steps). Statement 2 joins the two.
   That each line of the C text does what the definition beside it in TABLE-SFW.tsv does is a reading, checked by a
   script for the text and by tests for the values. It is not proved. *)
From Coq Require Import ZArith List Bool.
Import ListNotations.
Open Scope Z_scope.

(* what is written down *)
Inductive ev : Type :=
  | Ex (line v : Z)     (* an exponent or count expression at this line has the value v *)
  | Sh (line n : Z).    (* a word is shifted by n places at this line *)

Definition M (A : Type) : Type := (A * list ev)%type.
Definition ret {A : Type} (x : A) : M A := (x, []).
Definition bind {A B : Type} (m : M A) (f : A -> M B) : M B :=
  let (x, l) := m in let (y, k) := f x in (y, l ++ k).
Notation "'let!' p ':=' m 'in' k" := (bind m (fun x => match x with p => k end))
  (at level 200, p pattern, m at level 100, k at level 200, right associativity).

Definition ex (line v : Z) : M Z := (v, [Ex line v]).

(* one word shifted: left, cut to w bits; right *)
Definition shl (w line v n : Z) : M Z := (Z.shiftl v n mod 2 ^ w, [Sh line n]).
Definition shr (line v n : Z) : M Z := (Z.shiftr v n, [Sh line n]).
Definition b2z (b : bool) : Z := if b then 1 else 0.

(* what a wrong version changes; honest changes nothing *)
Record cfg : Type := Cfg {
  xoff : Z;             (* the exponent offset, 16384 in sf64.h *)
  tie_away : bool;      (* PLANT 1 of sf64.h: a tie rounds away from zero *)
  sticky_off : bool;    (* PLANT 3 of sf64.h: the bits below the round bit are ignored *)
  mark_off : bool;      (* PLANT 7 of sf64.h: the alignment shift leaves the lost-bit mark out *)
  no_case_w : bool;     (* the separate case for a shift of exactly one word is taken out *)
  clz : Z -> M Z        (* the count of leading zeros of a nonzero word *)
}.

(* ---- the count of leading zeros ---- *)

(* by its meaning *)
Definition clz_mean (w x : Z) : M Z := ret (w - 1 - Z.log2 x).

(* sf64_clz32, w = 32; lim is the second limit, 0x1000000 in sf64.h *)
Definition clz_steps (lim x : Z) : M Z :=
  let! c := ex 171 0 in
  let! (c, t) := (if x <? 65536 then let! c := ex 173 16 in let! t := shl 32 173 x 16 in ret (c, t)
                  else ret (c, x)) in
  let! (c, t) := (if t <? lim then let! c := ex 174 (c + 8) in let! t := shl 32 174 t 8 in ret (c, t)
                  else ret (c, t)) in
  let! (c, t) := (if t <? 268435456 then let! c := ex 175 (c + 4) in let! t := shl 32 175 t 4 in ret (c, t)
                  else ret (c, t)) in
  let! (c, t) := (if t <? 1073741824 then let! c := ex 176 (c + 2) in let! t := shl 32 176 t 2 in ret (c, t)
                  else ret (c, t)) in
  if t <? 2147483648 then ex 177 (c + 1) else ret c.

Definition honest (w : Z) : cfg := Cfg 16384 false false false false (clz_mean w).
Definition honest32 : cfg := Cfg 16384 false false false false (clz_steps 16777216).

(* ---- pairs of words ---- *)

Definition shl64 (w hi lo n : Z) : M (Z * Z) :=
  if n <? w then
    if n =? 0 then ret (hi, lo)
    else
      let! a := shl w 94 hi n in
      let! m := ex 94 (w - n) in
      let! b := shr 94 lo m in
      let! l := shl w 95 lo n in
      ret (Z.lor a b, l)
  else if n <? 2 * w then
    let! m := ex 98 (n - w) in
    let! h := shl w 98 lo m in
    ret (h, 0)
  else ret (0, 0).

Definition shr64 (w hi lo n : Z) : M (Z * Z) :=
  if n <? w then
    if n =? 0 then ret (hi, lo)
    else
      let! h := shr 114 hi n in
      let! a := shr 115 lo n in
      let! m := ex 115 (w - n) in
      let! b := shl w 115 hi m in
      ret (h, Z.lor a b)
  else if n <? 2 * w then
    let! m := ex 119 (n - w) in
    let! l := shr 119 hi m in
    ret (0, l)
  else ret (0, 0).

Definition shr64_jam (g : cfg) (w hi lo n : Z) : M (Z * Z) :=
  if n <? w then
    if n =? 0 then ret (hi, lo)
    else
      let! m := ex 135 (w - n) in
      let! h := shr 136 hi n in
      let! a := shr 137 lo n in
      let! b := shl w 137 hi m in
      let! c := shl w 137 lo m in
      ret (h, Z.lor (Z.lor a b) (b2z (negb (c =? 0))))
  else if n <? 2 * w then
    if (n =? w) && negb (no_case_w g) then ret (0, Z.lor hi (b2z (negb (lo =? 0))))
    else
      let! m := ex 144 (n - w) in
      let! a := shr 144 hi m in
      let! m' := ex 144 (2 * w - n) in
      let! b := shl w 144 hi m' in
      ret (0, Z.lor a (b2z (negb (Z.lor b lo =? 0))))
  else ret (0, b2z (negb (Z.lor hi lo =? 0))).

Definition add64 (w ah al bh bl : Z) : Z * Z :=
  let l := (al + bl) mod 2 ^ w in ((ah + bh + b2z (l <? al)) mod 2 ^ w, l).

Definition sub64 (w ah al bh bl : Z) : Z * Z :=
  ((ah - bh - b2z (al <? bl)) mod 2 ^ w, (al - bl) mod 2 ^ w).

Definition norm64 (g : cfg) (w hi lo : Z) : M (Z * Z * Z) :=
  let! n0 := ex 186 0 in
  let! (h, l, n) := (if hi =? 0 then let! n := ex 187 w in ret (lo, 0, n) else ret (hi, lo, n0)) in
  let! c := clz g h in
  let! (h, l) := (if c =? 0 then ret (h, l)
                  else
                    let! a := shl w 190 h c in
                    let! m := ex 190 (w - c) in
                    let! b := shr 190 l m in
                    let! l' := shl w 191 l c in
                    ret (Z.lor a b, l')) in
  let! n := ex 195 (n + c) in
  ret (h, l, n).

(* ---- packing of the special results ---- *)

Definition pack_zero (w eb fb sg : Z) : M (Z * Z) :=
  let! n := ex 378 (fb + eb) in shl64 w 0 sg n.

Definition pack_inf (w eb fb sg : Z) : M (Z * Z) :=
  let! s := shl w 383 sg eb in
  let! p := shl w 383 1 eb in
  let! p := ex 383 p in
  let! m := ex 383 (p - 1) in
  shl64 w 0 (Z.lor s m) fb.

Definition pack_qnan (w eb fb : Z) : M (Z * Z) :=
  let! p := shl w 388 1 eb in
  let! p := ex 388 p in
  let! m := ex 388 (p - 1) in
  let! t := shl w 388 m 1 in
  let! n := ex 388 (fb - 1) in
  shl64 w 0 (Z.lor t 1) n.

(* ---- unpacking ---- *)

Inductive kind : Type := KZero | KFin | KInf | KNan.
Record unp : Type := Unp { u_sg : Z; u_k : kind; u_xe : Z; u_hi : Z; u_lo : Z }.

Definition unpack (g : cfg) (w eb fb hi lo : Z) : M unp :=
  let! p := shl w 408 1 eb in
  let! p := ex 408 p in
  let! emaxf := ex 408 (p - 1) in
  let! (_, sel) := shr64 w hi lo fb in
  let! ns := ex 410 (fb + eb) in
  let! (_, ssl) := shr64 w hi lo ns in
  let! nm := ex 411 (2 * w - 1 - fb) in
  let! (mh, ml) := shl64 w hi lo nm in
  let! e := ex 412 (Z.land sel emaxf) in
  let sg := Z.land ssl 1 in
  let! xe0 := ex 415 0 in
  if e =? emaxf then
    let! t := shl w 420 mh 1 in
    ret (Unp sg (if Z.lor t ml =? 0 then KInf else KNan) xe0 mh ml)
  else if e =? 0 then
    if Z.lor mh ml =? 0 then ret (Unp sg KZero xe0 mh ml)
    else
      let! (h, l, n) := norm64 g w mh ml in
      let! x2 := ex 429 (xoff g + 2) in
      let! k := ex 429 (eb - 1) in
      let! q := shl w 429 1 k in
      let! q := ex 429 q in
      let! x := ex 429 (x2 - q) in
      let! xe := ex 429 (x - n) in
      ret (Unp sg KFin xe h l)
  else
    let! x1 := ex 434 (xoff g + 1) in
    let! k := ex 434 (eb - 1) in
    let! q := shl w 434 1 k in
    let! q := ex 434 q in
    let! x := ex 434 (x1 - q) in
    let! xe := ex 434 (e + x) in
    ret (Unp sg KFin xe (Z.lor mh (2 ^ (w - 1))) ml).

(* ---- the rounding core ---- *)

Definition round_pack (g : cfg) (w eb fb sg xe hi lo : Z) : M (Z * Z) :=
  let! k := ex 453 (eb - 1) in
  let! hb := shl w 453 1 k in
  let! hb := ex 453 hb in
  let! x2 := ex 454 (xoff g + 2) in
  let! eminx := ex 454 (x2 - hb) in
  let! xh := ex 455 (xoff g + hb) in
  let! emaxx := ex 455 (xh - 1) in
  let! sh := ex 456 (2 * w - 3 - fb) in
  let! eb0 := ex 457 0 in
  if emaxx <? xe then pack_inf w eb fb sg
  else
    let! (sh, ebase) :=
      (if eminx <=? xe then let! b := ex 481 (xe - eminx) in ret (sh, b)
       else
         let! d := ex 484 (eminx - xe) in
         let! s := ex 484 (sh + d) in
         let! s := (if 2 * w - 1 <? s then ex 485 (2 * w - 1) else ret s) in
         ret (s, eb0)) in
    let! (th, tl) := shr64_jam g w hi lo sh in
    let! l2 := shr 493 tl 2 in
    let so := Z.land (if sticky_off g then l2 else Z.lor tl l2) 1 in
    let so := if tie_away g then Z.lor so 1 else so in
    let! l1 := shr 499 tl 1 in
    let inc := Z.land l1 so in
    let! (kh, kl) := shr64 w th tl 2 in
    let! s := shl w 505 sg eb in
    let! (oh, ol) := shl64 w 0 (Z.lor s ebase) fb in
    ret (add64 w kh kl oh (Z.lor ol inc)).

(* ---- the addition ---- *)

Definition align (g : cfg) (w hi lo n : Z) : M (Z * Z) :=
  if mark_off g then shr64 w hi lo n else shr64_jam g w hi lo n.

(* line 551: the first operand has the smaller (exponent, significand) *)
Definition below (a b : unp) : bool :=
  (u_xe a <? u_xe b)
  || ((u_xe a =? u_xe b) && ((u_hi a <? u_hi b) || ((u_hi a =? u_hi b) && (u_lo a <? u_lo b)))).

Definition add_fin (g : cfg) (w eb fb : Z) (ua ub : unp) : M (Z * Z) :=
  let (big, sm) := if below ua ub then (ub, ua) else (ua, ub) in
  let! d := ex 555 (u_xe big - u_xe sm) in
  let! xe := ex 556 (u_xe big) in
  if u_sg big =? u_sg sm then
    let! n := ex 559 (d + 1) in
    let! (sh, sl) := align g w (u_hi sm) (u_lo sm) n in
    let! ah := shr 560 (u_hi big) 1 in
    let! al := shr 560 (u_lo big) 1 in
    let! ac := shl w 560 (u_hi big) (w - 1) in
    let (zh, zl) := add64 w ah (Z.lor al ac) sh sl in
    if 2 ^ (w - 1) <=? zh then
      let! xe := ex 562 (xe + 1) in
      round_pack g w eb fb (u_sg big) xe zh zl
    else
      let! a := shl w 564 zh 1 in
      let! b := shr 564 zl (w - 1) in
      let! l := shl w 565 zl 1 in
      round_pack g w eb fb (u_sg big) xe (Z.lor a b) l
  else
    let! (sh, sl) := align g w (u_hi sm) (u_lo sm) d in
    let (zh, zl) := sub64 w (u_hi big) (u_lo big) sh sl in
    if zh <? 2 ^ (w - 1) then
      if Z.lor zh zl =? 0 then pack_zero w eb fb 0
      else if 2 ^ (w - 2) <=? zh then
        let! a := shl w 573 zh 1 in
        let! b := shr 573 zl (w - 1) in
        let! l := shl w 574 zl 1 in
        let! xe := ex 575 (xe - 1) in
        round_pack g w eb fb (u_sg big) xe (Z.lor a b) l
      else
        let! (h, l, n) := norm64 g w zh zl in
        let! xe := ex 580 (xe - n) in
        round_pack g w eb fb (u_sg big) xe h l
    else round_pack g w eb fb (u_sg big) xe zh zl.

Definition add_words (g : cfg) (w eb fb ah al bh bl : Z) : M (Z * Z) :=
  let! ua := unpack g w eb fb ah al in
  let! ub := unpack g w eb fb bh bl in
  match u_k ua, u_k ub with
  | KNan, _ | _, KNan => pack_qnan w eb fb
  | KInf, KInf => if u_sg ua =? u_sg ub then ret (ah, al) else pack_qnan w eb fb
  | KInf, _ => ret (ah, al)
  | _, KInf => ret (bh, bl)
  | KZero, KZero => pack_zero w eb fb (Z.land (u_sg ua) (u_sg ub))
  | KZero, KFin => ret (bh, bl)
  | KFin, KZero => ret (ah, al)
  | KFin, KFin => add_fin g w eb fb ua ub
  end.

(* on patterns: a pattern is a whole number below 2^(1 + eb + fb), held as its high and its low word *)
Definition add_run (g : cfg) (w eb fb a b : Z) : M Z :=
  let! (rh, rl) := add_words g w eb fb (a / 2 ^ w) (a mod 2 ^ w) (b / 2 ^ w) (b mod 2 ^ w) in
  ret (rh * 2 ^ w + rl).

Definition add_pat (g : cfg) (w eb fb a b : Z) : Z := fst (add_run g w eb fb a b).
Definition add_log (g : cfg) (w eb fb a b : Z) : list ev := snd (add_run g w eb fb a b).
