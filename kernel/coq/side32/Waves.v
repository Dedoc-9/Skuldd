(* Waves.v: the sides of ln, sine and cosine (SD_LOG, SD_SIN, SD_COS). The two numbers whose sum each text rounds are
   the same on whole numbers and on real numbers (log_pair, sin_pair, cos_pair; the walks are those of Same.v). The sum
   is within a stated part of the true value (raise32), so an answer that is apart from the true value has the side of
   the sum. A plain answer has the side that the sign of the input gives. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement.
From MKF.hypot32c Require Import IEEE.
From MKF.raise32 Require Import Steps RAISE32_Statement Round64 LogGoals LogParts SinGoals CosGoals Walk Link.
From MKF.raise32 Require Lands Final LogProof SinProof CosProof.
From MKF.log32 Require Log32.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert Three Same Plain Raised.
From MKF.side32 Require Import SD_Model SIDE32_Statement Near Exact Pair Roots.
Import ListNotations.
Open Scope R_scope.

(* a binary64 number that stands for the number of a finite pattern *)
Definition two_num (r : Z * Z) (q : R * R) : Prop := num (fst r) (fst q) 200 /\ num (snd r) (snd q) 200.
Lemma two_of (r : Z * Z) (p : b64 * b64) (q : R * R) : tri2 r p q 200 -> two_num r q.
Proof. intros [A B]. split; [exists (fst p); exact A | exists (snd p); exact B]. Qed.
Lemma n_up (p : Z) (v : R) (e f : Z) : num p v e -> (e <= f)%Z -> num p v f.
Proof. intros (b & A) H. exists b. exact (t_up _ _ _ _ _ A H). Qed.
Lemma tri_in (u : Z) (f : Z) : fin32 u -> Rabs (real32 u) <= bpow radix2 f -> tri (widen32 u) (up32 u) (real32 u) f.
Proof.
  intros [W F] B. destruct (up_ok u F) as (A & V & _).
  exact (conj (SFC_Proof.s_up u W) (conj A (conj V B))).
Qed.

(* ---- ln ---- *)

Lemma log_pair (u : Z) : fin32 u -> 0 < real32 u ->
  two_num (lg_parts whole_steps (widen32 u)) (lg_parts model_steps (real32 u)).
Proof.
  intros Fu P. pose proof (ln_in u P) as D. change (ln_range (real32 u)) with (pos32 (real32 u)) in D.
  assert (X : tri (widen32 u) (up32 u) (real32 u) 128)
    by (apply (tri_in u 128 Fu); destruct D as [_ [D1 D2]]; rewrite Rabs_pos_eq by lra; lra).
  set (p := widen32 u) in *. set (f := up32 u) in *. set (x := real32 u) in *. clearbody p f x. clear Fu P u.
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
  apply (two_of _ (lg_parts Is f)). unfold lg_parts; cbv zeta; unfold Steps.look, Steps.whole. split; cbn [fst snd]; tws.
Qed.

(* the true value of ln is 0 or at least 2^-24 in size *)
Lemma ln_away (u : Z) : fin32 u -> 0 < real32 u -> u <> ONE32 -> b2 (-24) <= Rabs (ln (real32 u)).
Proof.
  intros F P N. destruct (positive u F P) as [R V]. unfold PINF32, ONE32 in *. apply (ln_low _ P).
  rewrite V, <- one_below, <- one_above. destruct (Z_lt_le_dec u 1065353216); [left | right]; apply worth_le; lia.
Qed.

Lemma sided_one (r : R) (u : Z) : fin32 u -> real32 u = r -> sided r (u, EXACT).
Proof.
  intros F <-. pose proof (most u F). apply sided_from; [exact F | | right; right; exact (conj eq_refl eq_refl) | lra |].
  - left. symmetry. apply round_generic; [apply valid_rnd_DN | exact (proj1 (real_in u))].
  - intros _ N. exfalso. apply N. reflexivity.
Qed.

Theorem SD_LOG_proved : SD_LOG.
Proof.
  intros u F P H. destruct EV_LOG_proved as (_ & _ & _ & _ & R). destruct (R u F P) as [B _]. pose proof (ln_in u P) as D.
  specialize (B D). specialize (H D). destruct (Z.eq_dec u ONE32) as [-> | N].
  - assert (E : S_log32c ONE32 = (0%Z, EXACT)) by (vm_compute; reflexivity).
    assert (V : real32 ONE32 = 1).
    { destruct (positive _ F P) as [_ V]. rewrite V. exact one_is. }
    rewrite E, V, ln_1. apply exact_zero. left. reflexivity.
  - specialize (H N). destruct (positive u F P) as [Rg _].
    assert (A : ask log_sides u = None) by (clear - Rg N; unfold ONE32 in N; table).
    assert (E : S_log32c u = (W_log32c u, log_side u (W_log32c u)))
      by (unfold S_log32c, with_side; rewrite A; reflexivity).
    rewrite E. clear E A.
    assert (V : real32 (W_log32c u) = RN32 (lg_sum (real32 u))).
    { assert (E : W_log32c u = path1 (G_log32c whole_steps) u) by (apply by_core; clear - Rg; asked). rewrite E.
      rewrite (core_value ln_range (@G_log32c) g_log32c u same_log32c LOG32C_LINK_proved
        (proj1 (proj2 (proj1 (proj2 (proj2 (proj2 (proj2 (proj2 (proj2 Final.RAISE32_proved)))))))) ) F D).
      exact (LogProof.answer _ T32_proof D). }
    pose proof (log_pair u F P) as [N1 N2]. pose proof (LogProof.LOG32C_PAIR_proved _ D) as Pr.
    pose proof (LogProof.LOG32C_BOUND_proved _ D) as Bd. unfold lg_sum in V, Bd. unfold log_side.
    destruct (lg_parts model_steps (real32 u)) as [a b]. cbn [fst snd] in N1, N2.
    pose proof (rest_ok a b Pr) as Rs. rewrite <- V in Rs. destruct Pr as (Fa & Fb & Hab & _).
    pose proof (ln_away u F P N) as Aw.
    apply (pair_sided _ a b _ log_clear); [exact (n_up _ _ _ 400 N1 ltac:(discriminate)) |
      exact (n_up _ _ _ 400 N2 ltac:(discriminate)) | exact Fa | exact Fb | exact Hab | exact Rs | exact B | | exact H | |].
    + apply (near_true lg_err); [unfold lg_err; pw; lra | unfold lg_err, log_clear; pw; lra | exact Bd].
    + destruct D as [Fm [D1 D2]]. pose proof (Log32.ln_range _ Fm D1 D2) as L. rewrite <- top_worth.
      rewrite (worth_is 2139095039 16777215 253 ltac:(discriminate) eq_refl). change (253 - 149)%Z with 104%Z. pw. lra.
    + intro Q. exfalso. refine (faith_zero _ _ (proj1 (proj2 B)) _ Q). apply Rle_trans with (2 := Aw).
      apply bpow_le. discriminate.
Qed.

(* ---- sine ---- *)

Lemma sin_pair (u : Z) : fin32 u -> sine_range (real32 u) ->
  two_num (sin_parts whole_steps (widen32 u)) (sin_parts model_steps (real32 u)).
Proof.
  intros Fu [_ D].
  assert (X : tri (widen32 u) (up32 u) (real32 u) 1).
  { apply (tri_in u 1 Fu). apply Rle_trans with (1 := D). change (bpow radix2 1) with 2. pw. lra. }
  apply (two_of _ (sin_parts Is (up32 u))). unfold sin_parts. cbv zeta.
  assert (C : tri2 (sc_core Ws (o_abs (s_ops Ws) (widen32 u)) (s_dy Ws (0, 0)%Z))
                (sc_core Is (o_abs (s_ops Is) (up32 u)) (s_dy Is (0, 0)%Z))
                (sc_core Ms (o_abs (s_ops Ms) (real32 u)) (s_dy Ms (0, 0)%Z)) 200) by (apply core_tri; tws).
  eapply lt2_tri; [exact X | exact (t_dyc (0, 0)%Z eq_refl) | exact (turn_tri _ _ _ _ C) | exact C].
Qed.

Lemma sin_ask (u : Z) : fin32 u -> sine_range (real32 u) -> real32 u <> 0 -> ask sin_sides u = None.
Proof.
  intros F D N. apply (sin_in u F) in D.
  assert (N0 : u <> 0%Z) by (intros ->; apply N; vm_compute; reflexivity).
  assert (N1 : u <> 2147483648%Z) by (intros ->; apply N; vm_compute; reflexivity). clear - D N0 N1. table.
Qed.
Lemma cos_ask (u : Z) : fin32 u -> cosine_range (real32 u) -> real32 u <> 0 -> ask cos_sides u = None.
Proof.
  intros F D N. apply (cos_in u F) in D.
  assert (N0 : u <> 0%Z) by (intros ->; apply N; vm_compute; reflexivity).
  assert (N1 : u <> 2147483648%Z) by (intros ->; apply N; vm_compute; reflexivity). clear - D N0 N1. table.
Qed.

(* the sign of a finite pattern that is not a zero *)
Lemma sign_of (u : Z) : fin32 u -> real32 u <> 0 ->
  (0 < real32 u /\ (u <? 2147483648)%Z = true) \/ (real32 u < 0 /\ (u <? 2147483648)%Z = false).
Proof.
  intros F N. destruct (key_form u F) as (a & Ha & [(E & _ & V & _) | (E & _ & V & _)]); unfold PINF32 in Ha;
    pose proof (worth_0 a ltac:(lia)) as A0; [left | right]; (split; [lra |]); destruct (Z.ltb_spec u 2147483648); lia.
Qed.
Lemma waves_low (r : R) : Rabs r <= 1 -> - FMAX32 <= r.
Proof.
  intro H. apply Rabs_le_inv in H. rewrite <- top_worth.
  rewrite (worth_is 2139095039 16777215 253 ltac:(discriminate) eq_refl). change (253 - 149)%Z with 104%Z. pw. lra.
Qed.

Lemma sin_beside (u : Z) : fin32 u -> sine_range (real32 u) -> fin32 (W_sin32c u) /\
  faithful32 (sin (real32 u)) (real32 (W_sin32c u)).
Proof.
  intros F D. destruct EV_SIN_proved as (_ & _ & _ & C). destruct (C u F D) as [B R].
  destruct (Rle_or_lt (Rabs (real32 u)) (b2 (-12))) as [S | S].
  - assert (R' : right32 (sin (real32 u)) (neg32 u) (W_sin32c u)) by (apply R; intros [_ L]; exfalso; lra).
    destruct (of_right _ _ _ R') as [(_ & G & V & _) | (O & _)].
    + split; [exact G |]. rewrite V. apply rn_faithful.
    + exfalso. pose proof (low_top 1 ltac:(pw; lra)). pose proof (SIN_bound (real32 u)) as K.
      apply Rabs_le in K. lra.
  - destruct (B (conj D S)) as (G & Fr & _). exact (conj G Fr).
Qed.

Theorem SD_SIN_proved : SD_SIN.
Proof.
  intros u F D H. specialize (H D). destruct (sin_beside u F D) as [G Fr].
  assert (Low : - FMAX32 <= sin (real32 u)) by (apply waves_low, Rabs_le; exact (SIN_bound (real32 u))).
  destruct (Req_dec (real32 u) 0) as [Z0 | N].
  - rewrite Z0, sin_0. pose proof (zeros u F Z0) as Zs.
    assert (E : S_sin32c u = (u, EXACT)) by (destruct Zs as [-> | ->]; vm_compute; reflexivity).
    rewrite E. apply exact_zero. exact Zs.
  - assert (E : S_sin32c u = (W_sin32c u, sin_side u (W_sin32c u)))
      by (unfold S_sin32c, with_side; rewrite (sin_ask u F D N); reflexivity).
    rewrite E. clear E. unfold sin_side, by_sign. destruct (Z.eqb_spec (W_sin32c u) u) as [Q | Q].
    + rewrite Q in *. apply sided_from; [exact F | exact Fr | | exact Low | intro Z0; exfalso; exact (N Z0)].
      destruct (sign_of u F N) as [[S ->] | [S ->]].
      * right. left. split; [reflexivity | exact (sin_lt_x _ S)].
      * left. split; [reflexivity |]. pose proof (sin_lt_x (- real32 u) ltac:(lra)) as K. rewrite sin_neg in K. lra.
    + specialize (H Q).
      assert (S : b2 (-12) < Rabs (real32 u)) by (apply Rnot_le_lt; intro S; exact (Q (sin_small u F S))).
      assert (D' : sin_range (real32 u)) by (destruct D as [D1 D2]; exact (conj D1 (conj S D2))).
      assert (V : real32 (W_sin32c u) = RN32 (sin_sum (real32 u))).
      { rewrite (sin_core u F D).
        rewrite (core_value sine_range (@G_sin32c) g_sin32c u same_sin32c SIN32C_LINK_proved
          (proj1 (proj2 (proj2 (proj1 (proj2 (proj2 (proj2 (proj2 (proj2 (proj2 Final.RAISE32_proved)))))))))) F D).
        exact (SinProof.answer _ T32_proof D'). }
      pose proof (sin_pair u F D) as [N1 N2]. pose proof (SinProof.SIN32C_PAIR_proved _ D') as Pr.
      pose proof (SinProof.SIN32C_BOUND_proved _ D') as Bd. unfold sin_sum in V, Bd.
      destruct (sin_parts model_steps (real32 u)) as [a b]. cbn [fst snd] in N1, N2.
      pose proof (rest_ok a b Pr) as Rs. rewrite <- V in Rs. destruct Pr as (Fa & Fb & Hab & _).
      apply sided_from; [exact G | exact Fr | | exact Low |].
      * apply (apart_told _ (a + b) _ wave_clear).
        -- exact (pair_ok _ a b _ (n_up _ _ _ 400 N1 ltac:(discriminate)) (n_up _ _ _ 400 N2 ltac:(discriminate)) Fa Fb Hab G Rs).
        -- apply (near_true sn_err); [unfold sn_err; pw; lra | unfold sn_err, wave_clear; pw; lra | exact Bd].
        -- exact H.
      * intro Z0. exfalso. refine (faith_zero _ _ Fr _ Z0). apply Rle_trans with (b2 (-26)); [apply bpow_le; discriminate |].
        apply floor_26. destruct D as [_ D]. revert D S. pw. lra.
Qed.

(* ---- cosine ---- *)

Lemma cos_pair (u : Z) : fin32 u -> cosine_range (real32 u) ->
  two_num (cos_parts whole_steps (widen32 u)) (cos_parts model_steps (real32 u)).
Proof.
  intros Fu [_ D].
  assert (X : tri (widen32 u) (up32 u) (real32 u) 2).
  { apply (tri_in u 2 Fu). apply Rle_trans with (1 := D). change (bpow radix2 2) with 4. pw. lra. }
  apply (two_of _ (cos_parts Is (up32 u))). unfold cos_parts. cbv zeta.
  assert (H : tri (o_sub (s_ops Ws) (s_dy Ws (105414357, -26)%Z) (o_abs (s_ops Ws) (widen32 u)))
                  (o_sub (s_ops Is) (s_dy Is (105414357, -26)%Z) (o_abs (s_ops Is) (up32 u)))
                  (o_sub (s_ops Ms) (s_dy Ms (105414357, -26)%Z) (o_abs (s_ops Ms) (real32 u))) 3) by tws.
  eapply le2_tri; [tw | tw | split; cbn [fst snd]; tws |].
  eapply lt2_tri; [exact H | tw | apply turn_tri | ]; apply core_tri; tws.
Qed.

(* the true value of the cosine in the range is at least 2^-26 in size (cos_low of Raised.v, its bound kept) *)
Lemma cos_away (x : R) : cosine_range x -> b2 (-26) <= Rabs (cos x).
Proof.
  intros [F H].
  assert (C : cos x = sin (PI / 2 - Rabs x)).
  { rewrite sin_shift. unfold Rabs. destruct (Rcase_abs x); [rewrite cos_neg |]; reflexivity. }
  rewrite C. apply floor_26. pose proof CosProof.half_pi as P. apply Rabs_le_inv in P.
  unfold CosProof.HP, CosProof.LP in P.
  assert (Fa : format32 (Rabs x)) by (apply generic_format_abs; exact F). pose proof (Rabs_pos x) as X0.
  set (y := Rabs x) in *. revert P H. pw. intros P H. destruct (Rle_or_lt (1 / 16) y) as [Y | Y].
  - pose proof (CosProof.far y Fa Y) as D. unfold CosProof.HP in D. revert D. pw.
    intro D. destruct (Rle_or_lt 0 (105414357 * / 67108864 - y)) as [S | S].
    + rewrite Rabs_pos_eq in D by exact S. rewrite Rabs_pos_eq by lra. lra.
    + rewrite Rabs_left in D by exact S. rewrite Rabs_left1 by lra. lra.
  - rewrite Rabs_pos_eq by lra. lra.
Qed.
Lemma cos_below (x : R) : cosine_range x -> x <> 0 -> cos x < 1.
Proof.
  intros [_ H] N. replace x with (2 * (x / 2)) by field. rewrite cos_2a_sin.
  assert (S : sin (x / 2) <> 0).
  { pose proof PI2_1 as P1. pose proof PI_RGT_0 as P0. revert H. pw. intro H. apply Rabs_le_inv in H.
    pose proof CosProof.half_pi as P. apply Rabs_le_inv in P. unfold CosProof.HP, CosProof.LP in P. revert P. pw. intro P.
    destruct (Rlt_or_le 0 x) as [X | X].
    - pose proof (sin_gt_0 (x / 2) ltac:(lra) ltac:(lra)). lra.
    - pose proof (sin_gt_0 (- (x / 2)) ltac:(lra) ltac:(lra)) as K. rewrite sin_neg in K. lra. }
  pose proof (Rsqr_pos_lt _ S) as K. unfold Rsqr in K. lra.
Qed.

Theorem SD_COS_proved : SD_COS.
Proof.
  intros u F D H. specialize (H D). destruct EV_COS_proved as (_ & _ & C). destruct (C u F D) as [B _].
  destruct (B D) as (G & Fr & _). clear B C.
  assert (Low : - FMAX32 <= cos (real32 u)) by (apply waves_low, Rabs_le; exact (COS_bound (real32 u))).
  assert (V1 : real32 ONE32 = 1).
  { destruct (key_form ONE32 (fin_at ONE32 ltac:(unfold ONE32, PINF32; lia))) as (a & Ha & [(E & _ & V & _) | (E & _)]).
    - rewrite V, <- E. exact one_is.
    - exfalso. unfold ONE32, PINF32 in *. lia. }
  destruct (Req_dec (real32 u) 0) as [Z0 | N].
  - assert (E : S_cos32c u = (ONE32, EXACT)) by (destruct (zeros u F Z0) as [-> | ->]; vm_compute; reflexivity).
    rewrite E, Z0, cos_0. apply sided_one; [| exact V1]. apply fin_at. unfold ONE32, PINF32. lia.
  - assert (E : S_cos32c u = (W_cos32c u, cos_side u (W_cos32c u)))
      by (unfold S_cos32c, with_side; rewrite (cos_ask u F D N); reflexivity).
    rewrite E. clear E. unfold cos_side.
    assert (Nz : real32 (W_cos32c u) = 0 -> False).
    { intro Q. refine (faith_zero _ _ Fr _ Q). apply Rle_trans with (2 := cos_away _ D). apply bpow_le. discriminate. }
    destruct (Z.eqb_spec (W_cos32c u) ONE32) as [Q | Q].
    + rewrite Q in *. apply sided_from; [exact G | exact Fr | | exact Low | intro Z0; exfalso; exact (Nz Z0)].
      right. left. split; [reflexivity |]. rewrite V1. exact (cos_below _ D N).
    + specialize (H Q).
      assert (V : real32 (W_cos32c u) = RN32 (cos_sum (real32 u))).
      { rewrite (cos_core u F D).
        rewrite (core_value cosine_range (@G_cos32c) g_cos32c u same_cos32c COS32C_LINK_proved
          (proj2 (proj2 (proj2 (proj1 (proj2 (proj2 (proj2 (proj2 (proj2 (proj2 Final.RAISE32_proved)))))))))) F D).
        exact (CosProof.answer _ T32_proof D). }
      pose proof (cos_pair u F D) as [N1 N2]. pose proof (CosProof.COS32C_PAIR_proved _ D) as Pr.
      pose proof (CosProof.COS32C_BOUND_proved _ D) as Bd. unfold cos_sum in V, Bd.
      destruct (cos_parts model_steps (real32 u)) as [a b]. cbn [fst snd] in N1, N2.
      pose proof (rest_ok a b Pr) as Rs. rewrite <- V in Rs. destruct Pr as (Fa & Fb & Hab & _).
      apply sided_from; [exact G | exact Fr | | exact Low | intro Z0; exfalso; exact (Nz Z0)].
      apply (apart_told _ (a + b) _ wave_clear).
      * exact (pair_ok _ a b _ (n_up _ _ _ 400 N1 ltac:(discriminate)) (n_up _ _ _ 400 N2 ltac:(discriminate)) Fa Fb Hab G Rs).
      * apply (near_true cs_err); [unfold cs_err; pw; lra | unfold cs_err, wave_clear; pw; lra | exact Bd].
      * exact H.
Qed.
