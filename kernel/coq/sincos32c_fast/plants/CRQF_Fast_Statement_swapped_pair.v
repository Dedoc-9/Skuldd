(* CRQF_Fast_Statement.v, version 3: a faster text for the sine and cosine in turns gives the same bits as the kernel
   crq of the folder sincos32c, at every 32-bit pattern. Definitions only, no proof. Written by the assistant,
   2026-11-29; this version, 2026-12-30 (UTC), has a new head and names the folder of CRQF_Plan.v anew. From the line
   Import ListNotations on it is version 2 (sha256 16ca868a...7b24, not in this repository) byte for byte.

   WHY. crq, the exact kernel of sincos32c, takes the same long steps for every input that reaches its series. crqf.c
   answers most inputs from a short check on 64-bit words and hands the rest to the exact kernel crql.h. Whoever uses it
   needs to know that nothing is lost by that: the same 32 bits come out, whichever tier answers.

   THE FILES THIS STATEMENT IS ABOUT, each by its sha256, so that this file's own hash fixes all of them. Imported:
     sincos32c/CRQ_Consts.v            3144f95ebfac66d557981de721e2c79c9b7f6bd95e5042e7c662ce2eb54d9842
     sincos32c/CRQ_Kernel.v            fc95f005faae6da25c988b7b5261950aa72d2a72319dded3baee24d72630cce4
     sincos32c/CRQ_Guard.v             272186c7c3b278ead2c2f82fc92f51d62dbf92b2e5fbfcfc9f262a7a808414fc
     sincos32c/CRQL_Limb_Statement.v   f544e13f1f51c4d321617d4ad64db81465dea01c782fbf53d7b1dd0b8510fe2d
     sincos32c_fast/CRQF_Plan.v        325a22cc33aea4645fe2f13839178941d607d492579a1103f7e7cca410b52368
   The constants, the kernel crq, the guards, the guarded copy crqlc of crql.h (with the statement CRQL_LIMB, which
   this file does not use), and the plan table, printed from crqf_plan.inc by crqf_plan_v.py. The C text that crqfc
   below copies, read and not loaded:
     sincos32c_fast/crqf.c             bea2db756544a728295c73d95fdcd8854521176749261ec16fa0c7cf8e043679
     sincos32c_fast/crqf_plan.inc      9bd5d8b3dfbd3be65594e30854c9cad4734a1117a29cda6c7164a7ed5181d161
     sincos32c/crql.h                  dc805105590eb7103e87863161bbebbd1ce5b1a61853d7cfe40ae40c88971281
     sincos32c/crql_consts.inc         dc3c12affd479613f44ffa9975fbf74e94b40455584642cb1771ac6a741cc0bf
   This crql.h is its third version. CRQL_Limb_Statement.v names the second, with the same tokens
   (sincos32c/NOTE-crql-2026-12-07.md).

   WHAT IS STATED. crqf.c computes the sine's and the cosine's pattern of a 32-bit pattern p in two tiers. Its first
   tier, crqf_fast, decodes p, drops the whole turns and folds to the quadrant and the eighth as crq does. It answers a
   NaN, an infinity and every multiple of a quarter turn at once. For the rest it looks up a row of the plan table, and
   runs a 48-bit series check of the sine and one of the cosine on 64-bit words; where both say yes it sets the two
   candidates' patterns with crq's signs and swap, and where either says no it returns 0 and crqf_sincos takes both
   results from the exact tier crql.h. crqfc below is the assistant's copy by hand of crqf_sincos, step by step in the
   order of the C text, with a guard at every step on a word of C:
     uint32_t, uint64_t   a sum or product below 2^w, a difference not below 0, a left shift that loses no bit,
                          every shift count below the word's width (word, sub, shl, shr of CRQ_Guard.v);
     int                  every sum, difference, product and negation, and the conversions (int)E and (int)j,
                          in [-2^31, 2^31) (crqf_int);
     a conversion         (unsigned)x and (uint32_t)x keep the value x: 0 <= x < 2^32 (word 32);
     an array read t[i]   0 <= i < the number of entries of t (crqf_at);
     a widening           to uint64_t, written or not, and of the table's uint8_t fields, keeps the value: no step;
   except at the three steps that wrap, below. One failed guard makes the whole result None. Where crqf.c calls
   crql_sincos, crqfc calls crqlc. The first tier's answer has the type option (option (Z * Z)): None is
   a failed guard, Some None is its return of 0, and Some (Some r) is a first-tier answer with the pair r.
   CRQF_FAST says that at every 32-bit pattern no guard fails and crqfc returns crq's pair. So it says two things at
   once: the steps of this copy stay in range, those of the first tier at every pattern and those of crqlc at every
   pattern that the first tier hands on; and the pair, whichever tier gives it, is crq's pair.

   THE THREE STEPS THAT WRAP. Three steps of crqf.c drop the bits above a 64-bit word on purpose. Each is the low
   word of a number held as two 64-bit words, whose high word the C text takes from elsewhere. They are modelled as
   C defines unsigned words, modulo 2^64, with only their shift counts guarded (crqf_low, crqf_shlw):
     crqf_mul    r.lo = (mid << 32) | ...     the bits of mid from 32 up reach r.hi as mid >> 32;
     crqf_shl    r.lo = x << s, 0 < s < 64    the bits of x from 64 - s up are r.hi = x >> (64 - s);
     crqf_add    r.lo = x.lo + e              the carry reaches r.hi as r.lo < e.
   Every other left shift, sum, product and difference has the guard that nothing is lost.

   HOW THE C TEXT IS READ.
   - A C function that returns 1 or 0 and writes its value through a pointer has a model of type option (option T):
     None where a guard fails, Some None where the C text returns 0, Some (Some v) where it returns 1 with v.
   - The struct crqf_w, a whole number below 2^128 as two 64-bit words, is the pair (hi, lo). A row of the plan
     table is the 6-tuple (ns, js, nc, jc, bs, bc), the fields of the C struct crqf_par in their C order.
   - Every operation the C text writes is a step each time it is written: a value it computes twice (cs[i - 1u] in
     crqf_horner, x >> b in crqf_log2, L - 23 in crqf_chk, k - 2 and k - 3 in crqf_fast) is computed twice here.
   - The loop of crqf_horner, i from n - 1 down to 1, is a fold_left over that list of i; its counter's decrement
     and test are the list, not guarded steps.
   - The two checks are both run, the sine's first, as the C text runs them; a return of 0 by either sends the
     input to the exact tier.

   WHAT IS NOT STATED.
   - That crq's pair is the pair of nearest binary32 numbers. That is SINCOS32_CR_OF_CLEAR of sincos32c, on the
     condition CRQ_CLEAR, which is proved in the long gate (kernel/longgate/sincos32c).
   - Anything about crqlc at a pattern that the first tier answers. CRQL_LIMB says it.
   - That crqfc follows crqf.c. That is by reading, not proved: the steps stand here in the order of the
     C text, under the names of its functions; crqf_ties, crqf_lstep and crqf_hstep are parts of its crqf_chk,
     crqf_log2 and crqf_horner. Nothing here is about a compiler, its flags, a binary or a device, or about speed; a
     binary is tied to crq only by comparison on inputs.
   - That crqlc follows crql.h: CRQL_Limb_Statement.v says the same of itself. That crql_consts.inc holds the digits
     of the constants of CRQ_Consts.v.
   - crqf_sincos_batch (its blocks of 256 and its list of misses).
   - That each check of the first tier is CRQ_NDefs.v's nsin or ncos, or that a yes of one is sound by nsin_sound
     or ncos_sound of CRQ_Narrow.v: those are the path of a proof, not part of this statement.
   - Which tier answers at which input, or how often.
   - Masks (AND), joins (OR), exclusive ors, comparisons and the choice of a branch are total and carry no guard.
   - The order of the guards inside one C expression, where C fixes none: one failed guard gives None in any order.
   - That the target's int and unsigned int are 32 bits wide: crqf_int and the 32-bit guards take it as given.
   - Where crqfc refuses and C has a value, because C reduces it: a conversion to an unsigned word of a value outside
     [0, 2^32); and, outside the three steps that wrap, a left shift that loses a bit, an unsigned sum or product that
     passes its word, and an unsigned difference below 0.
   - Where crqfc has no guard: crqf_shr at a count of 0 returns the low word, as C does, whatever the high word
     holds. CRQF_FAST's equality with crq speaks of the value there.
   - Anything at an integer outside [0, 2^32).
   WHAT IT TRUSTS. That C's unsigned arithmetic, shifts, conversions and array reads mean what the guards above say
   of them (read from C's standard, not proved here), and the files named above, by their sha256. *)
From Coq Require Import ZArith Bool List.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Guard CRQL_Limb_Statement.
From MKF.sincos32c_fast Require Import CRQF_Plan.
Import ListNotations.
Local Open Scope Z_scope.

(* crqf_int x: Some x if x is a value of C's int, 32 bits wide: -2^31 <= x < 2^31; None otherwise *)
Definition crqf_int (x : Z) : option Z :=
  if (-2147483648 <=? x) && (x <? 2147483648) then Some x else None.
(* crqf_low w x: the low w bits of x, what C keeps of an unsigned result that passes 2^w *)
Definition crqf_low (w x : Z) : Z := Z.land x (Z.ones w).
(* crqf_shlw w x s: x << s on a word of w bits with the bits above the word dropped; the count below w *)
Definition crqf_shlw (w x s : Z) : option Z := do c <- count w s; Some (crqf_low w (Z.shiftl x c)).
(* crqf_at t i: entry i of the table t for 0 <= i < length t; None where C would read outside the array *)
Definition crqf_at {A : Type} (t : list A) (i : Z) : option A :=
  if i <? 0 then None else nth_error t (Z.to_nat i).

(* crqf_mul a b: crqf_mul of crqf.c, the product of two 64-bit words as (hi, lo) from four 32-bit halves *)
Definition crqf_mul (a b : Z) : option (Z * Z) :=
  let a0 := Z.land a 4294967295 in
  do a1 <- shr 64 a 32;
  let b0 := Z.land b 4294967295 in
  do b1 <- shr 64 b 32;
  do p00 <- word 64 (a0 * b0);
  do p01 <- word 64 (a0 * b1);
  do p10 <- word 64 (a1 * b0);
  do p11 <- word 64 (a1 * b1);
  do m0 <- shr 64 p00 32;
  do m1 <- word 64 (m0 + Z.land p01 4294967295);
  do mid <- word 64 (m1 + Z.land p10 4294967295);
  do ml <- crqf_shlw 64 mid 32;
  let lo := Z.lor ml (Z.land p00 4294967295) in
  do h1 <- shr 64 p01 32;
  do h2 <- shr 64 p10 32;
  do h3 <- shr 64 mid 32;
  do s1 <- word 64 (p11 + h1);
  do s2 <- word 64 (s1 + h2);
  do hi <- word 64 (s2 + h3);
  Some (hi, lo).
(* crqf_shr x s: crqf_shr of crqf.c, the low 64 bits of x >> s; the high word's left shift may lose no bit *)
Definition crqf_shr (x : Z * Z) (s : Z) : option Z :=
  if s =? 0 then Some (snd x)
  else if s <? 64 then
    (do a <- shr 64 (snd x) s;
     do t <- sub 32 64 s;
     do b <- shl 64 (fst x) t;
     Some (Z.lor a b))
  else (do t <- sub 32 s 64; shr 64 (fst x) t).
(* crqf_shl x s: crqf_shl of crqf.c, x * 2^s as (hi, lo); the low word drops what the high word takes *)
Definition crqf_shl (x s : Z) : option (Z * Z) :=
  if s =? 0 then Some (0, x)
  else if s <? 64 then
    (do t <- sub 32 64 s;
     do hi <- shr 64 x t;
     do lo <- crqf_shlw 64 x s;
     Some (hi, lo))
  else (do t <- sub 32 s 64; do hi <- shl 64 x t; Some (hi, 0)).
(* crqf_add x e: crqf_add of crqf.c, x + e for x = (hi, lo): the low word wraps and its carry goes to the high *)
Definition crqf_add (x : Z * Z) (e : Z) : option (Z * Z) :=
  let lo := crqf_low 64 (snd x + e) in
  do hi <- word 64 (fst x + (if lo <? e then 1 else 0));
  Some (hi, lo).
(* crqf_lt a b: crqf_lt of crqf.c, a < b for two pairs (hi, lo) *)
Definition crqf_lt (a b : Z * Z) : bool := (fst a <? fst b) || ((fst a =? fst b) && (snd a <? snd b)).
(* crqf_lstep b xr: one test of crqf_log2 on (x, r): where x >> b is not 0, x becomes x >> b and r becomes r + b *)
Definition crqf_lstep (b : Z) (xr : Z * Z) : option (Z * Z) :=
  do t <- shr 64 (fst xr) b;
  if t =? 0 then Some xr else (do x <- shr 64 (fst xr) b; do r <- crqf_int (snd xr + b); Some (x, r)).
(* crqf_log2 x: crqf_log2 of crqf.c, its tests at 32, 16, 8, 4, 2 and 1: floor(log2 x) for x > 0, 0 at x = 0 *)
Definition crqf_log2 (x : Z) : option Z :=
  do s1 <- crqf_lstep 32 (x, 0);
  do s2 <- crqf_lstep 16 s1;
  do s3 <- crqf_lstep 8 s2;
  do s4 <- crqf_lstep 4 s3;
  do s5 <- crqf_lstep 2 s4;
  do t <- shr 64 (fst s5) 1;
  if t =? 0 then Some (snd s5) else crqf_int (snd s5 + 1).
(* crqf_cut P sh: crqf_cut of crqf.c, P / 2^sh to the nearest whole number from the bits at and above sh - 1 *)
Definition crqf_cut (P : Z * Z) (sh : Z) : option Z :=
  do s0 <- crqf_int (sh - 1);
  do s <- word 32 s0;
  do v <- crqf_shr P s;
  do a <- shr 64 v 1;
  word 64 (a + Z.land v 1).

(* crqf_ties P Q E N e: crqf_chk from its test of the candidate (N, e) on: Some (Some pattern) or Some None *)
Definition crqf_ties (P : Z * Z) (Q E N e : Z) : option (option Z) :=
  if negb (((8388608 <=? N) && (N <? 16777216) && (-149 <=? e) && (e <=? 104)) ||
           ((0 <? N) && (N <? 8388608) && (e =? -149))) then Some (@None Z) else
  do e2 <- crqf_int (e - 2);
  if negb (Q <=? e2) then Some (@None Z) else
  do e1 <- crqf_int (e - 1);
  do st <- crqf_int (e1 - Q);
  if st >? 100 then Some (@None Z) else
  do n2 <- word 64 (2 * N);
  do n21 <- word 64 (n2 + 1);
  do u1 <- word 32 st;
  do thi <- crqf_shl n21 u1;
  do tlo <- (if (N =? 8388608) && (e >? -149) then
               (do n4 <- word 64 (4 * N); do n41 <- sub 64 n4 1; do st1 <- crqf_int (st - 1);
                do u2 <- word 32 st1; crqf_shl n41 u2)
             else (do m2 <- word 64 (2 * N); do m21 <- sub 64 m2 1; do u3 <- word 32 st; crqf_shl m21 u3));
  do lt1 <- crqf_add tlo E;
  if negb (crqf_lt lt1 P) then Some (@None Z) else
  do lt2 <- crqf_add P E;
  if negb (crqf_lt lt2 thi) then Some (@None Z) else
  do b0 <- crqf_int (e + 149);
  do b1 <- word 32 b0;
  do b2 <- shl 32 b1 23;
  do n32 <- word 32 N;
  do pat <- word 32 (b2 + n32);
  Some (Some pat).
(* crqf_chk P Q E: crqf_chk of crqf.c: Some (Some pattern) where it returns 1, Some None where it returns 0 *)
Definition crqf_chk (P : Z * Z) (Q E : Z) : option (option Z) :=
  if (fst P =? 0) && (snd P =? 0) then Some (@None Z) else
  do L <- (if fst P =? 0 then crqf_log2 (snd P) else (do l <- crqf_log2 (fst P); crqf_int (64 + l)));
  do LQ <- crqf_int (L + Q);
  if LQ >=? -126 then
    (do sh <- crqf_int (L - 23);
     if sh <? 1 then Some (@None Z) else
     do N0 <- crqf_cut P sh;
     if N0 =? 16777216 then (do a <- crqf_int (L - 22); do e <- crqf_int (a + Q); crqf_ties P Q E 8388608 e)
     else (do a <- crqf_int (L - 23); do e <- crqf_int (a + Q); crqf_ties P Q E N0 e))
  else
    (do sh <- crqf_int (-149 - Q);
     if (sh <? 1) || (sh >? 127) then Some (@None Z) else
     do N <- crqf_cut P sh;
     crqf_ties P Q E N (-149)).

(* crqf_hstep cs W st i: the body of crqf_horner's loop at index i; Some None stays once the loop returned 0 *)
Definition crqf_hstep (cs : list Z) (W : Z) (st : option (option Z)) (i : Z) : option (option Z) :=
  do o <- st;
  match o with
  | None => Some (@None Z)
  | Some g =>
      do t <- crqf_mul g W;
      do t48 <- shr 64 (fst t) 48;
      if negb (t48 =? 0) then Some (@None Z) else
      do a <- shl 64 (fst t) 16;
      do b <- shr 64 (snd t) 48;
      let d := Z.lor a b in
      do i1 <- sub 32 i 1;
      do c1 <- crqf_at cs i1;
      if d >? c1 then Some (@None Z) else
      do i2 <- sub 32 i 1;
      do c2 <- crqf_at cs i2;
      do g1 <- sub 64 c2 d;
      Some (Some g1)
  end.
(* crqf_horner cs n W: crqf_horner of crqf.c on cs[0 .. n - 1]: Some (Some g) where it returns 1 with g *)
Definition crqf_horner (cs : list Z) (n W : Z) : option (option Z) :=
  do n1 <- sub 32 n 1;
  do g0 <- crqf_at cs n1;
  do i0 <- sub 32 n 1;
  fold_left (crqf_hstep cs W) (map (fun j : nat => i0 - Z.of_nat j) (seq 0%nat (Z.to_nat i0))) (Some (Some g0)).
(* crqf_w48 un k: crqf_w48 of crqf.c, floor(un * un / 2^(2k - 48)), and 0 where that count is 64 or more *)
Definition crqf_w48 (un k : Z) : option Z :=
  do k2 <- crqf_int (2 * k);
  do s <- crqf_int (k2 - 48);
  do q <- word 64 (un * un);
  if s >=? 64 then Some 0 else shr 64 q s.
(* crqf_pre j un k: crqf_pre of crqf.c, true where 0 <= k - 3 - j and un <= 2^(k - 3 - j) *)
Definition crqf_pre (j un k : Z) : option bool :=
  do ij <- crqf_int j;
  do k3 <- crqf_int (k - 3);
  do r <- crqf_int (k3 - ij);
  if r <? 0 then Some false else
  if r >=? 31 then Some true else
  do t <- shl 32 1 r;
  Some (un <=? t).
(* crqf_nsin n j bs un k: crqf_nsin of crqf.c, the sine's check: Some (Some pattern) on a yes, Some None on a no *)
Definition crqf_nsin (n j bs un k : Z) : option (option Z) :=
  do ok <- crqf_pre j un k;
  if negb ok then Some (@None Z) else
  do W <- crqf_w48 un k;
  do og <- crqf_horner CRQF_A48 n W;
  match og with
  | None => Some (@None Z)
  | Some g =>
      do P <- crqf_mul un g;
      do Q <- crqf_int (-48 - k);
      do ub <- word 64 (un * bs);
      do E <- word 64 (2 * ub);
      crqf_chk P Q E
  end.
(* crqf_ncos n j bc un k: crqf_ncos of crqf.c, the cosine's check: Some (Some pattern) on a yes, Some None on a no *)
Definition crqf_ncos (n j bc un k : Z) : option (option Z) :=
  do ok <- crqf_pre j un k;
  if negb ok then Some (@None Z) else
  do W <- crqf_w48 un k;
  do oh <- crqf_horner CRQF_B48 n W;
  match oh with
  | None => Some (@None Z)
  | Some h => do E <- word 64 (2 * bc); crqf_chk (0, h) (-48) E
  end.
(* crqf_cell m: crqf_cell of crqf.c, the entry of CRQF_K26 for m: floor(log2 m) below 2^20, 19 + m / 2^20 above *)
Definition crqf_cell (m : Z) : option Z :=
  if m <? 1048576 then (do l <- crqf_log2 m; word 32 l)
  else (do t <- shr 32 m 20; word 32 (19 + t)).

(* crqf_fast p: crqf_fast of crqf.c: Some (Some (s, c)) where tier 1 sets both results, Some None where it returns 0 *)
Definition crqf_fast (p : Z) : option (option (Z * Z)) :=
  do sgn <- shr 32 p 31;
  do p23 <- shr 32 p 23;
  let E := Z.land p23 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then Some (Some (2143289344, 2143289344)) else
  let m := if E =? 0 then F else Z.lor F 8388608 in
  do ex <- (if E =? 0 then Some (-149) else (do iE <- crqf_int E; crqf_int (iE - 150)));
  if (m =? 0) || (ex >=? 0) then (do s <- shl 32 sgn 31; Some (Some (s, 1065353216))) else
  do k <- crqf_int (- ex);
  do n <- (if k <? 24 then (do t <- shl 32 1 k; do t1 <- sub 32 t 1; Some (Z.land m t1)) else Some m);
  do qn <- (if k =? 1 then (do q <- word 32 (2 * n); Some (q, 0))
            else
              (do k2 <- crqf_int (k - 2);
               if k2 >=? 24 then Some (0, n)
               else
                 (do ka <- crqf_int (k - 2); do q <- shr 32 n ka;
                  do kb <- crqf_int (k - 2); do t <- shl 32 1 kb; do t1 <- sub 32 t 1;
                  Some (q, Z.land n t1))));
  let q := fst qn in
  let n1 := snd qn in
  do su <- (if k >=? 3 then
              (do k3 <- crqf_int (k - 3);
               if k3 <? 24 then
                 (do k3b <- crqf_int (k - 3); do t3 <- shl 32 1 k3b;
                  if n1 >? t3 then
                    (do k2 <- crqf_int (k - 2); do t2 <- shl 32 1 k2; do u <- sub 32 t2 n1; Some (1, u))
                  else Some (0, n1))
               else Some (0, n1))
            else Some (0, n1));
  let swap := fst su in
  let un := snd su in
  let f := Z.lxor swap (Z.land q 1) in
  let sneg := Z.lxor sgn (if q >=? 2 then 1 else 0) in
  let cneg := if (q =? 1) || (q =? 2) then 1 else 0 in
  if un =? 0 then
    (do s <- (if f =? 0 then shl 32 sgn 31 else (do x <- shl 32 sneg 31; Some (Z.lor 1065353216 x)));
     do c <- (if f =? 0 then (do x <- shl 32 cneg 31; Some (Z.lor 1065353216 x)) else Some 0);
     Some (Some (s, c)))
  else
    (do sel <- (if k <=? 26 then
                  (do d <- crqf_int (26 - k); do mm <- shl 32 un d; do cl <- crqf_cell mm;
                   do r <- crqf_at CRQF_K26 cl; Some (mm, 26, r))
                else if k <=? 43 then (do i <- crqf_int (k - 26); do r <- crqf_at CRQF_ROW i; Some (un, k, r))
                else if un >=? 8388608 then (do r <- crqf_at CRQF_ROW 18; Some (un, k, r))
                else (do r <- crqf_at CRQF_ROW 19; Some (un, k, r)));
     match sel with
     | (mm, kk, (ns, js, nc, jc, bs, bc)) =>
         do ys <- crqf_nsin ns js bs mm kk;
         do yc <- crqf_ncos nc jc bc mm kk;
         match ys, yc with
         | Some vs, Some vc =>
             do a <- shl 32 sneg 31;
             do b <- shl 32 cneg 31;
             Some (Some (Z.lor (if f =? 0 then vs else vc) a, Z.lor (if f =? 0 then vc else vs) b))
         | _, _ => Some (@None (Z * Z))
         end
     end).

(* crqfc p: crqf_sincos of crqf.c: tier 1's pair where it sets one, and where it returns 0 crqlc's pair *)
Definition crqfc (p : Z) : option (Z * Z) :=
  do t <- crqf_fast p;
  match t with
  | Some r => Some r
  | None => crqlc p
  end.

(* CRQF_FAST: at every 32-bit pattern no guard of crqfc fails and crqfc returns crq's pair *)
Definition CRQF_FAST : Prop := forall p : Z, 0 <= p < 4294967296 -> crqfc p = Some (snd (crq p), fst (crq p)).
