(* Rayline7s.v: proofs of the three parts of RAYLINE7S (stated in RAYLINE7S_Statement.v, which this file does not
   change). A CANDIDATE, scratch. Written by the assistant (Fable 5.2), 2026-12-13, after that statement was frozen.

   Over F_7: the 2 x 2 brackets of four points satisfy [ab][cd] - [ac][bd] + [ad][bc] = 0 over the integers (ring);
   the ray of a product is the product of the rays (49 cases); three integers with rays r1, r2, r3 and X - Y + W = 0
   give zero3 r1 r2 r3 (49 cases). Over F_4: all 4^8 choices of four points are computed. No axiom is used. *)

From MKF Require Import rayline7.RAYLINE7_Statement rayline7.Rayline7 rayline7s.RAYLINE7S_Statement.
Require Import Coq.Lists.List Coq.Bool.Bool Coq.Arith.Arith Coq.ZArith.ZArith Coq.micromega.Lia.
Import ListNotations.

Lemma res7 m : (0 <= m < 7)%Z -> (m = 0 \/ m = 1 \/ m = 2 \/ m = 3 \/ m = 4 \/ m = 5 \/ m = 6)%Z.
Proof. lia. Qed.

Lemma ray7_mul x y r s : ray7 x = Some r -> ray7 y = Some s -> ray7 (x * y)%Z = Some (rmul r s).
Proof.
  rewrite (ray7_mod x), (ray7_mod y), (ray7_mod (x * y)%Z).
  rewrite (Z.mul_mod x y 7) by lia.
  remember (x mod 7)%Z as u eqn:Eu.
  assert (B1 : (0 <= u < 7)%Z) by (subst u; apply Z.mod_pos_bound; lia). clear Eu.
  remember (y mod 7)%Z as v eqn:Ev.
  assert (B2 : (0 <= v < 7)%Z) by (subst v; apply Z.mod_pos_bound; lia). clear Ev.
  intros H1 H2.
  destruct (res7 u B1) as [C|[C|[C|[C|[C|[C|C]]]]]]; destruct (res7 v B2) as [D|[D|[D|[D|[D|[D|D]]]]]];
    subst u v; vm_compute in H1; vm_compute in H2; try discriminate H1; try discriminate H2;
    injection H1 as H1; injection H2 as H2; subst r s; reflexivity.
Qed.

Lemma three7 X Y W r1 r2 r3 :
  ray7 X = Some r1 -> ray7 Y = Some r2 -> ray7 W = Some r3 -> (X - Y + W = 0)%Z -> zero3 r1 r2 r3 = true.
Proof.
  intros H1 H2 H3 E. assert (EW : W = (Y - X)%Z) by lia. subst W. clear E.
  revert H1 H2 H3.
  rewrite (ray7_mod X), (ray7_mod Y), (ray7_mod (Y - X)%Z).
  rewrite (Zminus_mod Y X 7).
  remember (X mod 7)%Z as u eqn:Eu.
  assert (B1 : (0 <= u < 7)%Z) by (subst u; apply Z.mod_pos_bound; lia). clear Eu.
  remember (Y mod 7)%Z as v eqn:Ev.
  assert (B2 : (0 <= v < 7)%Z) by (subst v; apply Z.mod_pos_bound; lia). clear Ev.
  intros H1 H2 H3.
  destruct (res7 u B1) as [C|[C|[C|[C|[C|[C|C]]]]]]; destruct (res7 v B2) as [D|[D|[D|[D|[D|[D|D]]]]]];
    subst u v; vm_compute in H1; vm_compute in H2; vm_compute in H3;
    try discriminate H1; try discriminate H2; try discriminate H3;
    injection H1 as H1; injection H2 as H2; injection H3 as H3; subst r1 r2 r3; vm_compute; reflexivity.
Qed.

Theorem RL7_SOUND7_proof : RL7_SOUND7.
Proof.
  unfold RL7_SOUND7. intros n chi [ps R] a b c d Hab Hbc Hcd Hd.
  pose proof (R a b ltac:(lia) ltac:(lia)) as Rab.
  pose proof (R c d ltac:(lia) ltac:(lia)) as Rcd.
  pose proof (R a c ltac:(lia) ltac:(lia)) as Rac.
  pose proof (R b d ltac:(lia) ltac:(lia)) as Rbd.
  pose proof (R a d ltac:(lia) ltac:(lia)) as Rad.
  pose proof (R b c ltac:(lia) ltac:(lia)) as Rbc.
  apply (three7 _ _ _ _ _ _ (ray7_mul _ _ _ _ Rab Rcd) (ray7_mul _ _ _ _ Rac Rbd) (ray7_mul _ _ _ _ Rad Rbc)).
  destruct (nth a ps (0%Z, 0%Z)) as [xa ya]. destruct (nth b ps (0%Z, 0%Z)) as [xb yb].
  destruct (nth c ps (0%Z, 0%Z)) as [xc yc]. destruct (nth d ps (0%Z, 0%Z)) as [xd yd].
  unfold det7. cbn [fst snd]. ring.
