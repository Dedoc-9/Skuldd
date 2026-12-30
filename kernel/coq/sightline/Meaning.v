(* Meaning.v: what the program of SIGHTLINE_Statement.v computes, read over real numbers: a hair is a small positive
   number e, small enough for whole numbers up to M. Written by the assistant (Claude Opus 5.6),
   2026-12-27; in this form 2026-12-29. *)
From Coq Require Import ZArith Reals Lra Lia List Bool.
From MKF.sightline Require Import Plane Keep Move SIGHTLINE_Statement.
Import ListNotations.
Open Scope R_scope.

Definition ev (e : R) (h : hair) : R := IZR (fst h) + IZR (snd h) * e.
Definition ev2 (e : R) (a : hair2) : R := let '(a0, a1, a2) := a in IZR a0 + IZR a1 * e + IZR a2 * (e * e).
Definition ebox (e : R) (k : hbox) : rbox := RB (ev e (hxmin k)) (ev e (hymin k)) (ev e (hxmax k)) (ev e (hymax k)).
Definition inbox (strict : bool) (b : rbox) (x y : R) : Prop := if strict then oin b x y else cin b x y.

Definition b0 (M : Z) (h : hair) : Prop := (Z.abs (fst h) <= M /\ Z.abs (snd h) <= 1)%Z.
Definition b1 (M : Z) (h : hair) : Prop := (Z.abs (fst h) <= 2 * M /\ Z.abs (snd h) <= 2)%Z.
Definition b2 (M : Z) (a : hair2) : Prop := let '(_, a1, a2) := a in (Z.abs a1 <= 8 * M /\ Z.abs a2 <= 4)%Z.
Lemma b01 (M : Z) (M1 : (1 <= M)%Z) h : (b0 M) h -> (b1 M) h. Proof. unfold b0, b1; lia. Qed.
Lemma M1r (M : Z) (M1 : (1 <= M)%Z) : 1 <= IZR M. Proof. apply IZR_le; exact M1. Qed.
Lemma e13 (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) : e * 29 < 1. Proof.
  pose proof (M1r M M1). pose proof (Rmult_le_compat_l e 29 (16 * IZR M + 13) ltac:(lra) ltac:(lra)). lra. Qed.

Lemma prod_small (e : R) (e0 : 0 < e) z B : (Z.abs z <= B)%Z -> - (IZR B * e) <= IZR z * e <= IZR B * e.
Proof.
  intros H. assert (A : (- B <= z)%Z) by lia. assert (C : (z <= B)%Z) by lia. apply IZR_le in A, C.
    rewrite opp_IZR in A.
  pose proof (Rmult_le_compat_r e _ _ ltac:(lra) A). pose proof (Rmult_le_compat_r e _ _ ltac:(lra) C). lra.
Qed.
(** The first number that is not zero decides. *)
Lemma leading (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) d0 d1 d2 : (Z.abs d1 <=
  16 * M + 4)%Z -> (Z.abs d2 <= 8)%Z -> (0 < d0 \/ (d0 = 0 /\ (0 < d1 \/ (d1 = 0 /\ 0 < d2))))%Z ->
  0 < IZR d0 + IZR d1 * e + IZR d2 * (e * e).
