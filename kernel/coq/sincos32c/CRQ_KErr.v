(* CRQ_KErr.v, for version 2 of the statements: the kernel's half of lemma L6 of the proof plan for SINCOS32_CR
   (route A). For a folded turn fraction u = un / 2^k in (0, 1/8], the two numbers the kernel hands to round32 are
   close to the true values: the sine's un * (g >> 24) * 2^(-96-k) within u * 2^-95 of sin(2 pi u), and the
   cosine's h * 2^-120 within 2^-106 of cos(2 pi u). kernW is the kernel's w, written here once; that crq computes
   exactly these expressions is the folding lemma's business (CRQ_Fold.v).
   Ported from version 1's CRQ_KErr.v (sha256 bee87ac49c72e6dc889a3f07c2cdb8fcceb92f6ec79007666933c2db44dfecae) by
   gen/port.py. What changed: one import line (b2 is CRQ_Clear.v's). Every other line is version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool List.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear CRQ_Format CRQ_Horner CRQ_Series.
Local Open Scope R_scope.

(* ---- powers of two against 2^-120 ---- *)

Lemma b2_24_96 : b2 (-24) * b2 (-96) = b2 (-120).
Proof. rewrite <- bpow_plus. reflexivity. Qed.

Lemma b2_120_120 : b2 120 * b2 (-120) = 1.
Proof. rewrite <- bpow_plus. reflexivity. Qed.

Lemma b2_96 : b2 (-96) = 16777216 * b2 (-120).
Proof. change 16777216 with (b2 24). rewrite <- bpow_plus. reflexivity. Qed.

Lemma b2_99 : b2 (-99) = 2097152 * b2 (-120).
Proof. change 2097152 with (b2 21). rewrite <- bpow_plus. reflexivity. Qed.

Lemma b2_95 : b2 (-95) = 33554432 * b2 (-120).
Proof. change 33554432 with (b2 25). rewrite <- bpow_plus. reflexivity. Qed.

Lemma b2_107 : b2 (-107) = 8192 * b2 (-120).
Proof. change 8192 with (b2 13). rewrite <- bpow_plus. reflexivity. Qed.

Lemma b2_106 : b2 (-106) = 16384 * b2 (-120).
Proof. change 16384 with (b2 14). rewrite <- bpow_plus. reflexivity. Qed.

(* ---- the kernel's w ---- *)

Definition kernW (un k : Z) : Z :=
  if (k <=? 128)%Z then mulhi (Z.shiftl un (128 - k)) (Z.shiftl un (128 - k)) else 0%Z.

(* it is the square of the turn fraction as a 128-bit fraction, cut down *)
Lemma kernW_spec : forall un k : Z,
  (1 <= k <= 149)%Z -> (0 <= un)%Z -> (k <= 128 \/ un <= 16777216)%Z ->
  (0 <= kernW un k)%Z /\
  IZR (kernW un k) * b2 (-128) <= IZR un * b2 (- k) * (IZR un * b2 (- k)) /\
  IZR un * b2 (- k) * (IZR un * b2 (- k)) < IZR (kernW un k) * b2 (-128) + b2 (-128).
Proof.
  intros un k Hk Hun Hcase.
  set (u := IZR un * b2 (- k)).
  assert (Hn0 : 0 <= IZR un) by (apply IZR_le; exact Hun).
  assert (Hv : 0 < b2 (- k)) by apply bpow_gt_0.
  assert (Hu0 : 0 <= u) by (apply Rmult_le_pos; lra).
  assert (Hs0 : 0 <= u * u) by (apply Rmult_le_pos; exact Hu0).
  assert (HA : 0 < b2 128) by apply bpow_gt_0.
  assert (HB : 0 < b2 (-128)) by apply bpow_gt_0.
  assert (HAB : b2 128 * b2 (-128) = 1) by (rewrite <- bpow_plus; reflexivity).
  unfold kernW. destruct (Z.leb_spec k 128) as [Hle|Hgt]; cbv beta iota.
  - unfold mulhi.
    destruct (shiftr_real (Z.shiftl un (128 - k) * Z.shiftl un (128 - k)) 128 ltac:(lia)) as [Hf1 Hf2].
    change (Z.opp 128) with (-128)%Z in Hf1, Hf2.
    assert (EX : IZR (Z.shiftl un (128 - k) * Z.shiftl un (128 - k)) * b2 (-128) = u * u * b2 128).
    { rewrite Z.shiftl_mul_pow2 by lia. rewrite !mult_IZR, IZR_pow2 by lia.
      replace (128 - k)%Z with (128 + - k)%Z by lia. rewrite bpow_plus.
      transitivity (u * u * b2 128 * (b2 128 * b2 (-128))); [unfold u; ring | rewrite HAB; ring]. }
    rewrite EX in Hf1, Hf2.
    set (Wz := Z.shiftr (Z.shiftl un (128 - k) * Z.shiftl un (128 - k)) 128) in *.
    assert (H1 : IZR Wz * b2 (-128) <= u * u).
    { assert (H : IZR Wz * b2 (-128) <= u * u * b2 128 * b2 (-128)) by (apply Rmult_le_compat_r; lra).
      replace (u * u * b2 128 * b2 (-128)) with (u * u) in H by (rewrite Rmult_assoc, HAB; ring).
      exact H. }
    assert (H2 : u * u < IZR Wz * b2 (-128) + b2 (-128)).
    { assert (H : (u * u * b2 128 - 1) * b2 (-128) < IZR Wz * b2 (-128))
        by (apply Rmult_lt_compat_r; lra).
      replace ((u * u * b2 128 - 1) * b2 (-128)) with (u * u - b2 (-128)) in H.
      2:{ transitivity (u * u * (b2 128 * b2 (-128)) - b2 (-128)); [rewrite HAB; ring | ring]. }
      lra. }
    split; [|split; assumption].
    assert (H3 : -1 < IZR Wz).
    { assert (H : 0 <= u * u * b2 128) by (apply Rmult_le_pos; lra). lra. }
    apply lt_IZR in H3. lia.
  - destruct Hcase as [Hc|Hc]; [exfalso; lia|].
    split; [lia|]. split.
    + rewrite Rmult_0_l. exact Hs0.
    + rewrite Rmult_0_l, Rplus_0_l.
      assert (Hn1 : IZR un <= b2 24) by (change (b2 24) with 16777216; apply IZR_le; exact Hc).
      assert (Hv1 : b2 (- k) <= b2 (-129)) by (apply bpow_le; lia).
      assert (Hu1 : u <= b2 (-105)).
      { replace (b2 (-105)) with (b2 24 * b2 (-129)) by (rewrite <- bpow_plus; reflexivity).
        unfold u. apply Rmult_le_compat; lra. }
      assert (Hs1 : u * u <= b2 (-105) * b2 (-105)) by (apply Rmult_le_compat; lra).
      rewrite <- bpow_plus in Hs1.
      apply Rle_lt_trans with (b2 (-105 + -105)); [exact Hs1 | apply bpow_lt; lia].
Qed.

(* ---- the sine ---- *)

Theorem kernel_sin_err : forall un k : Z,
  (1 <= k <= 149)%Z -> (0 < un)%Z -> (k <= 128 \/ un <= 16777216)%Z ->
  IZR un * b2 (- k) <= / 8 ->
  Rabs (IZR (un * Z.shiftr (horner CRQ_A (kernW un k)) 24) * b2 (-96 - k)
        - sin (2 * PI * (IZR un * b2 (- k))))
    <= IZR un * b2 (- k) * b2 (-95).
Proof.
  intros un k Hk Hun Hcase Hu8.
  destruct (kernW_spec un k Hk ltac:(lia) Hcase) as (HW0 & HW1 & HW2).
  set (u := IZR un * b2 (- k)) in *.
  assert (Hu0 : 0 < u).
  { unfold u. apply Rmult_lt_0_compat; [apply (IZR_lt 0); exact Hun | apply bpow_gt_0]. }
  assert (Hw64 : u * u <= / 64).
  { replace (/ 64) with (/ 8 * / 8) by lra. apply Rmult_le_compat; lra. }
  pose proof (horner_A_err (kernW un k) (u * u) HW0 HW1 HW2 Hw64) as Hg.
  set (g := horner CRQ_A (kernW un k)) in *.
  set (Gw := hornerR sinR (u * u)) in *.
  assert (Hpi : 0 < PI) by apply PI_RGT_0.
  assert (Ha0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Ha1 : 2 * PI * u <= PI / 2).
  { apply Rle_trans with (2 * PI * / 8); [apply Rmult_le_compat_l; lra | lra]. }
  pose proof (sin_bracket (2 * PI * u) Ha0 Ha1) as [Hb1 Hb2].
  pose proof (sin_rem u ltac:(lra) Hu8) as Hrem.
  rewrite <- (sin_series u) in Hb1, Hb2. fold Gw in Hb1, Hb2.
  destruct (shiftr_real g 24 ltac:(lia)) as [Hs1 Hs2].
  change (Z.opp 24) with (-24)%Z in Hs1, Hs2.
  set (sg := Z.shiftr g 24) in *.
  assert (Hb96 : 0 < b2 (-96)) by apply bpow_gt_0.
  assert (Hb120 : 0 < b2 (-120)) by apply bpow_gt_0.
  set (y := IZR sg * b2 (-96)).
  assert (EV : IZR (un * sg) * b2 (-96 - k) = u * y).
  { unfold u, y. rewrite mult_IZR. replace (-96 - k)%Z with (-96 + - k)%Z by lia.
    rewrite bpow_plus. ring. }
  assert (Hy1 : y <= IZR g * b2 (-24) * b2 (-96)) by (unfold y; apply Rmult_le_compat_r; lra).
  replace (IZR g * b2 (-24) * b2 (-96)) with (IZR g * b2 (-120)) in Hy1
    by (rewrite <- b2_24_96; ring).
  assert (Hy2 : (IZR g * b2 (-24) - 1) * b2 (-96) < y) by (unfold y; apply Rmult_lt_compat_r; lra).
  replace ((IZR g * b2 (-24) - 1) * b2 (-96)) with (IZR g * b2 (-120) - b2 (-96)) in Hy2
    by (rewrite <- b2_24_96; ring).
  rewrite b2_96 in Hy2.
  apply Rabs_le_inv in Hg.
  assert (HgB : -5 * b2 (-120) <= IZR g * b2 (-120) - Gw <= 5 * b2 (-120)).
  { replace (IZR g * b2 (-120) - Gw) with ((IZR g - b2 120 * Gw) * b2 (-120)).
    2:{ transitivity (IZR g * b2 (-120) - (b2 120 * b2 (-120)) * Gw); [ring | rewrite b2_120_120; ring]. }
    split; apply Rmult_le_compat_r; lra. }
  assert (Hd : -16777221 * b2 (-120) <= y - Gw <= 5 * b2 (-120)) by lra.
  assert (Hu1 : u * (y - Gw) <= u * (5 * b2 (-120))) by (apply Rmult_le_compat_l; lra).
  assert (Hu2 : u * (-16777221 * b2 (-120)) <= u * (y - Gw)) by (apply Rmult_le_compat_l; lra).
  rewrite b2_99 in Hrem.
  assert (Hub : 0 <= u * b2 (-120)) by (apply Rmult_le_pos; lra).
  rewrite EV, b2_95. apply Rabs_le. split; lra.
Qed.

(* ---- the cosine ---- *)

Theorem kernel_cos_err : forall un k : Z,
  (1 <= k <= 149)%Z -> (0 < un)%Z -> (k <= 128 \/ un <= 16777216)%Z ->
  IZR un * b2 (- k) <= / 8 ->
  Rabs (IZR (horner CRQ_B (kernW un k)) * b2 (-120) - cos (2 * PI * (IZR un * b2 (- k))))
    <= b2 (-106).
Proof.
  intros un k Hk Hun Hcase Hu8.
  destruct (kernW_spec un k Hk ltac:(lia) Hcase) as (HW0 & HW1 & HW2).
  set (u := IZR un * b2 (- k)) in *.
  assert (Hu0 : 0 < u).
  { unfold u. apply Rmult_lt_0_compat; [apply (IZR_lt 0); exact Hun | apply bpow_gt_0]. }
  assert (Hw64 : u * u <= / 64).
  { replace (/ 64) with (/ 8 * / 8) by lra. apply Rmult_le_compat; lra. }
  pose proof (horner_B_err (kernW un k) (u * u) HW0 HW1 HW2 Hw64) as Hh.
  set (h := horner CRQ_B (kernW un k)) in *.
  set (Cw := hornerR cosR (u * u)) in *.
  assert (Hpi : 0 < PI) by apply PI_RGT_0.
  assert (Ha0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Ha1 : 2 * PI * u <= PI / 2).
  { apply Rle_trans with (2 * PI * / 8); [apply Rmult_le_compat_l; lra | lra]. }
  pose proof (cos_bracket (2 * PI * u) Ha0 Ha1) as [Hb1 Hb2].
  pose proof (cos_rem u ltac:(lra) Hu8) as Hrem.
  rewrite <- (cos_series u) in Hb1, Hb2. fold Cw in Hb1, Hb2.
  assert (Hb120 : 0 < b2 (-120)) by apply bpow_gt_0.
  apply Rabs_le_inv in Hh.
  assert (HhB : -5 * b2 (-120) <= IZR h * b2 (-120) - Cw <= 5 * b2 (-120)).
  { replace (IZR h * b2 (-120) - Cw) with ((IZR h - b2 120 * Cw) * b2 (-120)).
    2:{ transitivity (IZR h * b2 (-120) - (b2 120 * b2 (-120)) * Cw); [ring | rewrite b2_120_120; ring]. }
    split; apply Rmult_le_compat_r; lra. }
  rewrite b2_107 in Hrem. rewrite b2_106.
  apply Rabs_le. split; lra.
Qed.

Print Assumptions kernel_sin_err.
Print Assumptions kernel_cos_err.
