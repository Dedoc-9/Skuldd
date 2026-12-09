(* CRQL_Limb_Statement.v, version 2. Written by the assistant: drafted 2026-11-28, completed 2026-11-29 (UTC). It is
   a statement only under the owner's sha256 of this file (R1); a copy without that record is a draft. Nothing is
   proved here.

   WHAT IT SUCCEEDS. Version 1 of this file (sha256
   8d3d871c4256c175f786df0b842191e881fe4d04b4cb7b444b7972602a7a8cdb, written 2026-11-28), whose statement had the
   same name, CRQL_LIMB. Version 1 and the proof files written for it stay as they are.
   WHAT CHANGED, by item CR-L1, option (a), of the Turn 305 sheet of 2026-11-28 (sha256
   c1d0307b75ec672f40e51e016003cb19f681997cd1a4c1e64b83a53d925f4ed7):
   - Eight definitions were recursive definitions of their own (Fixpoints): addat, carry_of, limbs_of, mul_row,
     mul_cols, sub_l, mul24_cols and horner_l. The tier's feature rows refuse every such definition in a tier source
     (ruling Q4). Here the recursion of each is the standard library's recursor list_rect on the list version 1's
     text took apart, with the same cases and the same step.
   - The notation  do x <- o ; f  is no longer defined here. It stands once, in CRQ_Guard.v, with word, count, bind,
     shl, shr and sub, which version 1 took from the statement CRQ_NOWRAP. This file imports CRQ_Guard.v and no
     longer imports that statement.
   - The kernel file is version 2: horner changed there as horner_l did here.
   Every other definition, and the statement CRQL_LIMB, is version 1's, byte for byte. Comment lines were added so
   that each definition has its own.

   THE FILES THIS STATEMENT IS ABOUT, each by its sha256, so that this file's own hash fixes all three:
     sincos32c/CRQ_Consts.v   3144f95ebfac66d557981de721e2c79c9b7f6bd95e5042e7c662ce2eb54d9842   the 29 constants
     sincos32c/CRQ_Kernel.v   fc95f005faae6da25c988b7b5261950aa72d2a72319dded3baee24d72630cce4   the kernel crq
     sincos32c/CRQ_Guard.v    272186c7c3b278ead2c2f82fc92f51d62dbf92b2e5fbfcfc9f262a7a808414fc   the guards
   The first two are files the statement SINCOS32_CR_OF_CLEAR names too, and the statement CRQ_NOWRAP names all
   three; this file stands beside those statements and changes nothing in them.

   WHAT IS STATED. The limb build crql.h (second version, sha256
   ae011dec285501e94ed04337e56350657682a90e759301a06f94d620badca064) does crq's work with every 128-bit word held as
   eight 16-bit limbs in 32-bit unsigned words. crqlc below is the assistant's transcription of it, with a guard at
   every arithmetic step, all on words of 32 bits:
     add32, mul32, sub32   the sum or product is below 2^32, the difference is not below zero;
     shl32                 the count is below 32 and no bit is lost: the shifted value is below 2^32;
     shr32                 the count is below 32.
   One failed guard makes the whole result None. A limb word is a list of eight values, least significant first.
   CRQL_LIMB says that at every 32-bit pattern no guard fails and the guarded limb kernel returns crq's pair. So it
   says two things at once: the limb steps never leave a 32-bit word and never shift by 32 or more, and what they
   compute is what crq computes.

   HOW THE RECURSIONS ARE WRITTEN.  @list_rect Z (fun _ => T) a (fun x rest go => b) l  is the value, of type T, by
   recursion on the list l: a when l is empty, and b when l is x :: rest, where go stands for the value of the same
   recursion on rest. Where version 1's definition gave its recursive call other arguments than it had received (an
   index, a carry, the columns, a second list, a borrow), T is the type of functions of those arguments: a and b
   then take them, and go is applied to the values version 1 passed on. The list is: the columns for addat (whose
   index is matched inside the step, after the columns, as version 1's text matched it), carry_of and limbs_of; bs
   for mul_row; az for mul_cols; a for sub_l; ts for mul24_cols; cs for horner_l.

   WHAT IS NOT STATED.
   - Anything about the text of crql.h, a compiler, a shader compiler, a driver or a device. That crqlc follows
     crql.h line by line is to be read, not proved. A binary or a device is tied to crq by comparison on every
     input, as before.
   - The table crql_consts.inc. The limbs of the constants are computed here from CRQ_A and CRQ_B (limbs8); that
     the table holds the same limbs is measured by cmp_l.c's self-test, not proved.
   - Masks (AND), joins (OR), comparisons and the choice of a limb by its index are total here and carry no guard.
     A limb chosen past the eighth is 0, as in crql.h's selection loops. The loop counters of crql.h and the small
     sums that only name a limb or a column (i + k, j + 1, q + 2) are not modelled as guarded steps.
   - The high product's carry out of its last column and the 24-bit product's ninth column are dropped, as in
     crql.h; that they are zero is not stated separately (the equality with crq implies the value is right).
   - The order of the guards inside one C expression, where C fixes none.
   - Nothing here is about HLSL's own rules or about Orlog.
   - That the eight definitions in this form are version 1's functions. The cases and the steps are version 1's,
     written out again; that both forms return the same value on every input is for the proof that follows the
     owner's hash to show.
   - Anything separate about odd shapes, kept from version 1 as they were: sub_l on two lists of unequal length
     returns the limbs up to the end of the shorter, and no guard fails there; horner_l of an empty list of
     constants is None, where the statement CRQ_NOWRAP's horner_c of one is Some 0. CRQL_LIMB speaks of crqlc at a
     pattern only. *)
