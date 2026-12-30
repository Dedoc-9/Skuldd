(* DOT_Model.v: dot32, the exact dot product of binary32 numbers rounded once, as steps on 32-bit whole numbers.
   Definitions only: no statement, no proof. Written by the assistant (Claude Opus 5.6) on 2026-12-29. Coq 8.20.1.

   It follows the C text dot32.h step by step, sha256
   f85e65bda8673a60eac1cb331cf39fe634a8144bf479b78bd3ee76bab81ecc5c;
   that it does is a reading and tests, not a proof. Each sum, product and shift to the left is cut to 32 bits, as C
   cuts an unsigned word.

   A sum is held in 75 words. One unit is 2^-298. Words 0 to 36 are the columns of the positive products, column i
   counting units of 2^(16 i); words 37 to 73 are those of the negative ones; word 74 counts the terms with an infinity
   or a NaN. No carry is made before the end. *)
From Coq Require Import ZArith List Bool.
Import ListNotations.
Open Scope Z_scope.

Definition wcut (z : Z) : Z := z mod 2 ^ 32.
Definition low16 (z : Z) : Z := Z.land z 65535.
Definition at_word (s : list Z) (k : Z) : Z := nth (Z.to_nat k) s 0.
Definition places (n : nat) : list Z := map Z.of_nat (seq 0 n).

(* ---- one term ---- *)

(* is an input bad; the first of the four words it adds to; the four pieces *)
Definition piece : Set := (Z * Z * (Z * Z * Z * Z))%type.
Definition d32_term (x y : Z) : piece :=
  let ex := Z.land (Z.shiftr x 23) 255 in
  let ey := Z.land (Z.shiftr y 23) 255 in
  let neg := Z.shiftr (Z.lxor x y) 31 in
  if (ex =? 255) || (ey =? 255) then (1, wcut (neg * 37), (0, 0, 0, 0))
  else
    let nx := if ex =? 0 then 0 else 1 in
    let ny := if ey =? 0 then 0 else 1 in
    let mx := Z.lor (Z.land x 8388607) (wcut (Z.shiftl nx 23)) in
    let my := Z.lor (Z.land y 8388607) (wcut (Z.shiftl ny 23)) in
    let s := wcut ((ex - nx) + (ey - ny)) in
    let xl := low16 mx in
    let xh := Z.shiftr mx 16 in
    let yl := low16 my in
    let yh := Z.shiftr my 16 in
    let a := wcut (xl * yl) in
    let b := wcut (Z.shiftr a 16 + wcut (wcut (xl * yh) + wcut (xl * yh))) in
    let l0 := low16 a in
    let l1 := low16 b in
    let l2 := wcut (Z.shiftr b 16 + wcut (xh * yh)) in
    let n := Z.land s 15 in
    let m := 16 - n in
    (0, wcut (neg * 37 + Z.shiftr s 4),
     (low16 (wcut (Z.shiftl l0 n)),
      Z.lor (low16 (wcut (Z.shiftl l1 n))) (Z.shiftr l0 m),
      Z.lor (low16 (wcut (Z.shiftl l2 n))) (Z.shiftr l1 m),
      Z.shiftr l2 m)).

(* what a term adds to the word k *)
Definition d32_gives (t : piece) (k : Z) : Z :=
  let '(bad, base, (p0, p1, p2, p3)) := t in
  if k =? 74 then bad
  else if k =? base then p0 else if k =? base + 1 then p1 else if k =? base + 2 then p2 else if k =? base + 3 then p3
  else 0.

(* ---- the 75 words ---- *)

Definition d32_zero : list Z := map (fun _ => 0) (places 75).
Definition d32_add (s : list Z) (t : piece) : list Z :=
  map (fun k => wcut (at_word s k + d32_gives t k)) (places 75).
Definition d32_join (a b : list Z) : list Z := map (fun k => wcut (at_word a k + at_word b k)) (places 75).
Definition d32_sum (l : list (Z * Z)) : list Z :=
  fold_left (fun s xy => d32_add s (d32_term (fst xy) (snd xy))) l d32_zero.

(* ---- the end: the only carry, the difference, the one rounding ---- *)

(* the 37 columns from word k on as 16-bit digits, then two zeros *)
Definition d32_carry (s : list Z) (k : Z) : list Z :=
  snd (fold_left (fun (st : Z * list Z) i => let v := wcut (at_word s (k + i) + fst st) in
                    (Z.shiftr v 16, snd st ++ [low16 v])) (places 37) (0, [])) ++ [0; 0].

(* the number of bits of a digit from 1 to 65535 *)
Definition d32_bits (v : Z) : Z :=
  let '(n, v) := if 256 <=? v then (9, Z.shiftr v 8) else (1, v) in
  let '(n, v) := if 16 <=? v then (n + 4, Z.shiftr v 4) else (n, v) in
  let '(n, v) := if 4 <=? v then (n + 2, Z.shiftr v 2) else (n, v) in
  if 2 <=? v then n + 1 else n.

Definition d32_round (s : list Z) : Z :=
  if negb (at_word s 74 =? 0) then 2143289344
  else
    let a := d32_carry s 0 in
    let b := d32_carry s 37 in
    (* the highest digit that differs decides *)
    let '(diff, neg) := fold_left (fun (st : bool * bool) i =>
        if at_word a i =? at_word b i then st else (true, at_word a i <? at_word b i)) (places 37) (false, false) in
    if negb diff then 0
    else
      let big := if neg then b else a in
      let sml := if neg then a else b in
      let '(_, top, z0) := fold_left (fun (st : Z * Z * list Z) i =>
          let '(out, top, z) := st in
          let t := wcut (wcut (65536 + at_word big i) - wcut (at_word sml i + out)) in
          (wcut (1 - Z.shiftr t 16), (if low16 t =? 0 then top else i), z ++ [low16 t])) (places 37) (0, 0, []) in
      let z := z0 ++ [0; 0] in
      let sign := if neg then 2147483648 else 0 in
      let len := 16 * top + d32_bits (at_word z top) in
      if 426 <? len then Z.lor sign 2139095040
      else
        let low := if 173 <? len then len - 24 else 149 in
        let j := Z.shiftr low 4 in
        let n := Z.land low 15 in
        let hj := Z.shiftr (low - 1) 4 in
        let hn := Z.land (low - 1) 15 in
        let m0 := Z.lor (Z.shiftr (at_word z j) n) (wcut (Z.shiftl (at_word z (j + 1)) (16 - n))) in
        let m := if 8 <? n then Z.lor m0 (wcut (Z.shiftl (at_word z (j + 2)) (32 - n))) else m0 in
        let lost := fold_left (fun l i => if i <? hj then Z.lor l (at_word z i) else l) (places 37)
                      (Z.land (at_word z hj) (2 ^ hn - 1)) in
        let up := Z.land (Z.land (Z.shiftr (at_word z hj) hn) 1)
                    (Z.lor (if lost =? 0 then 0 else 1) (Z.land m 1)) in
        Z.lor sign (wcut (wcut (Z.shiftl (low - 149) 23) + (m + up))).

Definition W_dot32 (l : list (Z * Z)) : Z := d32_round (d32_sum l).
