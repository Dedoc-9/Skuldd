(* Ex_RAYLINE7S.v: plain examples of what the statement RAYLINE7S says (kernel/coq/rayline7s/RAYLINE7S_Statement.v).

   Each fact of EX_RAYLINE7S is about tables that are written out, and no condition is left in it. Coq derives each one
   from the statement alone, not from its proof. If no table met a condition of the statement, or if a part of it said
   nothing, this file would not compile.

   What it is about. A table writes +, - or | (Rp, Rm, Rb) on every pair of n things. The question is whether it comes
   from n points: each mark says what the bracket x1 * y2 - x2 * y1 of the two points is modulo 7, up to its sign. The
   statement: a table passes a test on every four things exactly when it comes from points, mod 7 or over the field of
   four elements.

   How to read the facts. GP n chi says that the table chi passes the four-point test on its first n things. realized7
   n chi says that n points with whole coordinates give the table: the bracket of two points leaves 1 or 6 on division
   by 7 where the table has +, 3 or 4 where it has -, and 2 or 5 where it has |. realized4 says the same over the field
   of four elements 0, 1, w and w + 1, with + for the bracket 1, - for w and | for w + 1. *)
From Coq Require Import List Bool Arith ZArith Lia.
From MKF.rayline7 Require Import RAYLINE7_Statement.
From MKF.rayline7s Require Import RAYLINE7S_Statement.
Import ListNotations.

(* 1. The tables. *)
(* The table of the eight points (1,0), (0,1), (1,1), (1,2), ..., (1,6) mod 7. *)
Definition ps8 : list (Z * Z) := [(1, 0); (0, 1); (1, 1); (1, 2); (1, 3); (1, 4); (1, 5); (1, 6)]%Z.
Definition chi8 (a b : nat) : ray :=
  match ray7 (det7 (nth a ps8 (0, 0)%Z) (nth b ps8 (0, 0)%Z)) with Some r => r | None => Rp end.
(* The table of the five points (1,0), (0,1), (1,1), (1,w), (1,w+1) over the field of four elements: - on the pairs
   (0, 3) and (2, 4), | on (0, 4) and (2, 3), + on the other six. *)
Definition ps5 : list (F4 * F4) := [(F1, F0); (F0, F1); (F1, F1); (F1, Fw); (F1, Fv)].
Definition chi5 (a b : nat) : ray := match a, b with 0, 3 | 2, 4 => Rm | 0, 4 | 2, 3 => Rb | _, _ => Rp end.
(* A table on four things: + on every pair but | on the pair (0, 3). *)
Definition chi4 (a b : nat) : ray := match a, b with 0, 3 => Rb | _, _ => Rp end.
(* The table that has + everywhere. *)
Definition all_plus (a b : nat) : ray := Rp.

(* 2. The facts, part by part of the statement. *)
Definition EX_RAYLINE7S : Prop := RAYLINE7S ->
  (* RL7_SOUND7: the table of the eight points mod 7 passes the test, on all 70 choices of four of them. *)
  GP 8 chi8 /\
  (* RL7_SOUND4: the table of the five points over the field of four elements passes the same test. *)
  GP 5 chi5 /\
  (* RL7_EXACT, from the test to points: chi4 passes the test and comes from no points over the field of four elements
     (Coq tries all points below), so it comes from four points mod 7. Four such points are (1,0), (0,1), (1,1),
     (1,2). *)
  realized7 4 chi4 /\
  (* RL7_EXACT, from points to the test, read backwards: the table with + everywhere fails the test on four things (no
     three of the numbers 1 and 6 add up to a multiple of 7), so no four points mod 7 have six brackets that all leave
     1 or 6 on division by 7 ... *)
  ~ realized7 4 all_plus /\
  (* ... and no four points over the field of four elements have six brackets that are all 1. *)
  ~ realized4 4 all_plus.

(* 3. What the derivation needs. First: the four-point test and the marks of all pairs, as computations. *)
Definition gp_all (n : nat) (chi : nat -> nat -> ray) : bool :=
  forallb (fun d => forallb (fun c => forallb (fun b => forallb (fun a =>
    zero3 (rmul (chi a b) (chi c d)) (rmul (chi a c) (chi b d)) (rmul (chi a d) (chi b c)))
    (seq 0 b)) (seq 0 c)) (seq 0 d)) (seq 0 n).
Lemma below (n a : nat) : a < n -> In a (seq 0 n).
Proof. intro A. apply in_seq. lia. Qed.
Lemma gp_by (n : nat) (chi : nat -> nat -> ray) : gp_all n chi = true -> GP n chi.
Proof.
  intros C a b c d AB BC CD DN. unfold gp_all in C.
  rewrite forallb_forall in C. specialize (C d (below n d DN)). cbv beta in C.
  rewrite forallb_forall in C. specialize (C c (below d c CD)). cbv beta in C.
  rewrite forallb_forall in C. specialize (C b (below c b BC)). cbv beta in C.
  rewrite forallb_forall in C. exact (C a (below b a AB)).