Qed.

(* ---- F_4: every choice of four points, computed ---- *)

Definition all4 : list F4 := [F0; F1; Fw; Fv].

Lemma all4_forall (f : F4 -> bool) : forallb f all4 = true -> forall x, f x = true.
Proof.
  unfold all4. cbn [forallb]. intros H x.
  apply andb_true_iff in H. destruct H as [H0 H].
  apply andb_true_iff in H. destruct H as [H1 H].
  apply andb_true_iff in H. destruct H as [H2 H].
  apply andb_true_iff in H. destruct H as [H3 _].
  destruct x; assumption.
Qed.

Definition ok4 (pa pb pc pd : F4 * F4) : bool :=
  match ray4 (det4 pa pb), ray4 (det4 pc pd), ray4 (det4 pa pc),
        ray4 (det4 pb pd), ray4 (det4 pa pd), ray4 (det4 pb pc) with
  | Some r1, Some r2, Some r3, Some r4, Some r5, Some r6 => z3 (rmul r1 r2) (rmul r3 r4) (rmul r5 r6)
  | _, _, _, _, _, _ => true
  end.

Definition all_ok4 : bool :=
  forallb (fun xa => forallb (fun ya => forallb (fun xb => forallb (fun yb =>
  forallb (fun xc => forallb (fun yc => forallb (fun xd => forallb (fun yd =>
    ok4 (xa, ya) (xb, yb) (xc, yc) (xd, yd)) all4) all4) all4) all4) all4) all4) all4) all4.

Lemma all_ok4_true : all_ok4 = true.
Proof. vm_compute. reflexivity. Qed.

Lemma ok4_all pa pb pc pd : ok4 pa pb pc pd = true.
Proof.
  destruct pa as [xa ya], pb as [xb yb], pc as [xc yc], pd as [xd yd].
  pose proof all_ok4_true as H. unfold all_ok4 in H.
  pose proof (all4_forall _ H xa) as H1. cbv beta in H1.
  pose proof (all4_forall _ H1 ya) as H2. cbv beta in H2.
  pose proof (all4_forall _ H2 xb) as H3. cbv beta in H3.
  pose proof (all4_forall _ H3 yb) as H4. cbv beta in H4.
  pose proof (all4_forall _ H4 xc) as H5. cbv beta in H5.
  pose proof (all4_forall _ H5 yc) as H6. cbv beta in H6.
  pose proof (all4_forall _ H6 xd) as H7. cbv beta in H7.
  pose proof (all4_forall _ H7 yd) as H8. cbv beta in H8.
  exact H8.
Qed.

Theorem RL7_SOUND4_proof : RL7_SOUND4.
Proof.
  unfold RL7_SOUND4. intros n chi [ps R] a b c d Hab Hbc Hcd Hd.
  pose proof (R a b ltac:(lia) ltac:(lia)) as Rab.
  pose proof (R c d ltac:(lia) ltac:(lia)) as Rcd.
  pose proof (R a c ltac:(lia) ltac:(lia)) as Rac.
  pose proof (R b d ltac:(lia) ltac:(lia)) as Rbd.
  pose proof (R a d ltac:(lia) ltac:(lia)) as Rad.
  pose proof (R b c ltac:(lia) ltac:(lia)) as Rbc.
  pose proof (ok4_all (nth a ps (F0, F0)) (nth b ps (F0, F0)) (nth c ps (F0, F0)) (nth d ps (F0, F0))) as Q.
  unfold ok4 in Q. rewrite Rab, Rcd, Rac, Rbd, Rad, Rbc in Q.
  rewrite zero3_tab. exact Q.
Qed.

Theorem RL7_EXACT_proof : RL7_EXACT.
Proof.
  unfold RL7_EXACT. intros n chi. split.
  - exact (RL7_LIFT_proof n chi).
  - intros [R|R]; [exact (RL7_SOUND7_proof n chi R) | exact (RL7_SOUND4_proof n chi R)].
Qed.
