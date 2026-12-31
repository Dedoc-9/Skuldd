(* Cores.v: when what an operation leaves over is itself a number of the binary32 format, for real numbers and without
   the upper limit. Plus, minus: always. Times: when the product is zero or at least 2^-102 in size. Divide, root: when
   the first number is. Proved as a trial before the statement (Pair32.v, 2026-12-31); here only the lines are broken.
   The assistant (Claude Opus 5.6). *)
From Coq Require Import ZArith Reals Lia Lra Psatz.
From Flocq Require Import Core Plus_error Mult_error.
Open Scope R_scope.

Notation fexp := (FLT_exp (-149) 24).
Notation F32 := (generic_format radix2 fexp).
Notation rnd := (round radix2 fexp ZnearestE).
Notation pow := (bpow radix2).
#[local] Instance prec_pos : Prec_gt_0 24. Proof. unfold Prec_gt_0. lia. Qed.

Lemma F32_of (x : R) (k e : Z) : (-149 <= e)%Z -> x = IZR k * pow e -> Rabs x < pow (24 + e) -> F32 x.
Proof.
  intros He Hx Hs. apply generic_format_FLT. apply (FLT_spec radix2 (-149) 24 x (Float radix2 k e));
    [exact Hx | | exact He].
  simpl Fnum. apply lt_IZR. rewrite abs_IZR. change (IZR (radix2 ^ 24)) with (pow 24).
  rewrite Hx, Rabs_mult, (Rabs_pos_eq (pow e)), bpow_plus in Hs by apply bpow_ge_0.
  exact (Rmult_lt_reg_r _ _ _ (bpow_gt_0 radix2 e) Hs).
Qed.

(* a number of the format: a whole number of at most 24 bits times a power of two;
    24 full bits, or the lowest power *)
Lemma parts (x : R) : F32 x -> exists k e : Z, x = IZR k * pow e /\ (-149 <= e)%Z /\ Rabs (IZR k) <= 16777215 /\
    (8388608 <= Rabs (IZR k) \/ e = (-149)%Z \/ x = 0) /\ (x <> 0 -> e = cexp radix2 fexp x).
Proof.
  intro H. destruct (Req_dec x 0) as [->|N]; [exists 0%Z, (-149)%Z; rewrite Rmult_0_l, Rabs_R0; repeat split;
    try lia; try lra; auto|].
  exists (Ztrunc (scaled_mantissa radix2 fexp x)), (cexp radix2 fexp x). split; [exact H|]. set (k := Ztrunc _).
  set (e := cexp radix2 fexp x).
  assert (Hx : x = IZR k * pow e) by exact H. assert (E : e = Z.max (mag radix2 x - 24) (-149)) by reflexivity.
  split; [lia|]. pose proof (bpow_mag_gt radix2 x) as U. pose proof (bpow_mag_le radix2 x N) as D.
  assert (A : Rabs x = Rabs (IZR k) * pow e) by (rewrite Hx at 1;
    rewrite Rabs_mult, (Rabs_pos_eq (pow e)) by apply bpow_ge_0; reflexivity). split; [|split; [|reflexivity]].
  - assert (L : Rabs (IZR k) < pow 24). { apply (Rmult_lt_reg_r (pow e)); [apply bpow_gt_0|].
  rewrite <- A, <- bpow_plus. apply Rlt_le_trans with (1 := U). apply bpow_le. lia. }
    rewrite <- abs_IZR in *. change (pow 24) with (IZR 16777216) in L. apply lt_IZR in L. apply IZR_le. lia.
  - destruct (Z.le_gt_cases (mag radix2 x - 24) (-149)) as [C|C]; [right; left; lia|]. left.
  apply (Rmult_le_reg_r (pow e)); [apply bpow_gt_0|]. rewrite <- A. change 8388608 with (pow 23).
  rewrite <- bpow_plus. replace (23 + e)%Z with (mag radix2 x - 1)%Z by lia. exact D.
Qed.

