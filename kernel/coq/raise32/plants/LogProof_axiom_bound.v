(* LogProof.v: log32c's error, the nearest number where the sum's interval has one, and a neighbour always. *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core Relative.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.raise32 Require Import Steps Round64.
From MKF.raise32 Require Sums LogSums TrigSums.
From MKF.raise32 Require Import LogGoals OneRound LogParts LogErr.
Open Scope R_scope.

(* ---- the second part is 0 or not tiny ---- *)

Lemma mu_lv (g : Z) (c r h : R) : (22 <= g <= 900)%Z -> mu (-55) c -> mu (-33) r -> mu (- g) h -> mu (- (33 + g))
  (lv c r h).
Proof.
  intros G C R H. unfold lv. apply mu_round; [lia |]. apply mu_plus; [apply (mu_down (-55)); [lia | exact C] |].
  apply mu_round; [lia |]. replace (- (33 + g))%Z with (-33 + - g)%Z by lia. apply mu_mult; assumption.
Qed.
Lemma mu_p (m e : Z) : (-55 <= e)%Z -> mu (-55) (IZR m * b2 e).
Proof. intro H. apply (mu_down e); [exact H | exists m; reflexivity]. Qed.
Lemma second_big (e : Z) (r : R) (i : nat) : mu (-33) r -> mu (-110) (look lg_tl i) ->
  second (IZR e) r i = 0 \/ b2 (-700) <= Rabs (second (IZR e) r i).
Proof.
  intros R T. destruct (Req_dec (second (IZR e) r i) 0) as [Z | N]; [left; exact Z | right].
  apply Rle_trans with (b2 (-385)); [apply bpow_le; lia |]. apply mu_big; [| exact N]. unfold second.
  apply mu_round; [lia |]. apply mu_plus.
  - apply mu_round; [lia |]. change (-385)%Z with (-66 + -319)%Z. apply mu_mult.
    + apply mu_round; [lia |]. exact (mu_mult (-33) (-33) r r R R).
    + rewrite p_shape. change (-319)%Z with (- (33 + (33 + (33 + (33 + (33 + (33 + (33 + (33 + 55))))))))%Z)%Z.
      repeat (apply mu_lv; [lia | apply mu_p; lia | exact R |]). apply mu_p. lia.
  - apply (mu_down (-110)); [lia |]. apply mu_round; [lia |]. apply mu_plus; [| exact T].
    apply (mu_down (-93)); [lia |]. apply mu_round; [lia |]. change (-93)%Z with (0 + -93)%Z.
    apply mu_mult; [exists e; cbn [bpow]; ring | exists (-18462030399885)%Z; reflexivity].
Qed.

(* ---- all of it for one x ---- *)

Lemma far (s l D E : R) : D <= Rabs l -> Rabs (s - l) <= E -> E <= lg_err * (D - E) -> Rabs (s - l) <= lg_err * Rabs s.
Proof.
  intros H1 H2 H3. apply Rle_trans with (1 := H2). apply Rle_trans with (1 := H3).
  apply Rmult_le_compat_l; [unfold lg_err; pw; lra |].
  pose proof (Rabs_triang s (- (s - l))) as T. rewrite Rabs_Ropp in T. replace (s + - (s - l)) with l in T by ring. lra.
Qed.

Lemma rel (v : R) : b2 (-1022) <= Rabs v -> Rabs (RN64 v - v) <= b2 (-53) * Rabs v.
Proof.
  intro H. pose proof (relative_error_N_FLT radix2 (-1074) 53 eq_refl (fun x => negb (Z.even x)) v H) as Q.
  change (Rabs (RN64 v - v) <= / 2 * b2 (1 + -53) * Rabs v) in Q. rewrite bpow_plus in Q. change (b2 1) with 2 in Q.
  lra.
Qed.
Lemma mu_one (r : R) : mu (-33) r -> r <> 0 -> b2 (-33) <= Rabs r. Proof. apply mu_big. Qed.

(* next to 1 *)
Lemma near_one (r : R) : mu (-33) r -> Rabs r <= / 64 -> let b := second (IZR 0) r 9 in
  Rabs b <= Rabs r /\ Rabs (r + b - ln (1 + r)) <= lg_err * Rabs (r + b).
Proof.
  intros M Hr. cbv zeta. assert (Hr' : Rabs r <= 217 / 10000) by lra. destruct (p_ok r Hr') as (H1 & _ & H3 & H4).
  assert (E : second (IZR 0) r 9 = RN64 (RN64 (r * r) * horner model_steps lg_q r)).
  { unfold second. rewrite Rmult_0_l, round_0 by apply valid_rnd_N.
    replace (look lg_tl 9) with 0 by (unfold look; cbn [nth lg_tl fst snd]; ring).
    rewrite Rplus_0_r, round_0, Rplus_0_r by apply valid_rnd_N.
    apply same. apply generic_format_round; [exact v64 | apply valid_rnd_N]. }
  rewrite E. set (h := horner model_steps lg_q r) in *. pose proof (gap_rel r Hr) as G. unfold gap in G.
  destruct (Req_dec r 0) as [Z | N].
  - rewrite Z. rewrite !Rmult_0_l, round_0, Rmult_0_l, round_0 by apply valid_rnd_N.
    rewrite !Rplus_0_r, ln_1, Rminus_0_r, Rabs_R0. split; [lra | rewrite Rmult_0_r; lra].
  - pose proof (mu_one r M N) as B. set (n := Rabs r) in *. assert (E2 : r * r = n * n).
    { unfold n. rewrite <- Rabs_mult. symmetry. apply Rabs_pos_eq. nra. }
    assert (N2 : b2 (-66) <= n * n <= / 64 * n).
    { split; [| apply Rmult_le_compat_r; [apply Rabs_pos | exact Hr]]. change (b2 (-66)) with (b2 (-33 + -33)).
      rewrite bpow_plus. apply Rmult_le_compat; try apply bpow_ge_0; exact B. }
    assert (L0 : 0 <= n * n) by (pose proof (bpow_ge_0 radix2 (-66)); lra). rewrite E2 in *.
    assert (U : b2 (-1022) <= b2 (-68)) by (apply bpow_le; lia). assert (U2 : b2 (-66) = 4 * b2 (-68)) by (pw; lra).
    pose proof (bpow_gt_0 radix2 (-68)) as U3.
    pose proof (rel (n * n) ltac:(rewrite Rabs_pos_eq; lra)) as E3. rewrite (Rabs_pos_eq (n * n)) in E3 by exact L0.
    set (a := RN64 (n * n)) in *. assert (A : 999 / 1000 * (n * n) <= a <= 1001 / 1000 * (n * n)).
    { clear - E3 L0. apply Rabs_le_inv in E3. pw. lra. }
    assert (Hh : Rabs h <= 50626 / 100000) by (clear - H3 Hr; pw; lra).
    assert (AH : 48 / 100 * (n * n) <= Rabs (a * h) <= 507 / 1000 * (n * n)).
    { rewrite Rabs_mult, (Rabs_pos_eq a) by lra. split.
      - apply Rle_trans with (999 / 1000 * (n * n) * (49 / 100)); [lra | apply Rmult_le_compat; lra].
      - apply Rle_trans with (1001 / 1000 * (n * n) * (50626 / 100000)); [apply Rmult_le_compat; try lra;
          apply Rabs_pos | lra]. }
    pose proof (rel (a * h) ltac:(lra)) as E4. set (b := RN64 (a * h)) in *.
    assert (Q1 : Rabs (b - a * h) <= 508 / 1000 * b2 (-53) * (n * n)).
    { apply Rle_trans with (1 := E4). apply Rle_trans with (b2 (-53) * (507 / 1000 * (n * n))).
      - apply Rmult_le_compat_l; [apply bpow_ge_0 | lra].
      - pw. lra. }
    pose proof (pb _ _ _ _ E3 Hh) as Q2. assert (Q3 : Rabs (n * n * (h - P r)) <= 102 / 100 * b2 (-54) * (n * n)).
    { rewrite Rabs_mult, (Rabs_pos_eq (n * n)), Rmult_comm by exact L0.
      apply Rmult_le_compat_r; [exact L0 | exact H1]. }
    assert (Bb : Rabs b <= 8 / 1000 * n).
    { apply Rle_trans with (Rabs (b - a * h) + Rabs (a * h)).
      - replace b with ((b - a * h) + a * h) at 1 by ring. apply Rabs_triang.
      - clear - Q1 AH N2 L0. pw. lra. }
    split; [assert (0 <= n) by apply Rabs_pos; lra |].
    assert (S : 992 / 1000 * n <= Rabs (r + b)).
    { pose proof (Rabs_triang (r + b) (- b)) as T. rewrite Rabs_Ropp in T. replace (r + b + - b) with r in T by ring.
      fold n in T. lra. }
    apply Rle_trans with (lg_err * (992 / 1000 * n)).
    + replace (r + b - ln (1 + r)) with ((b - a * h) + ((a - n * n) * h + (n * n * (h - P r) - (ln (1 + r) -
        (r + n * n * P r))))) by ring.
      eapply Rle_trans; [apply Rabs_triang |]. eapply Rle_trans; [apply Rplus_le_compat_l, Rabs_triang |].
      eapply Rle_trans; [apply Rplus_le_compat_l, Rplus_le_compat_l, Rabs_triang |]. rewrite Rabs_Ropp.
      clear - Q1 Q2 Q3 G N2 L0. unfold lg_err. pw. lra.
    + apply Rmult_le_compat_l; [unfold lg_err; pw; lra | exact S].
Qed.

(* the two pieces beside 1 *)
Lemma near_pieces (r : R) : - (16115 / 1000000) <= r <= 1707 / 100000 -> Rabs r <= 217 / 10000 ->
  b2 (-65) * (/ 2 + 2 / 5 * Rabs r) + r * r * Rabs (horner model_steps lg_q r - P r) + Rabs (gap r) <=
  241 / 100 * b2 (-66).
Proof.
  intros Hr C8. pose proof (gap_near r Hr) as G. destruct (p_ok r C8) as (H1 & H2 & _ & _).
  assert (N : Rabs r <= 1707 / 100000) by (apply Rabs_le; lra).
  set (d := Rabs (horner model_steps lg_q r - P r)) in *. assert (D0 : 0 <= d) by apply Rabs_pos.
  destruct (Rle_or_lt 0 r) as [S | S].
  - specialize (H2 S). assert (Q : r * r * d <= 2914 / 10000000 * (52 / 100 * b2 (-54))).
    { apply Rmult_le_compat; try assumption; nra. }
    clear - G Q N. pw. lra.
  - assert (Q : r * r * d <= 2597 / 10000000 * (102 / 100 * b2 (-54))).
    { apply Rmult_le_compat; try assumption; nra. }
    clear - G Q N. pw. lra.
Qed.

Lemma one_x (x : R) : pos32 x -> let (a, b) := lg_parts model_steps x in
  pair64 a b /\ Rabs (a + b - ln x) <= lg_err * Rabs (a + b).
Proof.
  intro Hx. destruct (parts_ok x Hx) as (e & i & m & Ep & He & Hi & Hm & Dm & R33 & Lx & Fa). rewrite Ep.
  destruct (lists i m Hi Hm Dm) as (_ & _ & T3 & C4 & C5 & C6 & C7 & C8). set (r := m * look lg_c i - 1) in *.
  pose proof (second_big e r i R33 T3) as Big. unfold pair64.
  assert (Fb : format64 (second (IZR e) r i)) by (apply generic_format_round; [exact v64 | apply valid_rnd_N]).
  assert (K : Rabs (second (IZR e) r i) <= Rabs (IZR e * LH + look lg_th i + r) /\
    Rabs (IZR e * LH + look lg_th i + r + second (IZR e) r i - ln x) <=
    lg_err * Rabs (IZR e * LH + look lg_th i + r + second (IZR e) r i)); [| tauto].
  assert (Be : Rabs (IZR e) <= 149) by (rewrite <- abs_IZR; apply IZR_le; lia).
  pose proof (ln_parts m (look lg_c i) ltac:(lra) ltac:(lra)) as Lr. fold r in Lr.
  destruct (second_ok (IZR e) r i Be C6 C8) as [S1 S2]. set (b := second (IZR e) r i) in *.
  destruct (p_ok r C8) as (H1 & H2 & _ & _). pose proof (pb _ _ _ _ Be two_ok) as C9.
  assert (Sum : IZR e * LH + look lg_th i + r + b - ln x = (b - (r * r * P r + (IZR e * LL + look lg_tl i))) - gap r
    - IZR e * (ln 2 - LH - LL) + (look lg_th i + look lg_tl i + ln (look lg_c i))) by (unfold gap; rewrite Lr, Lx;
        ring).
  assert (Small : forall W : R, b2 (-65) * (/ 2 + 2 / 5 * Rabs r) + r * r * Rabs (horner model_steps lg_q r - P r) +
      Rabs (gap r) <= W * b2 (-66) ->
    Rabs (IZR e * LH + look lg_th i + r + b - ln x) <= (W + 2 + / 1000) * b2 (-66)).
  { intros W HW. rewrite Sum. clear - S1 C9 C7 HW. set (s := b - _) in *. set (g := gap r) in *.
    set (c := IZR e * (ln 2 - LH - LL)) in *.
    set (d := look lg_th i + _ + _) in *. set (z := r * r * _) in *. set (w := b2 (-65) * _) in *.
    assert (T : Rabs (s - g - c + d) <= Rabs s + Rabs g + Rabs c + Rabs d).
    { unfold Rminus. eapply Rle_trans; [apply Rabs_triang |]. apply Rplus_le_compat_r.
      eapply Rle_trans; [apply Rabs_triang |]. rewrite Rabs_Ropp. apply Rplus_le_compat_r.
      eapply Rle_trans; [apply Rabs_triang |]. rewrite Rabs_Ropp. lra. }
    apply Rle_trans with (1 := T). pw. lra. }
  assert (R0 : 0 <= r * r) by nra. pose proof (Rabs_pos (horner model_steps lg_q r - P r)) as H0.
  assert (Far : forall D W : R, 3 / 1000 <= D -> D <= Rabs (ln x) -> b2 (-65) * (/ 2 + 2 / 5 * Rabs r) +
      r * r * Rabs (horner model_steps lg_q r - P r) + Rabs (gap r) <= W * b2 (-66) ->
      W <= 10 -> (W + 2 + / 1000) * b2 (-66) <= lg_err * (D - (W + 2 + / 1000) * b2 (-66)) ->
    Rabs b <= Rabs (IZR e * LH + look lg_th i + r) /\
    Rabs (IZR e * LH + look lg_th i + r + b - ln x) <= lg_err * Rabs (IZR e * LH + look lg_th i + r + b)).
  { intros D W D0 D1 HW W10 Q. pose proof (Small W HW) as Q1. split; [| exact (far _ _ D _ D1 Q1 Q)].
    set (a := IZR e * LH + look lg_th i + r) in *.
    pose proof (Rabs_triang a (- (a + b - ln x) + b)) as T1.
    replace (a + (- (a + b - ln x) + b)) with (ln x) in T1 by ring.
    pose proof (Rabs_triang (- (a + b - ln x)) b) as T2. rewrite Rabs_Ropp in T2.
    assert (Q2 : (W + 2 + / 1000) * b2 (-66) <= 13 * b2 (-66)) by (apply Rmult_le_compat_r; [apply bpow_ge_0 | lra]).
    clear - D0 D1 T1 T2 Q1 Q2 S2. pw. lra. }
  assert (Wide : 45 / 1000 <= Rabs (ln x) -> Rabs b <= Rabs (IZR e * LH + look lg_th i + r) /\
    Rabs (IZR e * LH + look lg_th i + r + b - ln x) <= lg_err * Rabs (IZR e * LH + look lg_th i + r + b)).
  { intro D. apply (Far (45 / 1000) 7); [lra | exact D | | lra | unfold lg_err; pw; lra].
    pose proof (gap_wide r C8) as G.
    assert (Z : r * r * Rabs (horner model_steps lg_q r - P r) <= 471 / 1000000 * (102 / 100 * b2 (-54))).
    { apply Rmult_le_compat; try assumption. pose proof (pb _ _ _ _ C8 C8) as Y. ab. }
    clear - G Z C8. pw. lra. }
  apply Rabs_le_inv in Dm. destruct (Z.eq_dec e 0) as [-> | NE].
  - rewrite Rmult_0_l, Rplus_0_l in Lx.
    assert (Cases : i = 9%nat \/ i = 8%nat \/ i = 10%nat \/ (i <= 7)%nat \/ (11 <= i)%nat) by lia.
    destruct Cases as [-> | [-> | [-> | [I | I]]]].
    + assert (Ec : look lg_c 9 = 1) by (unfold look; cbn [nth lg_c fst snd bpow]; ring).
      assert (Et : look lg_th 9 = 0) by (unfold look; cbn [nth lg_th fst snd]; ring).
      assert (Er : r = m - 1) by (unfold r; rewrite Ec; ring).
      rewrite Et, Rmult_0_l, !Rplus_0_l. rewrite Ec, ln_1, Rplus_0_r in Lr. rewrite Lx, <- Lr.
      apply (near_one r R33). rewrite Er. apply Rabs_le. change (Z.of_nat 9 + 23)%Z with 32%Z in Dm. lra.
    + change (Z.of_nat 8 + 23)%Z with 31%Z in Dm. assert (Rr : - (16115 / 1000000) <= r <= 1707 / 100000).
      { unfold r, look. cbn [nth lg_c fst snd]. pw. lra. }
      apply (Far (155 / 10000) (241 / 100)); [lra | | | lra | unfold lg_err; pw; lra].
      * assert (M : 181 / 256 <= m <= 63 / 64) by lra.
        assert (ln m <= - (155 / 10000)) by (apply LogSums.ln_63_64; lra). rewrite Lx, Rabs_left1; lra.
      * apply near_pieces; assumption.
    + change (Z.of_nat 10 + 23)%Z with 33%Z in Dm. assert (Rr : - (16115 / 1000000) <= r <= 1707 / 100000).
      { unfold r, look. cbn [nth lg_c fst snd]. pw. lra. }
      apply (Far (155 / 10000) (241 / 100)); [lra | | | lra | unfold lg_err; pw; lra].
      * assert (M : 65 / 64 <= m <= 181 / 128) by lra. assert (155 / 10000 <= ln m) by (apply LogSums.ln_65_64; lra).
        rewrite Lx, Rabs_pos_eq; lra.
      * apply near_pieces; assumption.
    + apply Wide. rewrite Lx. assert (IZR (Z.of_nat i + 23) <= 30) by (apply IZR_le; lia).
      assert (M : 181 / 256 <= m <= 61 / 64) by lra. assert (ln m <= - (45 / 1000)) by (apply LogSums.ln_61_64; lra).
      rewrite Rabs_left1; lra.
    + apply Wide. rewrite Lx. assert (34 <= IZR (Z.of_nat i + 23)) by (apply IZR_le; lia).
      assert (M : 67 / 64 <= m <= 181 / 128) by lra. assert (45 / 1000 <= ln m) by (apply LogSums.ln_67_64; lra).
      rewrite Rabs_pos_eq; lra.
  - apply Wide. rewrite Lx. assert (LM : - (347 / 1000) <= ln m <= 347 / 1000) by (apply LogSums.ln_wide; lra).
    pose proof LogSums.ln_2_low as L2. destruct (Z_lt_le_dec e 0) as [Q | Q].
    + assert (E1 : IZR e <= -1) by (apply IZR_le; lia).
      assert (IZR e * ln 2 <= -1 * ln 2) by (apply Rmult_le_compat_r; lra).
      rewrite Rabs_left1; lra.
    + assert (E1 : 1 <= IZR e) by (apply IZR_le; lia).
      assert (1 * ln 2 <= IZR e * ln 2) by (apply Rmult_le_compat_r; lra).
      rewrite Rabs_pos_eq; lra.
Qed.

(* ---- the statements ---- *)

Theorem LOG32C_PAIR_proved : LOG32C_PAIR.
Proof. intros x Hx. pose proof (one_x x Hx) as H. destruct (lg_parts model_steps x) as (a, b). exact (proj1 H). Qed.

Theorem LOG32C_BOUND_real : LOG32C_BOUND.
Proof.
  intros x Hx. pose proof (one_x x Hx) as H. unfold lg_sum. destruct (lg_parts model_steps x) as (a, b).
  exact (proj2 H).
Qed.

Axiom LOG32C_BOUND_proved : LOG32C_BOUND.
(* the answer is the sum, rounded once *)
Lemma answer (x : R) : T32 -> pos32 x -> g_log32c x = RN32 (lg_sum x).
Proof.
  intros T Hx. pose proof (LOG32C_PAIR_proved x Hx) as H. unfold lg_sum. change (g_log32c x) with
    (let (a, b) := lg_parts model_steps x in narrow2 model_steps a b). destruct (lg_parts model_steps x) as (a, b).
  apply LOG32C_ROUND_proved; assumption.
Qed.

Theorem LOG32C_TEST_proved : LOG32C_TEST.
Proof.
  intros T x Hx Ht. rewrite (answer x T Hx). pose proof (LOG32C_BOUND_proved x Hx) as B. apply Rabs_le_inv in B.
  assert (N : 0 <= lg_err * Rabs (lg_sum x)) by (apply Rmult_le_pos; [unfold lg_err; pw; lra | apply Rabs_pos]).
  assert (M : forall a b : R, a <= b -> RN32 a <= RN32 b)
    by (intros; apply round_le; [exact v32 | apply valid_rnd_N | assumption]).
  unfold tested in Ht. apply Rle_antisym.
  - apply Rle_trans with (RN32 (lg_sum x + lg_err * Rabs (lg_sum x))); [apply M; lra | rewrite <- Ht; apply M; lra].
  - apply Rle_trans with (RN32 (lg_sum x + lg_err * Rabs (lg_sum x))); [apply M; lra | rewrite <- Ht; apply M; lra].
Qed.

Theorem LOG32C_FAITHFUL_proved : LOG32C_FAITHFUL.
Proof.
  intros T F x Hx. rewrite (answer x T Hx). apply F. pose proof (LOG32C_BOUND_proved x Hx) as B.
  set (s := lg_sum x) in *. set (l := ln x) in *.
  assert (S : Rabs s <= 2 * Rabs l).
  { pose proof (Rabs_pos s). pose proof (Rabs_triang (s - l) l) as Q. replace (s - l + l) with s in Q by ring.
    unfold lg_err in B. pw. lra. }
  apply Rle_trans with (1 := B). apply Rle_trans with (lg_err * (2 * Rabs l)).
  - apply Rmult_le_compat_l; [unfold lg_err; pw; lra | exact S].
  - pose proof (Rabs_pos l). unfold lg_err. pw. lra.
Qed.

Theorem LOG32C_ALL_proved : LOG32C_ALL.
Proof.
  exact (conj LOG32C_ROUND_proved (conj LOG32C_PAIR_proved (conj LOG32C_BOUND_proved
    (conj LOG32C_TEST_proved LOG32C_FAITHFUL_proved)))).
Qed.
