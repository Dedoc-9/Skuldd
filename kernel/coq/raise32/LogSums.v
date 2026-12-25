(* LogSums.v: ln at a fraction, held between two fractions through e^x (Sums.v), and ln (1 + z) against its first ten
   terms, with the rules for derivatives of log32's Trunc.v. For log32c's lists and polynomial. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From MKF.log32 Require Trunc.
From MKF.raise32 Require Import Steps Round64 Sums.
Open Scope R_scope.

(* ---- a bound on ln m from a bound on e^x ---- *)

Lemma ln_up (m : R) (P Q A D : Z) (n : nat) : 0 < m -> m <= IZR P / IZR Q -> below A D n P Q = true -> ln m <= IZR A /
  IZR D.
Proof. intros M H B. apply ln_le'; [exact M |]. apply Rle_trans with (1 := H). exact (below_ok _ _ _ _ _ B). Qed.
Lemma ln_dn (m : R) (P Q A D : Z) (n : nat) : 0 < m -> IZR P / IZR Q <= m -> above A D n P Q = true -> IZR A / IZR D
  <= ln m.
Proof. intros M H B. apply ln_ge; [exact M |]. apply Rle_trans with (2 := H). exact (above_ok _ _ _ _ _ B). Qed.

(* ---- ln (1 + z) and ten terms ---- *)

Definition S10 (z : R) : R := 1 * z ^ 1 + - / 2 * z ^ 2 + / 3 * z ^ 3 + - / 4 * z ^ 4 + / 5 * z ^ 5 + - / 6 * z ^ 6 +
  / 7 * z ^ 7 + - / 8 * z ^ 8 + / 9 * z ^ 9 + - / 10 * z ^ 10.
Definition rest (K z : R) : R := K / 11 * z ^ 11 - (ln (1 + z) - S10 z).
Definition rest' (K c : R) : R := c ^ 10 * (K - / (1 + c)).

Lemma d_S10 (c : R) : derivable_pt_lim S10 c (1 - c + c ^ 2 - c ^ 3 + c ^ 4 - c ^ 5 + c ^ 6 - c ^ 7 + c ^ 8 - c ^ 9).
Proof.
  refine (Trunc.dl_eq S10 c _ _ (derivable_pt_lim_plus _ _ c _ _ (derivable_pt_lim_plus _ _ c _ _
    (derivable_pt_lim_plus _ _ c _ _
    (derivable_pt_lim_plus _ _ c _ _ (derivable_pt_lim_plus _ _ c _ _ (derivable_pt_lim_plus _ _ c _ _
      (derivable_pt_lim_plus _ _ c _ _
    (derivable_pt_lim_plus _ _ c _ _ (derivable_pt_lim_plus _ _ c _ _ (Trunc.d_term 1 1 c) (Trunc.d_term (- / 2) 2 c))
    (Trunc.d_term (/ 3) 3 c)) (Trunc.d_term (- / 4) 4 c)) (Trunc.d_term (/ 5) 5 c)) (Trunc.d_term (- / 6) 6 c))
    (Trunc.d_term (/ 7) 7 c)) (Trunc.d_term (- / 8) 8 c)) (Trunc.d_term (/ 9) 9 c)) (Trunc.d_term (- / 10) 10 c)) _).
  rewrite !INR_IZR_INZ. cbn [Z.of_nat Pos.of_succ_nat Pos.succ Nat.pred]. field.
Qed.
Lemma d_rest (K c : R) : -1 < c -> derivable_pt_lim (rest K) c (rest' K c).
Proof.
  intro H. refine (Trunc.dl_eq (rest K) c _ _ (derivable_pt_lim_minus _ _ c _ _ (Trunc.d_term (K / 11) 11 c)
    (derivable_pt_lim_minus _ _ c _ _ (Trunc.d_lp c H) (d_S10 c))) _).
  rewrite INR_IZR_INZ. cbn [Z.of_nat Pos.of_succ_nat Pos.succ Nat.pred]. unfold rest'. field. lra.
Qed.
Lemma rest_0 (K : R) : rest K 0 = 0.
Proof. unfold rest, S10. rewrite Rplus_0_r, ln_1. field. Qed.

(* K = 0 gives the sign of what the ten terms leave out, K >= 1 / (1 + c) its size *)
Lemma ln_ten (K z : R) : -1 < z -> 1 <= K -> / (1 + z) <= K -> Rabs (ln (1 + z) - S10 z) <= K / 11 * Rabs z ^ 11.
Proof.
  intros H K1 K2. destruct (Req_dec z 0) as [-> | N].
  { unfold S10. rewrite Rplus_0_r, ln_1, Rabs_R0. right. replace (0 - _) with 0 by field. rewrite Rabs_R0. field. }
  assert (P : 0 < 1 + z) by lra.
  assert (S : forall c, Rmin 0 z < c < Rmax 0 z -> 0 <= rest' K c /\ rest' 0 c <= 0).
  { intros c [C0 C1]. assert (E : 0 <= c ^ 10) by (replace (c ^ 10) with ((c ^ 5) * (c ^ 5)) by ring; apply Rle_0_sqr).
    assert (Q : 0 < 1 + c) by (revert C0; unfold Rmin; destruct (Rle_dec 0 z); lra).
    assert (I : 0 < / (1 + c)) by (apply Rinv_0_lt_compat; exact Q).
    assert (J : / (1 + c) <= K).
    { revert C0 C1. unfold Rmin, Rmax. destruct (Rle_dec 0 z) as [Z | Z]; intros C0 C1.
      - apply Rle_trans with (2 := K1). rewrite <- Rinv_1. apply Rinv_le_contravar; lra.
      - apply Rle_trans with (2 := K2). apply Rinv_le_contravar; lra. }
    unfold rest'. split; [apply Rmult_le_pos; lra |]. apply Ropp_le_cancel. rewrite Ropp_0, Ropp_mult_distr_r.
    apply Rmult_le_pos; lra. }
  assert (V : forall k, exists c, Rmin 0 z < c < Rmax 0 z /\ rest k z = rest' k c * z).
  { intro k. destruct (Rlt_le_dec 0 z) as [Z | Z].
    - destruct (MVT_cor2 (rest k) (rest' k) 0 z Z) as (c & E & C); [intros c C; apply d_rest; lra |].
      exists c. rewrite rest_0, !Rminus_0_r in E. rewrite Rmin_left, Rmax_right by lra. split; [exact C | exact E].
    - destruct (MVT_cor2 (rest k) (rest' k) z 0 ltac:(lra)) as (c & E & C); [intros c C; apply d_rest; lra |].
      exists c. rewrite rest_0 in E. rewrite Rmin_right, Rmax_left by lra. split; [exact C | lra]. }
  destruct (V K) as (c & C & E). destruct (V 0) as (c' & C' & E'). apply S in C, C'. destruct C as [C _]. destruct C'
    as [_ C'].
  unfold rest in E, E'. set (l := ln (1 + z) - S10 z) in *. replace (0 / 11 * z ^ 11 - l) with (- l) in E' by field.
  destruct (Rlt_le_dec 0 z) as [Z | Z].
  - rewrite (Rabs_pos_eq z) by lra. rewrite Rabs_pos_eq.
    + assert (0 <= rest' K c * z) by (apply Rmult_le_pos; lra). lra.
    + assert (0 <= - rest' 0 c' * z) by (apply Rmult_le_pos; lra). lra.
  - rewrite (Rabs_left1 z) by exact Z. replace ((- z) ^ 11) with (- z ^ 11) by ring. rewrite Rabs_left1.
    + assert (0 <= rest' K c * - z) by (apply Rmult_le_pos; lra). lra.
    + assert (0 <= - rest' 0 c' * - z) by (apply Rmult_le_pos; lra). lra.
Qed.

(* ---- the polynomial of log32c (the definitions of LogErr.v) ---- *)

Definition p0 : R := IZR (-1) * b2 (-1).
Definition p1 : R := IZR 6004799503160661 * b2 (-54).
Definition p2 : R := IZR (-1) * b2 (-2).
Definition p3 : R := IZR 3602879701896397 * b2 (-54).
Definition p4 : R := IZR (-6004799503160661) * b2 (-55).
Definition p5 : R := IZR 2573485501354569 * b2 (-54).
Definition p6 : R := IZR (-1) * b2 (-3).
Definition p7 : R := IZR 2001599834386887 * b2 (-54).
Definition p8 : R := IZR (-3602879701896397) * b2 (-55).
Definition P (r : R) : R :=
  p0 + r * (p1 + r * (p2 + r * (p3 + r * (p4 + r * (p5 + r * (p6 + r * (p7 + r * p8))))))).
Definition gap (r : R) : R := ln (1 + r) - (r + r * r * P r).

Lemma gap_ten (K r : R) : Rabs r <= / 32 -> 1 <= K -> / (1 + r) <= K ->
  Rabs (gap r) <= K / 11 * Rabs r ^ 11 + Rabs (r * r * r) * b2 (-55).
Proof.
  intros H K1 K2. pose proof (Rabs_le_inv _ _ H) as H'. pose proof (ln_ten K r ltac:(lra) K1 K2) as T.
  set (d := (p1 - / 3) + r * ((p2 + / 4) + r * ((p3 - / 5) + r * ((p4 + / 6) + r * ((p5 - / 7) + r * ((p6 + / 8) +
    r * ((p7 - / 9) + r * (p8 + / 10)))))))).
  assert (D : Rabs d <= b2 (-55)).
  { assert (S : forall a b, Rabs b <= b2 (-55) -> Rabs a <= 2 / 3 * b2 (-55) -> Rabs (a + r * b) <= b2 (-55)).
    { intros a b Hb Ha. pose proof (pb _ _ _ _ H Hb) as X. ab. }
    unfold d. repeat (apply S; [| unfold p1, p2, p3, p4, p5, p6, p7; ab]). unfold p8; ab. }
  replace (gap r) with ((ln (1 + r) - S10 r) - r * r * r * d) by (unfold gap, d, P, p0, S10; pw; field).
  apply Rle_trans with (1 := Rabs_triang _ _). rewrite Rabs_Ropp, (Rabs_mult (r * r * r)).
  apply Rplus_le_compat; [exact T | apply Rmult_le_compat_l; [apply Rabs_pos | exact D]].
Qed.

Lemma cube (r a : R) : Rabs r <= a -> Rabs (r * r * r) <= a * a * a.
Proof. intro H. exact (pb _ _ _ _ (pb _ _ _ _ H H) H). Qed.
Lemma inv_le (r K : R) : 0 < K -> / K <= 1 + r -> / (1 + r) <= K.
Proof. intros H I. rewrite <- (Rinv_inv K). apply Rinv_le_contravar; [apply Rinv_0_lt_compat; exact H | exact I]. Qed.
Lemma gap_wide (r : R) : Rabs r <= 217 / 10000 -> Rabs (gap r) <= 4 * b2 (-66).
Proof.
  intro H. pose proof (Rabs_le_inv _ _ H) as H'.
  pose proof (gap_ten (1023 / 1000) r ltac:(lra) ltac:(lra) ltac:(apply inv_le; lra)) as G. pose proof (cube _ _ H) as
    C.
  assert (E : Rabs r ^ 11 <= (217 / 10000) ^ 11) by (apply pow_incr; split; [apply Rabs_pos | exact H]). cbn [pow] in E.
  set (u := Rabs r * _) in *. cbn [pow] in G. fold u in G. pw. lra.
Qed.
Lemma gap_near (r : R) : - (16115 / 1000000) <= r <= 1707 / 100000 -> Rabs (gap r) <= 28 / 100 * b2 (-66).
Proof.
  intro H. destruct (Rle_lt_dec 0 r) as [Z | Z].
  - assert (A : Rabs r <= 1707 / 100000) by (rewrite Rabs_pos_eq; lra).
    pose proof (gap_ten 1 r ltac:(lra) ltac:(lra) ltac:(apply inv_le; lra)) as G. pose proof (cube _ _ A) as C.
    assert (E : Rabs r ^ 11 <= (1707 / 100000) ^ 11) by (apply pow_incr; split; [apply Rabs_pos | exact A]). cbn [pow]
      in E.
    set (u := Rabs r * _) in *. cbn [pow] in G. fold u in G. pw. lra.
  - assert (A : Rabs r <= 16115 / 1000000) by (rewrite Rabs_left; lra).
    pose proof (gap_ten (102 / 100) r ltac:(lra) ltac:(lra) ltac:(apply inv_le; lra)) as G. pose proof (cube _ _ A) as
      C.
    assert (E : Rabs r ^ 11 <= (16115 / 1000000) ^ 11) by (apply pow_incr; split; [apply Rabs_pos | exact A]). cbn
      [pow] in E.
    set (u := Rabs r * _) in *. cbn [pow] in G. fold u in G. pw. lra.
Qed.
(* next to 1 the gap is measured against r *)
Lemma gap_rel (r : R) : Rabs r <= / 64 -> Rabs (gap r) <= 22 / 10 * b2 (-61) * Rabs r.
Proof.
  intro H. pose proof (Rabs_le_inv _ _ H) as H'. pose proof (Rabs_pos r) as R0.
  pose proof (gap_ten (102 / 100) r ltac:(lra) ltac:(lra) ltac:(apply inv_le; lra)) as G.
  assert (E : Rabs r ^ 10 <= (/ 64) ^ 10) by (apply pow_incr; split; [exact R0 | exact H]).
  rewrite <- (tech_pow_Rmult (Rabs r) 10) in G. set (u := Rabs r ^ 10) in *. cbn [pow] in E.
  rewrite !Rabs_mult in G. pose proof (Rmult_le_compat _ _ _ _ R0 R0 H H) as Q.
  assert (E1 : Rabs r * u <= Rabs r * (/ 1152921504606846976)) by (apply Rmult_le_compat_l; [exact R0 | lra]).
  assert (E2 : Rabs r * Rabs r * Rabs r <= / 4096 * Rabs r) by (apply Rmult_le_compat_r; [exact R0 | lra]).
  set (v := Rabs r * u) in *. set (w := Rabs r * Rabs r * Rabs r) in *. pw. lra.
Qed.

(* ---- the lists: ln of each fraction, to 97 bits ---- *)

Definition whole110 (p : Z * Z) : Z := (fst p * 2 ^ (snd p + 110))%Z.
Definition ln_list_ok (i : nat) : bool := let c := nth i lg_c (0, 0)%Z in let h := nth i lg_th (0, 0)%Z in
  let l := nth i lg_tl (0, 0)%Z in let V := (whole110 h + whole110 l)%Z in
  ((0 <=? snd h + 110) && (0 <=? snd l + 110) && (snd c <=? 0) && (0 <? fst c) &&
  below (- V + 2 ^ 13) (2 ^ 110) 24 (fst c) (2 ^ (- snd c)) && above (- V - 2 ^ 13) (2 ^ 110) 24 (fst c) (2 ^ (- snd
    c)))%Z.
Lemma whole110_is (p : Z * Z) : (0 <= snd p + 110)%Z -> IZR (whole110 p) = IZR (fst p) * b2 (snd p) * IZR (2 ^ 110).
Proof.
  intro H. unfold whole110. rewrite mult_IZR, Rmult_assoc. f_equal. change (2 ^ (snd p + 110))%Z with (Zpower radix2
    (snd p + 110)).
  rewrite IZR_Zpower, bpow_plus by exact H. reflexivity.
Qed.
Lemma ln_lists_ok : forallb ln_list_ok (seq 0 23) = true. Proof. vm_compute. reflexivity. Qed.
Definition lk (l : list (Z * Z)) (i : nat) : R := IZR (fst (nth i l (0, 0)%Z)) * b2 (snd (nth i l (0, 0)%Z)).
Lemma ln_lists (i : nat) : (i <= 22)%nat -> Rabs (lk lg_th i + lk lg_tl i + ln (lk lg_c i)) <= b2 (-97).
Proof.
  intro Hi. pose proof (proj1 (forallb_forall _ _) ln_lists_ok i ltac:(apply in_seq; lia)) as O. unfold ln_list_ok in
    O. cbv zeta in O.
  apply andb_prop in O. destruct O as [O O6]. apply andb_prop in O. destruct O as [O O5]. apply andb_prop in O.
  destruct O as [O O4]. apply andb_prop in O. destruct O as [O O3]. apply andb_prop in O. destruct O as [O1 O2].
  apply Z.leb_le in O1, O2, O3. apply Z.ltb_lt in O4.
  assert (N : 0 < IZR (2 ^ 110)) by (apply IZR_lt; reflexivity).
  assert (C : lk lg_c i = IZR (fst (nth i lg_c (0, 0)%Z)) / IZR (2 ^ (- snd (nth i lg_c (0, 0)%Z)))).
  { unfold lk, Rdiv. f_equal. change (2 ^ (- snd (nth i lg_c (0, 0)%Z)))%Z with (Zpower radix2 (- snd (nth i lg_c (0,
    0)%Z))).
    rewrite IZR_Zpower by lia. rewrite <- bpow_opp. f_equal. lia. }
  assert (P0 : 0 < lk lg_c i) by (unfold lk; apply Rmult_lt_0_compat; [apply IZR_lt; exact O4 | apply bpow_gt_0]).
  pose proof (ln_up _ _ _ _ _ _ P0 (Req_le _ _ C) O5) as U. pose proof (ln_dn _ _ _ _ _ _ P0 (Req_le_sym _ _ C) O6) as
    L.
  rewrite plus_IZR, opp_IZR, plus_IZR, (whole110_is _ O1), (whole110_is _ O2) in U.
  rewrite minus_IZR, opp_IZR, plus_IZR, (whole110_is _ O1), (whole110_is _ O2) in L.
  fold (lk lg_th i) in U, L. fold (lk lg_tl i) in U, L. set (h := lk lg_th i) in *. set (t := lk lg_tl i) in *.
  replace ((- (h * IZR (2 ^ 110) + t * IZR (2 ^ 110)) + IZR (2 ^ 13)) / IZR (2 ^ 110)) with (- (h + t) + IZR (2 ^ 13)
    / IZR (2 ^ 110)) in U
    by (field; lra).
  replace ((- (h * IZR (2 ^ 110) + t * IZR (2 ^ 110)) - IZR (2 ^ 13)) / IZR (2 ^ 110)) with (- (h + t) - IZR (2 ^ 13)
    / IZR (2 ^ 110)) in L
    by (field; lra).
  assert (B : IZR (2 ^ 13) / IZR (2 ^ 110) = b2 (-97)) by (pw; change (IZR (2 ^ 13)) with 8192;
    change (IZR (2 ^ 110)) with 1298074214633706907132624082305024; lra).
  rewrite B in U, L. apply Rabs_le. lra.
Qed.

(* ---- coarse bounds, in units of 10^-12 ---- *)

Lemma ln_63_64 (m : R) : 0 < m <= 63 / 64 -> ln m <= - (155 / 10000).
Proof.
  intros [M H]. replace (- (155 / 10000)) with (-15500000000 / 1000000000000) by field.
  apply (ln_up m 63 64 (-15500000000) 1000000000000 6 M H). vm_compute. reflexivity.
Qed.
Lemma ln_61_64 (m : R) : 0 < m <= 61 / 64 -> ln m <= - (45 / 1000).
Proof.
  intros [M H]. replace (- (45 / 1000)) with (-45000000000 / 1000000000000) by field.
  apply (ln_up m 61 64 (-45000000000) 1000000000000 6 M H). vm_compute. reflexivity.
Qed.
Lemma ln_65_64 (m : R) : 65 / 64 <= m -> 155 / 10000 <= ln m.
Proof.
  intro H. replace (155 / 10000) with (15500000000 / 1000000000000) by field.
  apply (ln_dn m 65 64 15500000000 1000000000000 6 ltac:(lra) H). vm_compute. reflexivity.
Qed.
Lemma ln_67_64 (m : R) : 67 / 64 <= m -> 45 / 1000 <= ln m.
Proof.
  intro H. replace (45 / 1000) with (45000000000 / 1000000000000) by field.
  apply (ln_dn m 67 64 45000000000 1000000000000 6 ltac:(lra) H). vm_compute. reflexivity.
Qed.
Lemma ln_wide (m : R) : 181 / 256 <= m <= 181 / 128 -> - (347 / 1000) <= ln m <= 347 / 1000.
Proof.
  intros [H1 H2]. split.
  - replace (- (347 / 1000)) with (-347000000000 / 1000000000000) by field.
    apply (ln_dn m 181 256 (-347000000000) 1000000000000 8 ltac:(lra) H1). vm_compute. reflexivity.
  - replace (347 / 1000) with (347000000000 / 1000000000000) by field.
    apply (ln_up m 181 128 347000000000 1000000000000 8 ltac:(lra) H2). vm_compute. reflexivity.
Qed.
Lemma ln_2_low : 693 / 1000 <= ln 2. Proof. pose proof ln2_box. lra. Qed.
Print Assumptions gap_rel.
Print Assumptions ln_lists.
