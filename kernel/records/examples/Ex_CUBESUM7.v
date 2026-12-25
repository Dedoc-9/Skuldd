(* Ex_CUBESUM7.v: plain examples of what the statement CUBESUM7 says (kernel/coq/cubesum7/CUBESUM7_Statement.v).

   Each fact of EX_CUBESUM7 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone, not from its proof. If no number met a condition of the statement, or if a part of it said
   nothing, this file would not compile.

   What it is about. Sums of two cubes and their remainders on division by 7: if x^3 + y^3 and z^3 leave the same
   remainder, then 7 divides x * y * z.

   How to read the facts. (7 | n) says that 7 divides n; n mod 7 is the remainder of n; <> means "is not". *)
From Coq Require Import ZArith Lia.
From MKF.cubesum7 Require Import CUBESUM7_Statement.
Open Scope Z_scope.

(* 1. The numbers. They are whole numbers, written out in the facts. *)

(* 2. The facts, part by part of the statement. *)
Definition EX_CUBESUM7 : Prop := CUBESUM7 ->
  (* Part 1, remainders. 1^3 + 7^3 = 344 = 49 * 7 + 1 and 2^3 = 8 = 7 + 1 both leave 1. So 7 divides
     1 * 7 * 2 = 14. *)
  (7 | 1 * 7 * 2) /\
  (* 2^3 + 14^3 = 2752 = 393 * 7 + 1 and 9^3 = 729 = 104 * 7 + 1 both leave 1. So 7 divides
     2 * 14 * 9 = 252 = 36 * 7. *)
  (7 | 2 * 14 * 9) /\
  (* Negative numbers: (-1)^3 + (-7)^3 = -344 = -50 * 7 + 6 and 6^3 = 216 = 30 * 7 + 6 both leave 6. So 7 divides
     -1 * -7 * 6 = 42. *)
  (7 | -1 * -7 * 6) /\
  (* Read backwards: 7 does not divide 9 * 10 * 12 = 1080, so 9^3 + 10^3 = 1729 and 12^3 = 1728 leave different
     remainders (0 and 6). *)
  (9 * 9 * 9 + 10 * 10 * 10) mod 7 <> (12 * 12 * 12) mod 7 /\
  (* Part 2, the equation. 5^3 + 0^3 = 5^3, and 7 divides 5 * 0 * 5 = 0. *)
  (7 | 5 * 0 * 5) /\
  (* Read backwards: 7 does not divide 9 * 10 * 12, so 9^3 + 10^3 is not 12^3 (1729 is not 1728). *)
  9 * 9 * 9 + 10 * 10 * 10 <> 12 * 12 * 12.

(* 3. What the derivation needs. *)
Lemma not_1080 : ~ (7 | 9 * 10 * 12).
Proof. intros [k E]. lia. Qed.

(* 4. All of them, from the statement. *)
Theorem ex_CUBESUM7 : EX_CUBESUM7.
Proof.
  intros [R E]. refine (conj _ (conj _ (conj _ (conj _ (conj _ _))))).
  - exact (R 1 7 2 eq_refl).
  - exact (R 2 14 9 eq_refl).
  - exact (R (-1) (-7) 6 eq_refl).
  - intro S. exact (not_1080 (R 9 10 12 S)).
  - exact (E 5 0 5 eq_refl).
  - intro S. exact (not_1080 (E 9 10 12 S)).
Qed.
Print Assumptions ex_CUBESUM7.