(* the error of rounding, in the power of the ANSWER *)
Lemma half (x : R) : rnd x <> 0 -> Rabs (x - rnd x) <= / 2 * pow (cexp radix2 fexp (rnd x)).
Proof.
  intro N. rewrite Rabs_minus_sym. assert (X : x <> 0) by (intros ->; apply N, round_0; typeclasses eauto).
  pose proof (error_le_half_ulp radix2 fexp (fun z => negb (Z.even z)) x) as H. rewrite (ulp_neq_0 _ _ _ X) in H.
  apply Rle_trans with (1 := H). apply Rmult_le_compat_l; [lra|]. apply bpow_le. apply cexp_round_ge;
    try typeclasses eauto; assumption.
Qed.

Lemma closer (x g : R) : F32 g -> Rabs (x - rnd x) <= Rabs (x - g).
Proof. intro G. rewrite (Rabs_minus_sym x (rnd x)), (Rabs_minus_sym x g).
  destruct (round_N_pt radix2 fexp (fun z => negb (Z.even z)) x) as [_ H]. exact (H g G). Qed.

Lemma times_pow (k : Z) (e d : Z) : (d <= e)%Z -> IZR k * pow e = IZR (k * 2 ^ (e - d)) * pow d.
Proof. intro H. rewrite mult_IZR. change 2%Z with (radix_val radix2). rewrite IZR_Zpower by lia.
  rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia. Qed.

Theorem plus_pair (a b : R) : F32 a -> F32 b -> F32 (a + b - rnd (a + b)).
Proof. intros Ha Hb. rewrite <- Ropp_minus_distr. apply generic_format_opp. apply plus_error; try typeclasses eauto;
    assumption. Qed.

Theorem minus_pair (a b : R) : F32 a -> F32 b -> F32 (a - b - rnd (a - b)).
Proof. intros Ha Hb. exact (plus_pair a (- b) Ha (generic_format_opp radix2 fexp b Hb)). Qed.

Theorem times_pair (a b : R) : F32 a -> F32 b -> a * b = 0 \/ pow (-102) <= Rabs (a * b) -> F32 (a * b - rnd (a * b)).
Proof. intros Ha Hb S. rewrite <- Ropp_minus_distr. apply generic_format_opp. apply mult_error_FLT;
    try typeclasses eauto; try assumption. intro N. destruct S as [S|S]; [contradiction | exact S]. Qed.

Theorem divide_pair (a b : R) : F32 a -> F32 b -> b <> 0 -> a = 0 \/ pow (-102) <= Rabs a -> F32 (a - rnd (a / b) *
    b).
