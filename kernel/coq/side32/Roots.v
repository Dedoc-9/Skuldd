(* Roots.v: the sides of sqrt, 1/sqrt and hypot on every input that has a true value, without a condition (SD_SQRT,
   SD_RSQRT, SD_HYPOT). Each side compares two exact 64-bit numbers: q q with x; h q - 1 with - l q, where h + l = q x;
   and q q - s with t, where s + t = x x + y y. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra Psatz.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.sf64f Require Import SFC_Model.
From MKF.hypot32c Require Model.
From MKF.raise32 Require Import Round64 OneRound.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert Plain.
From MKF.side32 Require Import SD_Model SIDE32_Statement Near Exact.
Open Scope R_scope.

(* the answer of a table that is asked about a pattern in known bounds *)
Ltac table := cbv beta iota delta [ask no_nan sqrt_sides rsqrt_sides not_finite exp_sides log_sides zeros_exact sin_sides
    cos_sides app list_rect fst snd PINF32 NINF32 ONE32 EXACT BELOW ABOVE NONE] in *;
  repeat (match goal with |- context [Z.leb ?a ?b] =>
    destruct (Z.leb_spec a b); try (exfalso; lia) end; cbn [andb]); try reflexivity; try (exfalso; lia).

(* an answer that is the nearest number to a true value that is not negative, with its side *)
Lemma sided_right (r : R) (b : bool) (q s : Z) : right32 r b q -> 0 <= r -> r < OVF32 -> (r = 0 -> b = false) ->
  (RN32 r = 0 -> r = 0) -> (fin32 q -> real32 q = RN32 r -> told (real32 q) r s) -> sided r (q, s).
Proof.
  intros R R0 O B Z0 T. pose proof fmax_pos.
  destruct (of_right r b q R) as [(_ & F & V & S) | (L & _)]; [| rewrite Rabs_pos_eq in L by exact R0; lra].
  apply sided_from; [exact F | rewrite V; apply rn_faithful | exact (T F V) | lra |].
  intros Q _. split; [| exact R0]. rewrite (S Q). apply B, Z0. rewrite <- V. exact Q.
Qed.

Lemma told_root (y w : R) (s : Z) : 0 <= y -> 0 <= w -> told (y * y) w s -> told y (sqrt w) s.
Proof.
  intros Y W H. pose proof (sqrt_square y Y) as E. destruct H as [[-> H] | [[-> H] | [-> H]]].
  - left. split; [reflexivity |]. rewrite <- E. apply sqrt_lt_1_alt. split; [nra | exact H].
  - right. left. split; [reflexivity |]. rewrite <- E. apply sqrt_lt_1_alt. split; [exact W | exact H].
  - right. right. split; [reflexivity |]. rewrite <- H. symmetry. exact E.
Qed.

Lemma root_top (x : R) : x <= b2 128 -> sqrt x <= b2 64.
Proof.
  intro H. apply Rle_trans with (sqrt (b2 128)); [apply sqrt_le_1_alt; exact H |].
  change 128%Z with (64 + 64)%Z. rewrite bpow_plus, sqrt_square by apply bpow_ge_0. apply Rle_refl.
Qed.
Lemma low_top (r : R) : r <= b2 100 -> r < OVF32.
Proof. intro H. apply Rle_lt_trans with (1 := H). unfold OVF32. pw. lra. Qed.
Lemma in_top (u : Z) : real32 u <= b2 128.
Proof. destruct (real_in u) as [_ H]. pose proof fmax_lt. pose proof (Rle_abs (real32 u)). lra. Qed.

(* ---- sqrt ---- *)

Theorem SD_SQRT_proved : SD_SQRT.
Proof.
  intros u F P. destruct EV_SQRT_proved as (_ & _ & R). specialize (R u F P).
  destruct (Req_dec (real32 u) 0) as [Z0 | N].
  - rewrite Z0, sqrt_0. pose proof (zeros u F Z0) as Zs.
    assert (E : S_sqrt32 u = (u, EXACT)) by (destruct Zs as [-> | ->]; vm_compute; reflexivity).
    rewrite E. apply exact_zero. exact Zs.
  - assert (P' : 0 < real32 u) by lra. destruct (positive u F P') as [Rg V].
    assert (A : ask sqrt_sides u = None) by (clear - Rg; table).
    assert (E : S_sqrt32 u = (W_sqrt32 u, sqrt_side u (W_sqrt32 u)))
      by (unfold S_sqrt32, with_side; rewrite A; reflexivity).
    rewrite E. clear E A. set (q := W_sqrt32 u) in *. clearbody q.
    assert (Lo : b2 (-75) <= sqrt (real32 u)) by (apply sqrt_big; rewrite V; apply least; lia).
    pose proof (bpow_gt_0 radix2 (-75)) as B75. set (r := sqrt (real32 u)) in *.
    apply (sided_right r (neg32 u)); [exact R | lra | | intro Z0; lra | |].
    + apply low_top. apply Rle_trans with (1 := root_top _ (in_top u)). apply bpow_le. discriminate.
    + intro Z0. exfalso. apply (not_zero r (-75) eq_refl); [rewrite Rabs_pos_eq by lra; exact Lo | exact Z0].
    + intros Fq Vq. apply told_root; [rewrite Vq; apply rn_pos; lra | exact P |].
      pose proof (n_in q Fq) as Y. pose proof (n_mul _ _ _ _ _ _ Y Y eq_refl) as YY.
      rewrite (same _ (prod_fmt _ _ (proj1 (real_in q)) (proj1 (real_in q)))) in YY.
      exact (against_ok _ _ _ _ _ _ YY (n_in u F)).
Qed.

(* ---- 1/sqrt ---- *)

Lemma rsqrt_told (u q : Z) : fin32 u -> 0 < real32 u -> fin32 q -> real32 q = RN32 (/ sqrt (real32 u)) ->
  told (real32 q) (/ sqrt (real32 u)) (rsqrt_side u q).
Proof.
  intros Fu Px Fq Vq. destruct (positive u Fu Px) as [Rg V]. pose proof (in_top u) as X2.
  assert (X1 : b2 (-149) <= real32 u) by (rewrite V; apply least; lia).
  pose proof (n_in u Fu) as NX. pose proof (n_in q Fq) as NY.
  pose proof (proj1 (real_in u)) as Fx. pose proof (proj1 (real_in q)) as Fy.
  unfold rsqrt_side. cbv zeta. set (pu := widen32 u) in *. set (pq := widen32 q) in *. clearbody pu pq.
  set (x := real32 u) in *. set (y := real32 q) in *. clearbody x y. clear V Rg Fu Fq u q.
  pose proof (sqrt_big x X1) as Z1. pose proof (root_top x X2) as Z2.
  assert (ZZ : sqrt x * sqrt x = x) by (apply sqrt_sqrt; lra). set (z := sqrt x) in *. clearbody z.
  pose proof (bpow_gt_0 radix2 (-75)) as B75. assert (Rz : / z * z = 1) by (apply Rinv_l; lra).
  assert (R1 : b2 (-64) <= / z)
    by (change (-64)%Z with (- (64))%Z; rewrite bpow_opp; apply Rinv_le; lra).
  pose proof (bpow_gt_0 radix2 (-64)) as B64. set (r := / z) in *. clearbody r.
  assert (R2 : b2 (-126) <= Rabs r).
  { rewrite Rabs_pos_eq by lra. apply Rle_trans with (2 := R1). apply bpow_le. discriminate. }
  pose proof (near32 r R2) as E. rewrite <- Vq, (Rabs_pos_eq r) in E by lra.
  (* Y = q sqrt x is close to 1; the true value is where it is 1 *)
  set (Y := y * z).
  assert (EY : Rabs (Y - 1) <= b2 (-24)).
  { replace (Y - 1) with ((y - r) * z) by (unfold Y; rewrite Rmult_minus_distr_r, Rz; reflexivity).
    rewrite Rabs_mult, (Rabs_pos_eq z) by lra. apply Rle_trans with (b2 (-24) * r * z).
    - apply Rmult_le_compat_r; [lra | exact E].
    - rewrite Rmult_assoc, Rz. lra. }
  assert (Yr : y = Y * r) by (unfold Y; rewrite Rmult_assoc, (Rmult_comm z r), Rz; ring).
  assert (Yb : 9 / 10 <= Y <= 11 / 10) by (apply Rabs_le_inv in EY; revert EY; pw; intro EY; lra).
  assert (Tt : y * x = Y * z) by (unfold Y; rewrite <- ZZ; ring).
  assert (Ty : y * x * y = Y * Y) by (rewrite Tt; unfold Y; ring).
  assert (T1 : 9 / 10 * b2 (-75) <= y * x <= 11 / 10 * b2 64) by (rewrite Tt; split; apply Rmult_le_compat; lra).
  pose proof (n_mul _ _ _ _ _ _ NY NX eq_refl) as NT. rewrite (same _ (prod_fmt y x Fy Fx)) in NT.
  destruct (parts32 y Fy) as (m & e & Em & M & Ee). destruct (parts32 x Fx) as (n & f & En & N & Ef).
  assert (Et : y * x = IZR (m * n) * b2 (e + f)) by (rewrite Em, En, mult_IZR, bpow_plus; ring).
  assert (T0 : b2 (-126) <= Rabs (y * x)).
  { rewrite Rabs_pos_eq by lra. apply Rle_trans with (9 / 10 * b2 (-75)); [pw; lra | lra]. }
  pose proof (split24 (m * n) (e + f) (times24 m n M N)) as Sp. cbv zeta in Sp. rewrite <- Et in Sp.
  destruct (Sp T0) as (L & EL & BL). clear Sp. pose proof (near32 _ T0) as Eh. rewrite (Rabs_pos_eq (y * x)) in Eh by lra.
  set (t := y * x) in *. set (pt := wmul pq pu) in *. clearbody pt.
  (* h is q x to 24 bits, and l what that lost *)
  assert (Hb : 0 <= RN32 t < b2 128).
  { apply Rabs_le_inv in Eh. split; [apply rn_pos; lra |]. revert T1 Eh. pw. intros T1 Eh. lra. }
  destruct (n_narrow _ _ _ NT ltac:(rewrite Rabs_pos_eq by lra; lra)) as [Fh Vh].
  pose proof (n_in _ Fh) as NH. rewrite Vh in NH.
  assert (Gh : format32 (RN32 t)) by (apply generic_format_round; [exact v32 | apply valid_rnd_N]).
  set (h := RN32 t) in *. set (ph := widen32 (narrow32 pt)) in *. clearbody ph.
  pose proof (n_sub _ _ _ _ _ _ NT NH eq_refl) as NL.
  assert (Gl : format64 (t - h)) by (rewrite EL; apply fmt; lia). rewrite (same _ Gl) in NL.
  pose proof (n_mul _ _ _ _ _ _ NL NY eq_refl) as NLY.
  assert (Gly : format64 ((t - h) * y)).
  { rewrite EL, Em. replace (IZR L * b2 (e + f) * (IZR m * b2 e)) with (IZR (L * m) * b2 (e + f + e))
      by (rewrite mult_IZR, (bpow_plus radix2 (e + f)); ring).
    apply fmt; [| lia]. rewrite Z.abs_mul. apply Z.le_lt_trans with (2 ^ 23 * 2 ^ 24)%Z; [| reflexivity].
    apply Z.mul_le_mono_nonneg; lia. }
  rewrite (same _ Gly) in NLY. pose proof (n_mul _ _ _ _ _ _ NH NY eq_refl) as NHY.
  rewrite (same _ (prod_fmt h y Gh Fy)) in NHY. pose proof (n_sub _ _ _ _ _ _ NHY n_one eq_refl) as ND.
  assert (Y0 : 0 < y) by (rewrite Yr; apply Rmult_lt_0_compat; lra).
  assert (HY : 7 / 10 <= h * y <= 13 / 10).
  { assert (K : Rabs (h * y - t * y) <= b2 (-24) * (Y * Y)).
    { rewrite <- Rmult_minus_distr_r, Rabs_mult, (Rabs_pos_eq y), <- Ty by lra. rewrite <- Rmult_assoc.
      apply Rmult_le_compat_r; [lra | exact Eh]. }
    rewrite Ty in K. assert (YY : 81 / 100 <= Y * Y <= 121 / 100) by nra.
    apply Rabs_le_inv in K. revert K. pw. intro K. lra. }
  assert (Gd : format64 (h * y - 1)).
  { apply (mu_64 (-48)); [discriminate | | change (-48 + 53)%Z with 5%Z; apply Rabs_le; pw; lra].
    apply mu_minus; [| exists (2 ^ 48)%Z; change (IZR (2 ^ 48)) with (b2 48); rewrite <- bpow_plus; reflexivity].
    apply (mu_down (cexp radix2 fexp32 h + cexp radix2 fexp32 y)).
    - assert (Mg : (0 <= mag radix2 h + mag radix2 y)%Z).
      { apply Z.lt_succ_r, Z.lt_pred_lt_succ. apply (lt_bpow radix2). rewrite bpow_plus.
        pose proof (bpow_mag_gt radix2 h) as H1. pose proof (bpow_mag_gt radix2 y) as H2.
        rewrite Rabs_pos_eq in H1 by lra. rewrite Rabs_pos_eq in H2 by lra.
        apply Rlt_trans with (h * y); [change (b2 (Z.pred 0)) with (/ 2); lra |].
        apply Rmult_le_0_lt_compat; lra. }
      unfold cexp, FLT_exp. lia.
    - apply mu_mult; apply mu_format; assumption. }
  rewrite (same _ Gd) in ND.
  destruct (against_ok _ _ _ _ _ _ ND (n_neg _ _ _ NLY)) as [[-> K] | [[-> K] | [-> K]]].
  - left. split; [reflexivity |]. assert (Y * Y < 1) by (rewrite <- Ty; fold t; lra). assert (Y < 1) by nra.
    rewrite Yr. nra.
  - right. left. split; [reflexivity |]. assert (1 < Y * Y) by (rewrite <- Ty; fold t; lra). assert (1 < Y) by nra.
    rewrite Yr. nra.
  - right. right. split; [reflexivity |]. assert (Y * Y = 1) by (rewrite <- Ty; fold t; lra). assert (Y = 1) by nra.
    rewrite Yr, H0. ring.
Qed.

Theorem SD_RSQRT_proved : SD_RSQRT.
Proof.
  intros u F P. destruct EV_RSQRT_proved as (_ & _ & _ & _ & R). specialize (R u F P).
  destruct (positive u F P) as [Rg V].
  assert (A : ask rsqrt_sides u = None) by (clear - Rg; table).
  assert (E : S_rsqrt32 u = (W_rsqrt32 u, rsqrt_side u (W_rsqrt32 u)))
    by (unfold S_rsqrt32, with_side; rewrite A; reflexivity).
  rewrite E. clear E A. set (q := W_rsqrt32 u) in *. clearbody q.
  assert (Lo : b2 (-75) <= sqrt (real32 u)) by (apply sqrt_big; rewrite V; apply least; lia).
  pose proof (root_top _ (in_top u)) as Hi. pose proof (bpow_gt_0 radix2 (-75)) as B75.
  assert (R1 : b2 (-64) <= / sqrt (real32 u))
    by (change (-64)%Z with (- (64))%Z; rewrite bpow_opp; apply Rinv_le; lra).
  assert (R2 : / sqrt (real32 u) <= b2 75).
  { change 75%Z with (- (-75))%Z. rewrite bpow_opp. apply Rinv_le; lra. }
  pose proof (bpow_gt_0 radix2 (-64)) as B64.
  apply (sided_right _ false); [exact R | lra | | reflexivity | | exact (rsqrt_told u q F P)].
  - apply low_top. apply Rle_trans with (1 := R2). apply bpow_le. discriminate.
  - intro Z0. exfalso. apply (not_zero _ (-64) eq_refl) in Z0; [exact Z0 | rewrite Rabs_pos_eq by lra; exact R1].
Qed.

(* ---- hypot ---- *)

Lemma hypot_told (u v q : Z) : fin32 u -> fin32 v -> fin32 q ->
  real32 q = RN32 (sqrt (real32 u * real32 u + real32 v * real32 v)) ->
  told (real32 q) (sqrt (real32 u * real32 u + real32 v * real32 v)) (hypot_side u v q).
Proof.
  intros Fu Fv Fq Vq. pose proof (proj1 (real_in u)) as Fx. pose proof (proj1 (real_in v)) as Fw.
  pose proof (proj1 (real_in q)) as Fy. pose proof (square_less _ _ Fx Fw) as G. rewrite <- Vq in G.
  apply told_root; [rewrite Vq; apply rn_pos; apply sqrt_ge_0 | nra |].
  pose proof (prod_fmt _ _ Fx Fx) as Fa. pose proof (prod_fmt _ _ Fw Fw) as Fb. pose proof (Model.two_sum _ _ Fa Fb) as T2.
  pose proof (n_mul _ _ _ _ _ _ (n_in u Fu) (n_in u Fu) eq_refl) as A. rewrite (same _ Fa) in A.
  pose proof (n_mul _ _ _ _ _ _ (n_in v Fv) (n_in v Fv) eq_refl) as B. rewrite (same _ Fb) in B.
  pose proof (n_mul _ _ _ _ _ _ (n_in q Fq) (n_in q Fq) eq_refl) as Q. rewrite (same _ (prod_fmt _ _ Fy Fy)) in Q.
  unfold hypot_side. cbv zeta. set (y := real32 q) in *. set (a := real32 u * real32 u) in *.
  set (b := real32 v * real32 v) in *. set (pa := wmul (widen32 u) (widen32 u)) in *.
  set (pb := wmul (widen32 v) (widen32 v)) in *. set (py := wmul (widen32 q) (widen32 q)) in *.
  pose proof (n_add _ _ _ _ _ _ A B eq_refl) as S. set (ps := wadd pa pb) in *.
  pose proof (n_sub _ _ _ _ _ _ S A eq_refl) as R. set (pr := wsub ps pa) in *.
  pose proof (n_sub _ _ _ _ _ _ S R eq_refl) as D1. pose proof (n_sub _ _ _ _ _ _ A D1 eq_refl) as D2.
  pose proof (n_sub _ _ _ _ _ _ B R eq_refl) as D3. pose proof (n_add _ _ _ _ _ _ D2 D3 eq_refl) as T.
  pose proof (n_sub _ _ _ _ _ _ Q S eq_refl) as D. rewrite (same _ G) in D.
  destruct (against_ok _ _ _ _ _ _ D T) as [[-> K] | [[-> K] | [-> K]]]; [left | right; left | right; right];
    (split; [reflexivity | lra]).
Qed.

Lemma finite_none (u : Z) : fin32 u -> ask not_finite u = None.
Proof. intro F. apply fin_is in F. table. Qed.

Theorem SD_HYPOT_proved : SD_HYPOT.
Proof.
  intros u v Fu Fv. destruct (EV_HYPOT_proved u v (proj1 Fu) (proj1 Fv)) as (_ & _ & R). specialize (R Fu Fv).
  unfold S_hypot32c. cbv zeta. rewrite (finite_none u Fu), (finite_none v Fv). set (q := W_hypot32c u v) in *. clearbody q.
  set (r := sqrt (real32 u * real32 u + real32 v * real32 v)) in *. assert (R0 : 0 <= r) by apply sqrt_ge_0.
  destruct (of_right r false q R) as [(_ & F & V & S) | (O & E)].
  - destruct (Z.eqb_spec q PINF32) as [-> | _]; [exfalso; exact (pinf_not F) |]. pose proof fmax_pos.
    apply sided_from; [exact F | rewrite V; apply rn_faithful | exact (hypot_told u v q Fu Fv F V) | lra |].
    intros Q _. exact (conj (S Q) R0).
  - rewrite Rlt_bool_false in E by exact R0. subst q. rewrite Z.eqb_refl. apply sided_over.
    rewrite Rabs_pos_eq in O by exact R0. exact O.
Qed.
