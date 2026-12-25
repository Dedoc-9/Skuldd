(* Ex_RAYLINE7.v: plain examples of what the statement RAYLINE7 says (kernel/coq/rayline7/RAYLINE7_Statement.v).

   Each fact of EX_RAYLINE7 is about a table that is written out, or says that one exists, and no condition is left in
   it. Coq derives each one from the statement alone, not from its proof. If no table met a condition of the statement,
   or if a part of it said nothing, this file would not compile.

   What it is about. A table writes +, - or | (Rp, Rm, Rb) on every pair of n things. The question is whether it comes
   from n points: each mark says what the bracket x1 * y2 - x2 * y1 of the two points is modulo 7, up to its sign. The
   statement: a table that passes a test on every four things comes from points, mod 7 or over the field of four
   elements; no table passes on nine things; some table passes on eight.

   How to read the facts. GP n chi says that the table chi passes the four-point test on its first n things. realized7
   n chi says that n points with whole coordinates give the table: the bracket of two points leaves 1 or 6 on division
   by 7 where the table has +, 3 or 4 where it has -, and 2 or 5 where it has |. realized4 says the same over the field
   of four elements 0, 1, w and w + 1, with + for the bracket 1, - for w and | for w + 1. *)
From Coq Require Import List Bool Arith ZArith Lia.
From MKF.rayline7 Require Import RAYLINE7_Statement.
Import ListNotations.

(* 1. The tables. *)
(* A table on four things: + on every pair but | on the pair (0, 3). *)
Definition chi4 (a b : nat) : ray := match a, b with 0, 3 => Rb | _, _ => Rp end.
(* A table on five things: - on (0, 3) and (2, 4), | on (0, 4) and (2, 3), + on the other six pairs. *)
Definition chi5 (a b : nat) : ray := match a, b with 0, 3 | 2, 4 => Rm | 0, 4 | 2, 3 => Rb | _, _ => Rp end.
(* The table of the eight points (1,0), (0,1), (1,1), (1,2), ..., (1,6) mod 7, with + on every other pair, so also on
   every pair with a ninth thing. *)
Definition ps8 : list (Z * Z) := [(1, 0); (0, 1); (1, 1); (1, 2); (1, 3); (1, 4); (1, 5); (1, 6)]%Z.
Definition chi8 (a b : nat) : ray :=
  match ray7 (det7 (nth a ps8 (0, 0)%Z) (nth b ps8 (0, 0)%Z)) with Some r => r | None => Rp end.

(* The 28 pairs (a, b) with a < b < 8. *)
Definition pairs8 : list (nat * nat) := filter (fun ab => fst ab <? snd ab) (list_prod (seq 0 8) (seq 0 8)).

(* 2. The facts, part by part of the statement. *)
Definition EX_RAYLINE7 : Prop := RAYLINE7 ->
  (* RL7_LIFT: chi4 passes the test, so it comes from points, mod 7 or over the field of four elements. The second
     cannot be (Coq tries all points below), so it comes from four points mod 7. Four such points are (1,0), (0,1),
     (1,1), (1,2). *)
  realized7 4 chi4 /\
  (* chi5 passes the test too. Mod 7 it cannot come from points (Coq tries all signs below), so it comes from five
     points over the field of four elements. Five such points are (1,0), (0,1), (1,1), (1,w), (1,w+1). *)
  realized4 5 chi5 /\
  (* RL7_NINE: no table passes on nine things. The table of the eight points passes on eight (Ex_RAYLINE7S.v); with a
     ninth thing that is + with all of them it fails. *)
  ~ GP 9 chi8 /\
  (* RL7_EIGHT: some table passes on eight things and comes from eight points mod 7 (and fails on nine things). *)
  (exists chi, GP 8 chi /\ realized7 8 chi /\ ~ GP 9 chi) /\
  (* The same in plain numbers: there are eight points P 0, ..., P 7 with whole coordinates such that no bracket
     x1 y2 - x2 y1 of two of them is a multiple of 7. *)
  (exists P : nat -> Z * Z, Forall (fun ab => (det7 (P (fst ab)) (P (snd ab)) mod 7 <> 0)%Z) pairs8).

(* 3. What the derivation needs. First: the four-point test, as a computation. *)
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

(* No five points mod 7 give the table chi when try7 chi holds. A bracket leaves one of two remainders where the table
   has a given mark, and the brackets of four points satisfy [ab][cd] - [ac][bd] + [ad][bc] = 0; all choices of
   remainders are tried. *)