Proof.
  intros Ha Hb B S. set (q := rnd (a / b)). destruct (Req_dec q 0) as [Q|Q]; [rewrite Q, Rmult_0_l, Rminus_0_r;
    exact Ha|].
  destruct S as [->|S]; [exfalso; apply Q; unfold q, Rdiv; rewrite Rmult_0_l; apply round_0; typeclasses eauto|].
  assert (Fq : F32 q) by (apply generic_format_round; typeclasses eauto).
  destruct (parts a Ha) as (ka & ea & Ea & La & Ma & _ & _).
  destruct (parts b Hb) as (kb & eb & Eb & Lb & Mb & _ & _).
  destruct (parts q Fq) as (kq & eq & Eq & Lq & Mq & _ & Cq). specialize (Cq Q).
  assert (R1 : Rabs (a - q * b) = Rabs b * Rabs (a / b - q)) by (rewrite <- Rabs_mult; f_equal; field; exact B).
  assert (H1 : Rabs (a / b - q) <= / 2 * pow eq) by (rewrite Cq; exact (half (a / b) Q)).
  assert (H0 : Rabs (a / b - q) <= Rabs (a / b)) by (pose proof (closer (a / b) 0 (generic_format_0 _ _)) as H;
    rewrite Rminus_0_r in H; exact H).
  assert (Sb : Rabs b = Rabs (IZR kb) * pow eb) by (rewrite Eb, Rabs_mult, (Rabs_pos_eq (pow eb)) by apply bpow_ge_0;
    reflexivity).
  assert (Sq : Rabs q = Rabs (IZR kq) * pow eq) by (rewrite Eq, Rabs_mult, (Rabs_pos_eq (pow eq)) by apply bpow_ge_0;
    reflexivity).
  pose proof (bpow_gt_0 radix2 eq) as Pq. pose proof (bpow_gt_0 radix2 eb) as Pb.
  pose proof (Rabs_pos (IZR kb)) as Kb. pose proof (Rabs_pos (IZR kq)) as Kq. pose proof (Rabs_pos b) as Ab.
  assert (R2 : Rabs (a - q * b) <= Rabs (IZR kb) * / 2 * pow (eq + eb)).
  { rewrite R1, bpow_plus. apply Rle_trans with (Rabs b * (/ 2 * pow eq)); [apply Rmult_le_compat_l; assumption|].
  rewrite Sb. right. ring. }
  assert (LOW : (-149 <= eq + eb)%Z).
  { destruct (Z.le_gt_cases (-149) (eq + eb)) as [C|C]; [exact C|]. exfalso.
  assert (P : pow (eq + eb) <= pow (-150)) by (apply bpow_le; lia). pose proof (bpow_gt_0 radix2 (eq + eb)) as P0.
    assert (T : Rabs a <= Rabs (IZR kq) * Rabs (IZR kb) * pow (eq + eb) + Rabs (IZR kb) * / 2 * pow (eq + eb)).
    { replace a with (q * b + (a - q * b)) by ring. apply Rle_trans with (1 := Rabs_triang _ _).
    apply Rplus_le_compat; [|exact R2]. rewrite Rabs_mult, Sq, Sb, bpow_plus. right. ring. }
    assert (W : Rabs (IZR kq) * Rabs (IZR kb) <= 16777215 * 16777215) by (apply Rmult_le_compat; assumption).
    assert (V : pow (-102) = 281474976710656 * pow (-150)) by (change 281474976710656 with (pow 48);
      rewrite <- bpow_plus; reflexivity). rewrite V in S. pose proof (bpow_gt_0 radix2 (-150)) as P1. nra. }
  destruct (Z.le_gt_cases ea (eq + eb)) as [C|C].
  - apply (F32_of _ (ka - kq * kb * 2 ^ (eq + eb - ea)) ea La).
    + rewrite minus_IZR, Rmult_minus_distr_r, <- (times_pow (kq * kb) (eq + eb) ea C), <- Ea. f_equal.
    rewrite Eq, Eb, mult_IZR, bpow_plus. ring.
    + rewrite R1. apply Rle_lt_trans with (Rabs a). { apply Rle_trans with (Rabs b * Rabs (a / b));
      [apply Rmult_le_compat_l; assumption|]. rewrite <- Rabs_mult. right. f_equal. field. exact B. }
      rewrite Ea, Rabs_mult, (Rabs_pos_eq (pow ea)), bpow_plus by apply bpow_ge_0. apply Rmult_lt_compat_r;
        [apply bpow_gt_0|]. change (pow 24) with 16777216. lra.
  - apply (F32_of _ (ka * 2 ^ (ea - (eq + eb)) - kq * kb) (eq + eb) LOW).
    + rewrite minus_IZR, Rmult_minus_distr_r, <- (times_pow ka ea (eq + eb)) by lia. rewrite <- Ea. f_equal.
    rewrite Eq, Eb, mult_IZR, bpow_plus. ring.
    + apply Rle_lt_trans with (1 := R2). rewrite (bpow_plus radix2 24). apply Rmult_lt_compat_r; [apply bpow_gt_0|].
    change (pow 24) with 16777216. lra.
Qed.