Qed.
Lemma all_pairs (n : nat) (f : nat -> nat -> option ray) (chi : nat -> nat -> ray) :
  forallb (fun b => forallb (fun a => is_ray (f a b) (chi a b)) (seq 0 b)) (seq 0 n) = true ->
  forall a b, a < b -> b < n -> f a b = Some (chi a b).
Proof.
  intros C a b A B. rewrite forallb_forall in C. specialize (C b (below n b B)). cbv beta in C.
  rewrite forallb_forall in C. specialize (C a (below b a A)). cbv beta in C.
  destruct (f a b) as [r |]; [| discriminate C]. destruct r, (chi a b); try discriminate C; reflexivity.
Qed.
Lemma points8 : realized7 8 chi8.
Proof.
  exists ps8. exact (all_pairs 8 (fun a b => ray7 (det7 (nth a ps8 (0, 0)%Z) (nth b ps8 (0, 0)%Z))) chi8 eq_refl).
Qed.
Lemma points5 : realized4 5 chi5.
Proof.
  exists ps5. exact (all_pairs 5 (fun a b => ray4 (det4 (nth a ps5 (F0, F0)) (nth b ps5 (F0, F0)))) chi5 eq_refl).
Qed.

(* No four points over the field of four elements give the table chi when try4 chi holds: all points are tried. *)
Definition pts4 : list (F4 * F4) := list_prod [F0; F1; Fw; Fv] [F0; F1; Fw; Fv].
Definition on4 (p q : F4 * F4) (r : ray) : bool := is_ray (ray4 (det4 p q)) r.
Definition try4 (chi : nat -> nat -> ray) : bool :=
  forallb (fun p => forallb (fun q => implb (on4 p q (chi 0 1))
    (forallb (fun r => implb (on4 p r (chi 0 2) && on4 q r (chi 1 2))
      (forallb (fun s => negb (on4 p s (chi 0 3) && on4 q s (chi 1 3) && on4 r s (chi 2 3))) pts4)) pts4)) pts4) pts4.
Lemma in4 (p : F4 * F4) : In p pts4.
Proof. destruct p as [[] []]; vm_compute; tauto. Qed.
Lemma is_some (o : option ray) (r : ray) : o = Some r -> is_ray o r = true.
Proof. intro E. rewrite E. destruct r; reflexivity. Qed.
Lemma not4 (chi : nat -> nat -> ray) : try4 chi = true -> ~ realized4 4 chi.
Proof.
  intros C [ps H]. unfold try4 in C.
  assert (K : forall a b, a < b -> b < 4 -> on4 (nth a ps (F0, F0)) (nth b ps (F0, F0)) (chi a b) = true).
  { intros a b A B. apply is_some. exact (H a b A B). }
  rewrite forallb_forall in C. specialize (C _ (in4 (nth 0 ps (F0, F0)))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (in4 (nth 1 ps (F0, F0)))). cbv beta in C.
  rewrite (K 0 1) in C by lia. cbv beta iota delta [implb] in C.
  rewrite forallb_forall in C. specialize (C _ (in4 (nth 2 ps (F0, F0)))). cbv beta in C.
  rewrite (K 0 2), (K 1 2) in C by lia. cbv beta iota delta [implb andb] in C.
  rewrite forallb_forall in C. specialize (C _ (in4 (nth 3 ps (F0, F0)))). cbv beta in C.
  rewrite (K 0 3), (K 1 3), (K 2 3) in C by lia. discriminate C.
Qed.

(* The table with + everywhere fails the test at the four things 0, 1, 2, 3. *)
Lemma all_plus_fails : ~ GP 4 all_plus.
Proof. intro G. discriminate (G 0 1 2 3 ltac:(lia) ltac:(lia) ltac:(lia) ltac:(lia)). Qed.

(* 4. All of them, from the statement. *)
Theorem ex_RAYLINE7S : EX_RAYLINE7S.
Proof.
  intros [S7 [S4 EXACT]]. refine (conj _ (conj _ (conj _ (conj _ _)))).
  - exact (S7 8 chi8 points8).
  - exact (S4 5 chi5 points5).
  - destruct (proj1 (EXACT 4 chi4)) as [S | F]; [apply gp_by; vm_compute; reflexivity | exact S |].
    exfalso. revert F. apply not4. vm_compute. reflexivity.
  - intro S. exact (all_plus_fails (proj2 (EXACT 4 all_plus) (or_introl S))).
  - intro F. exact (all_plus_fails (proj2 (EXACT 4 all_plus) (or_intror F))).
Qed.
Print Assumptions ex_RAYLINE7S.
