(* XMUL64_Statement.v: what is stated of the product of two Fix numbers of Orlog. Definitions only, no proof.
   Written by the assistant (Claude Opus 5.6) on 2026-12-31. Coq 8.20.1, standard library.

   A Fix is a signed whole number of 64 bits that stands for itself divided by 2^32. The product of the Fix numbers a
   and b is a * b / 2^32, rounded to the nearest whole number, a tie to the even one, and refused if that does not fit
   in 64 bits. The four texts spoken of are those of Orlog at commit 34edddcb: src/orlog/numeric_ref.py (the
   reference), src/orlog/rt_py.py (Python), rt_c/orlog_rt.h (C) and rt_rs/orlog_rt.rs (Rust). Their formulas are copied
   here by hand.

   IN WORDS.
   1. NEAREST. The rounding that the reference writes as a floor and a comparison gives the nearest whole number, a tie
      to the even one, and no other number is that.
   2. TEXTS. The four texts work in four ways: with a reduced fraction, with sizes and a sign, with four products of
      32-bit halves on 64-bit words, and with one product of 128 bits. For every two numbers of 64 bits the four give
      the same answer: the same number, or all four a refusal.
   3. PROGRAM. A straight-line program of 54 instructions on 64-bit words, without a branch, gives that answer for every
      two words: a word that says whether it is refused, and the word of the number, which is 0 if it is refused.
   4. REFUSED. The product is refused exactly if a * b lies at or above 2^95 - 2^31 or below - 2^95 - 2^31.
   5. LAWS. The order of the two does not matter. One is neutral. Where products are not refused: a product is never
      further than half a step of 2^-32 from the true one; with a factor that is not negative, a larger number never
      gives a smaller product; and to turn the sign of one factor turns the sign of the product.

   WHAT IS NOT STATED. That the texts do what the formulas here do: that is a reading. That the Rust text's product fits
   in its 128 bits: the formula for it works on whole numbers without a bound. Nothing about a compiler, a processor or
   time; nothing about the name of the refusal or the clause that it carries; nothing about the other operations. *)
From Coq Require Import ZArith List Bool.
From MKF.walk64 Require Import PC_W64_Contract.
Import ListNotations.
Open Scope Z_scope.

(* ---- numbers of 64 bits, words, and an answer: a number, or None for a refusal ---- *)
Definition is_i64 (z : Z) : Prop := - 2 ^ 63 <= z < 2 ^ 63.
Definition in_i64 (z : Z) : bool := (- 2 ^ 63 <=? z) && (z <? 2 ^ 63).
Definition fix_chk (z : Z) : option Z := if in_i64 z then Some z else None.
Definition fix_word (z : Z) : Z := z mod 2 ^ 64.
Definition fix_num (x : Z) : Z := if x <? 2 ^ 63 then x else x - 2 ^ 64.

(* ---- 1: the rounding ---- *)
Definition nearest_even (n d q : Z) : Prop :=
  2 * Z.abs (n - q * d) <= d /\ (2 * Z.abs (n - q * d) = d -> Z.even q = true).
Definition half_even (n d : Z) : Z :=
  let q := n / d in let r := n mod d in
  if (d <? 2 * r) || ((2 * r =? d) && Z.odd q) then q + 1 else q.
Definition NEAREST : Prop :=
  forall n d, 0 < d -> nearest_even n d (half_even n d) /\ forall q, nearest_even n d q -> q = half_even n d.

(* the product, as the specification says it *)
Definition fix_mul (a b : Z) : option Z := fix_chk (half_even (a * b) (2 ^ 32)).

(* ---- 2: the four texts ---- *)

