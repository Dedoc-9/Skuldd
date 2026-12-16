(* CUBICCLASS: Gauss's cyclotomic numbers of order 3 modulo the primes p <= 999 with p mod 3 = 1, with a census of
   1 .. 999. For such p, and every L, M with 4p = L^2 + 27 M^2 and L mod 3 = 1, each u is labelled by its cubic
   class, fixed by L and M with no generator chosen: cls p L M u is 0 when u^((p-1)/3) = 1 mod p, 1 when
   (L + 9M) u^((p-1)/3) = L - 9M mod p, 2 when (L - 9M) u^((p-1)/3) = L + 9M mod p, and 3 otherwise.
   cnt p L M d i j counts the u in 1 .. p-1 with u + d not 0 mod p, u labelled i and u + d labelled j.
   - CENSUS: the list A80 has 80 entries, and an n in 1 .. 999 is in it exactly when n is prime and n mod 3 = 1.
   - COVER (every prime p with p mod 3 = 1, no bound): every u in 1 .. p-1 is labelled 0, 1 or 2.
   - SHIFT (every such prime, no bound): every shift d in 1 .. p-1 reduces to shift 1 by d's label c:
     cnt p L M d i j = cnt p L M 1 ((i - c) mod 3) ((j - c) mod 3), for i and j in 0 .. 2.
   - TB N, for every such p <= N: the nine counts at shift 1 as Gauss gave them, 9 N00 = p - 8 + L;
     18 N01 = 18 N10 = 18 N22 = 2p - 4 - L - 9M; 18 N02 = 18 N20 = 18 N11 = 2p - 4 - L + 9M;
     9 N12 = 9 N21 = p + 1 + L; 2 is labelled 0 (a cube) exactly when M is even; and such L, M exist.
   CUBICCLASS, the last sentence, is CENSUS, COVER, SHIFT and TB 999. Standard library only. Below this comment, the
   text was frozen before any proof of it was written. Written by the assistant (Opus 5.5), 2026-12-16 (UTC), as a
   candidate. *)
From Coq Require Import ZArith Znumtheory List Bool.
Import ListNotations.
Open Scope Z_scope.

(* 1, 2, ..., n *)
Definition zrange1 (n : Z) : list Z := map Z.of_nat (seq 1 (Z.to_nat n)).

Definition cls (p L M u : Z) : Z :=
  let r := u ^ ((p - 1) / 3) in
  if (r - 1) mod p =? 0 then 0
  else if ((L + 9 * M) * r - (L - 9 * M)) mod p =? 0 then 1
  else if ((L - 9 * M) * r - (L + 9 * M)) mod p =? 0 then 2
  else 3.

Definition cnt (p L M d i j : Z) : Z :=
  Z.of_nat (length (filter
    (fun u => negb ((u + d) mod p =? 0) && (cls p L M u =? i) && (cls p L M (u + d) =? j))
    (zrange1 (p - 1)))).

Definition rep (p L M : Z) : Prop := 4 * p = L * L + 27 * (M * M) /\ L mod 3 = 1.

Definition A80 : list Z :=
  [7; 13; 19; 31; 37; 43; 61; 67; 73; 79; 97; 103; 109; 127; 139; 151; 157; 163; 181; 193; 199; 211; 223; 229; 241;
   271; 277; 283; 307; 313; 331; 337; 349; 367; 373; 379; 397; 409; 421; 433; 439; 457; 463; 487; 499; 523; 541;
   547; 571; 577; 601; 607; 613; 619; 631; 643; 661; 673; 691; 709; 727; 733; 739; 751; 757; 769; 787; 811; 823;
   829; 853; 859; 877; 883; 907; 919; 937; 967; 991; 997].

Definition CENSUS : Prop :=
  length A80 = 80%nat /\ forall n, 1 <= n <= 999 -> (In n A80 <-> prime n /\ n mod 3 = 1).

Definition COVER : Prop :=
  forall p L M u, prime p -> p mod 3 = 1 -> rep p L M -> 1 <= u <= p - 1 -> 0 <= cls p L M u <= 2.

Definition SHIFT : Prop :=
  forall p L M d i j, prime p -> p mod 3 = 1 -> rep p L M -> 1 <= d <= p - 1 -> 0 <= i <= 2 -> 0 <= j <= 2 ->
    cnt p L M d i j = cnt p L M 1 ((i - cls p L M d) mod 3) ((j - cls p L M d) mod 3).

Definition TB (N : Z) : Prop :=
  (forall p L M, prime p -> p <= N -> p mod 3 = 1 -> rep p L M ->
     9 * cnt p L M 1 0 0 = p - 8 + L /\
     18 * cnt p L M 1 0 1 = 2 * p - 4 - L - 9 * M /\
     18 * cnt p L M 1 1 0 = 2 * p - 4 - L - 9 * M /\
     18 * cnt p L M 1 2 2 = 2 * p - 4 - L - 9 * M /\
     18 * cnt p L M 1 0 2 = 2 * p - 4 - L + 9 * M /\
     18 * cnt p L M 1 2 0 = 2 * p - 4 - L + 9 * M /\
     18 * cnt p L M 1 1 1 = 2 * p - 4 - L + 9 * M /\
     9 * cnt p L M 1 1 2 = p + 1 + L /\
     9 * cnt p L M 1 2 1 = p + 1 + L /\
     (cls p L M 2 = 0 <-> Z.even M = true)) /\
  (forall p, prime p -> p <= N -> p mod 3 = 1 -> exists L M, rep p L M).

Definition CUBICCLASS : Prop := CENSUS /\ COVER /\ SHIFT /\ TB 999.
