(* Link.v: exp32d, log32c, sin32c and cos32c, computed with the operations of IEEE 754, give a finite number, and its
   value is their formula's on real numbers. Each expression is walked by Walk.v. Three bounds do not come from the
   walk but from the earlier files: exp32d's whole number (n_ok, at_ok), which gives its power of two; log32c's search
   for the power of two (find_walk, find_ok); and that the scaled number is below 2 (m_ok). *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement Ops.
From MKF.raise32 Require Import Steps ExpGoals Round64 ExpReduce ExpProof LogGoals LogParts LogProof SinGoals SinProof
  CosGoals CosProof.
From MKF.hypot32c Require Import IEEE.
From MKF.raise32 Require Import Walk.
Import ListNotations.
Open Scope R_scope.

(* a finite number in, a finite number out, and its value is the formula's *)
Definition carried (dom : R -> Prop) (G : b64 -> b64) (g : R -> R) : Prop :=
  forall b : b64, is_finite b = true -> dom (B2R b) -> is_finite (G b) = true /\ B2R (G b) = g (B2R b).

(* the sine's range with the part on which it answers x itself, and the cosine's *)
Definition sin_all (x : R) : Prop := format32 x /\ Rabs x <= 13176795 * bpow radix2 (-23).

Definition EXP32D_LINK : Prop := carried ex_dom (G_exp32d ieee_steps) g_exp32d.
Definition LOG32C_LINK : Prop := carried pos32 (G_log32c ieee_steps) g_log32c.
Definition SIN32C_LINK : Prop := carried sin_all (G_sin32c ieee_steps) g_sin32c.
Definition COS32C_LINK : Prop := carried cos_range (G_cos32c ieee_steps) g_cos32c.

(* ---- exp32d ---- *)

Theorem EXP32D_LINK_proved : EXP32D_LINK.
Proof.
  intros b F D. set (x := B2R b) in *. destruct (n_ok x D) as (N & EN & HN & _).
  pose proof (at_ok x N EN HN) as EA.
  assert (X : at_ b x 7).
  { destruct D as [_ [D1 D2]]. unfold ex_low in D1. unfold ex_top in D2.
    change (bpow radix2 (-17)) with (/ IZR 131072) in D1, D2.
    split; [exact F | split; [reflexivity |]]. change (bpow radix2 7) with (IZR 128). apply Rabs_le. lra. }
  assert (A : at_ (ex_n Is b) (ex_n Ms x) 13) by (unfold ex_n; walked).
  assert (I : ex_at Is b = ex_at Ms x) by (unfold ex_at; eapply idx_same; walk).
  assert (Q : at_ (ex_r Is b) (ex_r Ms x) 20) by (unfold ex_r; cbv zeta; walked).
  assert (M : at_ (ex_m Is b) (ex_m Ms x) 200) by (unfold ex_m; cbv zeta; rewrite I; walked).
  assert (C : at_ (ex_core Is b) (ex_core Ms x) 328).
  { unfold ex_core. rewrite I. eapply w_mul with (e := 200%Z) (f := 128%Z); [exact M | | reflexivity].
    assert (T : (0 <= Z.of_nat (Nat.div (ex_at Ms x) 32) <= 279)%Z).
    { rewrite EA, Nat2Z.inj_div, Z2Nat.id by lia. split; [apply Z.div_pos; lia |].
      apply Z.lt_succ_r. apply Z.div_lt_upper_bound; lia. }
    apply at_dy; [lia | lia | lia |]. rewrite Rmult_1_l, Rabs_pos_eq by apply bpow_ge_0. apply bpow_le. lia. }
  assert (G : at_ (G_exp32d Is b) (G_exp32d Ms x) 400) by (unfold G_exp32d; walked).
  destruct G as (G1 & G2 & _). exact (conj G1 G2).
Qed.

(* ---- log32c: the search ---- *)

Definition stp {T : Type} (s : STEPS T) (x : T) (n : T) (d : Z) : T :=
  let n' := o_add (s_ops s) n (s_dy s (d, 0%Z)) in
  o_sel_le (s_ops s) (s_dy s (181, Z.of_nat (s_idx s n') - 157)%Z) x n' n.
Lemma find_is {T : Type} (s : STEPS T) (x : T) :
  lg_find s x = fold_left (stp s x) [256; 128; 64; 32; 16; 8; 4; 2; 1]%Z (s_dy s (0, 0)%Z).
Proof. reflexivity. Qed.

Definition halves (d : Z) (l : list Z) : Prop :=
  list_rect (fun _ : list Z => Z -> Prop) (fun _ : Z => True)
    (fun (c : Z) (_ : list Z) (h : Z -> Prop) (d : Z) => (0 < c)%Z /\ (2 * c = d)%Z /\ h c) l d.

Lemma find_walk (b : b64) (x : R) : at_ b x 128 -> forall (l : list Z) (d n : Z) (nb : b64), halves d l ->
  (0 <= n)%Z -> (n + d <= 512)%Z -> at_ nb (IZR n) 9 -> at_ (fold_left (stp Is b) l nb) (fold_left (stp Ms x) l (IZR
    n)) 9.
Proof.
  intros X l. induction l as [| c t IH]; intros d n nb H H0 H1 A; [exact A |].
  destruct H as (C0 & C1 & H). cbn [fold_left].
  assert (V : o_add (s_ops Ms) (IZR n) (s_dy Ms (c, 0%Z)) = IZR (n + c)).
  { change (RN64 (IZR n + IZR c * bpow radix2 0) = IZR (n + c)). change (bpow radix2 0) with 1.
    rewrite Rmult_1_r, <- plus_IZR. apply same. apply whole_fmt. lia. }
  assert (K : at_ (s_dy Is (c, 0%Z)) (s_dy Ms (c, 0%Z)) 9).
  { apply at_dy; [lia | lia | lia |]. change (bpow radix2 0) with 1. rewrite Rmult_1_r, <- abs_IZR.
    change (bpow radix2 9) with (IZR 512). apply IZR_le. lia. }
  pose proof (w_add _ _ _ _ _ _ A K eq_refl) as S. rewrite V in S.
  assert (S' : at_ (o_add (s_ops Is) nb (s_dy Is (c, 0%Z))) (IZR (n + c)) 9).
  { apply (at_tight _ _ _ _ S). rewrite <- abs_IZR. change (bpow radix2 9) with (IZR 512). apply IZR_le. lia. }
  assert (J : Z.of_nat (s_idx Ms (IZR (n + c))) = (n + c)%Z)
    by (cbn [s_idx model_steps]; rewrite Ztrunc_IZR; apply Z2Nat.id; lia).
  assert (E : stp Ms x (IZR n) c = IZR n \/ stp Ms x (IZR n) c = IZR (n + c)).
  { unfold stp. cbv zeta. rewrite V. cbv [o_sel_le s_ops model_steps model_ops]. destruct (Rle_dec _ x); auto. }
  assert (W : at_ (stp Is b nb c) (stp Ms x (IZR n) c) 9).
  { unfold stp. cbv zeta. rewrite V, (idx_same _ _ _ S'), J.
    exact (w_le _ _ _ _ _ _ _ _ 363 128 9 9
      (at_dy 181 (n + c - 157) 363 ltac:(lia) ltac:(lia) ltac:(lia)
         ltac:(rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 _)) by apply bpow_ge_0;
               apply Rle_trans with (bpow radix2 8 * bpow radix2 (n + c - 157));
               [apply Rmult_le_compat_r; [apply bpow_ge_0 | rewrite Rabs_pos_eq by lra; change (bpow radix2 8) with
                 (IZR 256); lra]
               | rewrite <- bpow_plus; apply bpow_le; lia])) X S' A). }
  destruct E as [E | E]; rewrite E in W |- *; apply (IH c _ _ H); try exact W; lia.
Qed.

Theorem LOG32C_LINK_proved : LOG32C_LINK.
Proof.
  intros b F D. set (x := B2R b) in *.
  assert (X : at_ b x 128).
  { destruct D as [_ [D1 D2]]. split; [exact F | split; [reflexivity |]]. rewrite Rabs_pos_eq by lra. lra. }
  destruct (find_ok x D) as (n & En & Hn & Tn). destruct (m_ok x n D Hn Tn) as (Em & Rm & _).
  assert (A : at_ (lg_find Is b) (lg_find Ms x) 9).
  { rewrite !find_is. pose proof (at_dyc (0, 0)%Z eq_refl) as Z0. change (s_dy Ms (0, 0)%Z) with (0 * 1) in *.
    rewrite Rmult_0_l in *. apply (find_walk b x X _ 512 0); [cbv [halves list_rect]; lia | lia | lia |].
    apply (at_up _ _ (dyb (0, 0)%Z)); [exact Z0 | vm_compute; discriminate]. }
  assert (I : s_idx Is (lg_find Is b) = s_idx Ms (lg_find Ms x)) by (exact (idx_same _ _ _ A)).
  assert (J : Z.of_nat (s_idx Ms (lg_find Ms x)) = n)
    by (rewrite En; cbn [s_idx model_steps]; rewrite Ztrunc_IZR; apply Z2Nat.id; lia).
  assert (M : at_ (o_mul (s_ops Is) b (s_dy Is (1, 149 - Z.of_nat (s_idx Is (lg_find Is b)))%Z))
                  (o_mul (s_ops Ms) x (s_dy Ms (1, 149 - Z.of_nat (s_idx Ms (lg_find Ms x)))%Z)) 1).
  { rewrite I, J. apply (at_tight _ _ (128 + 149)).
    - apply w_mul; [exact X | | reflexivity]. apply at_dy; [lia | lia | lia |].
      rewrite Rmult_1_l, Rabs_pos_eq by apply bpow_ge_0. apply bpow_le. lia.
    - change (Rabs (RN64 (x * (IZR 1 * bpow radix2 (149 - n)))) <= 2). rewrite Em. rewrite Rabs_pos_eq by lra. lra. }
  assert (P : at_ (fst (lg_parts Is b)) (fst (lg_parts Ms x)) 200 /\ at_ (snd (lg_parts Is b)) (snd (lg_parts Ms x))
    200)
    by (unfold lg_parts; cbv zeta; unfold Steps.look, Steps.whole; cbn [fst snd]; split; walked).
  assert (G : at_ (G_log32c Is b) (G_log32c Ms x) 300).
  { unfold G_log32c. destruct (lg_parts Is b) as [p q]. destruct (lg_parts Ms x) as [u v]. exact (w_narrow2 _ _ _ _
    (proj1 P) (proj2 P)). }
  destruct G as (G1 & G2 & _). exact (conj G1 G2).
Qed.

(* ---- sin32c and cos32c ---- *)

Definition at2 (p : b64 * b64) (q : R * R) (e : Z) : Prop := at_ (fst p) (fst q) e /\ at_ (snd p) (snd q) e.

Lemma core_at (h l : b64) (u v : R) : at_ h u 3 -> at_ l v 1 -> at2 (sc_core Is h l) (sc_core Ms u v) 200.
Proof. intros H L. unfold sc_core. cbv zeta. unfold Steps.look, Steps.whole. split; cbn [fst snd]; walked. Qed.
Lemma turn_at (p : b64 * b64) (q : R * R) (e : Z) : at2 p q e -> at2 (turn Is p) (turn Ms q) e.
Proof. destruct p, q. intros [A B]. split; [exact (w_neg _ _ _ A) | exact (w_neg _ _ _ B)]. Qed.
Lemma le2_at (a b : b64) (u v : R) (e f : Z) (p r : b64 * b64) (q s : R * R) (g : Z) : at_ a u e -> at_ b v f ->
  at2 p q g -> at2 r s g -> at2 (sel_le2 Is a b p r) (sel_le2 Ms u v q s) g.
Proof.
  destruct p, q, r, s. intros A B [C1 C2] [D1 D2].
  split; [apply (at_up _ _ (Z.max g g)); [exact (w_le _ _ _ _ _ _ _ _ _ _ _ _ A B C1 D1) | lia]
         | apply (at_up _ _ (Z.max g g)); [exact (w_le _ _ _ _ _ _ _ _ _ _ _ _ A B C2 D2) | lia]].
Qed.
Lemma lt2_at (a b : b64) (u v : R) (e f : Z) (p r : b64 * b64) (q s : R * R) (g : Z) : at_ a u e -> at_ b v f ->
  at2 p q g -> at2 r s g -> at2 (sel_lt2 Is a b p r) (sel_lt2 Ms u v q s) g.
Proof.
  destruct p, q, r, s. intros A B [C1 C2] [D1 D2].
  split; [apply (at_up _ _ (Z.max g g)); [exact (w_lt _ _ _ _ _ _ _ _ _ _ _ _ A B C1 D1) | lia]
         | apply (at_up _ _ (Z.max g g)); [exact (w_lt _ _ _ _ _ _ _ _ _ _ _ _ A B C2 D2) | lia]].
Qed.
Lemma last_at (p : b64 * b64) (q : R * R) : at2 p q 200 ->
  at_ (let (a, b) := p in narrow2 Is a b) (let (a, b) := q in narrow2 Ms a b) 300.
Proof. destruct p, q. intros [A B]. exact (w_narrow2 _ _ _ _ A B). Qed.

Lemma input_at (b : b64) (m e : Z) (E : Z) : is_finite b = true -> Rabs (B2R b) <= IZR m * bpow radix2 e ->
  IZR m * bpow radix2 e <= bpow radix2 E -> at_ b (B2R b) E.
Proof. intros F H K. exact (conj F (conj eq_refl (Rle_trans _ _ _ H K))). Qed.

Theorem SIN32C_LINK_proved : SIN32C_LINK.
Proof.
  intros b F [_ D]. pose proof (input_at b _ _ 1 F D ltac:(cbn; lra)) as X. set (x := B2R b) in *.
  assert (P : at2 (sin_parts Is b) (sin_parts Ms x) 200).
  { unfold sin_parts. cbv zeta.
    assert (C : at2 (sc_core Is (o_abs (s_ops Is) b) (s_dy Is (0, 0)%Z)) (sc_core Ms (o_abs (s_ops Ms) x) (s_dy Ms (0,
      0)%Z)) 200)
      by (apply core_at; walked).
    eapply lt2_at; [exact X | exact (at_dyc (0, 0)%Z eq_refl) | exact (turn_at _ _ _ C) | exact C]. }
  pose proof (last_at _ _ P) as L.
  assert (G : at_ (G_sin32c Is b) (G_sin32c Ms x) 300).
  { unfold G_sin32c. destruct (sin_parts Is b) as [p q]. destruct (sin_parts Ms x) as [u v]. cbn iota beta in L |- *.
    eapply at_up; [eapply w_le; [walk | walk | exact X | exact L] | vm_compute; discriminate]. }
  destruct G as (G1 & G2 & _). exact (conj G1 G2).
Qed.

Theorem COS32C_LINK_proved : COS32C_LINK.
Proof.
  intros b F [_ D]. pose proof (input_at b _ _ 2 F D ltac:(cbn; lra)) as X. set (x := B2R b) in *.
  assert (P : at2 (cos_parts Is b) (cos_parts Ms x) 200).
  { unfold cos_parts. cbv zeta.
    assert (H : at_ (o_sub (s_ops Is) (s_dy Is (105414357, -26)%Z) (o_abs (s_ops Is) b))
                    (o_sub (s_ops Ms) (s_dy Ms (105414357, -26)%Z) (o_abs (s_ops Ms) x)) 3) by walked.
    eapply le2_at; [walk | walk | split; cbn [fst snd]; walked |].
    eapply lt2_at; [exact H | walk | apply turn_at | ]; apply core_at; walked. }
  pose proof (last_at _ _ P) as L.
  assert (G : at_ (G_cos32c Is b) (G_cos32c Ms x) 300).
  { unfold G_cos32c. destruct (cos_parts Is b) as [p q]. destruct (cos_parts Ms x) as [u v]. exact L. }
  destruct G as (G1 & G2 & _). exact (conj G1 G2).
Qed.
