(* OneRound.v: one rounding of a sum kept in two parts (LOG32C_ROUND). Where the binary64 sum y is halfway between two
   binary32 numbers, the part that y lost says which of the two is nearer. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From Flocq Require Import Pff.Pff2Flocq.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.raise32 Require Import Steps Round64 LogGoals.
Open Scope R_scope.

(* ---- whole multiples of a power of two ---- *)

Definition mu (g : Z) (v : R) : Prop := exists k : Z, v = IZR k * b2 g.
Lemma mu_down (g h : Z) (v : R) : (h <= g)%Z -> mu g v -> mu h v.
Proof.
  intros H (k & ->). exists (k * 2 ^ (g - h))%Z. rewrite mult_IZR, Rmult_assoc. f_equal.
  change (2 ^ (g - h))%Z with (Zpower radix2 (g - h)). rewrite IZR_Zpower by lia. rewrite <- bpow_plus. f_equal. lia.
Qed.
Lemma mu_plus (g : Z) (u v : R) : mu g u -> mu g v -> mu g (u + v).
Proof. intros (k & ->) (l & ->). exists (k + l)%Z. rewrite plus_IZR. ring. Qed.
Lemma mu_opp (g : Z) (v : R) : mu g v -> mu g (- v).
Proof. intros (k & ->). exists (- k)%Z. rewrite opp_IZR. ring. Qed.
Lemma mu_minus (g : Z) (u v : R) : mu g u -> mu g v -> mu g (u - v).
Proof. intros H1 H2. apply mu_plus; [exact H1 | apply mu_opp; exact H2]. Qed.
Lemma mu_mult (g h : Z) (u v : R) : mu g u -> mu h v -> mu (g + h) (u * v).
Proof. intros (k & ->) (l & ->). exists (k * l)%Z. rewrite mult_IZR, bpow_plus. ring. Qed.
Lemma mu_format (fexp : Z -> Z) (v : R) : generic_format radix2 fexp v -> mu (cexp radix2 fexp v) v.
Proof. intro F. exists (Ztrunc (scaled_mantissa radix2 fexp v)). exact F. Qed.
(* a rounding of a multiple is a multiple *)
Lemma mu_round (g : Z) (v : R) : (-1074 <= g)%Z -> mu g v -> mu g (RN64 v).
Proof.
  intros Hg M. destruct (Z.le_gt_cases g (cexp radix2 fexp64 v)) as [C | C].
  - apply (mu_down (cexp radix2 fexp64 v)); [exact C |].
    exists (ZnearestE (scaled_mantissa radix2 fexp64 v)). reflexivity.
  - destruct M as (k & E). rewrite same; [exists k; exact E |].
    apply (generic_format_F2R' radix2 fexp64 v (Float radix2 k g)); [symmetry; exact E |]. intros _. cbn [Fexp]. lia.
Qed.
(* a multiple that is not 0 is at least the power *)
Lemma mu_big (g : Z) (v : R) : mu g v -> v <> 0 -> b2 g <= Rabs v.
Proof.
  intros (k & ->) N. rewrite Rabs_mult, (Rabs_pos_eq (b2 g)) by apply bpow_ge_0. rewrite <- (Rmult_1_l (b2 g)) at 1.
  apply Rmult_le_compat_r; [apply bpow_ge_0 |]. rewrite <- abs_IZR. apply IZR_le.
  assert (k <> 0)%Z by (intro Z; apply N; rewrite Z; ring). lia.
Qed.
Lemma mu_64 (g : Z) (v : R) : (-1074 <= g)%Z -> mu g v -> Rabs v <= b2 (g + 53) -> format64 v.
Proof.
  intros Hg (k & E) [H | H].
  - rewrite E. apply fmt; [| exact Hg]. apply lt_IZR. rewrite abs_IZR.
    apply Rmult_lt_reg_r with (b2 g); [apply bpow_gt_0 |]. change (IZR (2 ^ 53)) with (b2 53).
    rewrite <- bpow_plus, Z.add_comm.
    rewrite <- (Rabs_pos_eq (b2 g)) at 1 by apply bpow_ge_0. rewrite <- Rabs_mult, <- E. exact H.
  - apply generic_format_abs_inv. rewrite H. apply generic_format_bpow. unfold FLT_exp. lia.
Qed.

(* ---- the points halfway between two neighbours are binary64 numbers ---- *)

Notation up := (succ radix2 fexp32).
Notation down := (pred radix2 fexp32).
Lemma mid_pos (f : R) : format32 f -> 0 <= f -> format64 ((f + up f) / 2) /\ b2 (-150) <= up f / 2 - f / 2.
Proof.
  intros F P. rewrite succ_eq_pos by exact P. set (c := cexp radix2 fexp32 f).
  assert (E : ulp radix2 fexp32 f = b2 (match Req_bool f 0 with true => -149 | false => c end)).
  { destruct (Req_dec f 0) as [-> | N].
    - rewrite Req_bool_true by reflexivity. apply ulp_FLT_small; [exact p24 |]. rewrite Rabs_R0. apply bpow_gt_0.
    - rewrite Req_bool_false by exact N. apply ulp_neq_0. exact N. }
  assert (G : exists k g : Z, (0 <= k < 2 ^ 24)%Z /\ (-149 <= g)%Z /\ f = IZR k * b2 g /\ ulp radix2 fexp32 f = b2 g).
  { destruct (Req_dec f 0) as [Z | N].
    - exists 0%Z, (-149)%Z. rewrite E, Req_bool_true by exact Z. repeat split; try lia; try reflexivity.
      rewrite Z. ring.
    - rewrite Req_bool_false in E by exact N. exists (Ztrunc (scaled_mantissa radix2 fexp32 f)), c.
      assert (K : f = IZR (Ztrunc (scaled_mantissa radix2 fexp32 f)) * b2 c) by exact F.
      split; [| split; [unfold c, cexp, FLT_exp; lia | split; [exact K | exact E]]].
      set (k := Ztrunc (scaled_mantissa radix2 fexp32 f)) in *. split.
      + apply le_IZR. apply Rmult_le_reg_r with (b2 c); [apply bpow_gt_0 |]. rewrite <- K, Rmult_0_l. exact P.
      + apply lt_IZR. apply Rmult_lt_reg_r with (b2 c); [apply bpow_gt_0 |]. rewrite <- K.
        change (IZR (2 ^ 24)) with (b2 24). rewrite <- bpow_plus. apply Rlt_le_trans with (b2 (mag radix2 f)).
        * rewrite <- (Rabs_pos_eq f) at 1 by exact P. apply bpow_mag_gt.
        * apply bpow_le. unfold c, cexp, FLT_exp. lia. }
  destruct G as (k & g & K & G & Ef & Eu). rewrite Eu. rewrite Ef.
  assert (H : b2 g = 2 * b2 (g - 1)).
  { replace g with (1 + (g - 1))%Z at 1 by lia. rewrite bpow_plus. change (b2 1) with 2. reflexivity. }
  split.
  - replace ((IZR k * b2 g + (IZR k * b2 g + b2 g)) / 2) with (IZR (2 * k + 1) * b2 (g - 1)).
    + apply fmt; lia.
    + rewrite plus_IZR, mult_IZR, H. field.
  - replace ((IZR k * b2 g + b2 g) / 2 - IZR k * b2 g / 2) with (b2 (g - 1)) by (rewrite H; field).
    apply bpow_le. lia.
Qed.
Lemma mid (f : R) : format32 f -> format64 ((f + up f) / 2) /\ b2 (-150) <= up f / 2 - f / 2.
Proof.
  intro F. destruct (Rle_or_lt 0 f) as [P | N]; [apply mid_pos; assumption |].
  assert (Fs : format32 (up f)) by (apply generic_format_succ; [exact v32 | exact F]).
  assert (S : up (- up f) = - f).
  { rewrite succ_opp. f_equal. apply pred_succ; [exact v32 | exact F]. }
  destruct (mid_pos (- up f)) as [M1 M2].
  - apply generic_format_opp. exact Fs.
  - assert (up f <= 0); [| lra]. apply succ_le_lt; [exact v32 | exact F | apply generic_format_0 | exact N].
  - rewrite S in M1, M2. split; [| lra]. replace ((f + up f) / 2) with (- ((- up f + - f) / 2)) by field.
    apply generic_format_opp. exact M1.
Qed.

(* a number strictly between the two halfway points around f rounds to f *)
Lemma near_f (f v : R) : format32 f -> (down f + f) / 2 < v < (f + up f) / 2 -> RN32 v = f.
Proof.
  intros F [H1 H2]. apply Rle_antisym.
  - apply round_N_le_midp; [exact v32 | exact F | exact H2].
  - apply round_N_ge_midp; [exact v32 | exact F |]. lra.
Qed.
Lemma around (y : R) : (down (RN32 y) + RN32 y) / 2 <= y <= (RN32 y + up (RN32 y)) / 2.
Proof.
  set (f := RN32 y). assert (F : format32 f) by (apply generic_format_round; [exact v32 | apply valid_rnd_N]).
  assert (Fs : format32 (up f)) by (apply generic_format_succ; [exact v32 | exact F]).
  assert (Fp : format32 (down f)) by (apply generic_format_pred; [exact v32 | exact F]).
  split; apply Rnot_lt_le; intro H.
  - assert (Q : f <= down f).
    { apply round_N_le_midp; [exact v32 | exact Fp |]. rewrite succ_pred by (exact v32 || exact F). exact H. }
    destruct (Req_dec f 0) as [Z | N].
    + pose proof (pred_0 radix2 fexp32) as P0. rewrite Z in Q. rewrite P0 in Q. pose proof (ulp_ge_0 radix2 fexp32 0).
      rewrite ulp_FLT_small in Q by (try exact p24; rewrite Rabs_R0; apply bpow_gt_0).
      pose proof (bpow_gt_0 radix2 (-149)). lra.
    + pose proof (pred_lt_id radix2 fexp32 f N). lra.
  - assert (Q : up f <= f).
    { apply round_N_ge_midp; [exact v32 | exact Fs |]. rewrite pred_succ by (exact v32 || exact F). lra. }
    destruct (Req_dec f 0) as [Z | N].
    + rewrite Z, succ_0 in Q. rewrite ulp_FLT_small in Q by (try exact p24; rewrite Rabs_R0; apply bpow_gt_0).
      pose proof (bpow_gt_0 radix2 (-149)). lra.
    + pose proof (succ_gt_id radix2 fexp32 f N). lra.
Qed.

(* ---- the step itself ---- *)

(* what a sum of two binary64 numbers loses in rounding *)
Lemma lost (a b : R) : format64 a -> format64 b -> Rabs b <= Rabs a ->
  RN64 (RN64 (a - RN64 (a + b)) + b) = a + b - RN64 (a + b).
Proof.
  intros Fa Fb H.
  assert (S : forall x : Z, negb (Z.even x) = negb (negb (Z.even (- (x + 1))))).
  { intro x. rewrite Z.even_opp, Z.even_add. destruct (Z.even x); reflexivity. }
  assert (P1 : (1 < 53)%Z) by reflexivity. assert (P2 : (-1074 <= 0)%Z) by discriminate.
  pose proof (Fast2Sum_correct (-1074) 53 (fun x => negb (Z.even x)) P1 P2 S a b Fa Fb H) as E.
  rewrite (Rplus_comm (RN64 (a - RN64 (a + b))) b). apply Rplus_eq_reg_l with (RN64 (a + b)).
  transitivity (a + b); [exact E | ring].
Qed.

(* the facts about a + b = s, its rounding y, the rounding f of y, and d = y - f; the last is the step itself *)
Lemma steps (a b : R) : format64 a -> format64 b -> Rabs b <= Rabs a -> (b = 0 \/ b2 (-700) <= Rabs b) ->
  let s := a + b in let y := RN64 s in let f := RN32 y in let d := y - f in
  format64 y /\ RN64 (y - f) = d /\ RN64 (y + d) = 2 * y - f /\
  (if Rlt_dec 0 (RN64 ((s - y) * d)) then
    (if Rle_dec (RN32 (2 * y - f)) (2 * y - f) then
      (if Rle_dec (2 * y - f) (RN32 (2 * y - f)) then 2 * y - f else f) else f) else f) = RN32 s.
Proof.
  intros Fa Fb Hab Hb s y f d.
  assert (Fy : format64 y).
  { apply generic_format_round; [exact v64 | apply valid_rnd_N]. }
  assert (Ff : format32 f).
  { apply generic_format_round; [exact v32 | apply valid_rnd_N]. }
  assert (nearest : forall (g : R), format32 g -> Rabs d <= Rabs (g - y)).
  { intros g. intro G. unfold d. rewrite <- Rabs_Ropp, Ropp_minus_distr.
  exact (proj2 (round_N_pt radix2 fexp32 (fun x => negb (Z.even x)) y) g G). }
  assert (d_y : Rabs d <= Rabs y).
  { replace (Rabs y) with (Rabs (0 - y)) by (rewrite Rminus_0_l; apply Rabs_Ropp). apply nearest. apply
    generic_format_0. }
  pose (c := cexp radix2 fexp64 y).
  assert (c_low : (-1074 <= c)%Z).
  { unfold c, cexp, FLT_exp. lia. }
  assert (y_top : Rabs y <= b2 (c + 53)).
  { destruct (Req_dec y 0) as [-> | N]; [rewrite Rabs_R0; apply bpow_ge_0 |].
  left. apply Rlt_le_trans with (1 := bpow_mag_gt radix2 y). apply bpow_le. unfold c, cexp, FLT_exp. lia. }
  assert (mu_y : mu c y).
  { apply mu_format. exact Fy. }
  assert (mu_f : mu c f).
  { apply (mu_down (cexp radix2 fexp32 y)); [unfold c, cexp, FLT_exp; lia |].
  exists (ZnearestE (scaled_mantissa radix2 fexp32 y)). reflexivity. }
  assert (d_same : RN64 (y - f) = d).
  { apply same. apply (mu_64 c); [exact c_low | apply mu_minus; [exact mu_y | exact mu_f] |].
  apply Rle_trans with (1 := d_y). exact y_top. }
  assert (g_same : RN64 (y + d) = 2 * y - f).
  { replace (2 * y - f) with (y + d) by (unfold d; ring). apply same.
  destruct (Rlt_or_le (Rabs y) (b2 (-150))) as [T | T].
  - assert (Z : f = 0).
    { apply near_f; [apply generic_format_0 |]. rewrite pred_0, succ_0.
      rewrite ulp_FLT_small by (try exact p24; rewrite Rabs_R0; apply bpow_gt_0).
      assert (H2 : b2 (-149) = 2 * b2 (-150)) by (change (-149)%Z with (1 + -150)%Z; rewrite bpow_plus; reflexivity).
      apply Rabs_lt_inv in T. rewrite H2. lra. }
    replace (y + d) with (y * b2 1) by (unfold d; rewrite Z; change (b2 1) with 2; ring).
    apply (mu_64 (c + 1)); [pose proof c_low; lia | apply mu_mult; [exact mu_y | exists 1%Z; ring] |].
    replace (c + 1 + 53)%Z with (c + 53 + 1)%Z by lia.
    rewrite (bpow_plus radix2 (c + 53)), Rabs_mult, (Rabs_pos_eq (b2 1)) by apply bpow_ge_0.
    apply Rmult_le_compat_r; [apply bpow_ge_0 | exact y_top].
  - assert (M : (-149 <= mag radix2 y)%Z) by (apply mag_ge_bpow; exact T).
    assert (EC : c = (mag radix2 y - 53)%Z) by (unfold c, cexp, FLT_exp; lia).
    assert (G : format32 (b2 (mag radix2 y))) by (apply generic_format_bpow; unfold FLT_exp; lia).
    apply (mu_64 c); [exact c_low | apply mu_plus; [exact mu_y | apply mu_minus; [exact mu_y | exact mu_f]] |].
    pose proof y_top as Y. replace (c + 53)%Z with (mag radix2 y : Z) in * by lia. set (B := b2 (mag radix2 y)) in *.
    pose proof d_y as D0. pose proof (nearest B G) as D1. pose proof (nearest (- B) (generic_format_opp _ _ _ G)) as D2.
    apply Rabs_le_inv in Y. rewrite (Rabs_pos_eq (B - y)) in D1 by lra. rewrite (Rabs_left1 (- B - y)) in D2 by lra.
    apply Rabs_le_inv in D1. apply Rabs_le_inv in D2.
    destruct (Rle_or_lt 0 y) as [P | P].
    + rewrite (Rabs_pos_eq y P) in D0. apply Rabs_le_inv in D0. apply Rabs_le. lra.
    + rewrite (Rabs_left y P) in D0. apply Rabs_le_inv in D0. apply Rabs_le. lra. }
  (* the sum and its rounding lie on the same side of every binary64 number *)
  assert (below : forall (p : R), format64 p -> y < p -> s < p).
  { intros p. intros P H. apply Rnot_le_lt. intro Q. assert (p <= y); [| lra].
  apply round_ge_generic; [exact v64 | apply valid_rnd_N | exact P | exact Q]. }
  assert (above : forall (p : R), format64 p -> p < y -> p < s).
  { intros p. intros P H. apply Rnot_le_lt. intro Q. assert (y <= p); [| lra].
  apply round_le_generic; [exact v64 | apply valid_rnd_N | exact P | exact Q]. }
  (* the product of the two signs does not vanish *)
  assert (s_part : s - y = 0 \/ b2 (-752) <= Rabs (s - y)).
  { destruct Hb as [Z | B].
  - left. unfold y, s. rewrite Z, Rplus_0_r, (same a Fa). ring.
  - destruct (Req_dec (s - y) 0) as [Z | N]; [left; exact Z | right]. apply mu_big; [| exact N].
    assert (M : forall v : R, format64 v -> b2 (-700) <= Rabs v -> mu (-752) v).
    { intros v V H. apply (mu_down (cexp radix2 fexp64 v)); [| apply mu_format; exact V].
      assert (-699 <= mag radix2 v)%Z by (apply mag_ge_bpow; exact H). unfold cexp, FLT_exp. lia. }
    assert (S : mu (-752) s) by (apply mu_plus; apply M; try assumption; lra).
    apply mu_minus; [exact S | apply mu_round; [lia | exact S]]. }
  assert (sign_pos : forall (u v : R), b2 (-752) <= u -> b2 (-150) <= v -> 0 < RN64 (u * v)).
  { intros u v. intros U V. apply Rlt_le_trans with (b2 (-902)); [apply bpow_gt_0 |].
  apply round_ge_generic; [exact v64 | apply valid_rnd_N | apply generic_format_bpow; unfold FLT_exp; lia |].
  change (-902)%Z with (-752 + -150)%Z. rewrite bpow_plus. apply Rmult_le_compat; try apply bpow_ge_0; assumption. }
  assert (sign_neg : forall (u : R), u <= 0 -> RN64 u <= 0).
  { intros u. intro H. apply round_le_generic; [exact v64 | apply valid_rnd_N | apply generic_format_0 | exact H]. }
  split; [exact Fy | split; [exact d_same | split; [exact g_same |]]].
  pose proof Ff as F. pose proof (around y) as [A1 A2]. fold f in A1, A2.
  assert (Fs : format32 (up f)) by (apply generic_format_succ; [exact v32 | exact F]).
  assert (Fp : format32 (down f)) by (apply generic_format_pred; [exact v32 | exact F]).
  destruct (mid f F) as [P1 P2]. destruct (mid (down f) Fp) as [N1 N2].
  rewrite succ_pred in N1, N2 by (exact v32 || exact F).
  pose proof (bpow_gt_0 radix2 (-150)) as B0. pose proof (bpow_gt_0 radix2 (-752)) as B1.
  assert (K : forall g : R, format32 g -> RN32 g = g)
    by (intros g G; apply round_generic; [apply valid_rnd_N | exact G]).
  destruct A2 as [A2 | A2]; [destruct A1 as [A1 | A1] |].
  - (* no tie *)
    transitivity f; [| symmetry; apply near_f; [exact F | split; [apply above; assumption | apply below; assumption]]].
    destruct (Rlt_dec 0 _); [| reflexivity]. destruct (Rle_dec _ _) as [L1 | _]; [| reflexivity].
    destruct (Rle_dec _ _) as [L2 | _]; [| reflexivity].
    assert (G : format32 (2 * y - f)).
    { rewrite <- (Rle_antisym _ _ L1 L2). apply generic_format_round; [exact v32 | apply valid_rnd_N]. }
    destruct (Rtotal_order (2 * y - f) f) as [Q | [Q | Q]]; [| exact Q |].
    + pose proof (pred_ge_gt radix2 fexp32 _ _ G F Q). lra.
    + pose proof (succ_le_lt radix2 fexp32 _ _ F G Q). lra.
  - (* halfway to the number below *)
    assert (G : 2 * y - f = down f) by lra. assert (D : b2 (-150) <= - d) by (unfold d; lra). rewrite G, (K _ Fp).
    destruct (Rle_dec (down f) (down f)) as [_ | X]; [| exfalso; apply X; apply Rle_refl].
    destruct s_part as [Z | Z].
    + rewrite Z, Rmult_0_l, round_0 by apply valid_rnd_N. destruct (Rlt_dec 0 0); [lra |].
      replace s with y by lra. reflexivity.
    + destruct (Rle_or_lt (s - y) 0) as [S | S].
      * rewrite Rabs_left1 in Z by exact S. replace ((s - y) * d) with (- (s - y) * - d) by ring.
        destruct (Rlt_dec 0 _) as [_ | X]; [| exfalso; apply X; apply sign_pos; assumption].
        symmetry. apply near_f; [exact Fp |]. rewrite succ_pred by (exact v32 || exact F). split; [| lra].
        assert (Fq : format32 (down (down f))) by (apply generic_format_pred; [exact v32 | exact Fp]).
        destruct (mid _ Fq) as [Q1 Q2]. rewrite succ_pred in Q1, Q2 by (exact v32 || exact Fp).
        apply above; [exact Q1 | lra].
      * destruct (Rlt_dec 0 _) as [X | _].
        { exfalso. assert (RN64 ((s - y) * d) <= 0); [| lra]. apply sign_neg.
          replace ((s - y) * d) with (- ((s - y) * - d)) by ring.
          assert (0 <= (s - y) * - d) by (apply Rmult_le_pos; lra). lra. }
        symmetry. apply near_f; [exact F |]. split; [lra | apply below; [exact P1 | lra]].
  - (* halfway to the number above *)
    assert (G : 2 * y - f = up f) by lra. assert (D : b2 (-150) <= d) by (unfold d; lra). rewrite G, (K _ Fs).
    destruct (Rle_dec (up f) (up f)) as [_ | X]; [| exfalso; apply X; apply Rle_refl].
    destruct s_part as [Z | Z].
    + rewrite Z, Rmult_0_l, round_0 by apply valid_rnd_N. destruct (Rlt_dec 0 0); [lra |].
      replace s with y by lra. reflexivity.
    + destruct (Rle_or_lt 0 (s - y)) as [S | S].
      * rewrite Rabs_pos_eq in Z by exact S.
        destruct (Rlt_dec 0 _) as [_ | X]; [| exfalso; apply X; apply sign_pos; assumption].
        symmetry. apply near_f; [exact Fs |]. rewrite pred_succ by (exact v32 || exact F). split; [lra |].
        destruct (mid _ Fs) as [Q1 Q2]. apply below; [exact Q1 | lra].
      * destruct (Rlt_dec 0 _) as [X | _].
        { exfalso. assert (RN64 ((s - y) * d) <= 0); [| lra]. apply sign_neg.
          replace ((s - y) * d) with (- (- (s - y) * d)) by ring.
          assert (0 <= - (s - y) * d) by (apply Rmult_le_pos; lra). lra. }
        symmetry. apply near_f; [exact F |]. split; [apply above; [exact N1 | lra] | lra].
Qed.

Lemma narrow2_shape (a b : R) : narrow2 model_steps a b =
  let y := RN64 (a + b) in let f := narrow y in let g := RN64 (y + RN64 (y - f)) in
  let g' := if Rle_dec (narrow g) g then (if Rle_dec g (narrow g) then g else f) else f in
  if Rlt_dec (IZR 0 * b2 0) (RN64 (RN64 (RN64 (a - y) + b) * RN64 (y - f))) then g' else f.
Proof. reflexivity. Qed.

Theorem LOG32C_ROUND_proved : LOG32C_ROUND.
Proof.
  intros T a b (Fa & Fb & Hab & Hb). rewrite narrow2_shape. cbv zeta.
  destruct (steps a b Fa Fb Hab Hb) as (E0 & E1 & E2 & E3).
  rewrite (T _ E0), E1, E2, (lost a b Fa Fb Hab), Rmult_0_l.
  rewrite (T (2 * RN64 (a + b) - RN32 (RN64 (a + b)))).
  - exact E3.
  - rewrite <- E2. apply generic_format_round; [exact v64 | apply valid_rnd_N].
Qed.
