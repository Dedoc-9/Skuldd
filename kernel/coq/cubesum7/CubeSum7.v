(* CubeSum7.v: a proof of CUBESUM7_Statement.CUBESUM7. Written by the assistant (Opus 5.5), 2026-12-15 (UTC).
   Method: x, y and z are replaced by their remainders on division by 7 (the remainders of a sum and of a product are
   those of the remainders), and the 343 triples of remainders are checked by a boolean run by vm_compute, with a
   proof that the boolean is sound. The list of remainders is proved to hold every remainder, so no triple is left
   out. The integer form follows from the remainder form. No library beyond the statement's, List, Bool and Lia. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.cubesum7 Require Import CUBESUM7_Statement.
Import ListNotations.
Open Scope Z_scope.

(* the remainders on division by 7 *)
Definition r7 : list Z := [0; 1; 2; 3; 4; 5; 6].

Lemma in_r7 : forall a, 0 <= a < 7 -> In a r7.
Proof.
  intros a H. simpl. lia.
Qed.

(* one triple: if the cubes agree mod 7, the product is 0 mod 7 *)
Definition ok (a b c : Z) : bool :=
  negb (Z.eqb ((a * a * a + b * b * b) mod 7) ((c * c * c) mod 7)) || Z.eqb ((a * b * c) mod 7) 0.

Definition check : bool :=
  forallb (fun a => forallb (fun b => forallb (fun c => ok a b c) r7) r7) r7.

Lemma check_true : check = true.
Proof. vm_compute. reflexivity. Qed.

Lemma ok_sound : forall a b c, 0 <= a < 7 -> 0 <= b < 7 -> 0 <= c < 7 ->
  (a * a * a + b * b * b) mod 7 = (c * c * c) mod 7 -> (a * b * c) mod 7 = 0.
Proof.
  intros a b c Ha Hb Hc E.
  pose proof check_true as K. unfold check in K.
  rewrite forallb_forall in K. specialize (K a (in_r7 a Ha)).
  rewrite forallb_forall in K. specialize (K b (in_r7 b Hb)).
  rewrite forallb_forall in K. specialize (K c (in_r7 c Hc)).
  unfold ok in K. rewrite E, Z.eqb_refl in K. simpl in K. apply Z.eqb_eq in K. exact K.
Qed.

(* remainders of cubes, sums of cubes and products *)
Lemma cube_mod : forall x, (x * x * x) mod 7 = ((x mod 7) * (x mod 7) * (x mod 7)) mod 7.
Proof.
  intros x.
  rewrite (Z.mul_mod (x * x) x 7) by lia. rewrite (Z.mul_mod x x 7) by lia.
  rewrite (Z.mul_mod (x mod 7 * (x mod 7)) (x mod 7) 7) by lia.
  rewrite (Z.mod_mod x 7) by lia. reflexivity.
Qed.

Lemma sum_mod : forall x y, (x * x * x + y * y * y) mod 7 =
  ((x mod 7) * (x mod 7) * (x mod 7) + (y mod 7) * (y mod 7) * (y mod 7)) mod 7.
Proof.
  intros x y.
  rewrite (Z.add_mod (x * x * x) (y * y * y) 7) by lia. rewrite (cube_mod x), (cube_mod y).
  rewrite (Z.add_mod (x mod 7 * (x mod 7) * (x mod 7)) (y mod 7 * (y mod 7) * (y mod 7)) 7) by lia.
  reflexivity.
Qed.

Lemma prod_mod : forall x y z, (x * y * z) mod 7 = ((x mod 7) * (y mod 7) * (z mod 7)) mod 7.
Proof.
  intros x y z.
  rewrite (Z.mul_mod (x * y) z 7) by lia. rewrite (Z.mul_mod x y 7) by lia.
  rewrite (Z.mul_mod (x mod 7 * (y mod 7)) (z mod 7) 7) by lia.
  rewrite (Z.mod_mod z 7) by lia. reflexivity.
Qed.

Lemma residue_form : forall x y z : Z,
  (x * x * x + y * y * y) mod 7 = (z * z * z) mod 7 -> (7 | x * y * z).
Proof.
  intros x y z E.
  apply (Z.mod_divide (x * y * z) 7 ltac:(lia)).
  rewrite prod_mod.
  apply ok_sound; try (apply Z.mod_pos_bound; lia).
  rewrite <- (sum_mod x y), <- (cube_mod z). exact E.
Qed.

Theorem cubesum7 : CUBESUM7.
Proof.
  unfold CUBESUM7. split.
  - exact residue_form.
  - intros x y z E. apply residue_form. rewrite E. reflexivity.
Qed.