From Coq Require Import ZArith Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard.
Import ListNotations.
Local Open Scope Z_scope.

(* add32: a + b on a 32-bit word with no wrap *)
Definition add32 (a b : Z) : option Z := word 32 (a + b).
(* mul32: a * b on a 32-bit word with no wrap *)
Definition mul32 (a b : Z) : option Z := word 32 (a * b).
(* sub32: a - b on a 32-bit word with no borrow *)
Definition sub32 (a b : Z) : option Z := sub 32 a b.
(* shl32: x << s on a 32-bit word, the count below 32 and no bit lost *)
Definition shl32 (x s : Z) : option Z := shl 32 x s.
(* shr32: x >> s on a 32-bit word, the count below 32 *)
Definition shr32 (x s : Z) : option Z := shr 32 x s.

(* L8: the eight limb indices *)
Definition L8 : list Z := [0; 1; 2; 3; 4; 5; 6; 7].
(* the eight limbs of a 128-bit value, and limb number j of a word (0 past the eighth) *)
Definition limbs8 (c : Z) : list Z := map (fun i => Z.land (Z.shiftr c (16 * i)) 65535) L8.
(* limb: limb number j of a word, 0 past its last *)
Definition limb (P : list Z) (j : Z) : Z := nth (Z.to_nat j) P 0.

(* col[j] += v *)
(* addat, by list_rect on the columns: None for no column; at c :: rest, go j' stands for addat j' v rest *)
Definition addat (j : nat) (v : Z) (col : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => nat -> option (list Z))
    (fun _ : nat => @None (list Z))
    (fun (c : Z) (rest : list Z) (go : nat -> option (list Z)) (j0 : nat) =>
       match j0 with
       | O => do s <- add32 c v; Some (s :: rest)
       | S j' => do r <- go j'; Some (c :: r)
       end) col j.
