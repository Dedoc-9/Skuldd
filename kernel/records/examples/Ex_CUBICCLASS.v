(* Ex_CUBICCLASS.v: plain examples of what the statement CUBICCLASS says
   (kernel/coq/cubicclass/CUBICCLASS_Statement.v).

   Each fact of EX_CUBICCLASS is about numbers that are written out, or says that some exist, and no condition is left
   in it. Coq derives each one from the statement alone, not from its proof. If no number met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. For a prime p that leaves 1 on division by 3, the numbers 1, ..., p - 1 fall into three classes of
   equal size, labelled 0, 1 and 2; the numbers labelled 0 are the cubes mod p. Two whole numbers L and M with
   4 * p = L^2 + 27 * M^2 fix which of the other two classes is 1 and which is 2. The statement counts how often two
   neighbours u and u + 1 fall into given classes, as Gauss did.

   How to read the facts. cls p L M u is the label of u. cnt p L M d i j is how many u in 1 .. p-1 are labelled i while
   u + d is labelled j. For p = 19, L = 7, M = 1 the labels of 1, 2, ..., 18 are 0 1 1 2 1 2 0 0 2 2 0 0 2 1 2 1 1 0;
   the numbers labelled 0 are 1, 7, 8, 11, 12 and 18, the cubes mod 19. *)
From Coq Require Import ZArith Znumtheory List Bool Lia.
From MKF.cubicclass Require Import CUBICCLASS_Statement.
Import ListNotations.
Open Scope Z_scope.

(* 1. The numbers. They are whole numbers, written out in the facts. The primes and their L and M:
   4 * 7 = 1^2 + 27 * 1^2, 4 * 19 = 7^2 + 27 * 1^2, 4 * 31 = 4^2 + 27 * 2^2, 4 * 997 = 10^2 + 27 * 12^2,
   4 * 1009 = 43^2 + 27 * 9^2 and 4 * 1000003 = 1003^2 + 27 * 333^2. *)

