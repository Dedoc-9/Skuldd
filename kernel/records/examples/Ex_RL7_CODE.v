(* Ex_RL7_CODE.v: plain examples of what the statement RL7_CODE says (kernel/coq/rayline7w/RL7_CODE_Statement.v).

   Each fact of EX_RL7_CODE is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone, not from its proof. If no number met a condition of the statement, or if a part of it said
   nothing, this file would not compile.

   What it is about. CODE is a list of numbers below 3^20 = 3486784401. Such a number has 20 digits in base 3, and
   word_chi w reads them as a table that writes +, - or | on every pair of eight things (0 is +, 1 is -, 2 is |; the
   pairs with the thing 0 and the pair (1, 2) are always +). The statement: the list has 120 numbers, and they are
   exactly those whose table passes the four-point test.

   How to read the facts. GP 8 says that the table passes the test. realized7 8 says that eight points with whole
   coordinates give the table through their brackets x1 * y2 - x2 * y1 mod 7. trit_dist v w is the number of base-3
   digits, out of 20, in which v and w differ. The digits of 243177901, lowest first, are 1 2 2 0 0 1 1 0 2 0 2 1 1 2 2
   1 2 1 0 0. *)
From Coq Require Import List Bool Arith NArith Lia.
From MKF.rayline7 Require Import RAYLINE7_Statement.
From MKF.rayline7w Require Import RL7_CODE_Statement.
Import ListNotations.

(* 1. The numbers. They are whole numbers; the statement reads their digits in base 3. *)
Definition word1 : N := 243177901.                  (* the first number of the list *)
Definition word2 : N := 243488941.                  (* the second *)
Definition word120 : N := 3120742553.               (* the last, and the largest *)
Definition changed : N := 243177900.                (* the first number with its lowest base-3 digit, a 1, made a 0 *)
Definition all_twos : N := 3486784400.              (* 3^20 - 1, the largest number with 20 base-3 digits: all are 2 *)

(* 2. The facts, part by part of the statement. *)
Definition EX_RL7_CODE : Prop := RL7_CODE ->
  (* RL7W_LIST: the list has 120 numbers; its first number does not come again; its last one is below 3^20. *)
  length CODE = 120 /\
  ~ In word1 (tl CODE) /\
  (word120 < 3 ^ 20)%N /\
  (* So 3^20 itself is not in the list. (The line above compares two written numbers, which Coq settles by itself;
     this one needs the bound.) *)
  ~ In (3 ^ 20)%N CODE /\
  (* RL7W_TEST, from the list to the test: the tables of the first and of the last number pass the four-point test. *)
  GP 8 (word_chi word1) /\
  GP 8 (word_chi word120) /\
  (* RL7W_TEST, from the test to the list, read backwards: a number that is not in the list stands for a table that
     fails. Three such numbers: 0 (+ everywhere), 3^20 - 1 (| on every pair that is read), and the first number with
     one digit changed. *)
  ~ GP 8 (word_chi 0) /\
  ~ GP 8 (word_chi all_twos) /\
  ~ GP 8 (word_chi changed) /\
  (* RL7W_POINTS: the table of the first number comes from eight points mod 7. Eight such points are (0,1), (1,0),
     (1,1), (1,3), (1,2), (1,4), (1,6), (1,5). *)
  realized7 8 (word_chi word1) /\
  (* RL7W_DIST: the first two numbers differ in at least 8 of their 20 digits (in exactly 8, if one counts). *)
  8 <= trit_dist word1 word2.

(* 3. What the derivation needs. *)
(* Being in a list of numbers, as a computation. *)
Lemma listed (x : N) (l : list N) : In x l <-> existsb (N.eqb x) l = true.
Proof.
  rewrite existsb_exists. split.
  - intro I. exists x. split; [exact I | apply N.eqb_refl].
  - intros [y [I E]]. apply N.eqb_eq in E. rewrite E. exact I.
Qed.
Lemma unlisted (x : N) (l : list N) : existsb (N.eqb x) l = false -> ~ In x l.
Proof. intros C I. apply listed in I. rewrite I in C. discriminate C. Qed.

Lemma in1 : In word1 CODE.
Proof. apply listed. vm_compute. reflexivity. Qed.
Lemma in2 : In word2 CODE.
Proof. apply listed. vm_compute. reflexivity. Qed.
Lemma in120 : In word120 CODE.
Proof. apply listed. vm_compute. reflexivity. Qed.

(* 4. All of them, from the statement. *)
Theorem ex_RL7_CODE : EX_RL7_CODE.
Proof.
  intros [LIST [TEST [POINTS DIST]]].
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))))).
  - exact (proj1 LIST).
  - destruct LIST as [_ [NODUP _]]. exact (proj1 (proj1 (NoDup_cons_iff word1 (tl CODE)) NODUP)).
  - destruct LIST as [_ [_ BELOW]]. exact (proj1 (Forall_forall _ CODE) BELOW word120 in120).
  - destruct LIST as [_ [_ BELOW]]. intro I. pose proof (proj1 (Forall_forall _ CODE) BELOW (3 ^ 20)%N I) as B.
    cbv beta in B. apply N.ltb_lt in B. vm_compute in B. discriminate B.
  - exact (proj2 (TEST word1 eq_refl) in1).
  - exact (proj2 (TEST word120 eq_refl) in120).
  - intro G. apply (unlisted 0%N CODE); [vm_compute; reflexivity | exact (proj1 (TEST 0%N eq_refl) G)].
  - intro G. apply (unlisted all_twos CODE); [vm_compute; reflexivity | exact (proj1 (TEST all_twos eq_refl) G)].
  - intro G. apply (unlisted changed CODE); [vm_compute; reflexivity | exact (proj1 (TEST changed eq_refl) G)].
  - exact (POINTS word1 in1).
  - exact (DIST word1 word2 in1 in2 ltac:(discriminate)).
Qed.
Print Assumptions ex_RL7_CODE.