Proof.
  intros H1 H2 H. pose proof ((prod_small e e0) _ _ H1) as P1. pose proof ((prod_small e e0) _ _ H2) as P2.
    rewrite plus_IZR, mult_IZR in P1. pose proof (e13 M e M1 e0 eM) as E.
  assert (ee : 0 < e * e) by (apply Rmult_lt_0_compat; lra).
  assert (P3 : - (8 * e) * e <= IZR d2 * (e * e)) by (replace (IZR d2 * (e * e)) with (IZR d2 * e * e) by ring;
    apply Rmult_le_compat_r; lra).
  assert (P4 : 8 * e * e < e) by (rewrite <- (Rmult_1_l e) at 3; apply Rmult_lt_compat_r; lra).
  destruct H as [H|[-> [H|[-> H]]]].
  - assert (H' : (1 <= d0)%Z) by lia. apply IZR_le in H'. lra.
  - assert (H' : (1 <= d1)%Z) by lia. apply IZR_le in H'. pose proof (Rmult_le_compat_r e _ _ ltac:(lra) H'). lra.
  - assert (H' : (1 <= d2)%Z) by lia. apply IZR_le in H'. pose proof (Rmult_le_compat_r (e * e) _ _ ltac:(lra) H'). lra.
Qed.
Lemma hlt_t (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) a b : (b1 M) a ->
  (b1 M) b -> hlt a b = true -> ev e a < ev e b.
Proof.
  destruct a as [a0 a1], b as [c0 c1]; unfold b1, hlt, ev; cbn [fst snd]; intros A B H.
  assert (L : 0 < IZR (c0 - a0) + IZR (c1 - a1) * e + IZR 0 * (e * e)).
  { apply (leading M e M1 e0 eM); [lia|lia|]. apply orb_true_iff in H.
    rewrite andb_true_iff, Z.eqb_eq, !Z.ltb_lt in H. lia. }
  rewrite !minus_IZR in L. lra.
Qed.
Lemma hlt_f (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) a b : (b1 M) a ->
  (b1 M) b -> hlt a b = false -> ev e b <= ev e a.
Proof.
  destruct a as [a0 a1], b as [c0 c1]; unfold b1, hlt, ev; cbn [fst snd]; intros A B H.
  apply orb_false_iff in H. rewrite andb_false_iff, Z.eqb_neq, !Z.ltb_ge in H.
  destruct (Z.eq_dec a0 c0) as [<-|D]; [destruct (Z.eq_dec a1 c1) as [<-|D1]; [lra|]|];
  (assert (L : 0 < IZR (a0 - a0) + IZR (a1 - c1) * e + IZR 0 * (e * e)) by (apply (leading M e M1 e0 eM); lia)) ||
  (assert (L : 0 < IZR (a0 - c0) + IZR (a1 - c1) * e + IZR 0 * (e * e)) by (apply (leading M e M1 e0 eM); lia));
    rewrite !minus_IZR in L; lra.
Qed.
Lemma lt2_t (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) a b : (b2 M) a ->
  (b2 M) b -> lt2 a b = true -> ev2 e a < ev2 e b.
Proof.
  destruct a as [[a0 a1] a2], b as [[c0 c1] c2]; unfold b2, lt2, ev2; intros A B H.
  assert (L : 0 < IZR (c0 - a0) + IZR (c1 - a1) * e + IZR (c2 - a2) * (e * e)).
  { apply (leading M e M1 e0 eM); [lia|lia|]. rewrite !orb_true_iff, !andb_true_iff, !orb_true_iff, !andb_true_iff,
    !Z.eqb_eq, !Z.ltb_lt in H. lia. }
  rewrite !minus_IZR in L. lra.
Qed.
Lemma lt2_f (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) a b : (b2 M) a ->
  (b2 M) b -> lt2 a b = false -> ev2 e b <= ev2 e a.
Proof.
  destruct a as [[a0 a1] a2], b as [[c0 c1] c2]; unfold b2, lt2, ev2; intros A B H.
  destruct (Z.ltb_spec a0 c0); [discriminate|]. destruct (Z.eqb_spec a0 c0) as [<-|D]; cbn [orb andb] in H.
  - destruct (Z.ltb_spec a1 c1); [discriminate|]. destruct (Z.eqb_spec a1 c1) as [<-|D1]; cbn [orb andb] in H.
    + destruct (Z.ltb_spec a2 c2); [discriminate|]. assert (H' : (c2 <= a2)%Z) by lia. apply IZR_le in H'.
      pose proof (Rmult_le_compat_r (e * e) _ _ ltac:(apply Rmult_le_pos; lra) H'). lra.
    + assert (L : 0 < IZR (a0 - a0) + IZR (a1 - c1) * e + IZR (a2 - c2) * (e * e)) by (apply (leading M e M1 e0 eM);
      lia). rewrite !minus_IZR in L. lra.
  - assert (L : 0 < IZR (a0 - c0) + IZR (a1 - c1) * e + IZR (a2 - c2) * (e * e)) by (apply (leading M e M1 e0 eM);
    lia). rewrite !minus_IZR in L. lra.
Qed.
Lemma ev_sub (e : R) a b : ev e (hsub a b) = ev e a - ev e b.
Proof. unfold ev, hsub; cbn [fst snd]. rewrite !minus_IZR. ring. Qed.
Lemma ev_mul (e : R) a b : ev2 e (hmul a b) = ev e a * ev e b.
Proof. unfold ev, ev2, hmul. rewrite plus_IZR, !mult_IZR. ring. Qed.
Lemma b1_sub (M : Z) (M1 : (1 <= M)%Z) a b : (b0 M) a -> (b0 M) b -> (b1 M) (hsub a b).
Proof. unfold b0, b1, hsub; cbn [fst snd]; lia. Qed.
Lemma b2_mul (M : Z) (M1 : (1 <= M)%Z) a b : (b1 M) a -> (b1 M) b -> (b2 M) (hmul a b).
Proof.
  unfold b1, b2, hmul. intros [A1 A2] [B1 B2].
  pose proof (Z.mul_le_mono_nonneg _ _ _ _ (Z.abs_nonneg _) A1 (Z.abs_nonneg _) B2) as H1.
    pose proof (Z.mul_le_mono_nonneg _ _ _ _ (Z.abs_nonneg _) A2 (Z.abs_nonneg _) B1) as H2.
  pose proof (Z.mul_le_mono_nonneg _ _ _ _ (Z.abs_nonneg _) A2 (Z.abs_nonneg _) B2) as H3.
    rewrite <- Z.abs_mul in H1, H2, H3. lia.
Qed.
Lemma b1_zero (M : Z) (M1 : (1 <= M)%Z) : (b1 M) (0, 0)%Z. Proof. unfold b1; cbn [fst snd]; lia. Qed.
Lemma ev_zero (e : R) : ev e (0, 0)%Z = 0. Proof. unfold ev; cbn [fst snd]; ring. Qed.

Lemma measure_ok (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) d : (b1 M) d ->
  (b1 M) (measure d) /\ 0 < ev e (measure d) /\ (ev e d <> 0 -> ev e (measure d) = Rabs (ev e d)).
Proof.
  intros B. unfold measure. pose proof (b1_zero M M1) as Z0. destruct (hlt (0, 0) d)%Z eqn:E1.
  - apply (hlt_t M e M1 e0 eM) in E1; auto. rewrite (ev_zero e) in E1. split; [exact B|split; [exact E1|]]. intros _.
    rewrite Rabs_pos_eq; lra.
  - apply (hlt_f M e M1 e0 eM) in E1; auto. rewrite (ev_zero e) in E1. destruct (hlt d (0, 0))%Z eqn:E2.
    + apply (hlt_t M e M1 e0 eM) in E2; auto. rewrite (ev_zero e) in E2. rewrite (ev_sub e), (ev_zero e). split;
      [unfold b1, hsub in *; cbn [fst snd]; lia|split; [lra|]]. intros _. rewrite Rabs_left; lra.
    + apply (hlt_f M e M1 e0 eM) in E2; auto. rewrite (ev_zero e) in E2. split; [unfold b1; cbn [fst snd]; lia|split;
      [unfold ev; cbn [fst snd]; lra|intros; lra]].
Qed.

(** *** Parts *)
Definition mem (e : R) (strict : bool) (p : part) (s : R) : Prop :=
  match p with Nothing => False | All => True | FromTo a b => if strict then ev2 e a < s < ev2 e b else ev2 e a <= s <=
    ev2 e b end.
Definition bp (M : Z) (p : part) : Prop := match p with FromTo a b => (b2 M) a /\ (b2 M) b | _ => True end.

Lemma cancel_lt m a b : 0 < m -> (a * m < b * m <-> a < b).
Proof. intros H; split; intros L; [apply (Rmult_lt_reg_r m); assumption|apply Rmult_lt_compat_r; assumption]. Qed.
Lemma cancel_le m a b : 0 < m -> (a * m <= b * m <-> a <= b).
Proof. intros H; split; intros L; [apply (Rmult_le_reg_r m); assumption|apply Rmult_le_compat_r; lra]. Qed.

Lemma axis_ok (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) strict lo hi u d m m0 :
  (b0 M) lo -> (b0 M) hi -> (b0 M) u -> (b1 M) d -> (b1 M) m -> 0 < ev e m -> (ev e d <> 0 ->
  Rabs (ev e d) * ev e m = m0) ->
  (bp M) (on_axis strict lo hi u d m) /\ (ev e d <> 0 -> on_axis strict lo hi u d m <> All) /\ (ev e d = 0 ->
    forall a b, on_axis strict lo hi u d m <> FromTo a b) /\
  forall r, (mem e) strict (on_axis strict lo hi u d m) (r * m0) <->
    if strict then ev e lo < ev e u + r * ev e d < ev e hi else ev e lo <= ev e u + r * ev e d <= ev e hi.
Proof.
  intros Bl Bh Bu Bd Bm m1 E. unfold on_axis. pose proof (b1_zero M M1) as Z0. destruct (hlt (0, 0) d)%Z eqn:E1.
  - apply (hlt_t M e M1 e0 eM) in E1; auto. rewrite (ev_zero e) in E1. specialize (E ltac:(lra)).
    rewrite Rabs_pos_eq in E by lra.
    split; [split; apply (b2_mul M M1); (assumption || (apply (b1_sub M M1); assumption))|split; [discriminate|split;
      [intros; lra|]]].
      intros r. unfold mem. rewrite !(ev_mul e), !(ev_sub e), <- E.
    replace (r * (ev e d * ev e m)) with (r * ev e d * ev e m) by ring. destruct strict;
      [rewrite !(cancel_lt (ev e m)) by exact m1|rewrite !(cancel_le (ev e m)) by exact m1]; split; intros; lra.
  - apply (hlt_f M e M1 e0 eM) in E1; auto. rewrite (ev_zero e) in E1. destruct (hlt d (0, 0))%Z eqn:E2.
    + apply (hlt_t M e M1 e0 eM) in E2; auto. rewrite (ev_zero e) in E2. specialize (E ltac:(lra)).
      rewrite Rabs_left in E by lra.
      split; [split; apply (b2_mul M M1); (assumption || (apply (b1_sub M M1); assumption))|split;
        [discriminate|split; [intros; lra|]]].
        intros r. unfold mem. rewrite !(ev_mul e), !(ev_sub e), <- E.
      replace (r * (- ev e d * ev e m)) with (- (r * ev e d) * ev e m) by ring. destruct strict;
        [rewrite !(cancel_lt (ev e m)) by exact m1|rewrite !(cancel_le (ev e m)) by exact m1]; split; intros; lra.
    + apply (hlt_f M e M1 e0 eM) in E2; auto. rewrite (ev_zero e) in E2. assert (D : ev e d = 0) by lra. rewrite D.
      apply (b01 M M1) in Bl, Bh, Bu. destruct strict.
      * destruct (hlt lo u) eqn:A1, (hlt u hi) eqn:A2; cbn [andb];
        (split; [exact I|split; [intros; lra|split; [discriminate|]]]); intros r; unfold mem;
        [apply (hlt_t M e M1 e0 eM) in A1, A2|apply (hlt_t M e M1 e0 eM) in A1; [apply (hlt_f M e M1 e0 eM) in A2|
          |]|apply (hlt_f M e M1 e0 eM) in A1|apply (hlt_f M e M1 e0 eM) in A1]; auto; split; intros; try exact I; lra.
      * unfold hle. destruct (hlt u lo) eqn:A1, (hlt hi u) eqn:A2; cbn [andb negb];
        (split; [exact I|split; [intros; lra|split; [discriminate|]]]); intros r; unfold mem;
        [apply (hlt_t M e M1 e0 eM) in A1|apply (hlt_t M e M1 e0 eM) in A1|apply (hlt_t M e M1 e0 eM) in A2|apply
          (hlt_f M e M1 e0 eM) in A1, A2]; auto; split; intros; try exact I; lra.
Qed.
Lemma overlap_ok (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) strict a b : (bp M) a
  -> (bp M) b -> (bp M) (overlap a b) /\ forall s, (mem e) strict (overlap a b) s <-> (mem e) strict a s /\
  (mem e) strict b s.
Proof.
  destruct a as [| |a0 a1], b as [| |c0 c1]; unfold bp; intros A B; cbn [overlap mem]; try (split; [tauto|intros;
    tauto]).
  destruct A as [A0 A1], B as [B0 B1]. split; [destruct (lt2 a0 c0), (lt2 a1 c1); tauto|]. intros s.
  destruct (lt2 a0 c0) eqn:E0; [apply (lt2_t M e M1 e0 eM) in E0|apply (lt2_f M e M1 e0 eM) in E0]; auto;
    (destruct (lt2 a1 c1) eqn:E1; [apply (lt2_t M e M1 e0 eM) in E1|apply (lt2_f M e M1 e0 eM) in E1]; auto);
    destruct strict; split; intros; lra.
Qed.

(** *** A line through two corners *)


Definition bb (M : Z) (k : hbox) : Prop := (b0 M) (hxmin k) /\ (b0 M) (hymin k) /\ (b0 M) (hxmax k) /\ (b0 M) (hymax k).
Definition m0 (e : R) (ux uy vx vy : hair) : R := ev e (measure (hsub vx ux)) * ev e (measure (hsub vy uy)).

Lemma m0_pos (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) (ux uy vx vy : hair) (Ux :
  b0 M ux) (Uy : b0 M uy) (Vx : b0 M vx) (Vy : b0 M vy) : 0 < (m0 e ux uy vx vy).
Proof. unfold m0. apply Rmult_lt_0_compat; apply (measure_ok M e M1 e0 eM); apply (b1_sub M M1); assumption. Qed.
Lemma along_ok (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) (ux uy vx vy : hair) (Ux
  : b0 M ux) (Uy : b0 M uy) (Vx : b0 M vx) (Vy : b0 M vy) (X0 := ev e ux) (Y0 := ev e uy) (X1 := ev e vx) (Y1 := ev e vy)
  strict k : (bb M) k -> X0 <> X1 \/ Y0 <> Y1 -> (bp M) (along strict k ux uy vx vy) /\
  along strict k ux uy vx vy <> All /\
  forall r, (mem e) strict (along strict k ux uy vx vy) (r * (m0 e ux uy vx vy)) <-> inbox strict (ebox e k) (X0 + r *
    (X1 - X0)) (Y0 + r * (Y1 - Y0)).
Proof.
  intros (K1 & K2 & K3 & K4) D. unfold along. cbv zeta.
  assert (Bx : (b1 M) (hsub vx ux)) by (apply (b1_sub M M1); assumption).
    assert (By : (b1 M) (hsub vy uy)) by (apply (b1_sub M M1); assumption).
  destruct ((measure_ok M e M1 e0 eM) _ Bx) as (Mx1 & Mx2 & Mx3). destruct ((measure_ok M e M1 e0 eM) _ By) as (My1 &
    My2 & My3).
  destruct ((axis_ok M e M1 e0 eM) strict (hxmin k) (hxmax k) ux (hsub vx ux) (measure (hsub vy uy)) (m0 e ux uy vx
    vy)) as (A1 & A2 & _ & A3); auto; [intros H; unfold m0; rewrite Mx3 by exact H; reflexivity|].
  destruct ((axis_ok M e M1 e0 eM) strict (hymin k) (hymax k) uy (hsub vy uy) (measure (hsub vx ux)) (m0 e ux uy vx
    vy)) as (B1 & B2 & _ & B3); auto; [intros H; unfold m0; rewrite My3 by exact H; ring|].
  destruct ((overlap_ok M e M1 e0 eM) strict _ _ A1 B1) as [O1 O2]. split; [exact O1|split].
  - rewrite (ev_sub e) in A2, B2. fold X0 X1 in A2. fold Y0 Y1 in B2.
    destruct (on_axis strict (hxmin k) (hxmax k) ux (hsub vx ux) (measure (hsub vy uy))), (on_axis strict (hymin k)
      (hymax k) uy (hsub vy uy) (measure (hsub vx ux)));
    cbn [overlap]; try discriminate. intros _. destruct D as [D|D]; [apply A2; [lra|reflexivity]|apply B2;
      [lra|reflexivity]].
  - intros r. rewrite O2, A3, B3, !(ev_sub e). fold X0 X1 Y0 Y1. destruct strict; unfold inbox, oin, cin, ebox;
    cbn [bx0 by0 bx1 by1]; tauto.
Qed.

Lemma line_sound (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) (ux uy vx vy : hair)
  (Ux : b0 M ux) (Uy : b0 M uy) (Vx : b0 M vx) (Vy : b0 M vy) (X0 := ev e ux) (Y0 := ev e uy) (X1 := ev e vx) (Y1 := ev e vy) P
  Q W : (bb M) P -> (bb M) Q -> (forall w, In w W -> (bb M) w) -> line_sees P Q W ux uy vx vy = true ->
  exists a b, a <= b /\ cin (ebox e P) (X0 + a * (X1 - X0)) (Y0 + a * (Y1 - Y0)) /\
    cin (ebox e Q) (X0 + b * (X1 - X0)) (Y0 + b * (Y1 - Y0)) /\
    forall r, a <= r <= b -> forall w, In w W -> ~ oin (ebox e w) (X0 + r * (X1 - X0)) (Y0 + r * (Y1 - Y0)).
Proof.
  intros BP BQ BW H. unfold line_sees in H.
  assert (D : X0 <> X1 \/ Y0 <> Y1).
  { destruct (Req_dec X0 X1) as [E1|]; [|tauto]. destruct (Req_dec Y0 Y1) as [E2|]; [|tauto]. exfalso.
    assert (Bx : (b1 M) (hsub vx ux)) by (apply (b1_sub M M1); assumption).
      assert (By : (b1 M) (hsub vy uy)) by (apply (b1_sub M M1); assumption).
    destruct ((measure_ok M e M1 e0 eM) _ Bx) as (Mx1 & Mx2 & Mx3). destruct ((measure_ok M e M1 e0 eM) _ By) as (My1 &
      My2 & My3). destruct BP as (K1 & K2 & K3 & K4). unfold along in H. cbv zeta in H.
    destruct ((axis_ok M e M1 e0 eM) false (hxmin P) (hxmax P) ux (hsub vx ux) (measure (hsub vy uy)) (m0 e ux uy vx
      vy)) as (_ & _ & A2 & _); auto; [intros H1; unfold m0; rewrite Mx3 by exact H1; reflexivity|].
    destruct ((axis_ok M e M1 e0 eM) false (hymin P) (hymax P) uy (hsub vy uy) (measure (hsub vx ux)) (m0 e ux uy vx
      vy)) as (_ & _ & B2 & _); auto; [intros H1; unfold m0; rewrite My3 by exact H1; ring|].
    rewrite (ev_sub e) in A2, B2. fold X0 X1 in A2. fold Y0 Y1 in B2. specialize (A2 ltac:(lra)).
      specialize (B2 ltac:(lra)).
    destruct (on_axis false (hxmin P) (hxmax P) ux (hsub vx ux) (measure (hsub vy uy))); [discriminate|
      |exact (A2 _ _ eq_refl)].
    destruct (on_axis false (hymin P) (hymax P) uy (hsub vy uy) (measure (hsub vx ux)));
      [discriminate|discriminate|exact (B2 _ _ eq_refl)]. }
  destruct ((along_ok M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) false P BP D) as (p1 & _ & p3).
    destruct ((along_ok M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) false Q BQ D) as (q1 & _ & q3).
  destruct (along false P ux uy vx vy) as [| |a b]; try discriminate. destruct (along false Q ux uy vx vy) as [|
    |c d]; try discriminate.
  rewrite !andb_true_iff, !negb_true_iff in H. destruct H as [[[H1 H2] H3] H4]. destruct p1 as [ba bb'], q1 as [bc bd].
  apply (lt2_f M e M1 e0 eM) in H1, H2, H3; auto. pose proof (m0_pos M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) as mp.
  assert (R0 : forall z, z / (m0 e ux uy vx vy) * (m0 e ux uy vx vy) = z) by (intros; field; lra).
  exists (ev2 e b / (m0 e ux uy vx vy)), (ev2 e c / (m0 e ux uy vx vy)). split;
    [apply (Rmult_le_reg_r (m0 e ux uy vx vy)); [exact mp|rewrite !R0; exact H3]|].
  split; [apply p3; rewrite R0; cbn [mem]; lra|]. split; [apply q3; rewrite R0; cbn [mem]; lra|].
  intros r [r1 r2] w I J. unfold way_open in H4. rewrite forallb_forall in H4. specialize (H4 w I).
    destruct ((along_ok M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) true w (BW w I) D) as (w1 & w2 & w3).
  apply w3 in J. apply (Rmult_le_compat_r (m0 e ux uy vx vy)) in r1, r2; try lra. rewrite R0 in r1, r2.
  destruct (along true w ux uy vx vy) as [| |g h]; [exact J|exact (w2 eq_refl)|]. cbn [mem] in J.
    destruct w1 as [bg bh]. apply negb_true_iff in H4.
  assert (Y : lt2 g h && lt2 g c && lt2 b h = true); [|congruence].
  rewrite !andb_true_iff. split; [split|].
  - destruct (lt2 g h) eqn:E; [reflexivity|apply (lt2_f M e M1 e0 eM) in E; auto; lra].
  - destruct (lt2 g c) eqn:E; [reflexivity|apply (lt2_f M e M1 e0 eM) in E; auto; lra].
  - destruct (lt2 b h) eqn:E; [reflexivity|apply (lt2_f M e M1 e0 eM) in E; auto; lra].
Qed.

Lemma between c d b0' c0 : c < d -> c < c0 -> b0' < d -> b0' <= c0 -> exists y, c < y < d /\ b0' <= y <= c0.
Proof. intros. exists ((Rmax c b0' + Rmin d c0) / 2). unfold Rmax, Rmin. destruct (Rle_dec c b0'), (Rle_dec d c0);
  lra. Qed.

Lemma line_complete (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) (ux uy vx vy :
  hair) (Ux : b0 M ux) (Uy : b0 M uy) (Vx : b0 M vx) (Vy : b0 M vy) (X0 := ev e ux) (Y0 := ev e uy) (X1 := ev e vx) (Y1 := ev e
  vy) P Q W a0 c0 : (bb M) P -> (bb M) Q -> (forall w, In w W -> (bb M) w) -> X0 <> X1 \/ Y0 <> Y1 ->
  covered (ebox e P) (ebox e Q) (map (ebox e) W) ->
  a0 <= c0 -> cin (ebox e P) (X0 + a0 * (X1 - X0)) (Y0 + a0 * (Y1 - Y0)) ->
    cin (ebox e Q) (X0 + c0 * (X1 - X0)) (Y0 + c0 * (Y1 - Y0)) ->
  (forall r, a0 <= r <= c0 -> forall w, In w W -> ~ oin (ebox e w) (X0 + r * (X1 - X0)) (Y0 + r * (Y1 - Y0))) ->
    line_sees P Q W ux uy vx vy = true.
Proof.
  intros BP BQ BW D N ac CP CQ F. unfold line_sees. pose proof (m0_pos M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) as mp.
  assert (R0 : forall z, z / (m0 e ux uy vx vy) * (m0 e ux uy vx vy) = z) by (intros; field; lra).
  destruct ((along_ok M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) false P BP D) as (p1 & p2 & p3).
    destruct ((along_ok M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) false Q BQ D) as (q1 & q2 & q3).
  apply p3 in CP. apply q3 in CQ.
  destruct (along false P ux uy vx vy) as [| |a b]; [contradiction|contradiction|].
    destruct (along false Q ux uy vx vy) as [| |c d]; [contradiction|contradiction|].
  cbn [mem] in CP, CQ. destruct p1 as [ba bb'], q1 as [bc bd]. pose proof (Rmult_le_compat_r (m0 e ux uy vx vy) _ _
    ltac:(lra) ac) as ac'.
  assert (L : lt2 c b = false).
  { destruct (lt2 c b) eqn:E; [exfalso|reflexivity]. apply (lt2_t M e M1 e0 eM) in E; auto.
    set (m := Rmax (a0 * (m0 e ux uy vx vy)) (ev2 e c)).
    assert (Hm : a0 * (m0 e ux uy vx vy) <= m <= c0 * (m0 e ux uy vx vy) /\ ev2 e a <= m <= ev2 e b /\
      ev2 e c <= m <= ev2 e d) by (unfold m, Rmax; destruct (Rle_dec _ _); lra). clearbody m.
    destruct (N (X0 + m / (m0 e ux uy vx vy) * (X1 - X0)) (Y0 + m / (m0 e ux uy vx vy) * (Y1 - Y0))) as (w & I & J);
      [apply p3; rewrite R0; cbn [mem]; lra|apply q3; rewrite R0; cbn [mem]; lra|].
    apply in_map_iff in I. destruct I as (w0 & <- & I). apply (F (m / (m0 e ux uy vx vy))) with (w := w0); auto.
      split; apply (Rmult_le_reg_r (m0 e ux uy vx vy)); try exact mp; rewrite R0; lra. }
  assert (L1 : lt2 b a = false) by (destruct (lt2 b a) eqn:E; [apply (lt2_t M e M1 e0 eM) in E; auto; lra|reflexivity]).
  assert (L2 : lt2 d c = false) by (destruct (lt2 d c) eqn:E; [apply (lt2_t M e M1 e0 eM) in E; auto; lra|reflexivity]).
  rewrite L, L1, L2. cbn [negb andb]. apply (lt2_f M e M1 e0 eM) in L; auto. unfold way_open. apply forallb_forall.
    intros w I.
  destruct ((along_ok M e M1 e0 eM ux uy vx vy Ux Uy Vx Vy) true w (BW w I) D) as (w1 & w2 & w3).
    destruct (along true w ux uy vx vy) as [| |g h]; [reflexivity|reflexivity|]. destruct w1 as [bg bh].
  apply negb_true_iff. destruct (lt2 g h && lt2 g c && lt2 b h) eqn:E; [exfalso|reflexivity].
    rewrite !andb_true_iff in E. destruct E as [[E1 E2] E3].
  apply (lt2_t M e M1 e0 eM) in E1, E2, E3; auto. destruct (between _ _ _ _ E1 E2 E3 L) as (y & Y2 & Y3).
  apply (F (y / (m0 e ux uy vx vy))) with (w := w); auto; [split; apply (Rmult_le_reg_r (m0 e ux uy vx vy));
    try exact mp; rewrite R0; lra|]. apply w3. rewrite R0. cbn [mem]. exact Y2.
Qed.

