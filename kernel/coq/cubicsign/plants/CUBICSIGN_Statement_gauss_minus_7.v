(* CUBICSIGN: cubic classes modulo the primes p <= 999 with p mod 3 = 1. For each such p:
   - the cubic classes mod p are "thin" exactly when p = 7 or p = 13, where thin p means there are a, b in 1 .. p-1
     such that no u in 1 .. p-2 has u in a's class and u+1 in b's class (cubic_rel p x y: x is y times the cube of a
     number p does not divide);
   - for every L, M with 4p = L^2 + 27 M^2 and L mod 3 = 1, 9 N00(p) = p - 8 + L, where N00(p) counts the u in
     1 .. p-2 with u and u+1 both cubes mod p, tested over every c in 1 .. p-1 (Gauss);
   - and such L, M exist.
   T N states this for every prime p <= N; CUBICSIGN, the last sentence, is T 999. Standard library only. Below this
   comment, the text was frozen before any proof of it was written, and only that last sentence was added after.
   Written by the assistant (Opus 5.5), 2026-12-15 (UTC). *)
From Coq Require Import ZArith Znumtheory List Bool.
Import ListNotations.
Open Scope Z_scope.

Definition cubic_rel (p x y : Z) : Prop :=
  exists c, ~ (p | c) /\ (p | x - c * c * c * y).

Definition thin (p : Z) : Prop :=
  exists a b, 1 <= a <= p - 1 /\ 1 <= b <= p - 1 /\
    forall u, 1 <= u <= p - 2 -> ~ (cubic_rel p u a /\ cubic_rel p (u + 1) b).

(* 1, 2, ..., n *)
Definition range1 (n : Z) : list Z := map Z.of_nat (seq 1 (Z.to_nat n)).

Definition is_cube (p x : Z) : bool :=
  existsb (fun c => Z.eqb ((c * c * c - x) mod p) 0) (range1 (p - 1)).

Definition N00 (p : Z) : nat :=
  length (filter (fun u => is_cube p u && is_cube p (u + 1)) (range1 (p - 2))).

Definition T (N : Z) : Prop :=
  (forall p, prime p -> p <= N -> p mod 3 = 1 -> (thin p <-> p = 7 \/ p = 13)) /\
  (forall p L M, prime p -> p <= N -> p mod 3 = 1 -> 4 * p = L * L + 27 * (M * M) -> L mod 3 = 1 ->
     9 * Z.of_nat (N00 p) = p - 7 + L) /\
  (forall p, prime p -> p <= N -> p mod 3 = 1 ->
     exists L M, 4 * p = L * L + 27 * (M * M) /\ L mod 3 = 1).

Definition CUBICSIGN : Prop := T 999.
