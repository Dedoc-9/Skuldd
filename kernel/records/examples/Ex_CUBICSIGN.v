(* Ex_CUBICSIGN.v: plain examples of what the statement CUBICSIGN says (kernel/coq/cubicsign/CUBICSIGN_Statement.v).

   Each fact of EX_CUBICSIGN is about numbers that are written out, or says that some exist, and no condition is left in
   it, only a range (one fact speaks of every u from 1 to 5). Coq derives each one from the statement alone, not from
   its proof. If no number met a condition of the statement, or if a part of it said nothing, this file would not
   compile.

   What it is about. The cubes modulo the primes p up to 999 that leave 1 on division by 3. Two numbers are in one
   cubic class mod p when one is the other times a cube, mod p; there are three classes.

   How to read the facts. thin p says that some two classes (or one class twice) never stand side by side: no u in
   1 .. p-2 is in the first while u + 1 is in the second. N00 p is how many u in 1 .. p-2 are cubes mod p together with
   u + 1. The cubes mod 7 are 1 and 6; mod 13 they are 1, 5, 8 and 12; mod 19 they are 1, 7, 8, 11, 12 and 18. *)
From Coq Require Import ZArith Znumtheory List Bool Lia.
From MKF.cubicsign Require Import CUBICSIGN_Statement.
Import ListNotations.
Open Scope Z_scope.

(* 1. The numbers. They are whole numbers, written out in the facts. The primes are 7, 13, 19 and 997: 7 is the
   smallest and 997 the largest that the statement speaks of. *)

(* 2. The facts, part by part of the statement. *)
Definition EX_CUBICSIGN : Prop := CUBICSIGN ->
  (* The first part: thin at 7 and at 13 (in both, no two neighbours are cubes) ... *)
  thin 7 /\
  thin 13 /\
  (* ... or, spelled out for 7: there are a and b from 1 to 6 such that no u from 1 to 5 is a times a cube mod 7 while
     u + 1 is b times a cube ... *)
  (exists a b, 1 <= a <= 6 /\ 1 <= b <= 6 /\ forall u, 1 <= u <= 5 ->
     ~ ((exists c, ~ (7 | c) /\ (7 | u - c * c * c * a)) /\
        (exists c, ~ (7 | c) /\ (7 | u + 1 - c * c * c * b)))) /\
  (* ... and not at 19, the next prime, nor at 997: there every two classes have neighbours. *)
  ~ thin 19 /\
  ~ thin 997 /\
  (* The second part, Gauss's count. 4 * 7 = 1^2 + 27 * 1^2, so L = 1 and 9 * N00 = 7 - 8 + 1 = 0: no two neighbours
     are cubes mod 7. *)
  N00 7 = 0%nat /\
  (* 4 * 13 = 5^2 + 27 * 1^2, and L must leave 1 on division by 3, so L = -5 and 9 * N00 = 13 - 8 - 5: none mod 13. *)
  N00 13 = 0%nat /\
  (* 4 * 19 = 7^2 + 27 * 1^2, so L = 7 and 9 * N00 = 19 - 8 + 7: two pairs of neighbours, 7, 8 and 11, 12. *)
  N00 19 = 2%nat /\
  (* 4 * 997 = 10^2 + 27 * 12^2, so L = 10 and 9 * N00 = 997 - 8 + 10: 111 pairs of neighbours. *)
  N00 997 = 111%nat /\
  (* The third part: such L and M exist for 997. *)
  (exists L M, 4 * 997 = L * L + 27 * (M * M) /\ L mod 3 = 1).

(* 3. What the derivation needs. *)
(* A number p below (m + 1)^2 that no d in 2 .. m divides is prime. *)
Lemma prime_by (p : Z) (m : nat) : 1 < p < (Z.of_nat m + 1) * (Z.of_nat m + 1) ->
  forallb (fun d => negb (p mod Z.of_nat d =? 0)) (seq 2 (m - 1)) = true -> prime p.
Proof.
  intros [P1 P2] C. rewrite forallb_forall in C.
  assert (N : forall d, 2 <= d <= Z.of_nat m -> ~ (d | p)).
  { intros d D V. specialize (C (Z.to_nat d)). rewrite in_seq, Z2Nat.id in C by lia.
    apply Z.mod_divide in V; [| lia]. rewrite V in C. discriminate C. lia. }
  apply prime_alt. split; [exact P1 |]. intros n [N1 N2] [q Q].
  destruct (Z.le_gt_cases n (Z.of_nat m)) as [S | S].
  - apply (N n); [lia | exists q; exact Q].
  - apply (N q); [nia | exists n; lia].
Qed.
Lemma p7 : prime 7.
Proof. apply (prime_by 7 2); [lia | reflexivity]. Qed.
Lemma p13 : prime 13.
Proof. apply (prime_by 13 3); [lia | reflexivity]. Qed.
Lemma p19 : prime 19.
Proof. apply (prime_by 19 4); [lia | reflexivity]. Qed.
Lemma p997 : prime 997.
Proof. apply (prime_by 997 31); [lia | reflexivity]. Qed.

(* 4. All of them, from the statement. *)
Theorem ex_CUBICSIGN : EX_CUBICSIGN.
Proof.
  intro H.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _))))))))).
  - exact (proj2 (proj1 H 7 p7 ltac:(lia) eq_refl) (or_introl eq_refl)).
  - exact (proj2 (proj1 H 13 p13 ltac:(lia) eq_refl) (or_intror eq_refl)).
  - exact (proj2 (proj1 H 7 p7 ltac:(lia) eq_refl) (or_introl eq_refl)).
  - intro T19. destruct (proj1 (proj1 H 19 p19 ltac:(lia) eq_refl) T19) as [E | E]; discriminate E.
  - intro T997. destruct (proj1 (proj1 H 997 p997 ltac:(lia) eq_refl) T997) as [E | E]; discriminate E.
  - pose proof (proj1 (proj2 H) 7 1 1 p7 ltac:(lia) eq_refl eq_refl eq_refl) as E.
    change (9 * Z.of_nat (N00 7) = 0) in E. lia.
  - pose proof (proj1 (proj2 H) 13 (-5) 1 p13 ltac:(lia) eq_refl eq_refl eq_refl) as E.
    change (9 * Z.of_nat (N00 13) = 0) in E. lia.
  - pose proof (proj1 (proj2 H) 19 7 1 p19 ltac:(lia) eq_refl eq_refl eq_refl) as E.
    change (9 * Z.of_nat (N00 19) = 18) in E. lia.
  - pose proof (proj1 (proj2 H) 997 10 12 p997 ltac:(lia) eq_refl eq_refl eq_refl) as E.
    change (9 * Z.of_nat (N00 997) = 999) in E. lia.
  - exact (proj2 (proj2 H) 997 p997 ltac:(lia) eq_refl).
Qed.
Print Assumptions ex_CUBICSIGN.