(* the reference: Python's Fraction reduces a * b / 2^32 before it is rounded *)
Definition ref_mul (a b : Z) : option Z :=
  let g := Z.gcd (a * b) (2 ^ 32) in fix_chk (half_even (a * b / g) (2 ^ 32 / g)).

(* Python: the sizes are multiplied, shifted and rounded; then the sign *)
Definition rhe_shift (m k : Z) : Z :=
  let q := Z.shiftr m k in let r := Z.land m (Z.shiftl 1 k - 1) in let half := Z.shiftl 1 (k - 1) in
  if (half <? r) || ((r =? half) && Z.odd q) then q + 1 else q.
Definition py_mul (a b : Z) : option Z :=
  let m := rhe_shift (Z.abs a * Z.abs b) 32 in fix_chk (if Bool.eqb (a <? 0) (b <? 0) then m else - m).

(* Rust: one signed product of 128 bits, an arithmetic shift, the low bits, and the check *)
Definition rs_mul (a b : Z) : option Z :=
  let p := a * b in let q := Z.shiftr p 32 in let r := Z.land p (2 ^ 32 - 1) in
  fix_chk (if (2 ^ 31 <? r) || ((r =? 2 ^ 31) && (Z.land q 1 =? 1)) then q + 1 else q).

(* C: words of 64 bits; every sum, difference and product is taken modulo 2^64 *)
Definition wrap (z : Z) : Z := z mod 2 ^ 64.
Definition c_mag (a : Z) : Z := if a <? 0 then wrap (0 - wrap a) else wrap a.
Definition c_mul64 (a b : Z) : Z * Z :=
  let a0 := Z.land a (2 ^ 32 - 1) in let a1 := Z.shiftr a 32 in
  let b0 := Z.land b (2 ^ 32 - 1) in let b1 := Z.shiftr b 32 in
  let p00 := wrap (a0 * b0) in let p01 := wrap (a0 * b1) in
  let p10 := wrap (a1 * b0) in let p11 := wrap (a1 * b1) in
  let mid := wrap (wrap (Z.shiftr p00 32 + Z.land p01 (2 ^ 32 - 1)) + Z.land p10 (2 ^ 32 - 1)) in
  (wrap (wrap (wrap (p11 + Z.shiftr p01 32) + Z.shiftr p10 32) + Z.shiftr mid 32),
   Z.lor (wrap (Z.shiftl mid 32)) (Z.land p00 (2 ^ 32 - 1))).
Definition c_signed (neg : bool) (m : Z) : option Z :=
  if neg then (if 2 ^ 63 - 1 <? m then None else if m =? 2 ^ 63 then Some (- 2 ^ 63) else Some (- m))
  else if 2 ^ 63 - 1 <? m then None else Some m.
Definition c_mul (a b : Z) : option Z :=
  let hl := c_mul64 (c_mag a) (c_mag b) in let hi := fst hl in let lo := snd hl in
  let qh := Z.shiftr hi 32 in
  let ql := Z.lor (wrap (Z.shiftl hi 32)) (Z.shiftr lo 32) in
  let f := Z.land lo (2 ^ 32 - 1) in
  let up := (2 ^ 31 <? f) || ((f =? 2 ^ 31) && negb (Z.land ql 1 =? 0)) in
  let ql' := if up then wrap (ql + 1) else ql in
  let qh' := if up && (ql' =? 0) then wrap (qh + 1) else qh in
  if negb (qh' =? 0) then None else c_signed (negb (Bool.eqb (a <? 0) (b <? 0))) ql'.

Definition TEXTS : Prop :=
  forall a b, is_i64 a -> is_i64 b ->
  ref_mul a b = fix_mul a b /\ py_mul a b = fix_mul a b /\ rs_mul a b = fix_mul a b /\ c_mul a b = fix_mul a b.

(* ---- 3: a program without a branch, on 64-bit words ---- *)
Definition k31 : amt := mk_amt 31 eq_refl.
Definition k32 : amt := mk_amt 32 eq_refl.
Definition k63 : amt := mk_amt 63 eq_refl.

(* inputs: v0 = a, v1 = b, signed numbers in two's complement; outputs: all ones if refused, else 0; and the number,
   0 if refused *)
Definition xmul_program : program :=
  mk_program 2
    [ Shr 0 k63      (* v2: 1 if a is negative *)
    ; Shr 1 k63      (* v3: 1 if b is *)
    ; Const 0        (* v4 *)
    ; Sub 4 2        (* v5: all ones if a is negative *)
    ; Sub 4 3        (* v6: all ones if b is *)
    ; Xor 0 5        (* v7 *)
    ; Sub 7 5        (* v8: the size of a *)
    ; Xor 1 6        (* v9 *)
    ; Sub 9 6        (* v10: the size of b *)
    ; Trunc32 8      (* v11: a0 *)
    ; Shr 8 k32      (* v12: a1 *)
    ; Trunc32 10     (* v13: b0 *)
    ; Shr 10 k32     (* v14: b1 *)
    ; MulW32 11 13   (* v15: p00 *)
    ; MulW32 11 14   (* v16: p01 *)
    ; MulW32 12 13   (* v17: p10 *)
    ; MulW32 12 14   (* v18: p11 *)
    ; Shr 15 k32     (* v19 *)
    ; Trunc32 16     (* v20 *)
    ; Trunc32 17     (* v21 *)
    ; Add 19 20      (* v22 *)
    ; Add 22 21      (* v23: mid *)
    ; Shl 23 k32     (* v24 *)
    ; Trunc32 15     (* v25 *)
    ; Or 24 25       (* v26: the low word of the product of the sizes *)
    ; Shr 16 k32     (* v27 *)
    ; Shr 17 k32     (* v28 *)
    ; Add 18 27      (* v29 *)
    ; Add 29 28      (* v30 *)
    ; Shr 23 k32     (* v31 *)
    ; Add 30 31      (* v32: its high word *)
    ; Shr 32 k32     (* v33: the quotient by 2^32, above 64 bits *)
    ; Shl 32 k32     (* v34 *)
    ; Shr 26 k32     (* v35 *)
    ; Or 34 35       (* v36: the quotient's low 64 bits *)
    ; Trunc32 26     (* v37: the rest *)
    ; Const 1        (* v38 *)
    ; And 36 38      (* v39: 1 if the quotient is odd *)
    ; Add 37 39      (* v40: above 2^31 exactly if the quotient is to be rounded up *)
    ; Shl 38 k31     (* v41: 2^31 *)
    ; LtuMask 41 40  (* v42: all ones if it is *)
    ; Sub 36 42      (* v43: the size of the answer, its low 64 bits *)
    ; LtuMask 43 36  (* v44: all ones if that addition ran over *)
    ; Sub 33 44      (* v45: the size of the answer above 64 bits *)
    ; Xor 5 6        (* v46: all ones if the signs differ *)
    ; Const (2 ^ 63 - 1)  (* v47 *)
    ; Sub 47 46      (* v48: the largest size that fits: 2^63 - 1, or 2^63 below zero *)
    ; LtuMask 48 43  (* v49 *)
    ; LtuMask 4 45   (* v50 *)
    ; Or 49 50       (* v51: all ones if the product is refused *)
    ; Xor 43 46      (* v52 *)
    ; Sub 52 46      (* v53: the answer's word *)
    ; Not 51         (* v54 *)
    ; And 53 54 ]    (* v55: the same, 0 if refused *)
    [51; 55]%nat.

Definition any_words (ins : list Z) : Prop := True.
Definition xmul_spec (ins : list Z) : list Z :=
  match ins with
  | [x; y] => match fix_mul (fix_num x) (fix_num y) with Some z => [0; fix_word z] | None => [MASK; 0] end
  | _ => []
  end.
Definition PROGRAM : Prop := implements xmul_program any_words xmul_spec.

(* ---- 4: when it is refused ---- *)
Definition REFUSED : Prop :=
  forall a b, fix_mul a b = None <-> (2 ^ 95 - 2 ^ 31 <= a * b \/ a * b < - 2 ^ 95 - 2 ^ 31).

(* ---- 5: laws ---- *)
Definition LAWS : Prop :=
  (forall a b, fix_mul a b = fix_mul b a) /\
  (forall a, is_i64 a -> fix_mul a (2 ^ 32) = Some a) /\
  (forall a b z, fix_mul a b = Some z -> 2 * Z.abs (z * 2 ^ 32 - a * b) <= 2 ^ 32) /\
  (forall a a' b z z', 0 <= b -> a <= a' -> fix_mul a b = Some z -> fix_mul a' b = Some z' -> z <= z') /\
  (forall a b z z', fix_mul a b = Some z -> fix_mul (- a) b = Some z' -> z' = - z).

Definition XMUL64 : Prop := NEAREST /\ TEXTS /\ PROGRAM /\ REFUSED /\ LAWS.
