(* Same.v: exp32d, log32c, sin32c and cos32c over steps on whole numbers give the pattern of what they give over the
   standard's steps, on the ranges of raise32. The walk is that of raise32's Link.v with the patterns beside it. About
   the models of the steps and not about a C text. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement Ops.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Proof.
From MKF.hypot32c Require Import IEEE.
From MKF.raise32 Require Import Steps ExpGoals Round64 ExpReduce ExpProof LogGoals LogParts LogProof SinGoals CosGoals.
From MKF.raise32 Require Import Walk Link.
From MKF.every32 Require Import EV_Model Trunc Three.
Import ListNotations.
Open Scope R_scope.

Definition same_on (dom : R -> Prop) (G : forall T : Type, STEPS T -> T -> T) : Prop :=
  forall (p : Z) (f : b64), stands p f -> is_finite f = true -> dom (B2R f) ->
  stands (G Z whole_steps p) (G b64 ieee_steps f).

(* ---- exp32d ---- *)

Theorem same_exp32d : same_on ex_dom (@G_exp32d).
Proof.
  intros p f P F D. set (x := B2R f) in *. destruct (n_ok x D) as (N & EN & HN & _). pose proof (at_ok x N EN HN) as EA.
  assert (X : tri p f x 7).
  { split; [exact P |]. destruct D as [_ [D1 D2]]. unfold ex_low in D1. unfold ex_top in D2.
    change (bpow radix2 (-17)) with (/ IZR 131072) in D1, D2.
    split; [exact F | split; [reflexivity |]]. change (bpow radix2 7) with (IZR 128). apply Rabs_le. lra. }
  assert (I : ex_at Is f = ex_at Ms x) by (unfold ex_at, ex_n; pose proof (proj2 X) as X'; eapply idx_same; walk).
  assert (J : ex_at Ws p = ex_at Ms x) by (unfold ex_at, ex_n; eapply t_idx2; [tw | sid]).
  assert (Q : tri (ex_r Ws p) (ex_r Is f) (ex_r Ms x) 20) by (unfold ex_r, ex_n; cbv zeta; tws).
  assert (M : tri (ex_m Ws p) (ex_m Is f) (ex_m Ms x) 200) by (unfold ex_m; cbv zeta; rewrite I, J; tws).
  assert (C : tri (ex_core Ws p) (ex_core Is f) (ex_core Ms x) 328).
  { unfold ex_core. rewrite I, J. eapply t_mul with (e := 200%Z) (f := 128%Z); [exact M | | reflexivity].
    assert (T : (0 <= Z.of_nat (Nat.div (ex_at Ms x) 32) <= 279)%Z).
    { rewrite EA, Nat2Z.inj_div, Z2Nat.id by lia. split; [apply Z.div_pos; lia |].
      apply Z.lt_succ_r. apply Z.div_lt_upper_bound; lia. }
    apply t_dy. apply at_dy; [lia | lia | lia |]. rewrite Rmult_1_l, Rabs_pos_eq by apply bpow_ge_0. apply bpow_le.
      lia. }
  assert (G : tri (G_exp32d Ws p) (G_exp32d Is f) (G_exp32d Ms x) 400) by (unfold G_exp32d; tws).
  exact (proj1 G).
Qed.

(* ---- log32c ---- *)

(* one step of the search, said for any steps: with the whole-number steps in place Coq would compute them to compare *)
Lemma stp_is {T : Type} (s : STEPS T) (x n : T) (d : Z) : stp s x n d =
  o_sel_le (s_ops s) (s_dy s (181, Z.of_nat (s_idx s (o_add (s_ops s) n (s_dy s (d, 0)))) - 157)%Z) x
    (o_add (s_ops s) n (s_dy s (d, 0%Z))) n.
Proof. reflexivity. Qed.

Lemma fold_cons {A B : Type} (f : A -> B -> A) (c : B) (l : list B) (a : A) : fold_left f (c :: l) a = fold_left f l (f
  a c).
Proof. reflexivity. Qed.

Lemma find_same (p : Z) (b : b64) (x : R) : tri p b x 128 -> forall (l : list Z) (d n : Z) (np : Z) (nb : b64), halves
  d l ->
  (0 <= n)%Z -> (n + d <= 512)%Z -> tri np nb (IZR n) 9 ->
  tri (fold_left (stp Ws p) l np) (fold_left (stp Is b) l nb) (fold_left (stp Ms x) l (IZR n)) 9.
Proof.
  intros X l. induction l as [| c t IH]; intros d n np nb H H0 H1 A; [exact A |].
  destruct H as (C0 & C1 & H). rewrite !fold_cons.
  assert (V : o_add (s_ops Ms) (IZR n) (s_dy Ms (c, 0%Z)) = IZR (n + c)).
  { change (RN64 (IZR n + IZR c * bpow radix2 0) = IZR (n + c)). change (bpow radix2 0) with 1.
    rewrite Rmult_1_r, <- plus_IZR. apply same. apply whole_fmt. lia. }
  assert (K : tri (s_dy Ws (c, 0%Z)) (s_dy Is (c, 0%Z)) (s_dy Ms (c, 0%Z)) 9).
  { apply t_dy. apply at_dy; [lia | lia | lia |]. change (bpow radix2 0) with 1. rewrite Rmult_1_r, <- abs_IZR.
    change (bpow radix2 9) with (IZR 512). apply IZR_le. lia. }
  pose proof (t_add _ _ _ _ _ _ _ _ A K eq_refl) as S. rewrite V in S.
  assert (S' : tri (o_add (s_ops Ws) np (s_dy Ws (c, 0%Z))) (o_add (s_ops Is) nb (s_dy Is (c, 0%Z))) (IZR (n + c)) 9).
  { apply (t_tight _ _ _ _ _ S). rewrite <- abs_IZR. change (bpow radix2 9) with (IZR 512). apply IZR_le. lia. }
  assert (J : Z.of_nat (s_idx Ms (IZR (n + c))) = (n + c)%Z)
    by (cbn [s_idx model_steps]; rewrite Ztrunc_IZR; apply Z2Nat.id; lia).
  assert (E : stp Ms x (IZR n) c = IZR n \/ stp Ms x (IZR n) c = IZR (n + c)).
  { rewrite stp_is, V. cbv [o_sel_le s_ops model_steps model_ops]. destruct (Rle_dec _ x); auto. }
  assert (T : tri (s_dy Ws (181, n + c - 157)%Z) (s_dy Is (181, n + c - 157)%Z) (s_dy Ms (181, n + c - 157)%Z) 363).
  { apply t_dy. apply at_dy; [lia | lia | lia |]. rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 _)) by apply bpow_ge_0.
    apply Rle_trans with (bpow radix2 8 * bpow radix2 (n + c - 157)).
    - apply Rmult_le_compat_r; [apply bpow_ge_0 | rewrite Rabs_pos_eq by lra; change (bpow radix2 8) with (IZR 256);
      lra].
    - rewrite <- bpow_plus. apply bpow_le. lia. }
  assert (W : tri (stp Ws p np c) (stp Is b nb c) (stp Ms x (IZR n) c) 9).
  { rewrite !stp_is, V, (idx_same _ _ _ (proj2 S')), (t_idx2 _ _ _ _ S' eq_refl), J.
    exact (t_le _ _ _ _ _ _ _ _ _ _ _ _ 363 128 9 9 T X S' A). }
  destruct E as [E | E]; rewrite E in W |- *; apply (IH c _ _ _ H); try exact W; lia.
Qed.

Theorem same_log32c : same_on pos32 (@G_log32c).
Proof.
  intros p f P F D. set (x := B2R f) in *.
  assert (X : tri p f x 128).
  { split; [exact P |]. destruct D as [_ [D1 D2]]. split; [exact F | split; [reflexivity |]].
    rewrite Rabs_pos_eq by lra. lra. }
  destruct (find_ok x D) as (n & En & Hn & Tn). destruct (LogParts.m_ok x n D Hn Tn) as (Em & Rm & _).
  assert (A : tri (lg_find Ws p) (lg_find Is f) (lg_find Ms x) 9).
  { rewrite !find_is. pose proof (t_dyc (0, 0)%Z eq_refl) as Z0. change (s_dy Ms (0, 0)%Z) with (0 * 1) in *.
    rewrite Rmult_0_l in *. apply (find_same p f x X _ 512 0); [cbv [halves list_rect]; lia | lia | lia |].
    apply (t_up _ _ _ (dyb (0, 0)%Z)); [exact Z0 | vm_compute; discriminate]. }
  pose proof (idx_same _ _ _ (proj2 A)) as I. pose proof (t_idx2 _ _ _ _ A eq_refl) as I'.
  assert (J : Z.of_nat (s_idx Ms (lg_find Ms x)) = n)
    by (rewrite En; cbn [s_idx model_steps]; rewrite Ztrunc_IZR; apply Z2Nat.id; lia).
  assert (M : tri (o_mul (s_ops Ws) p (s_dy Ws (1, 149 - Z.of_nat (s_idx Ws (lg_find Ws p)))%Z))
                  (o_mul (s_ops Is) f (s_dy Is (1, 149 - Z.of_nat (s_idx Is (lg_find Is f)))%Z))
                  (o_mul (s_ops Ms) x (s_dy Ms (1, 149 - Z.of_nat (s_idx Ms (lg_find Ms x)))%Z)) 1).
  { rewrite I, I', J. apply (t_tight _ _ _ (128 + 149)).
    - apply t_mul; [exact X | | reflexivity]. apply t_dy. apply at_dy; [lia | lia | lia |].
      rewrite Rmult_1_l, Rabs_pos_eq by apply bpow_ge_0. apply bpow_le. lia.
    - change (Rabs (RN64 (x * (IZR 1 * bpow radix2 (149 - n)))) <= 2). rewrite Em. rewrite Rabs_pos_eq by lra. lra. }
  assert (P2 : tri (fst (lg_parts Ws p)) (fst (lg_parts Is f)) (fst (lg_parts Ms x)) 200 /\
               tri (snd (lg_parts Ws p)) (snd (lg_parts Is f)) (snd (lg_parts Ms x)) 200)
    by (unfold lg_parts; cbv zeta; unfold Steps.look, Steps.whole; cbn [fst snd]; split; tws).
  unfold G_log32c. destruct (lg_parts Ws p) as [p1 q1]. destruct (lg_parts Is f) as [b1 c1].
    destruct (lg_parts Ms x) as [u v].
  exact (proj1 (t_narrow2 _ _ _ _ _ _ (proj1 P2) (proj2 P2))).
Qed.

(* ---- sin32c and cos32c ---- *)

Definition tri2 (r : Z * Z) (p : b64 * b64) (q : R * R) (e : Z) : Prop :=
  tri (fst r) (fst p) (fst q) e /\ tri (snd r) (snd p) (snd q) e.

Lemma core_tri (i j : Z) (h l : b64) (u v : R) : tri i h u 3 -> tri j l v 1 ->
  tri2 (sc_core Ws i j) (sc_core Is h l) (sc_core Ms u v) 200.
Proof. intros H L. unfold sc_core. cbv zeta. unfold Steps.look, Steps.whole. split; cbn [fst snd]; tws. Qed.
Lemma turn_tri (r : Z * Z) (p : b64 * b64) (q : R * R) (e : Z) : tri2 r p q e ->
  tri2 (turn Ws r) (turn Is p) (turn Ms q) e.
Proof. destruct r, p, q. intros [A B]. exact (conj (t_neg _ _ _ _ A) (t_neg _ _ _ _ B)). Qed.
Lemma le2_tri (i j : Z) (a b : b64) (u v : R) (e f : Z) (k m : Z * Z) (p r : b64 * b64) (q s : R * R) (g : Z) :
  tri i a u e -> tri j b v f -> tri2 k p q g -> tri2 m r s g ->
  tri2 (sel_le2 Ws i j k m) (sel_le2 Is a b p r) (sel_le2 Ms u v q s) g.
Proof.
  destruct k, m, p, q, r, s. intros A B [C1 C2] [D1 D2].
  split; [apply (t_up _ _ _ (Z.max g g)); [exact (t_le _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ A B C1 D1) | lia]
         | apply (t_up _ _ _ (Z.max g g)); [exact (t_le _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ A B C2 D2) | lia]].
Qed.
Lemma lt2_tri (i j : Z) (a b : b64) (u v : R) (e f : Z) (k m : Z * Z) (p r : b64 * b64) (q s : R * R) (g : Z) :
  tri i a u e -> tri j b v f -> tri2 k p q g -> tri2 m r s g ->
  tri2 (sel_lt2 Ws i j k m) (sel_lt2 Is a b p r) (sel_lt2 Ms u v q s) g.
Proof.
  destruct k, m, p, q, r, s. intros A B [C1 C2] [D1 D2].
  split; [apply (t_up _ _ _ (Z.max g g)); [exact (t_lt _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ A B C1 D1) | lia]
         | apply (t_up _ _ _ (Z.max g g)); [exact (t_lt _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ A B C2 D2) | lia]].
Qed.
Lemma last_tri (r : Z * Z) (p : b64 * b64) (q : R * R) : tri2 r p q 200 ->
  tri (let (a, b) := r in narrow2 Ws a b) (let (a, b) := p in narrow2 Is a b) (let (a, b) := q in narrow2 Ms a b) 300.
Proof. destruct r, p, q. intros [A B]. exact (t_narrow2 _ _ _ _ _ _ A B). Qed.

Theorem same_sin32c : same_on sin_all (@G_sin32c).
Proof.
  intros p f P F [_ D].
  assert (X : tri p f (B2R f) 1) by (exact (conj P (input_at f _ _ 1 F D ltac:(cbn; lra)))). set (x := B2R f) in *.
  assert (Q : tri2 (sin_parts Ws p) (sin_parts Is f) (sin_parts Ms x) 200).
  { unfold sin_parts. cbv zeta.
    assert (C : tri2 (sc_core Ws (o_abs (s_ops Ws) p) (s_dy Ws (0, 0)%Z)) (sc_core Is (o_abs (s_ops Is) f) (s_dy Is (0,
      0)%Z))
                  (sc_core Ms (o_abs (s_ops Ms) x) (s_dy Ms (0, 0)%Z)) 200) by (apply core_tri; tws).
    eapply lt2_tri; [exact X | exact (t_dyc (0, 0)%Z eq_refl) | exact (turn_tri _ _ _ _ C) | exact C]. }
  pose proof (last_tri _ _ _ Q) as L. unfold G_sin32c.
  destruct (sin_parts Ws p) as [p1 q1]. destruct (sin_parts Is f) as [b1 c1]. destruct (sin_parts Ms x) as [u v].
  cbn iota beta in L |- *. refine (proj1 (t_le _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ X L)).
  - exact (t_abs _ _ _ _ X).
  - exact (t_dyc (1, -12)%Z eq_refl).
Qed.

Theorem same_cos32c : same_on cos_range (@G_cos32c).
Proof.
  intros p f P F [_ D].
  assert (X : tri p f (B2R f) 2) by (exact (conj P (input_at f _ _ 2 F D ltac:(cbn; lra)))). set (x := B2R f) in *.
  assert (Q : tri2 (cos_parts Ws p) (cos_parts Is f) (cos_parts Ms x) 200).
  { unfold cos_parts. cbv zeta.
    assert (H : tri (o_sub (s_ops Ws) (s_dy Ws (105414357, -26)%Z) (o_abs (s_ops Ws) p))
                    (o_sub (s_ops Is) (s_dy Is (105414357, -26)%Z) (o_abs (s_ops Is) f))
                    (o_sub (s_ops Ms) (s_dy Ms (105414357, -26)%Z) (o_abs (s_ops Ms) x)) 3) by tws.
    eapply le2_tri; [tw | tw | split; cbn [fst snd]; tws |].
    eapply lt2_tri; [exact H | tw | apply turn_tri | ]; apply core_tri; tws. }
  pose proof (last_tri _ _ _ Q) as L. unfold G_cos32c.
  destruct (cos_parts Ws p) as [p1 q1]. destruct (cos_parts Is f) as [b1 c1]. destruct (cos_parts Ms x) as [u v].
  exact (proj1 L).
Qed.

