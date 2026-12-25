(* Ex_CUBICACF.v: plain examples of what the statement CUBICACF says (kernel/coq/cubicacf/CUBICACF_Statement.v).

   Each fact of EX_CUBICACF is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone, not from its proof. If no number met a condition of the statement, or if a part of it said
   nothing, this file would not compile.

   What it is about. For a prime p up to 999 that leaves 1 on division by 3, the numbers 1, ..., p - 1 fall into three
   classes of equal size, labelled 0, 1 and 2; the numbers labelled 0 are the cubes mod p. Two whole numbers L and M
   with 4 * p = L^2 + 27 * M^2 fix which of the other two classes is 1 and which is 2. The labels, with 0 at the
   multiples of p, make a sequence that repeats after p steps. Compare it with itself, moved by t steps: the statement
   gives the sum of w^(s(u) - s(u + t)) over one period, for a cube root of unity w other than 1. The sum is 1 when t is
   labelled 0, and -2 otherwise.

   How to read the facts. acf p L M t = (a, b) says that this sum is a + b w; so (1, 0) is the number 1 and (-2, 0) is
   the number -2. For p = 7 the sequence at 0, 1, ..., 6 is 0 0 2 1 1 2 0. The shift 1 by hand: s(u) - s(u + 1) mod 3
   is 0 three times, 1 twice and 2 twice, and 3 + 2 w + 2 w^2 = 3 - 2 = 1. *)
From Coq Require Import ZArith Znumtheory List Bool Lia.
From MKF.cubicclass Require Import CUBICCLASS_Statement.
From MKF.cubicacf Require Import CUBICACF_Statement.
Import ListNotations.
Open Scope Z_scope.

(* 1. The numbers. They are whole numbers, written out in the facts. The primes are 7 and 997, the smallest and the
   largest that the statement speaks of: 4 * 7 = 1^2 + 27 * 1^2 and 4 * 997 = 10^2 + 27 * 12^2. *)

(* 2. The facts, part by part of the statement. *)
Definition EX_CUBICACF : Prop := CUBICACF ->
  (* p = 7, with L = 1 and M = 1. The shifts 1 and 6 are labelled 0 (1 and 6 are the cubes mod 7): the answer is 1. *)
  acf 7 1 1 1 = (1, 0) /\
  acf 7 1 1 6 = (1, 0) /\
  (* The shift 2 is labelled 2 and the shift 3 is labelled 1: the answer is -2. *)
  acf 7 1 1 2 = (-2, 0) /\
  acf 7 1 1 3 = (-2, 0) /\
  (* The other choice, M = -1, swaps the labels 1 and 2; the answer stays. *)
  acf 7 1 (-1) 2 = (-2, 0) /\
  (* p = 997, with L = 10 and M = 12. The shift 2 is labelled 0, the shift 7 is labelled 2. *)
  acf 997 10 12 2 = (1, 0) /\
  acf 997 10 12 7 = (-2, 0).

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
Lemma p997 : prime 997.
Proof. apply (prime_by 997 31); [lia | reflexivity]. Qed.

(* 4. All of them, from the statement. The statement asks "is the shift labelled 0?"; each fact answers that by working
   out the label. *)
Theorem ex_CUBICACF : EX_CUBICACF.
Proof.
  intro H. refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))).
  - pose proof (H 7 1 1 1 p7 ltac:(lia) eq_refl (conj eq_refl eq_refl) ltac:(lia)) as E.
    replace (cls 7 1 1 1 =? 0) with true in E by (vm_compute; reflexivity). exact E.
  - pose proof (H 7 1 1 6 p7 ltac:(lia) eq_refl (conj eq_refl eq_refl) ltac:(lia)) as E.
    replace (cls 7 1 1 6 =? 0) with true in E by (vm_compute; reflexivity). exact E.
  - pose proof (H 7 1 1 2 p7 ltac:(lia) eq_refl (conj eq_refl eq_refl) ltac:(lia)) as E.
    replace (cls 7 1 1 2 =? 0) with false in E by (vm_compute; reflexivity). exact E.
  - pose proof (H 7 1 1 3 p7 ltac:(lia) eq_refl (conj eq_refl eq_refl) ltac:(lia)) as E.
    replace (cls 7 1 1 3 =? 0) with false in E by (vm_compute; reflexivity). exact E.
  - pose proof (H 7 1 (-1) 2 p7 ltac:(lia) eq_refl (conj eq_refl eq_refl) ltac:(lia)) as E.
    replace (cls 7 1 (-1) 2 =? 0) with false in E by (vm_compute; reflexivity). exact E.
  - pose proof (H 997 10 12 2 p997 ltac:(lia) eq_refl (conj eq_refl eq_refl) ltac:(lia)) as E.
    replace (cls 997 10 12 2 =? 0) with true in E by (vm_compute; reflexivity). exact E.
  - pose proof (H 997 10 12 7 p997 ltac:(lia) eq_refl (conj eq_refl eq_refl) ltac:(lia)) as E.
    replace (cls 997 10 12 7 =? 0) with false in E by (vm_compute; reflexivity). exact E.
Qed.
Print Assumptions ex_CUBICACF.