(* 2. The facts, part by part of the statement. *)
Definition EX_CUBICCLASS : Prop := CUBICCLASS ->
  (* CENSUS: the list A80 has 80 entries. *)
  length A80 = 80%nat /\
  (* 997 is in the list, so it is prime. *)
  prime 997 /\
  (* 91 leaves 1 on division by 3 and is not in the list, so it is not prime (it is 7 * 13). *)
  ~ prime 91 /\
  (* COVER: modulo 7 the number 3 gets one of the labels 0, 1 and 2 (it is 1, if one works it out), and not the label
     3, which stands for "none of these". *)
  0 <= cls 7 1 1 3 <= 2 /\
  (* The same modulo the prime 1000003: this part has no bound on the prime. The definition of this label asks for the
     333334-th power of 3, a number of 159041 digits; the statement answers without it. *)
  0 <= cls 1000003 1003 333 3 <= 2 /\
  (* SHIFT: 2 is labelled 1 mod 19. So the u with u and u + 2 both labelled 0 (only u = 18) are as many as the u with
     u and u + 1 both labelled 2 (only u = 9). *)
  cnt 19 7 1 2 0 0 = cnt 19 7 1 1 2 2 /\
  (* With Gauss's count for the shift 1 (below) the number itself follows: 1. *)
  cnt 19 7 1 2 0 0 = 1 /\
  (* A shift with another label: 4 is labelled 2 mod 19. So the u labelled 0 with u + 4 labelled 1 are as many as the
     u labelled 1 with u + 1 labelled 2, and with Gauss's count they are 3 (u = 1, 12 and 18). *)
  cnt 19 7 1 4 0 1 = cnt 19 7 1 1 1 2 /\
  cnt 19 7 1 4 0 1 = 3 /\
  (* The same modulo 1009, a prime above 999, where 2 is labelled 1 too. *)
  cnt 1009 43 9 2 0 0 = cnt 1009 43 9 1 2 2 /\
  (* TB 999: Gauss's nine counts, at p = 19. Two u have u and u + 1 both cubes mod 19 (7, 8 and 11, 12), and so on. *)
  cnt 19 7 1 1 0 0 = 2 /\ cnt 19 7 1 1 0 1 = 1 /\ cnt 19 7 1 1 0 2 = 2 /\
  cnt 19 7 1 1 1 0 = 1 /\ cnt 19 7 1 1 1 1 = 2 /\ cnt 19 7 1 1 1 2 = 3 /\
  cnt 19 7 1 1 2 0 = 2 /\ cnt 19 7 1 1 2 1 = 3 /\ cnt 19 7 1 1 2 2 = 1 /\
  (* The other choice, M = -1, swaps the labels 1 and 2: this count was 1 and is now 2. *)
  cnt 19 7 (-1) 1 0 1 = 2 /\
  (* The largest prime of this part, 997: 111 pairs of neighbours labelled 0. *)
  cnt 997 10 12 1 0 0 = 111 /\
  (* 2 is labelled 0 mod 31, where M = 2 is even (4^3 = 64 = 2 + 2 * 31, so 2 is a cube) ... *)
  cls 31 4 2 2 = 0 /\
  (* ... and not mod 19, where M = 1 is odd. *)
  cls 19 7 1 2 <> 0 /\
  (* Such L and M exist for 997. *)
  (exists L M, rep 997 L M).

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
Lemma p19 : prime 19.
Proof. apply (prime_by 19 4); [lia | reflexivity]. Qed.
Lemma p31 : prime 31.
Proof. apply (prime_by 31 5); [lia | reflexivity]. Qed.
Lemma p997 : prime 997.
Proof. apply (prime_by 997 31); [lia | reflexivity]. Qed.
Lemma p1009 : prime 1009.
Proof. apply (prime_by 1009 31); [lia | reflexivity]. Qed.
Lemma p1000003 : prime 1000003.
Proof. apply (prime_by 1000003 1000); [lia | vm_compute; reflexivity]. Qed.

(* Being in a list of whole numbers, as a computation. *)
Lemma listed (x : Z) (l : list Z) : In x l <-> existsb (Z.eqb x) l = true.
Proof.
  rewrite existsb_exists. split.
  - intro I. exists x. split; [exact I | apply Z.eqb_refl].
  - intros [y [I E]]. apply Z.eqb_eq in E. rewrite E. exact I.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_CUBICCLASS : EX_CUBICCLASS.
Proof.
  intros [CE [CO [SH TB1]]].
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _))))))))))))))))))))))).
  - exact (proj1 CE).
  - apply (proj2 CE 997); [lia | apply listed; reflexivity].
  - intro P. assert (I : In 91 A80) by (apply (proj2 CE); [lia | exact (conj P eq_refl)]).
    apply listed in I. discriminate I.
  - exact (CO 7 1 1 3 p7 eq_refl (conj eq_refl eq_refl) ltac:(lia)).
  - exact (CO 1000003 1003 333 3 p1000003 eq_refl (conj eq_refl eq_refl) ltac:(lia)).
  - pose proof (SH 19 7 1 2 0 0 p19 eq_refl (conj eq_refl eq_refl) ltac:(lia) ltac:(lia) ltac:(lia)) as E.
    replace (cls 19 7 1 2) with 1 in E by (vm_compute; reflexivity). exact E.
  - pose proof (SH 19 7 1 2 0 0 p19 eq_refl (conj eq_refl eq_refl) ltac:(lia) ltac:(lia) ltac:(lia)) as E.
    replace (cls 19 7 1 2) with 1 in E by (vm_compute; reflexivity). change ((0 - 1) mod 3) with 2 in E. rewrite E.
    destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [N _]]]]. lia.
  - pose proof (SH 19 7 1 4 0 1 p19 eq_refl (conj eq_refl eq_refl) ltac:(lia) ltac:(lia) ltac:(lia)) as E.
    replace (cls 19 7 1 4) with 2 in E by (vm_compute; reflexivity).
    replace ((0 - 2) mod 3) with 1 in E by reflexivity. replace ((1 - 2) mod 3) with 2 in E by reflexivity. exact E.
  - pose proof (SH 19 7 1 4 0 1 p19 eq_refl (conj eq_refl eq_refl) ltac:(lia) ltac:(lia) ltac:(lia)) as E.
    replace (cls 19 7 1 4) with 2 in E by (vm_compute; reflexivity).
    replace ((0 - 2) mod 3) with 1 in E by reflexivity. replace ((1 - 2) mod 3) with 2 in E by reflexivity.
    rewrite E.
    destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [_ [_ [_ [_ [N _]]]]]]]]. lia.
  - pose proof (SH 1009 43 9 2 0 0 p1009 eq_refl (conj eq_refl eq_refl) ltac:(lia) ltac:(lia) ltac:(lia)) as E.
    replace (cls 1009 43 9 2) with 1 in E by (vm_compute; reflexivity). exact E.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [N _]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [N _]]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [_ [N _]]]]]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [N _]]]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [_ [_ [_ [N _]]]]]]]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [_ [_ [_ [_ [N _]]]]]]]]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [_ [_ [N _]]]]]]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [_ [_ [_ [_ [_ [N _]]]]]]]]]. lia.
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl))
      as [_ [_ [_ [N _]]]]. lia.
  - destruct (proj1 TB1 19 7 (-1) p19 ltac:(lia) eq_refl (conj eq_refl eq_refl)) as [_ [N _]]. lia.
  - destruct (proj1 TB1 997 10 12 p997 ltac:(lia) eq_refl (conj eq_refl eq_refl)) as [N _]. lia.
  - destruct (proj1 TB1 31 4 2 p31 ltac:(lia) eq_refl (conj eq_refl eq_refl)) as [_ [_ [_ [_ [_ [_ [_ [_ [_ T]]]]]]]]].
    exact (proj2 T eq_refl).
  - destruct (proj1 TB1 19 7 1 p19 ltac:(lia) eq_refl (conj eq_refl eq_refl)) as [_ [_ [_ [_ [_ [_ [_ [_ [_ T]]]]]]]]].
    intro Z0. discriminate (proj1 T Z0).
  - exact (proj2 TB1 997 p997 ltac:(lia) eq_refl).
Qed.
Print Assumptions ex_CUBICCLASS.