(* carry = (col + carry) >> 16 along a list of columns; the same with each sum's low 16 bits kept as a limb *)
(* carry_of, by list_rect on the columns: the carry itself for no column; at c :: rest, go x stands for
   carry_of rest x *)
Definition carry_of (cols : list Z) (carry : Z) : option Z :=
  @list_rect Z (fun _ : list Z => Z -> option Z)
    (fun cy : Z => Some cy)
    (fun (c : Z) (rest : list Z) (go : Z -> option Z) (cy : Z) =>
       do s <- add32 c cy; go (Z.shiftr s 16)) cols carry.
(* limbs_of, by list_rect on the columns: no limb for no column; at c :: rest, go x stands for limbs_of rest x *)
Definition limbs_of (cols : list Z) (carry : Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => Z -> option (list Z))
    (fun _ : Z => Some (@nil Z))
    (fun (c : Z) (rest : list Z) (go : Z -> option (list Z)) (cy : Z) =>
       do s <- add32 c cy; do r <- go (Z.shiftr s 16); Some (Z.land s 65535 :: r)) cols carry.

(* crql_mulhi: 64 products of two limbs, each split into 16-bit halves before it is added to its two columns *)
(* mul_step: one product ai * bk, its low half added to column j and its high half to column j + 1 *)
Definition mul_step (ai bk : Z) (j : nat) (col : list Z) : option (list Z) :=
  do p <- mul32 ai bk;
  do c1 <- addat j (Z.land p 65535) col;
  addat (S j) (Z.shiftr p 16) c1.
(* mul_row, by list_rect on the limbs bs: the columns as they are for no limb; at bk :: rest, go j' c stands for
   mul_row ai rest j' c *)
Definition mul_row (ai : Z) (bs : list Z) (j : nat) (col : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => nat -> list Z -> option (list Z))
    (fun (_ : nat) (cl : list Z) => Some cl)
    (fun (bk : Z) (rest : list Z) (go : nat -> list Z -> option (list Z)) (j0 : nat) (cl : list Z) =>
       do c <- mul_step ai bk j0 cl; go (S j0) c) bs j col.
(* mul_cols, by list_rect on the limbs az: the columns as they are for no limb; at ai :: rest, go i' c stands for
   mul_cols rest bs i' c *)
Definition mul_cols (az bs : list Z) (i : nat) (col : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => nat -> list Z -> option (list Z))
    (fun (_ : nat) (cl : list Z) => Some cl)
    (fun (ai : Z) (rest : list Z) (go : nat -> list Z -> option (list Z)) (i0 : nat) (cl : list Z) =>
       do c <- mul_row ai bs i0 cl; go (S i0) c) az i col.
(* mulhi_l: the 16 columns of a * b, the carry out of the low eight, the limbs of the high eight *)
Definition mulhi_l (a b : list Z) : option (list Z) :=
  do col <- mul_cols a b 0 (repeat 0 16);
  do c <- carry_of (firstn 8 col) 0;
  limbs_of (skipn 8 col) c.

(* crql_sub: d = a + 0x10000 - b - borrow, limb by limb, from borrow 0 *)
(* sub_l, by list_rect on the limbs a: no limb when a or b has none left; at x :: a', go b' bo stands for
   sub_l a' b' bo *)
Definition sub_l (a b : list Z) (borrow : Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => list Z -> Z -> option (list Z))
    (fun (_ : list Z) (_ : Z) => Some (@nil Z))
    (fun (x : Z) (a' : list Z) (go : list Z -> Z -> option (list Z)) (b0 : list Z) (bw : Z) =>
       match b0 with
       | y :: b' =>
           do t <- add32 x 65536;
           do u <- sub32 t y;
           do d <- sub32 u bw;
           do bo <- sub32 1 (Z.shiftr d 16);
           do r <- go b' bo;
           Some (Z.land d 65535 :: r)
       | [] => Some []
       end) a b borrow.

(* crql_shl24: un * 2^s as three limbs placed at limbs q, q + 1 and q + 2 *)
Definition shl24_l (un s : Z) : option (list Z) :=
  let q := Z.shiftr s 4 in
  let r := Z.land s 15 in
  do v0 <- shl32 (Z.land un 65535) r;
  do v1 <- shl32 (Z.shiftr un 16) r;
  do x1 <- add32 v1 (Z.shiftr v0 16);
  let w0 := Z.land v0 65535 in
  let w1 := Z.land x1 65535 in
  let w2 := Z.shiftr x1 16 in
  Some (map (fun j => if j =? q then w0 else if j =? q + 1 then w1 else if j =? q + 2 then w2 else 0) L8).

(* crql_shr24: floor(g / 2^24) *)
(* shr24_at: limb j of floor(g / 2^24), from limbs j + 1 and j + 2 of g *)
Definition shr24_at (g : list Z) (j : Z) : option Z :=
  do t <- shl32 (limb g (j + 2)) 8;
  Some (Z.land (Z.lor (Z.shiftr (limb g (j + 1)) 8) t) 65535).
(* shr24_l: the eight limbs of floor(g / 2^24) *)
Definition shr24_l (g : list Z) : option (list Z) :=
  do r0 <- shr24_at g 0;
  do r1 <- shr24_at g 1;
  do r2 <- shr24_at g 2;
  do r3 <- shr24_at g 3;
  do r4 <- shr24_at g 4;
  do r5 <- shr24_at g 5;
  Some [r0; r1; r2; r3; r4; r5; Z.shiftr (limb g 7) 8; 0].

(* crql_mul24: un * t for t of seven limbs *)
(* mul24_step: the two halves u0 and u1 of un times one limb tj, added to columns j, j + 1 and j + 2 *)
Definition mul24_step (u0 u1 tj : Z) (j : nat) (col : list Z) : option (list Z) :=
  do p0 <- mul32 u0 tj;
  do p1 <- mul32 u1 tj;
  do c0 <- addat j (Z.land p0 65535) col;
  do mid <- add32 (Z.shiftr p0 16) (Z.land p1 65535);
  do c1 <- addat (S j) mid c0;
  addat (S (S j)) (Z.shiftr p1 16) c1.
(* mul24_cols, by list_rect on the limbs ts: the columns as they are for no limb; at tj :: rest, go j' c stands for
   mul24_cols u0 u1 rest j' c *)
Definition mul24_cols (u0 u1 : Z) (ts : list Z) (j : nat) (col : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => nat -> list Z -> option (list Z))
    (fun (_ : nat) (cl : list Z) => Some cl)
    (fun (tj : Z) (rest : list Z) (go : nat -> list Z -> option (list Z)) (j0 : nat) (cl : list Z) =>
       do c <- mul24_step u0 u1 tj j0 cl; go (S j0) c) ts j col.
(* mul24_l: the nine columns of un * t and the limbs of the low eight *)
Definition mul24_l (un : Z) (t : list Z) : option (list Z) :=
  do col <- mul24_cols (Z.land un 65535) (Z.shiftr un 16) (firstn 7 t) 0 (repeat 0 9);
  limbs_of (firstn 8 col) 0.

(* crql_bitlen16 and crql_bitlen *)
(* bitlen16_l: the number of bits of a 16-bit v, counted as the powers of two not above it *)
Definition bitlen16_l (v : Z) : option Z :=
  fold_left (fun acc i => do n <- acc; do t <- shl32 1 i; add32 n (if v >=? t then 1 else 0))
            (L8 ++ [8; 9; 10; 11; 12; 13; 14; 15]) (Some 0).
(* bitlen_l: the number of bits of a limb word, from its highest limb that is not 0 *)
Definition bitlen_l (P : list Z) : option Z :=
  let ta := fold_left (fun st j => if limb P j =? 0 then st else (limb P j, j)) L8 (0, 0) in
  do hi <- mul32 16 (snd ta);
  do lo <- bitlen16_l (fst ta);
  add32 hi lo.

(* crql_bits32: bits s .. s + 31 of P; the third limb's part is cut to 16 bits before its last shift *)
Definition bits32_l (P : list Z) (s : Z) : option Z :=
  let i := Z.shiftr s 4 in
  let r := Z.land s 15 in
  do hb <- shl32 (limb P (i + 1)) 16;
  do lo <- shr32 (Z.lor (limb P i) hb) r;
  do cr <- sub32 16 r;
  do t <- shl32 (limb P (i + 2)) cr;
  do hi <- shl32 (Z.land t 65535) 16;
  Some (Z.lor lo hi).

(* crql_cut: the window from bit sh - 1; its lowest bit is the rounding bit *)
Definition cut_l (P : list Z) (sh : Z) : option Z :=
  do s <- sub32 sh 1;
  do v <- bits32_l P s;
  if Z.odd v then add32 (Z.shiftr v 1) 1 else Some (Z.shiftr v 1).

(* crql_round: P / 2^nq to the nearest binary32 pattern, sign bit clear *)
Definition round_l (P : list Z) (nq : Z) : option Z :=
  do L <- bitlen_l P;
  do a <- add32 L 125;
  if a >=? nq then
    (do sh <- sub32 L 24;
     do m <- cut_l P sh;
     do b0 <- add32 L 126;
     do be <- sub32 b0 nq;
     do be' <- (if m =? 16777216 then add32 be 1 else Some be);
     let m' := if m =? 16777216 then 8388608 else m in
     do e <- shl32 be' 23;
     Some (Z.lor e (Z.land m' 8388607)))
  else (do sh <- sub32 nq 149; cut_l P sh).

(* the two Horner loops on limb words: g = c - mulhi(g, W), from the last constant down *)
(* horner_l, by list_rect: None for an empty list; at c :: rest, r stands for horner_l rest W and is used only
   where rest is not empty *)
Definition horner_l (cs : list Z) (W : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => option (list Z)) (@None (list Z))
    (fun (c : Z) (rest : list Z) (r : option (list Z)) =>
       match rest with
       | [] => Some (limbs8 c)
       | _ => do g <- r; do t <- mulhi_l g W; sub_l (limbs8 c) t 0
       end) cs.

(* crql_sincos *)
Definition crqlc (p : Z) : option (Z * Z) :=
  let sgn := Z.shiftr p 31 in
  let E := Z.land (Z.shiftr p 23) 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then Some (NAN32, NAN32) else
  let m := if E =? 0 then F else Z.lor F 8388608 in
  if (m =? 0) || (E >=? 150) then (do s <- shl32 sgn 31; Some (s, ONE32)) else
  do k <- (if E =? 0 then Some 149 else sub32 150 E);
  do n <- (if k <? 24 then (do t <- shl32 1 k; do t1 <- sub32 t 1; Some (Z.land m t1)) else Some m);
  do qn <- (if k =? 1 then (do q <- mul32 2 n; Some (q, 0))
            else if k <? 26 then
              (do k2 <- sub32 k 2; do q <- shr32 n k2; do t <- shl32 1 k2; do t1 <- sub32 t 1;
               Some (q, Z.land n t1))
            else Some (0, n));
  let q := fst qn in
  let n1 := snd qn in
  do su <- (if (k >=? 3) && (k <? 27) then
              (do k3 <- sub32 k 3;
               do t3 <- shl32 1 k3;
               if n1 >? t3 then (do k2 <- sub32 k 2; do t2 <- shl32 1 k2; do u <- sub32 t2 n1; Some (true, u))
               else Some (false, n1))
            else Some (false, n1));
  let sw := fst su in
  let un := snd su in
  let f := xorb sw (Z.odd q) in
  let sneg := xorb (sgn =? 1) (q >=? 2) in
  let cneg := (q =? 1) || (q =? 2) in
  if un =? 0 then
    (do s <- (if f then (do x <- shl32 (Z.b2z sneg) 31; Some (Z.lor ONE32 x)) else shl32 sgn 31);
     do c <- (if f then Some 0 else (do x <- shl32 (Z.b2z cneg) 31; Some (Z.lor ONE32 x)));
     Some (s, c))
  else
    (do W <- (if k <=? 128 then (do s <- sub32 128 k; do U <- shl24_l un s; mulhi_l U U) else Some (repeat 0 8));
     do g <- horner_l CRQ_A W;
     do h <- horner_l CRQ_B W;
     do t <- shr24_l g;
     do Psin <- mul24_l un t;
     do nqs <- add32 96 k;
     do rs <- round_l Psin nqs;
     do rc <- round_l h 120;
     do ss <- shl32 (Z.b2z sneg) 31;
     do cs <- shl32 (Z.b2z cneg) 31;
     Some (Z.lor (if f then rc else rs) ss, Z.lor (if f then rs else rc) cs)).

(* CRQL_LIMB: at every 32-bit pattern no guard fails and the guarded limb kernel returns crq's pair *)
Definition CRQL_LIMB : Prop := forall p : Z, 0 <= p < 4294967296 -> crqlc p = Some (crq p).
