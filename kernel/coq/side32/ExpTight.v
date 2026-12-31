(* ExpTight.v: exp32d's last sum left open. Its two numbers a and b are exact multiples by a power of two (pair_exact),
   their rounded sum is the number that the text rounds, and a + b is within the smaller of 2^-57 and 2^-50 |x| of e^x,
   as a part of e^x (pair_tight). The last rounding to 64 bits is not in the sum, so its bound is below that of
   ExpBound.v (5 2^-55); for a small x every loss is a part of x itself. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.exp32 Require Import Taylor.
From MKF.raise32 Require Import Steps ExpGoals Round64 OneRound ExpReduce ExpBound Walk.
From MKF.raise32 Require ExpSums.
From MKF.side32 Require Import SD_Model SIDE32_Statement.
Import ListNotations.
Open Scope R_scope.

(* ---- times a power of two, without a loss ---- *)

Lemma scale_mu (g z : Z) (v : R) : format64 v -> mu g v -> (-1074 <= g)%Z -> (-1074 <= g + z)%Z -> format64 (v * b2 z).
Proof.
  intros F M G Gz. set (c := cexp radix2 fexp64 v).
  assert (T : Rabs v <= b2 (c + 53)).
  { destruct (Req_dec v 0) as [-> | N]; [rewrite Rabs_R0; apply bpow_ge_0 |].
    left. apply Rlt_le_trans with (1 := bpow_mag_gt radix2 v). apply bpow_le. unfold c, cexp, FLT_exp. lia. }
  assert (K : exists d : Z, (g <= d)%Z /\ mu d v /\ Rabs v <= b2 (d + 53)).
  { destruct (Z.le_gt_cases g c) as [H | H].
    - exists c. split; [exact H | split; [apply mu_format; exact F | exact T]].
    - exists g. split; [lia | split; [exact M |]]. apply Rle_trans with (1 := T). apply bpow_le. lia. }
  destruct K as (d & D1 & D2 & D3). apply (mu_64 (d + z)); [lia | |].
  - apply mu_mult; [exact D2 | exists 1%Z; ring].
  - rewrite Rabs_mult, (Rabs_pos_eq (b2 z)) by apply bpow_ge_0. replace (d + z + 53)%Z with (d + 53 + z)%Z by lia.
    rewrite (bpow_plus radix2 (d + 53)). apply Rmult_le_compat_r; [apply bpow_ge_0 | exact D3].
Qed.

(* the numbers of a list are multiples of one power of two *)
Lemma list_mu (g : Z) (l : list (Z * Z)) (i : nat) : (g <= 0)%Z -> forallb (fun p => (g <=? snd p)%Z) l = true ->
  mu g (IZR (fst (nth i l (0, 0)%Z)) * b2 (snd (nth i l (0, 0)%Z))).
Proof.
  intros G H. destruct (nth_in_or_default i l (0, 0)%Z) as [I | ->].
  - rewrite forallb_forall in H. specialize (H _ I). apply Z.leb_le in H.
    apply (mu_down (snd (nth i l (0, 0)%Z))); [exact H |]. eexists. reflexivity.
  - exists 0%Z. cbn [fst snd]. ring.
Qed.
Lemma h_format (j : nat) : format64 (at_h j).
Proof.
  destruct (at_nth ex_h j eq_refl) as (_ & V & _). change (at_h j) with (s_dy model_steps (nth j ex_h (0, 0)%Z)).
  rewrite <- V. exact (generic_format_B2R 53 1024 _).
Qed.

(* ---- the parts of the last sum ---- *)

Definition low (x : R) (j : nat) : R := RN64 (RN64 (at_h j * U (ex_r model_steps x)) + at_l j).
Lemma pair_shape (x : R) : ex_pair model_steps x =
  let j := Nat.modulo (ex_at model_steps x) 32 in
  let p := IZR 1 * b2 (Z.of_nat (Nat.div (ex_at model_steps x) 32) - 151) in (RN64 (at_h j * p), RN64 (low x j * p)).
Proof. reflexivity. Qed.
Lemma low_format (x : R) (j : nat) : format64 (low x j).
Proof. apply generic_format_round; [exact v64 | apply valid_rnd_N]. Qed.

Lemma mu_r (x : R) (N : Z) : ex_dom x -> b2 (-7) <= Rabs x -> ex_n model_steps x = IZR N -> mu (-98) (ex_r model_steps x).
Proof.
  intros [F _] B E. rewrite r_shape, E. destruct (f32_steps x (-7) (-30) ltac:(lia) eq_refl F B) as (k & Ek).
  assert (X : mu (-98) x) by (apply (mu_down (-30)); [lia | exists k; exact Ek]).
  apply mu_round; [lia |]. apply mu_minus; apply mu_round; try lia.
  - apply mu_minus; [exact X |]. apply mu_round; [lia |]. apply (mu_down (-44)); [lia |].
    exists (N * 381061692393)%Z. unfold lh. rewrite mult_IZR. ring.
  - exists (N * -1707311890663821)%Z. unfold ll. rewrite mult_IZR. ring.
Qed.
Lemma mu_level (g : Z) (c r h : R) : (98 <= g <= 900)%Z -> mu (- g) c -> mu (-98) r -> mu (- g) h ->
  mu (- (g + 98)) (RN64 (c + RN64 (r * h))).
Proof.
  intros G C R H. apply mu_round; [lia |]. apply mu_plus; [apply (mu_down (- g)); [lia | exact C] |].
  apply mu_round; [lia |]. apply (mu_down (-98 + - g)); [lia | apply mu_mult; assumption].
Qed.
Lemma mu_low (x : R) (j : nat) : mu (-98) (ex_r model_steps x) -> mu (-1000 + 98) (low x j).
Proof.
  intro R. set (r := ex_r model_steps x) in *. unfold low. fold r. apply mu_round; [lia |].
  apply mu_plus; [| apply (mu_down (-120)); [lia |]; exact (list_mu (-120) ex_l j ltac:(lia) eq_refl)].
  apply mu_round; [lia |]. apply (mu_down (-60 + -842)); [lia |].
  apply mu_mult; [exact (list_mu (-60) ex_h j ltac:(lia) eq_refl) |]. unfold U. apply mu_round; [lia |].
  apply mu_plus; [apply (mu_down (-98)); [lia | exact R] |]. apply mu_round; [lia |].
  apply (mu_down (-196 + -(98 + 98 + 98 + 98 + 98 + 98))); [lia |].
  apply mu_mult; [apply mu_round; [lia |]; exact (mu_mult (-98) (-98) _ _ R R) |]. rewrite q_shape.
  assert (C : forall m e g : Z, (-98 <= e)%Z -> (98 <= g)%Z -> mu (- g) (IZR m * b2 e))
    by (intros m e g He Hg; apply (mu_down e); [lia | exists m; reflexivity]).
  do 5 (apply mu_level; [lia | apply C; lia | exact R |]). apply C; lia.
Qed.

(* ---- how close the open sum is ---- *)

(* the losses of m_ok without the last rounding: within 2^-57 *)
Lemma open_ok (h l t r p : R) : 1 <= h <= 1958 / 1000 -> Rabs l <= b2 (-53) -> Rabs (h + l - t) <= b2 (-100) ->
  Rabs p <= 109 / 10000 -> Rabs (r - p) <= b2 (-60) + b2 (-88) ->
  let b := RN64 (RN64 (h * U r) + l) in Rabs b <= / 16 /\ Rabs (h + b - t * exp p) <= b2 (-57) * (t * exp p).
Proof.
  intros Hh Hl Ht Hp Hd b. pose proof (u_ok r p Hp Hd) as X. set (u := U r) in *.
  pose proof (ExpSums.exp_p p Hp) as Ep. set (e := exp p) in *. assert (Hu : Rabs u <= 112 / 10000) by ab.
  assert (Hh' : Rabs h <= 1958 / 1000) by (rewrite Rabs_pos_eq; lra).
  assert (Hh2 : Rabs h <= h) by (rewrite Rabs_pos_eq; lra).
  pose proof (pb _ _ _ _ Hh' Hu) as P1. pose proof (pb _ _ _ _ Hh2 X) as P2.
  pose proof (rnd (h * u) (-5) (-59) ltac:(lia) eq_refl ltac:(ab)) as E1. set (a := RN64 (h * u)) in *.
  pose proof (rnd (a + l) (-5) (-59) ltac:(lia) eq_refl ltac:(ab)) as E2. fold b in E2.
  assert (E1' : Rabs (e - 1) <= 11 / 1000) by (apply Rabs_le; lra).
  pose proof (pb _ _ _ _ Hl E1') as P3. assert (E4 : Rabs e <= 1011 / 1000) by (apply Rabs_le; lra).
  pose proof (pb _ _ _ _ Ht E4) as P4. split; [ab |].
  assert (V : (h - b2 (-52)) * (989 / 1000) <= t * e) by (apply Rmult_le_compat; try lra; [pw; lra | ab]).
  replace (h + b - t * e) with ((b - (a + l)) + (a - h * u) + h * (u - (e - 1)) - l * (e - 1) + (h + l - t) * e) by ring.
  clear - E1 E2 P2 P3 P4 V Hh. repeat match goal with H : Rabs _ <= _ |- _ => apply Rabs_le_inv in H end.
  apply Rabs_le. revert V E1 E2 P2 P3 P4. pw. intros. lra.
Qed.

(* the polynomial against e^x for a small x, as a part of x *)
Lemma taylor_small (r : R) : Rabs r <= / 128 -> Rabs (exp r - (1 + r + r * r * Q r)) <= b2 (-60) * Rabs r.
Proof.
  intro H. pose proof (exp_tail r 7 ltac:(lra)) as T. rewrite sum7 in T. unfold tm in T.
  rewrite (fact_IZR 8 40320 eq_refl) in T. pose proof (Rabs_pos r) as R0.
  assert (P : Rabs r ^ 7 <= (/ 128) ^ 7) by (apply pow_incr; split; [exact R0 | exact H]).
  assert (E : (/ 128) ^ 7 = / 562949953421312) by (cbn [pow]; field). rewrite E in P. clear E.
  assert (P8 : Rabs r ^ 8 <= Rabs r * / 562949953421312).
  { change (Rabs r ^ 8) with (Rabs r * Rabs r ^ 7). apply Rmult_le_compat_l; [exact R0 | exact P]. }
  set (d := (q1 - / 6) + r * ((q2 - / 24) + r * ((q3 - / 120) + r * ((q4 - / 720) + r * (q5 - / 5040))))).
  assert (H' : Rabs r <= 11 / 1000) by lra.
  assert (D : Rabs d <= b2 (-55)).
  { assert (S : forall a b c, Rabs a <= c -> Rabs b <= b2 (-55) -> c <= b2 (-56) -> Rabs (a + r * b) <= b2 (-55)).
    { intros a b c Ha Hb Hc. pose proof (pb _ _ _ _ H' Hb) as K. ab. }
    unfold d. repeat (eapply S; [apply Rle_refl | | unfold q1, q2, q3, q4; ab]). unfold q5; ab. }
  assert (R2 : Rabs (r * r) <= / 16384) by (pose proof (pb _ _ _ _ H H); lra).
  pose proof (pb _ _ _ _ (Rle_refl (Rabs r)) (pb _ _ _ _ R2 D)) as K.
  replace (exp r - (1 + r + r * r * Q r)) with ((exp r - (5040 + r * (5040 + r * (2520 + r * (840 + r * (210 + r *
    (42 + r * (7 + r))))))) / 5040) - r * (r * r * d)) by (unfold d, Q, q0; pw; field).
  set (p8 := Rabs r ^ 8) in *. set (y := Rabs r) in *. clearbody p8 y d.
  revert K. pw. intro K. set (w := exp r - _) in *. clearbody w.
  assert (T' : Rabs w <= 2 * (/ 40320 * p8)) by exact T.
  apply Rle_trans with (Rabs w + Rabs (r * (r * r * d))).
  - unfold Rminus. rewrite <- (Rabs_Ropp (r * (r * r * d))). apply Rabs_triang.
  - lra.
Qed.

(* for a small x every loss is a part of x *)
Lemma small_ok (x : R) : b2 (-149) <= Rabs x -> Rabs x <= / 128 -> Rabs (1 + U x - exp x) <= b2 (-50) * Rabs x * exp x.
Proof.
  intros X1 X2. destruct (q_ok x ltac:(lra)) as [E B]. pose proof (taylor_small x X2) as T. unfold U.
  set (h := horner model_steps ex_q x) in *. set (q := Q x) in *. pose proof (bpow_gt_0 radix2 (-149)) as B0.
  assert (N : x <> 0) by (intros ->; rewrite Rabs_R0 in X1; lra).
  set (e := mag radix2 x : Z). assert (L1 : b2 (e - 1) <= Rabs x) by (apply bpow_mag_le; exact N).
  assert (L2 : Rabs x <= b2 e) by (left; apply bpow_mag_gt).
  assert (Le : (-148 <= e <= -6)%Z).
  { split; [apply mag_ge_bpow; exact X1 |]. apply mag_le_bpow; [exact N |]. apply Rle_lt_trans with (1 := X2). pw. lra. }
  assert (H2 : b2 e = 2 * b2 (e - 1)).
  { replace e with (1 + (e - 1))%Z at 1 by lia. rewrite bpow_plus. reflexivity. }
  (* the square, its product with the polynomial, and the sum *)
  assert (S0 : Rabs (x * x) <= b2 (e + e)) by (rewrite bpow_plus; exact (pb _ _ _ _ L2 L2)).
  pose proof (rnd (x * x) (e + e) (e + e - 54) ltac:(lia) eq_refl S0) as E1.
  assert (S1 : Rabs (RN64 (x * x)) <= b2 (e + e)).
  { apply abs_round_le_generic; [exact v64 | apply valid_rnd_N | apply generic_format_bpow; unfold FLT_exp; lia | exact S0]. }
  set (s := RN64 (x * x)) in *.
  assert (S2 : Rabs (s * h) <= b2 (e + e)) by (rewrite <- (Rmult_1_r (b2 (e + e))); exact (pb _ _ _ _ S1 B)).
  pose proof (rnd (s * h) (e + e) (e + e - 54) ltac:(lia) eq_refl S2) as E2.
  assert (S3 : Rabs (RN64 (s * h)) <= b2 (e + e)).
  { apply abs_round_le_generic; [exact v64 | apply valid_rnd_N | apply generic_format_bpow; unfold FLT_exp; lia | exact S2]. }
  set (g := RN64 (s * h)) in *.
  assert (Q2 : b2 (e + e) <= b2 (-6) * b2 e).
  { rewrite bpow_plus. apply Rmult_le_compat_r; [apply bpow_ge_0 | apply bpow_le; lia]. }
  assert (S4 : Rabs (x + g) <= b2 (e + 1)).
  { rewrite bpow_plus. change (b2 1) with 2. apply Rle_trans with (1 := Rabs_triang x g).
    pose proof (bpow_gt_0 radix2 e). revert Q2. pw. intro Q2. lra. }
  pose proof (rnd (x + g) (e + 1) (e + 1 - 54) ltac:(lia) eq_refl S4) as E3.
  pose proof (pb _ _ _ _ E1 B) as P2. pose proof (pb _ _ _ _ S0 E) as P3.
  replace (1 + RN64 (x + g) - exp x) with ((RN64 (x + g) - (x + g)) + (g - s * h) + (s - x * x) * h + x * x * (h - q)
    - (exp x - (1 + x + x * x * q))) by ring.
  assert (Ex : 989 / 1000 <= exp x) by (apply ExpSums.exp_p; lra).
  assert (Z1 : b2 (e + e - 54) = b2 (e + e) * b2 (-54)) by (rewrite <- bpow_plus; f_equal; lia).
  assert (Z2 : b2 (e + 1 - 54) = b2 e * b2 (-53)) by (rewrite <- bpow_plus; f_equal; lia).
  rewrite Z1 in E1, E2, P2. rewrite Z2 in E3. pose proof (bpow_gt_0 radix2 e) as Be.
  apply Rle_trans with (b2 (-50) * Rabs x * (989 / 1000)).
  2: { apply Rmult_le_compat_l; [| exact Ex]. apply Rmult_le_pos; [apply bpow_ge_0 | apply Rabs_pos]. }
  set (w := b2 (e + e)) in *. set (y := Rabs x) in *. set (k := b2 e) in *. set (k' := b2 (e - 1)) in *.
  clearbody w y k k'. clear - E1 E2 E3 P2 P3 T Q2 H2 L1 L2 Be.
  repeat match goal with H : Rabs _ <= _ |- _ => apply Rabs_le_inv in H end.
  apply Rabs_le. revert E2 E3 P2 P3 T Q2. pw. intros. lra.
Qed.

(* ---- both together ---- *)

Theorem pair_tight (x : R) : ex_dom x -> x <> 0 -> let (a, b) := ex_pair model_steps x in
  format64 a /\ format64 b /\ Rabs b <= Rabs a /\ RN64 (a + b) = ex_core model_steps x /\
  Rabs (a + b - exp x) <= exp_apart x * Rabs (exp x).
Proof.
  intros Hx N0. destruct (n_ok x Hx) as (N & EN & HN & HR). pose proof (r_ok x N Hx EN HN HR) as D.
  assert (EC : ex_core model_steps x =
    RN64 (ex_m model_steps x * (IZR 1 * b2 (Z.of_nat (Nat.div (ex_at model_steps x) 32) - 151)))) by exact (core_shape x).
  assert (EM : ex_m model_steps x = RN64 (at_h (Nat.modulo (ex_at model_steps x) 32) + low x (Nat.modulo (ex_at model_steps x) 32)))
    by exact (m_shape x).
  rewrite pair_shape. rewrite EC, EM. clear EC EM. rewrite (at_ok x N EN HN). cbv zeta. set (a := Z.to_nat (N + 4832)).
  assert (A : Z.of_nat a = (N + 4832)%Z) by (apply Z2Nat.id; lia).
  pose proof (Nat.mod_upper_bound a 32 ltac:(lia)) as J1. pose proof (Nat.div_mod_eq a 32) as J2.
  set (j := Nat.modulo a 32) in *. set (k := Nat.div a 32) in *.
  assert (EJ : N = (32 * (Z.of_nat k - 151) + Z.of_nat j)%Z) by lia. set (z := (Z.of_nat k - 151)%Z) in *.
  assert (Hz : (-151 <= z)%Z) by (unfold z; lia). rewrite !Rmult_1_l.
  destruct (lists j J1) as (Hh & Hl & Ht).
  destruct (open_ok _ _ _ _ _ Hh Hl Ht HR D) as [M1 M2]. fold (low x j) in M1, M2.
  pose proof (h_format j) as Fh. pose proof (low_format x j) as Fb.
  assert (E : exp x = exp (IZR (Z.of_nat j) * L) * exp (x - IZR N * L) * b2 z).
  { rewrite <- power_two, <- !exp_plus. f_equal. rewrite EJ, plus_IZR, mult_IZR. unfold L. field. }
  (* a small x takes the whole number 0 *)
  assert (Small : Rabs x < b2 (-7) -> N = 0%Z).
  { intro S. pose proof L_range as L1. assert (B : Rabs (IZR N * L) < L).
    { pose proof (Rabs_triang x (- (x - IZR N * L))) as T. rewrite Rabs_Ropp in T.
      replace (x + - (x - IZR N * L)) with (IZR N * L) in T by ring. revert S. pw. intro S. lra. }
    rewrite Rabs_mult, (Rabs_pos_eq L) in B by lra. destruct (Z.eq_dec N 0) as [Z0 | NZ]; [exact Z0 | exfalso].
    assert (T : 1 <= Rabs (IZR N)) by (rewrite <- abs_IZR; apply IZR_le; lia).
    pose proof (Rmult_le_compat_r L _ _ ltac:(lra) T). lra. }
  assert (Zero : N = 0%Z -> z = 0%Z /\ j = 0%nat) by (intro Z0; lia).
  assert (G1 : RN64 (at_h j * b2 z) = at_h j * b2 z).
  { rewrite (round_scale 0 z (at_h j)); [rewrite (same _ Fh); reflexivity | | lia | lia]. change (b2 0) with 1. lra. }
  assert (G2 : RN64 (low x j * b2 z) = low x j * b2 z).
  { apply same. destruct (Rlt_or_le (Rabs x) (b2 (-7))) as [S | S].
    - destruct (Zero (Small S)) as [-> _]. change (b2 0) with 1. rewrite Rmult_1_r. exact Fb.
    - apply (scale_mu (-1000 + 98)); [exact Fb | exact (mu_low x j (mu_r x N Hx S EN)) | lia | lia]. }
  rewrite G1, G2. pose proof (bpow_gt_0 radix2 z) as Bz.
  assert (F1 : format64 (at_h j * b2 z)).
  { rewrite <- G1. apply generic_format_round; [exact v64 | apply valid_rnd_N]. }
  assert (F2 : format64 (low x j * b2 z)).
  { rewrite <- G2. apply generic_format_round; [exact v64 | apply valid_rnd_N]. }
  split; [exact F1 | split; [exact F2 |]]. rewrite <- Rmult_plus_distr_r. apply Rabs_le_inv in M1. split; [| split].
  - rewrite !Rabs_mult. apply Rmult_le_compat_r; [apply Rabs_pos |]. rewrite (Rabs_pos_eq (at_h j)) by lra.
    apply Rabs_le. lra.
  - assert (O1 : b2 (-1) <= at_h j + low x j) by (change (b2 (-1)) with (/ 2); lra).
    rewrite (round_scale (-1) z _ O1) by lia. symmetry. apply same.
    rewrite <- (round_scale (-1) z _ O1) by lia. apply generic_format_round; [exact v64 | apply valid_rnd_N].
  - rewrite (Rabs_pos_eq (exp x)) by (left; apply exp_pos). unfold exp_apart. apply Rmin_case_strong; intro C.
    + rewrite E. set (v := exp (IZR (Z.of_nat j) * L) * exp (x - IZR N * L)) in *.
      replace ((at_h j + low x j) * b2 z - v * b2 z) with ((at_h j + low x j - v) * b2 z) by ring.
      rewrite Rabs_mult, (Rabs_pos_eq (b2 z)) by lra. rewrite <- Rmult_assoc.
      apply Rmult_le_compat_r; [lra | exact M2].
    + assert (S : Rabs x <= / 128).
      { apply Rmult_le_reg_l with (b2 (-50)); [apply bpow_gt_0 |]. apply Rle_trans with (1 := C). pw. lra. }
      destruct (Req_dec (Rabs x) (/ 128)) as [B | B].
      * (* at the seam the two parts are equal *)
        assert (Q : b2 (-50) * Rabs x = b2 (-57)) by (rewrite B; pw; lra). rewrite Q, E.
        set (v := exp (IZR (Z.of_nat j) * L) * exp (x - IZR N * L)) in *.
        replace ((at_h j + low x j) * b2 z - v * b2 z) with ((at_h j + low x j - v) * b2 z) by ring.
        rewrite Rabs_mult, (Rabs_pos_eq (b2 z)) by lra. rewrite <- Rmult_assoc.
        apply Rmult_le_compat_r; [lra | exact M2].
      * assert (S' : Rabs x < b2 (-7)) by (change (b2 (-7)) with (/ 128); lra).
        pose proof (Small S') as Z0. destruct (Zero Z0) as [-> ->]. change (b2 0) with 1. rewrite Rmult_1_r.
        destruct Hx as [Fx _]. assert (Rx : ex_r model_steps x = x).
        { rewrite r_shape, EN, Z0, !Rmult_0_l, !(same 0 (generic_format_0 _ _)), !Rminus_0_r, !(same x (f32_64 x Fx)).
          reflexivity. }
        assert (Lw : low x 0 = U x).
        { unfold low. rewrite Rx. assert (H1 : at_h 0 = 1) by (unfold at_h; cbn [nth ex_h fst snd]; pw; lra).
          assert (H0 : at_l 0 = 0) by (unfold at_l; cbn [nth ex_l fst snd]; pw; lra).
          assert (FU : format64 (U x)) by (apply generic_format_round; [exact v64 | apply valid_rnd_N]).
          rewrite H1, H0, Rmult_1_l, (same _ FU), Rplus_0_r. exact (same _ FU). }
        assert (H1 : at_h 0 = 1) by (unfold at_h; cbn [nth ex_h fst snd]; pw; lra).
        rewrite Lw, H1. apply small_ok; [| exact S]. apply mu_big; [| exact N0].
        apply (mu_down (cexp radix2 fexp32 x)); [unfold cexp, FLT_exp; lia | apply mu_format; exact Fx].
Qed.
