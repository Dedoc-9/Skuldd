(* Walk.v: each step of the four functions, computed with the operations of IEEE 754, gives the value of the step on
   real numbers, as long as nothing comes near the overflow threshold. at_ b v e (hypot32c's IEEE.v): the binary64
   value b is finite, its real number is v, and |v| <= 2^e. The bounds are far too large on purpose; the tactic walk
   computes them, and each is checked by computation to stay below 2^1024. Only a sum with 3 2^51, which rounds to a
   whole number, keeps the bound of its argument (w_whole). *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement Ops.
From MKF.raise32 Require Import Steps.
From MKF.hypot32c Require Import IEEE.
Import ListNotations.
Open Scope R_scope.

#[local] Instance w53 : Prec_gt_0 53 := prec64_gt_0.
Notation Is := ieee_steps.
Notation Ms := model_steps.

Lemma at_tight (b : b64) (v : R) (e f : Z) : at_ b v e -> Rabs v <= bpow radix2 f -> at_ b v f.
Proof. intros (F & V & _) H. exact (conj F (conj V H)). Qed.

(* ---- constants m 2^e and lists of them ---- *)

Lemma at_dy (m e E : Z) : (Z.abs m < 2 ^ 53)%Z -> (-1074 <= e)%Z -> (-1074 <= E < 1024)%Z ->
  Rabs (IZR m * bpow radix2 e) <= bpow radix2 E -> at_ (s_dy Is (m, e)) (s_dy Ms (m, e)) E.
Proof.
  intros M1 M2 M3 B.
  assert (F : format64 (F2R (Float radix2 m e))).
  { apply generic_format_FLT. exists (Float radix2 m e); [reflexivity | exact M1 | exact M2]. }
  pose proof (binary_normalize_correct 53 1024 prec64_gt_0 prec64_lt_emax mode_NE m e false) as C.
  cbv zeta in C. change (round radix2 (SpecFloat.fexp 53 1024) (round_mode mode_NE) (F2R (Float radix2 m e)))
    with (RN64 (F2R (Float radix2 m e))) in C.
  assert (S : RN64 (F2R (Float radix2 m e)) = F2R (Float radix2 m e))
    by (apply round_generic; [typeclasses eauto | exact F]).
  rewrite S, Rlt_bool_true in C.
  - destruct C as (V & Fn & _). exact (conj Fn (conj V B)).
  - apply Rle_lt_trans with (1 := B). apply bpow_lt. lia.
Qed.

Definition dyb (p : Z * Z) : Z := Z.max 0 (Z.log2 (Z.abs (fst p)) + 1 + snd p).
Definition okd (p : Z * Z) : bool := (Z.abs (fst p) <? 2 ^ 53)%Z && (-1074 <=? snd p)%Z && (dyb p <=? 900)%Z.

Lemma at_dyc (p : Z * Z) : okd p = true -> at_ (s_dy Is p) (s_dy Ms p) (dyb p).
Proof.
  destruct p as [m e]. intros H. apply andb_true_iff in H. destruct H as [H H3]. apply andb_true_iff in H.
  destruct H as [H1 H2]. apply Z.ltb_lt in H1. apply Z.leb_le in H2, H3. cbn [fst snd] in *.
  assert (D : (0 <= dyb (m, e))%Z) by apply Z.le_max_l.
  apply at_dy; [exact H1 | exact H2 | lia |].
  rewrite Rabs_mult, <- abs_IZR, (Rabs_pos_eq (bpow radix2 e)) by apply bpow_ge_0.
  set (l := (Z.log2 (Z.abs m) + 1)%Z).
  assert (L : (0 <= l)%Z) by (pose proof (Z.log2_nonneg (Z.abs m)); lia).
  assert (B : IZR (Z.abs m) <= bpow radix2 l).
  { rewrite <- (IZR_Zpower radix2 l L). apply IZR_le. change (radix_val radix2) with 2%Z.
    destruct (Z.eq_dec (Z.abs m) 0) as [-> | N]; [apply Z.pow_nonneg; lia |].
    pose proof (Z.log2_spec (Z.abs m) ltac:(lia)) as [_ Q]. unfold l. rewrite <- Z.add_1_r in Q. lia. }
  apply Rle_trans with (bpow radix2 l * bpow radix2 e); [apply Rmult_le_compat_r; [apply bpow_ge_0 | exact B] |].
  rewrite <- bpow_plus. apply bpow_le. apply Z.le_max_r.
Qed.

Definition lmax (l : list (Z * Z)) : Z := fold_right (fun p a => Z.max (dyb p) a) 1%Z l.

Lemma at_nth (l : list (Z * Z)) (i : nat) : forallb okd l = true ->
  at_ (s_dy Is (nth i l (0, 0)%Z)) (s_dy Ms (nth i l (0, 0)%Z)) (lmax l).
Proof.
  revert i. induction l as [| p l IH]; intros i H.
  - assert (E : nth i (@nil (Z * Z)) (0, 0)%Z = (0, 0)%Z) by (destruct i; reflexivity). rewrite E.
    exact (at_dyc (0, 0)%Z eq_refl).
  - cbn [forallb] in H. apply andb_true_iff in H. destruct H as [H1 H2]. destruct i as [| i]; cbn [nth].
    + apply (at_up _ _ (dyb p)); [exact (at_dyc p H1) | apply Z.le_max_l].
    + apply (at_up _ _ (lmax l)); [exact (IH i H2) | apply Z.le_max_r].
Qed.

(* the place in a list is the same on both sides *)
Lemma idx_same (b : b64) (v : R) (e : Z) : at_ b v e -> s_idx Is b = s_idx Ms v.
Proof.
  intros (F & V & _). cbn [s_idx ieee_steps model_steps]. f_equal. apply eq_IZR.
  rewrite Btrunc_correct by exact prec64_lt_emax. rewrite V.
  unfold round, scaled_mantissa, cexp, FIX_exp, F2R. cbn [Fnum Fexp Z.opp bpow]. rewrite !Rmult_1_r. reflexivity.
Qed.

Lemma at_look (l : list (Z * Z)) (b : b64) (v : R) (e : Z) : at_ b v e -> forallb okd l = true ->
  at_ (s_dy Is (nth (s_idx Is b) l (0, 0)%Z)) (s_dy Ms (nth (s_idx Ms v) l (0, 0)%Z)) (lmax l).
Proof. intros H L. rewrite (idx_same b v e H). exact (at_nth l _ L). Qed.

(* ---- the operations, each with a bound that is computed ---- *)

Definition two (e f m : Z) : bool := (0 <=? e)%Z && (0 <=? f)%Z && (e <=? m)%Z && (f <=? m)%Z.
Lemma two_ok (e f m : Z) : two e f m = true -> (0 <= e <= m)%Z /\ (0 <= f <= m)%Z.
Proof. unfold two. rewrite !andb_true_iff, !Z.leb_le. lia. Qed.

Lemma w_add (a b : b64) (u v : R) (e f : Z) : at_ a u e -> at_ b v f -> two e f 900 = true ->
  at_ (o_add (s_ops Is) a b) (o_add (s_ops Ms) u v) (Z.max e f + 1).
Proof.
  intros A B H. apply two_ok in H.
  exact (at_add a b u v (Z.max e f) (at_up _ _ _ _ A (Z.le_max_l e f)) (at_up _ _ _ _ B (Z.le_max_r e f)) ltac:(lia)).
Qed.
Lemma w_sub (a b : b64) (u v : R) (e f : Z) : at_ a u e -> at_ b v f -> two e f 900 = true ->
  at_ (o_sub (s_ops Is) a b) (o_sub (s_ops Ms) u v) (Z.max e f + 1).
Proof.
  intros A B H. apply two_ok in H.
  exact (at_sub a b u v (Z.max e f) (at_up _ _ _ _ A (Z.le_max_l e f)) (at_up _ _ _ _ B (Z.le_max_r e f)) ltac:(lia)).
Qed.
Lemma w_mul (a b : b64) (u v : R) (e f : Z) : at_ a u e -> at_ b v f -> two e f 500 = true ->
  at_ (o_mul (s_ops Is) a b) (o_mul (s_ops Ms) u v) (e + f).
Proof. intros A B H. apply two_ok in H. destruct H as [H1 H2]. exact (at_mul a b u v e f A B H1 H2). Qed.
Lemma w_abs (a : b64) (u : R) (e : Z) : at_ a u e -> at_ (o_abs (s_ops Is) a) (o_abs (s_ops Ms) u) e.
Proof. exact (at_abs a u e). Qed.
Lemma w_neg (a : b64) (u : R) (e : Z) : at_ a u e -> at_ (s_neg Is a) (s_neg Ms u) e.
Proof.
  intros (F & V & B). cbn [s_neg ieee_steps model_steps]. repeat split.
  - rewrite is_finite_Bopp. exact F.
  - rewrite B2R_Bopp, V. reflexivity.
  - rewrite Rabs_Ropp. exact B.
Qed.
Lemma w_le (a b c d : b64) (u v w z : R) (e f g h : Z) : at_ a u e -> at_ b v f -> at_ c w g -> at_ d z h ->
  at_ (o_sel_le (s_ops Is) a b c d) (o_sel_le (s_ops Ms) u v w z) (Z.max g h).
Proof.
  intros A B C D.
  exact (at_sel_le a b u v (Z.max e f) (at_up _ _ _ _ A (Z.le_max_l e f)) (at_up _ _ _ _ B (Z.le_max_r e f)) c d w z _
           (at_up _ _ _ _ C (Z.le_max_l g h)) (at_up _ _ _ _ D (Z.le_max_r g h))).
Qed.
Lemma w_lt (a b c d : b64) (u v w z : R) (e f g h : Z) : at_ a u e -> at_ b v f -> at_ c w g -> at_ d z h ->
  at_ (o_sel_lt (s_ops Is) a b c d) (o_sel_lt (s_ops Ms) u v w z) (Z.max g h).
Proof.
  intros A B C D.
  exact (at_sel_lt a b u v (Z.max e f) (at_up _ _ _ _ A (Z.le_max_l e f)) (at_up _ _ _ _ B (Z.le_max_r e f)) c d w z _
           (at_up _ _ _ _ C (Z.le_max_l g h)) (at_up _ _ _ _ D (Z.le_max_r g h))).
Qed.
Lemma w_nar (a : b64) (u : R) (e : Z) : at_ a u e -> (e <=? 400)%Z = true ->
  at_ (G_narrow b64 (s_ops Is) a) (G_narrow R (s_ops Ms) u) (Z.max 30 e + 32).
Proof.
  intros A H. apply Z.leb_le in H.
  exact (at_narrow a u (Z.max 30 e) (at_up _ _ _ _ A (Z.le_max_r 30 e)) ltac:(lia)).
Qed.

(* v + 3 2^51 - 3 2^51, the nearest whole number: no larger than v's bound *)
Lemma w_whole (a : b64) (u : R) (e : Z) : at_ a u e -> two e e 50 = true ->
  at_ (o_sub (s_ops Is) (o_add (s_ops Is) a (s_dy Is (3, 51)%Z)) (s_dy Is (3, 51)%Z))
      (o_sub (s_ops Ms) (o_add (s_ops Ms) u (s_dy Ms (3, 51)%Z)) (s_dy Ms (3, 51)%Z)) e.
Proof.
  intros A H. apply two_ok in H. destruct H as [H _]. pose proof (at_dyc (3, 51)%Z eq_refl) as K.
  pose proof (w_add _ _ _ _ _ _ A K) as S. pose proof (w_sub _ _ _ _ _ _ (S ltac:(unfold two; cbv [dyb fst snd];
    rewrite !andb_true_iff, !Z.leb_le; cbn; lia)) K) as D.
  assert (D' := D ltac:(unfold two; cbv [dyb fst snd]; rewrite !andb_true_iff, !Z.leb_le; cbn; lia)). clear D S.
  apply (at_tight _ _ _ e D'). destruct A as (_ & _ & B). apply Rabs_le_inv in B.
  change (Rabs (RN64 (RN64 (u + F2R (Float radix2 3 51)) - F2R (Float radix2 3 51))) <= bpow radix2 e).
  assert (G : forall s : Z, (Z.abs s <= 1)%Z -> format64 (F2R (Float radix2 3 51) + IZR s * bpow radix2 e)).
  { intros s Hs. apply generic_format_FLT. exists (Float radix2 (3 * 2 ^ (51 - e) + s) e).
    - unfold F2R. cbn [Fnum Fexp]. rewrite plus_IZR, mult_IZR. change 2%Z with (radix_val radix2) at 1.
      rewrite IZR_Zpower by lia. rewrite Rmult_plus_distr_r, Rmult_assoc, <- bpow_plus.
      replace (51 - e + e)%Z with 51%Z by lia. reflexivity.
    - cbn [Fnum]. assert (P : (2 ^ (51 - e) <= 2 ^ 51)%Z) by (apply Z.pow_le_mono_r; lia).
      assert (P0 : (0 < 2 ^ (51 - e))%Z) by (apply Z.pow_pos_nonneg; lia).
      change (radix2 ^ 53)%Z with (4 * 2 ^ 51)%Z. lia.
    - cbn [Fexp]. lia. }
  apply rn64_abs_le; [lia |]. apply Rabs_le. split.
  - assert (Q : F2R (Float radix2 3 51) + IZR (-1) * bpow radix2 e <= RN64 (u + F2R (Float radix2 3 51)))
      by (apply round_ge_generic; [typeclasses eauto | typeclasses eauto | apply G; lia | lra]). lra.
  - assert (Q : RN64 (u + F2R (Float radix2 3 51)) <= F2R (Float radix2 3 51) + IZR 1 * bpow radix2 e)
      by (apply round_le_generic; [typeclasses eauto | typeclasses eauto | apply G; lia | lra]). lra.
Qed.

(* c0 + r (c1 + r (...)) *)
Definition hbd (l : list (Z * Z)) (e : Z) : Z :=
  list_rect (fun _ : list (Z * Z) => Z) 1%Z
    (fun (c : Z * Z) (t : list (Z * Z)) (h : Z) =>
       match t with [] => dyb c | _ :: _ => (Z.max (dyb c) (e + h) + 1)%Z end) l.
Definition hok (l : list (Z * Z)) (e : Z) : bool :=
  list_rect (fun _ : list (Z * Z) => bool) true
    (fun (c : Z * Z) (t : list (Z * Z)) (h : bool) =>
       match t with
       | [] => okd c
       | _ :: _ => okd c && h && two e (hbd t e) 500 && two (dyb c) (e + hbd t e) 900
       end) l.
Lemma w_horner (l : list (Z * Z)) (r : b64) (v : R) (e : Z) : at_ r v e -> hok l e = true ->
  at_ (horner Is l r) (horner Ms l v) (hbd l e).
Proof.
  intros A. induction l as [| c t IH]; intros H; [exact (at_dyc (0, 0)%Z eq_refl) |].
  destruct t as [| d t]; [exact (at_dyc c H) |].
  change (okd c && hok (d :: t) e && two e (hbd (d :: t) e) 500 && two (dyb c) (e + hbd (d :: t) e) 900 = true) in H.
  rewrite !andb_true_iff in H. destruct H as [[[H1 H2] H3] H4].
  exact (w_add _ _ _ _ _ _ (at_dyc c H1) (w_mul _ _ _ _ _ _ A (IH H2) H3) H4).
Qed.

(* ---- walking a graph ---- *)

Ltac sid := vm_compute; reflexivity.
Ltac walk := cbv beta; lazymatch goal with
  | H : at_ ?b _ _ |- at_ ?b _ _ => exact H
  | |- at_ (o_sub _ (o_add _ _ (s_dy _ (3, 51)%Z)) (s_dy _ (3, 51)%Z)) _ _ => eapply w_whole; [walk | sid]
  | |- at_ (o_add _ _ _) _ _ => eapply w_add; [walk | walk | sid]
  | |- at_ (o_sub _ _ _) _ _ => eapply w_sub; [walk | walk | sid]
  | |- at_ (o_mul _ _ _) _ _ => eapply w_mul; [walk | walk | sid]
  | |- at_ (o_abs _ _) _ _ => eapply w_abs; walk
  | |- at_ (s_neg _ _) _ _ => eapply w_neg; walk
  | |- at_ (o_sel_le _ _ _ _ _) _ _ => eapply w_le; walk
  | |- at_ (o_sel_lt _ _ _ _ _) _ _ => eapply w_lt; walk
  | |- at_ (G_narrow _ _ _) _ _ => eapply w_nar; [walk | sid]
  | |- at_ (horner _ _ _) _ _ => eapply w_horner; [walk | sid]
  | |- at_ (s_dy _ (nth (s_idx _ _) _ _)) _ _ => eapply at_look; [walk | sid]
  | |- at_ (s_dy _ (nth _ _ _)) _ _ => eapply at_nth; sid
  | |- at_ (s_dy _ _) _ _ => eapply at_dyc; sid
  end.
Ltac walked := eapply at_up; [walk | vm_compute; discriminate].

(* the last step of log32c, sin32c and cos32c *)
Lemma w_narrow2 (a b : b64) (u v : R) : at_ a u 200 -> at_ b v 200 -> at_ (narrow2 Is a b) (narrow2 Ms u v) 300.
Proof. intros A B. unfold narrow2. cbv zeta. walked. Qed.
