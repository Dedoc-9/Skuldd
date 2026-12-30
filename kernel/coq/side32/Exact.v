(* Exact.v: the steps of the three roots' sides that lose nothing. The product of two binary32 numbers is a binary64
   number (prod_fmt). What a product loses when it is rounded to 24 bits has 24 bits again (split24), and its product
   with a third number is exact. The square of the rounded root less the rounded sum of two squares is exact
   (square_less). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith Lia Lra Psatz.
From Flocq Require Import Core.
From Flocq Require Import Relative Sterbenz.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.raise32 Require Import Round64 OneRound.
From MKF.every32 Require Import Convert.
Open Scope R_scope.

Lemma parts32 (a : R) : format32 a -> exists m e : Z, a = IZR m * b2 e /\ (Z.abs m < 2 ^ 24)%Z /\ (-149 <= e)%Z.
Proof.
  intro F. apply FLT_format_generic in F; [| reflexivity]. destruct F as [f Fx Fm Fe].
  exists (Fnum f), (Fexp f). exact (conj Fx (conj Fm Fe)).
Qed.
Lemma mu_32 (x : R) : format32 x -> mu (-149) x.
Proof.
  intro F. apply (mu_down (cexp radix2 fexp32 x)); [unfold cexp, FLT_exp; lia | apply mu_format; exact F].
Qed.
Lemma times24 (m n : Z) : (Z.abs m < 2 ^ 24)%Z -> (Z.abs n < 2 ^ 24)%Z -> (Z.abs (m * n) < 2 ^ 48)%Z.
Proof.
  intros M N. rewrite Z.abs_mul. pose proof (Z.abs_nonneg m). pose proof (Z.abs_nonneg n).
  change (2 ^ 48)%Z with (2 ^ 24 * 2 ^ 24)%Z. apply Z.mul_lt_mono_nonneg; lia.
Qed.
Lemma prod_fmt (a b : R) : format32 a -> format32 b -> format64 (a * b).
Proof.
  intros A B. destruct (parts32 a A) as (m & e & -> & M & E). destruct (parts32 b B) as (n & f & -> & N & F).
  replace (IZR m * b2 e * (IZR n * b2 f)) with (IZR (m * n) * b2 (e + f)) by (rewrite mult_IZR, bpow_plus; ring).
  apply fmt; [| lia]. pose proof (times24 m n M N) as K. apply Z.lt_trans with (1 := K). reflexivity.
Qed.

(* ---- the error of one rounding, as a part of the number ---- *)

Lemma near32 (r : R) : b2 (-126) <= Rabs r -> Rabs (RN32 r - r) <= b2 (-24) * Rabs r.
Proof.
  intro H. pose proof (relative_error_N_FLT radix2 (-149) 24 eq_refl (fun x => negb (Z.even x)) r H) as Q.
  change (Rabs (RN32 r - r) <= / 2 * b2 (1 + -24) * Rabs r) in Q. rewrite bpow_plus in Q. change (b2 1) with 2 in Q. lra.
Qed.
Lemma near64 (r : R) : b2 (-1022) <= Rabs r -> Rabs (RN64 r - r) <= b2 (-53) * Rabs r.
Proof.
  intro H. pose proof (relative_error_N_FLT radix2 (-1074) 53 eq_refl (fun x => negb (Z.even x)) r H) as Q.
  change (Rabs (RN64 r - r) <= / 2 * b2 (1 + -53) * Rabs r) in Q. rewrite bpow_plus in Q. change (b2 1) with 2 in Q. lra.
Qed.
Lemma le64 (a b : R) : a <= b -> RN64 a <= RN64 b.
Proof. intro H. apply round_le; [exact v64 | apply valid_rnd_N | exact H]. Qed.

(* ---- what a product of at most 48 bits loses when it is rounded to 24 ---- *)

Lemma split24 (T g : Z) : (Z.abs T < 2 ^ 48)%Z -> let t := IZR T * b2 g in b2 (-126) <= Rabs t ->
  exists L : Z, t - RN32 t = IZR L * b2 g /\ (Z.abs L <= 2 ^ 23)%Z.
Proof.
  intros B t Lo. assert (N : t <> 0).
  { intro Z0. rewrite Z0, Rabs_R0 in Lo. pose proof (bpow_gt_0 radix2 (-126)). lra. }
  assert (Mt : mu g t) by (exists T; reflexivity).
  destruct (Z.le_gt_cases (cexp radix2 fexp32 t) g) as [C | C].
  - exists 0%Z. split; [| discriminate].
    assert (F : format32 t).
    { apply (generic_format_F2R' radix2 fexp32 t (Float radix2 T g)); [reflexivity |]. intros _. exact C. }
    rewrite (rn_same t F). ring.
  - assert (Mh : mu g (RN32 t)).
    { apply (mu_down (cexp radix2 fexp32 t)); [lia |].
      exists (ZnearestE (scaled_mantissa radix2 fexp32 t)). reflexivity. }
    destruct (mu_minus g t (RN32 t) Mt Mh) as (L & E). exists L. split; [exact E |].
    assert (U : Rabs (t - RN32 t) <= b2 (23 + g)).
    { rewrite <- Rabs_Ropp, Ropp_minus_distr.
      apply Rle_trans with (/ 2 * ulp radix2 fexp32 t); [apply error_le_half_ulp; exact v32 |].
      rewrite ulp_neq_0 by exact N. change (/ 2) with (b2 (-1)). rewrite <- bpow_plus. apply bpow_le.
      assert (M1 : (mag radix2 t <= 48 + g)%Z).
      { apply mag_le_bpow; [exact N |]. unfold t. rewrite Rabs_mult, (Rabs_pos_eq (b2 g)) by apply bpow_ge_0.
        rewrite bpow_plus. apply Rmult_lt_compat_r; [apply bpow_gt_0 |]. rewrite <- abs_IZR.
        change (b2 48) with (IZR (2 ^ 48)). apply IZR_lt. exact B. }
      assert (M2 : (-125 <= mag radix2 t)%Z) by (apply mag_ge_bpow; exact Lo). unfold cexp, FLT_exp. lia. }
    rewrite E, Rabs_mult, (Rabs_pos_eq (b2 g)), bpow_plus in U by apply bpow_ge_0.
    apply Rmult_le_reg_r in U; [| apply bpow_gt_0]. rewrite <- abs_IZR in U. change (b2 23) with (IZR (2 ^ 23)) in U.
    apply le_IZR. exact U.
Qed.

(* ---- hypot: q q - s, with s the rounded sum of the squares and q the rounded root ---- *)

Lemma square_less (x v : R) : format32 x -> format32 v ->
  format64 (RN32 (sqrt (x * x + v * v)) * RN32 (sqrt (x * x + v * v)) - RN64 (x * x + v * v)).
Proof.
  intros Fx Fv. set (w := x * x + v * v). set (r := sqrt w). set (y := RN32 r). set (s := RN64 w).
  assert (W0 : 0 <= w) by (unfold w; nra). assert (R0 : 0 <= r) by apply sqrt_ge_0.
  assert (RR : r * r = w) by (apply sqrt_sqrt; exact W0).
  assert (Fy : format32 y) by (apply generic_format_round; [exact v32 | apply valid_rnd_N]).
  destruct (Rlt_or_le r (b2 (-126))) as [S | S].
  - assert (Mw : mu (-298) w).
    { apply mu_plus; [exact (mu_mult (-149) (-149) _ _ (mu_32 x Fx) (mu_32 x Fx)) |].
      exact (mu_mult (-149) (-149) _ _ (mu_32 v Fv) (mu_32 v Fv)). }
    assert (Ms : mu (-298) s) by (apply mu_round; [discriminate | exact Mw]).
    assert (My : mu (-298) (y * y)) by exact (mu_mult (-149) (-149) _ _ (mu_32 y Fy) (mu_32 y Fy)).
    apply (mu_64 (-298)); [discriminate | exact (mu_minus _ _ _ My Ms) |].
    assert (Y : 0 <= y <= b2 (-126)).
    { split.
      - rewrite <- (rn_same 0 zero32). apply rn_le. exact R0.
      - rewrite <- (rn_same (b2 (-126))) by (apply generic_format_bpow; vm_compute; discriminate). apply rn_le. lra. }
    assert (Y2 : 0 <= y * y <= b2 (-126) * b2 (-126)) by (split; [nra | apply Rmult_le_compat; lra]).
    assert (S2 : 0 <= s <= b2 (-126) * b2 (-126)).
    { rewrite <- bpow_plus. split.
      - rewrite <- (same 0 (generic_format_0 _ _)). apply le64. exact W0.
      - rewrite <- (same (b2 (-126 + -126))) by (apply generic_format_bpow; vm_compute; discriminate). apply le64.
        rewrite bpow_plus, <- RR. apply Rmult_le_compat; lra. }
    rewrite <- bpow_plus in Y2, S2.
    pose proof (bpow_le radix2 (-126 + -126) (-298 + 53) ltac:(discriminate)) as B. apply Rabs_le. lra.
  - pose proof (near32 r ltac:(rewrite Rabs_pos_eq by exact R0; exact S)) as E. rewrite (Rabs_pos_eq r R0) in E. fold y in E.
    pose proof (bpow_gt_0 radix2 (-126)) as P0.
    assert (W1 : b2 (-1022) <= Rabs w).
    { rewrite Rabs_pos_eq by exact W0. apply Rle_trans with (b2 (-126) * b2 (-126)).
      - rewrite <- bpow_plus. apply bpow_le. discriminate.
      - rewrite <- RR. apply Rmult_le_compat; lra. }
    pose proof (near64 w W1) as E2. rewrite (Rabs_pos_eq w W0) in E2. fold s in E2.
    apply Rabs_le_inv in E, E2.
    assert (Y1 : 9 / 10 * r <= y <= 11 / 10 * r) by (revert E; pw; intro E; lra).
    assert (S1 : 99 / 100 * w <= s <= 101 / 100 * w) by (revert E2; pw; intro E2; lra).
    assert (Y2 : 81 / 100 * w <= y * y <= 121 / 100 * w).
    { rewrite <- RR. split.
      - apply Rle_trans with ((9 / 10 * r) * (9 / 10 * r)); [right; field | apply Rmult_le_compat; lra].
      - apply Rle_trans with ((11 / 10 * r) * (11 / 10 * r)); [apply Rmult_le_compat; lra | right; field]. }
    apply sterbenz; [exact v64 | apply FLT_exp_monotone | exact (prod_fmt y y Fy Fy) | | lra].
    apply generic_format_round; [exact v64 | apply valid_rnd_N].
Qed.