Theorem root_pair (a : R) : F32 a -> a = 0 \/ pow (-102) <= a -> F32 (a - rnd (sqrt a) * rnd (sqrt a)).
Proof.
  intros Ha S. set (s := sqrt a). set (q := rnd s). destruct (Req_dec q 0) as [Q|Q];
    [rewrite Q, Rmult_0_l, Rminus_0_r; exact Ha|].
  destruct S as [->|S]; [exfalso; apply Q; unfold q, s; rewrite sqrt_0; apply round_0; typeclasses eauto|].
  assert (A0 : 0 <= a) by (pose proof (bpow_gt_0 radix2 (-102)); lra). assert (S0 : 0 <= s) by apply sqrt_pos.
  assert (SS : s * s = a) by (apply sqrt_sqrt; exact A0).
  assert (Fq : F32 q) by (apply generic_format_round; typeclasses eauto).
  assert (Q0 : 0 <= q) by (unfold q; rewrite <- (round_0 radix2 fexp ZnearestE); apply round_le;
    try typeclasses eauto; exact S0).
  destruct (parts a Ha) as (ka & ea & Ea & La & Ma & _ & _).
  destruct (parts q Fq) as (kq & eq & Eq & Lq & Mq & Nq & Cq). specialize (Cq Q).
  assert (H1 : Rabs (s - q) <= / 2 * pow eq) by (rewrite Cq; exact (half s Q)). apply Rabs_le_inv in H1.
  pose proof (bpow_gt_0 radix2 eq) as Pq. pose proof (bpow_gt_0 radix2 ea) as Pa.
  assert (Kq : 0 <= IZR kq) by (apply (Rmult_le_reg_r (pow eq)); [exact Pq|]; rewrite Rmult_0_l, <- Eq; exact Q0).
  rewrite (Rabs_pos_eq _ Kq) in Mq, Nq.
  assert (E2 : pow (2 * eq) = pow eq * pow eq) by (rewrite <- bpow_plus; f_equal; lia).
  assert (LOW : (-149 <= 2 * eq)%Z).
  { destruct (Z.le_gt_cases (-149) (2 * eq)) as [C|C]; [exact C|]. exfalso.
  assert (P : pow (2 * eq) <= pow (-150)) by (apply bpow_le; lia). rewrite E2 in P.
    assert (V : pow (-102) = 281474976710656 * pow (-150)) by (change 281474976710656 with (pow 48);
      rewrite <- bpow_plus; reflexivity). rewrite V, <- SS in S.
    assert (T : s <= 16777215.5 * pow eq) by (rewrite Eq in H1; nra).
    assert (T2 : s * s <= (16777215.5 * pow eq) * (16777215.5 * pow eq)) by (apply Rmult_le_compat; assumption).
    pose proof (bpow_gt_0 radix2 (-150)). nra. }
  assert (C : (2 * eq <= ea)%Z).
  { destruct (Z.le_gt_cases (2 * eq) ea) as [C|C]; [exact C|]. exfalso. destruct Nq as [Nq|[Nq|Nq]];
    [|lia|exact (Q Nq)].
    assert (P : pow ea <= pow (2 * eq)) by (apply bpow_le; lia). rewrite E2 in P.
    assert (T : 4194304 * pow eq <= s) by (rewrite Eq in H1; nra).
    assert (T2 : (4194304 * pow eq) * (4194304 * pow eq) <= s * s) by (apply Rmult_le_compat; nra). rewrite SS in T2.
    assert (T3 : a <= 16777215 * pow ea) by (rewrite Ea; pose proof (Rle_abs (IZR ka)); nra). nra. }
  apply (F32_of _ (ka * 2 ^ (ea - 2 * eq) - kq * kq) (2 * eq) LOW).
  - rewrite minus_IZR, Rmult_minus_distr_r, <- (times_pow ka ea (2 * eq) C), <- Ea. f_equal.
  rewrite Eq, mult_IZR, E2. ring.
  - replace (a - q * q) with ((s - q) * (s + q)) by (rewrite <- SS; ring).
  rewrite Rabs_mult, (Rabs_pos_eq (s + q)) by lra. rewrite (bpow_plus radix2 24), E2. change (pow 24) with 16777216.
    assert (T : s + q <= (2 * 16777215 + / 2) * pow eq) by (rewrite Eq in *; nra).
    assert (U : Rabs (s - q) <= / 2 * pow eq) by (apply Rabs_le; exact H1).
    apply Rle_lt_trans with ((/ 2 * pow eq) * ((2 * 16777215 + / 2) * pow eq)); [apply Rmult_le_compat;
      [apply Rabs_pos | lra | exact U | exact T]|]. nra.
Qed.