Definition two (r : ray) : list Z := match r with Rp => [1; 6] | Rm => [3; 4] | Rb => [2; 5] end%Z.
Definition rel (x y z t u v : Z) : bool := Z.eqb ((x * y - z * t + u * v) mod 7) 0.
Definition try7 (chi : nat -> nat -> ray) : bool :=
  forallb (fun x01 => forallb (fun x02 => forallb (fun x12 => forallb (fun x03 => forallb (fun x13 =>
  forallb (fun x23 =>
    implb (rel x01 x23 x02 x13 x03 x12)
      (forallb (fun x04 => forallb (fun x14 => forallb (fun x24 => forallb (fun x34 =>
        negb (rel x01 x24 x02 x14 x04 x12 && rel x01 x34 x03 x14 x04 x13))
      (two (chi 3 4))) (two (chi 2 4))) (two (chi 1 4))) (two (chi 0 4))))
    (two (chi 2 3))) (two (chi 1 3))) (two (chi 0 3))) (two (chi 1 2))) (two (chi 0 2))) (two (chi 0 1)).
Lemma residue (x : Z) (r : ray) : ray7 x = Some r -> In (x mod 7)%Z (two r).
Proof.
  unfold ray7. rewrite Zmult_mod. assert (B : (0 <= x mod 7 < 7)%Z) by (apply Z.mod_pos_bound; lia).
  assert (E : (x mod 7 = 0 \/ x mod 7 = 1 \/ x mod 7 = 2 \/ x mod 7 = 3 \/ x mod 7 = 4 \/ x mod 7 = 5 \/ x mod 7 = 6)%Z)
    by lia.
  destruct E as [E | [E | [E | [E | [E | [E | E]]]]]]; rewrite E; destruct r; intro S; try discriminate S; simpl; tauto.
Qed.
Lemma four_brackets (p q r s : Z * Z) : rel (det7 p q mod 7) (det7 r s mod 7) (det7 p r mod 7) (det7 q s mod 7)
  (det7 p s mod 7) (det7 q r mod 7) = true.
Proof.
  unfold rel. apply Z.eqb_eq. rewrite Zplus_mod, Zminus_mod, <- !Zmult_mod, <- Zminus_mod, <- Zplus_mod.
  replace (det7 p q * det7 r s - det7 p r * det7 q s + det7 p s * det7 q r)%Z with 0%Z by (unfold det7; ring).
  reflexivity.
Qed.
Lemma not7 (chi : nat -> nat -> ray) : try7 chi = true -> ~ realized7 5 chi.
Proof.
  intros C [ps H]. unfold try7 in C.
  assert (K : forall a b, a < b -> b < 5 -> In (det7 (nth a ps (0, 0)%Z) (nth b ps (0, 0)%Z) mod 7)%Z (two (chi a b))).
  { intros a b A B. apply residue. exact (H a b A B). }
  rewrite forallb_forall in C. specialize (C _ (K 0 1 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 0 2 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 1 2 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 0 3 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 1 3 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 2 3 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite four_brackets in C. cbv beta iota delta [implb] in C.
  rewrite forallb_forall in C. specialize (C _ (K 0 4 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 1 4 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 2 4 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite forallb_forall in C. specialize (C _ (K 3 4 ltac:(lia) ltac:(lia))). cbv beta in C.
  rewrite !four_brackets in C. discriminate C.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_RAYLINE7 : EX_RAYLINE7.
Proof.
  intros [LIFT [NINE EIGHT]]. refine (conj _ (conj _ (conj _ (conj _ _)))).
  - destruct (LIFT 4 chi4) as [S | F]; [apply gp_by; vm_compute; reflexivity | exact S |].
    exfalso. revert F. apply not4. vm_compute. reflexivity.
  - destruct (LIFT 5 chi5) as [S | F]; [apply gp_by; vm_compute; reflexivity | | exact F].
    exfalso. revert S. apply not7. vm_compute. reflexivity.
  - exact (NINE chi8).
  - destruct EIGHT as [chi [G S]]. exists chi. exact (conj G (conj S (NINE chi))).
  - destruct EIGHT as [chi [_ [ps S]]]. exists (fun a => nth a ps (0, 0)%Z). apply Forall_forall.
    intros [a b] I E. apply filter_In in I. destruct I as [I A]. apply in_prod_iff in I. destruct I as [_ B].
    apply in_seq in B. apply Nat.ltb_lt in A. simpl fst in *. simpl snd in *.
    specialize (S a b A (proj2 B)). unfold ray7 in S. rewrite Zmult_mod, E in S. discriminate S.
Qed.
Print Assumptions ex_RAYLINE7.
