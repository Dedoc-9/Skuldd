(* CRQ_Main.v, for version 2 of the statements: lemma L8 of the proof plan for SINCOS32_CR (exact points, zero
   signs, the non-finite patterns, the outputs as patterns) and the closing theorem of the statement of record,
       Theorem SINCOS32_CR_OF_CLEAR_proved : SINCOS32_CR_OF_CLEAR.
   which is CRQ_CLEAR -> SINCOS32_CR (SINCOS32_CR_Statement.v): IF, for every folded numerator and exponent the
   kernel's series can meet (crq_class), the true sine and the true cosine each lie between the two ties around one
   binary32 value with the kernel's error to spare (CRQ_CLEAR, CRQ_Clear.v), THEN the four clauses CRQ_RANGE,
   CRQ_NEAREST, CRQ_ZERO and CRQ_NONFINITE hold. CRQ_CLEAR is not proved here: this file does not prove
   SINCOS32_CR.
   Ported from version 1's CRQ_Main.v (sha256 a3e3439529dd74c884d97d32cab11c38a5f54a6da24eb3e7453f33cacccf8667) by
   gen/port.py. What changed: the import lines; the outside reviewer's words, which are the statement's;
   tie_clear and CRQ_CLEAR are no longer defined here (they are CRQ_Clear.v's, with the same bodies); is_zero32 is
   this file's own word for "0 or 80000000", where version 1 used the reviewer's word for it; the last theorem
   is the statement's SINCOS32_CR_OF_CLEAR, its four clauses proved from crq_point as version 1 proved the
   reviewer's parts (a), (c) and (d) and CRQ_NEAREST, with CRQ_ZERO in the statement's own form (on zero32 s) and
   no faithful half; one Print Assumptions line, of that theorem. Every other line is version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement.
From MKF.sincos32c Require Import CRQ_Format CRQ_Round CRQ_Transfer CRQ_Pi CRQ_Series CRQ_KErr CRQ_Fold.
Local Open Scope Z_scope.
Local Open Scope R_scope.

(* ---- a zero of either sign, as a pattern ---- *)

(* is_zero32 w: w is the pattern of +0 or of -0 (the statement's zero32 false or zero32 true) *)
Definition is_zero32 (w : Z) : Prop := w = 0%Z \/ w = 2147483648%Z.

(* ---- exact results ---- *)

Lemma exact_nearest : forall (out : Z) (V : R),
  finite_pattern32 out -> value32 out = V -> nearest_rounding32 out V.
Proof.
  intros out V Hf Hv. split; [exact Hf|]. intros q _ Hne. rewrite Hv in Hne |- *.
  replace (V - V) with 0 by ring. rewrite Rabs_R0. apply Rabs_pos_lt. intro H0. apply Hne. lra.
Qed.

Lemma value_zero : value32 0 = 0 /\ finite_pattern32 0.
Proof.
  destruct (enc32_sub false 0 ltac:(lia)) as (Hf & _ & Hv).
  change (enc32 false 0 0) with 0%Z in Hf, Hv. cbv beta iota in Hv.
  split; [rewrite Hv; ring | exact Hf].
Qed.

Lemma value_negzero : value32 2147483648 = 0 /\ finite_pattern32 2147483648.
Proof.
  destruct (enc32_sub true 0 ltac:(lia)) as (Hf & _ & Hv).
  change (enc32 true 0 0) with 2147483648%Z in Hf, Hv. cbv beta iota in Hv.
  split; [rewrite Hv; ring | exact Hf].
Qed.

Lemma value_one : value32 ONE32 = 1 /\ finite_pattern32 ONE32 /\ Z.testbit ONE32 31 = false.
Proof.
  destruct (enc32_normal false 127 0 ltac:(lia) ltac:(lia)) as (Hf & Ht & Hv).
  change (enc32 false 127 0) with ONE32 in Hf, Ht, Hv. cbv beta iota in Hv.
  change (0 + 8388608)%Z with 8388608%Z in Hv. change (127 - 150)%Z with (-23)%Z in Hv.
  change (b2 (-23)) with (/ 8388608) in Hv.
  split; [rewrite Hv; field | split; assumption].
Qed.

Lemma value_signed_one : forall b : bool,
  finite_pattern32 (ONE32 + signbit b) /\ value32 (ONE32 + signbit b) = sgn_if b 1 /\
  ~ is_zero32 (ONE32 + signbit b).
Proof.
  intro b. destruct value_one as (Hv & Hf & Ht).
  split; [|split].
  - rewrite (signbit_flip ONE32 b Hf Ht). destruct b; cbv beta iota.
    + exact (proj1 (flip32_value ONE32 Hf)).
    + exact Hf.
  - rewrite (signbit_flip ONE32 b Hf Ht). destruct b; cbv beta iota.
    + rewrite (proj2 (flip32_value ONE32 Hf)), Hv. reflexivity.
    + exact Hv.
  - unfold is_zero32, ONE32, signbit. destruct b; cbv beta iota; lia.
Qed.

Lemma zero_nearest : forall (w : Z) (b : bool), (w = 0%Z \/ w = 2147483648%Z) ->
  nearest_rounding32 w (sgn_if b 0).
Proof.
  intros w b Hw. replace (sgn_if b 0) with 0 by (destruct b; cbv beta iota delta [sgn_if]; ring).
  apply exact_nearest; destruct Hw; subst w;
    first [exact (proj2 value_zero) | exact (proj1 value_zero)
          | exact (proj2 value_negzero) | exact (proj1 value_negzero)].
Qed.

Lemma one_nearest : forall b : bool, nearest_rounding32 (ONE32 + signbit b) (sgn_if b 1).
Proof. intro b. destruct (value_signed_one b) as (Hf & Hv & _). apply exact_nearest; assumption. Qed.

(* a whole number of turns: the sine is 0 and the cosine is 1 *)
Lemma sincos_whole : forall (s : R) (j : Z), (s = 1 \/ s = -1) -> (0 <= j)%Z ->
  sin (2 * PI * (s * IZR j)) = 0 /\ cos (2 * PI * (s * IZR j)) = 1.
Proof.
  intros s j Hs Hj.
  destruct (whole_turns j 0 Hj) as [H1 H2].
  rewrite Rplus_0_l, sin_0 in H1. rewrite Rplus_0_l, cos_0 in H2.
  destruct Hs as [Hs | Hs]; subst s.
  - replace (2 * PI * (1 * IZR j)) with (2 * PI * IZR j) by ring. split; assumption.
  - replace (2 * PI * (-1 * IZR j)) with (- (2 * PI * IZR j)) by ring.
    rewrite sin_neg, cos_neg, H1, H2. split; [ring | reflexivity].
Qed.

Lemma whole_value : forall p : Z, ((mant32 p =? 0)%Z || (expo32 p >=? 0)%Z)%bool = true ->
  exists j : Z, (0 <= j)%Z /\ IZR (mant32 p) * b2 (expo32 p) = IZR j.
Proof.
  intros p H. apply orb_prop in H. destruct H as [H | H].
  - apply Z.eqb_eq in H. exists 0%Z. split; [lia|]. rewrite H. ring.
  - rewrite Z.geb_leb in H. apply Z.leb_le in H. pose proof (mant32_range p) as Hm.
    exists (mant32 p * 2 ^ expo32 p)%Z. split.
    + apply Z.mul_nonneg_nonneg; [lia | apply Z.pow_nonneg; lia].
    + rewrite mult_IZR, IZR_pow2 by lia. reflexivity.
Qed.

(* ---- one magnitude: the kernel's number within err of V, and V clear of the ties by err ---- *)

Lemma mag_point : forall (P Q : Z) (V err : R) (b : bool),
  (0 < P)%Z ->
  ((24 <= Z.log2 P)%Z /\ (-126 <= Z.log2 P + Q <= 126)%Z) \/
  ((Z.log2 P + Q < -126)%Z /\ (Q <= -150)%Z) ->
  Rabs (IZR P * b2 Q - V) <= err -> tie_clear V err ->
  nearest_rounding32 (round32 P Q + signbit b) (sgn_if b V) /\
  ~ is_zero32 (round32 P Q + signbit b).
Proof.
  intros P Q V err b HP Hrange Herr (N & e & Hn & H1 & H2).
  apply Rabs_le_inv in Herr.
  assert (Hx : tie_lo N e < IZR P * b2 Q < tie_hi N e) by lra.
  assert (HV : tie_lo N e < V < tie_hi N e) by lra.
  split.
  - exact (round32_transfer P Q N e V b HP Hrange Hn Hx HV).
  - destruct (round32_nearest P Q HP Hrange) as (Hf & Hs & Hw).
    destruct (transfer32 (round32 P Q) N e (IZR P * b2 Q) V Hn Hf Hw Hx HV) as [Hval _].
    intro Hz.
    assert (Hw0 : round32 P Q = 0%Z).
    { destruct Hf as [[Ha Hb] _]. rewrite testbit31 in Hs by lia. apply Z.leb_gt in Hs.
      unfold is_zero32, signbit in Hz. destruct b; cbv beta iota in Hz; lia. }
    rewrite Hw0, (proj1 value_zero) in Hval.
    assert (HN : 0 < IZR N * b2 e).
    { apply Rmult_lt_0_compat; [apply (IZR_lt 0); unfold norm32 in Hn; lia | apply bpow_gt_0]. }
    lra.
Qed.

(* ---- the kernel's two numbers are in round32's range ---- *)

Lemma sin_approx_1 : forall y : R, sin_approx y 1 = y - y * y * y / 6.
Proof.
  intro y. unfold sin_approx. cbn [sum_f_R0]. unfold sin_term. rewrite !INR_fact_Z.
  change (zfact (2 * 0 + 1)) with 1%Z. change (zfact (2 * 1 + 1)) with 6%Z.
  change (2 * 0 + 1)%nat with 1%nat. change (2 * 1 + 1)%nat with 3%nat. field.
Qed.

Lemma sin_half : forall y : R, 0 <= y -> y <= 1 -> y / 2 <= sin y.
Proof.
  intros y H0 H1. pose proof PI2_1 as Hpi.
  destruct (sin_bound y 0 H0 ltac:(lra)) as [Hlo _].
  change (2 * 0 + 1)%nat with 1%nat in Hlo. rewrite sin_approx_1 in Hlo.
  assert (H2 : y * y <= 1 * 1) by (apply Rmult_le_compat; lra).
  assert (H3 : y * y * y <= 1 * 1 * y) by (apply Rmult_le_compat_r; lra).
  lra.
Qed.

Lemma cos_half : forall y : R, 0 <= y -> y <= PI / 4 -> / 2 <= cos y.
Proof.
  intros y H0 H1. pose proof PI_RGT_0 as Hpi.
  assert (H : cos (PI / 3) <= cos y) by (apply cos_decr_1; lra).
  rewrite cos_PI3 in H. lra.
Qed.

Lemma sin_mag_range : forall un k : Z, crq_class un k ->
  (0 < un * Z.shiftr (horner CRQ_A (kernW un k)) 24)%Z /\
  (((24 <= Z.log2 (un * Z.shiftr (horner CRQ_A (kernW un k)) 24))%Z /\
    (-126 <= Z.log2 (un * Z.shiftr (horner CRQ_A (kernW un k)) 24) + (-96 - k) <= 126)%Z) \/
   ((Z.log2 (un * Z.shiftr (horner CRQ_A (kernW un k)) 24) + (-96 - k) < -126)%Z /\
    (-96 - k <= -150)%Z)).
Proof.
  intros un k Hc.
  destruct (class_small un k Hc) as (Hk & Hun & Hcase & Hu0 & Hu8).
  pose proof (kernel_sin_err un k Hk Hun Hcase Hu8) as Herr.
  set (G := Z.shiftr (horner CRQ_A (kernW un k)) 24) in *.
  set (u := IZR un * b2 (- k)) in *.
  apply Rabs_le_inv in Herr.
  destruct two_pi_le_8 as [Hp0 Hp8]. pose proof PI2_1 as Hpi2.
  assert (Hy0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Hy1 : 2 * PI * u <= 1).
  { apply Rle_trans with (8 * / 8); [apply Rmult_le_compat; lra | lra]. }
  pose proof (sin_half (2 * PI * u) Hy0 Hy1) as Hlo.
  destruct (SIN_bound (2 * PI * u)) as [_ Hhi].
  assert (Hpu : 0 <= (PI - 2) * u) by (apply Rmult_le_pos; lra).
  assert (Hb95 : b2 (-95) <= b2 0) by (apply bpow_le; lia).
  change (b2 0) with 1 in Hb95.
  assert (Hub : u * b2 (-95) <= u * 1) by (apply Rmult_le_compat_l; lra).
  assert (EV : IZR (un * G) * b2 (-96 - k) = u * (IZR G * b2 (-96))).
  { unfold u. rewrite mult_IZR. replace (-96 - k)%Z with (-96 + - k)%Z by lia. rewrite bpow_plus. ring. }
  assert (HK1 : u <= IZR (un * G) * b2 (-96 - k)) by lra.
  assert (HK2 : IZR (un * G) * b2 (-96 - k) < 2) by lra.
  assert (Hy : 1 <= IZR G * b2 (-96)).
  { destruct (Rle_lt_dec 1 (IZR G * b2 (-96))) as [H|H]; [exact H|]. exfalso.
    assert (u * (IZR G * b2 (-96)) < u * 1) by (apply Rmult_lt_compat_l; lra). lra. }
  assert (E96 : b2 96 * b2 (-96) = 1) by (rewrite <- bpow_plus; reflexivity).
  assert (HG : (2 ^ 96 <= G)%Z).
  { apply le_IZR. rewrite IZR_pow2 by lia.
    assert (H : 1 * b2 96 <= IZR G * b2 (-96) * b2 96)
      by (apply Rmult_le_compat_r; [apply bpow_ge_0 | exact Hy]).
    replace (IZR G * b2 (-96) * b2 96) with (IZR G * (b2 96 * b2 (-96))) in H by ring.
    rewrite E96 in H. lra. }
  assert (H96 : (0 < 2 ^ 96)%Z) by (apply Z.pow_pos_nonneg; lia).
  assert (HP96 : (2 ^ 96 <= un * G)%Z).
  { apply Z.le_trans with (1 * G)%Z; [lia | apply Z.mul_le_mono_nonneg_r; lia]. }
  assert (HP : (0 < un * G)%Z) by lia.
  assert (HPu : (un * G < 2 ^ (97 + k))%Z).
  { apply lt_IZR. rewrite IZR_pow2 by lia.
    replace (97 + k)%Z with (1 + (96 + k))%Z by lia. rewrite bpow_plus. change (b2 1) with 2.
    assert (E : b2 (96 + k) * b2 (-96 - k) = 1).
    { rewrite <- bpow_plus. replace (96 + k + (-96 - k))%Z with 0%Z by lia. reflexivity. }
    assert (Hbp : 0 < b2 (96 + k)) by apply bpow_gt_0.
    assert (H : IZR (un * G) * b2 (-96 - k) * b2 (96 + k) < 2 * b2 (96 + k))
      by (apply Rmult_lt_compat_r; lra).
    replace (IZR (un * G) * b2 (-96 - k) * b2 (96 + k))
      with (IZR (un * G) * (b2 (96 + k) * b2 (-96 - k))) in H by ring.
    rewrite E in H. lra. }
  assert (L1 : (96 <= Z.log2 (un * G))%Z) by (apply Z.log2_le_pow2; [exact HP | exact HP96]).
  assert (L2 : (Z.log2 (un * G) < 97 + k)%Z) by (apply Z.log2_lt_pow2; [exact HP | exact HPu]).
  split; [exact HP|]. lia.
Qed.

Lemma cos_mag_range : forall un k : Z, crq_class un k ->
  (0 < horner CRQ_B (kernW un k))%Z /\
  (24 <= Z.log2 (horner CRQ_B (kernW un k)))%Z /\
  (-126 <= Z.log2 (horner CRQ_B (kernW un k)) + -120 <= 126)%Z.
Proof.
  intros un k Hc.
  destruct (class_small un k Hc) as (Hk & Hun & Hcase & Hu0 & Hu8).
  pose proof (kernel_cos_err un k Hk Hun Hcase Hu8) as Herr.
  set (h := horner CRQ_B (kernW un k)) in *.
  set (u := IZR un * b2 (- k)) in *.
  apply Rabs_le_inv in Herr.
  pose proof PI_RGT_0 as Hpi.
  assert (Hy0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Hy1 : 2 * PI * u <= PI / 4).
  { apply Rle_trans with (2 * PI * / 8); [apply Rmult_le_compat_l; lra | lra]. }
  pose proof (cos_half (2 * PI * u) Hy0 Hy1) as Hlo.
  destruct (COS_bound (2 * PI * u)) as [_ Hhi].
  assert (Hb106 : b2 (-106) <= b2 (-2)) by (apply bpow_le; lia).
  change (b2 (-2)) with (/ 4) in Hb106.
  assert (Hb120 : 0 < b2 120) by apply bpow_gt_0.
  assert (H1 : / 4 * b2 120 <= IZR h * b2 (-120) * b2 120) by (apply Rmult_le_compat_r; lra).
  assert (H2 : IZR h * b2 (-120) * b2 120 < 2 * b2 120) by (apply Rmult_lt_compat_r; lra).
  replace (IZR h * b2 (-120) * b2 120) with (IZR h * (b2 120 * b2 (-120))) in H1, H2 by ring.
  rewrite b2_120_120 in H1, H2.
  assert (E118 : b2 120 = 4 * b2 118).
  { change 4 with (b2 2). rewrite <- bpow_plus. reflexivity. }
  assert (E121 : b2 121 = 2 * b2 120).
  { change 2 with (b2 1). rewrite <- bpow_plus. reflexivity. }
  assert (Hh1 : (2 ^ 118 <= h)%Z).
  { apply le_IZR. rewrite IZR_pow2 by lia. lra. }
  assert (Hh2 : (h < 2 ^ 121)%Z).
  { apply lt_IZR. rewrite IZR_pow2 by lia. lra. }
  assert (H118 : (0 < 2 ^ 118)%Z) by (apply Z.pow_pos_nonneg; lia).
  assert (HP : (0 < h)%Z) by lia.
  assert (L1 : (118 <= Z.log2 h)%Z) by (apply Z.log2_le_pow2; [exact HP | exact Hh1]).
  assert (L2 : (Z.log2 h < 121)%Z) by (apply Z.log2_lt_pow2; [exact HP | exact Hh2]).
  split; [exact HP|]. lia.
Qed.

(* ---- every finite input ---- *)

Definition point_ok (p : Z) : Prop :=
  nearest_rounding32 (crq_sin p) (sin (2 * PI * value32 p)) /\
  nearest_rounding32 (crq_cos p) (cos (2 * PI * value32 p)) /\
  (is_zero32 (crq_sin p) -> crq_sin p = (if Z.testbit p 31 then 2147483648 else 0)%Z) /\
  (is_zero32 (crq_cos p) -> crq_cos p = 0%Z).

Theorem crq_point : CRQ_CLEAR -> forall p : Z, finite_pattern32 p -> point_ok p.
Proof.
  intros Hclear p Hf. unfold point_ok, crq_sin, crq_cos.
  destruct ((mant32 p =? 0)%Z || (expo32 p >=? 0)%Z)%bool eqn:Hcase.
  - (* a whole number of turns, or zero *)
    rewrite (crq_finite p Hf), Hcase. cbn [fst snd].
    destruct (whole_value p Hcase) as (j & Hj & Hjv).
    pose proof (value_decode p) as Hval. rewrite Hjv in Hval.
    destruct (sincos_whole (sgn32 p) j (sign_factor_cases p) Hj) as [Hs Hc].
    rewrite Hval, Hs, Hc.
    split; [|split; [|split]].
    + apply exact_nearest; destruct (Z.testbit p 31);
        first [exact (proj2 value_negzero) | exact (proj1 value_negzero)
              | exact (proj2 value_zero) | exact (proj1 value_zero)].
    + apply exact_nearest; [exact (proj1 (proj2 value_one)) | exact (proj1 value_one)].
    + intros _. reflexivity.
    + unfold is_zero32, ONE32. lia.
  - destruct (fold_point p Hf Hcase) as (k & q & un & sw & Hcrq & Hq & Hcls & Hs & Hc).
    rewrite Hcrq, Hs, Hc.
    destruct Hf as [Hw Hfin]. destruct (kernel_fields p Hw) as (_ & _ & Hsb & Hz).
    unfold tail. cbv beta zeta. rewrite Hsb, Hz.
    destruct Hcls as [Hun0 | Hcls].
    + (* the exact points: the folded numerator is zero *)
      subst un. change (0 =? 0)%Z with true.
      assert (Ht : turn 0 k = 0) by (unfold turn; ring).
      rewrite Ht, sin_0, cos_0.
      destruct (xorb sw (Z.odd q)); cbv beta iota delta [pick fst snd].
      * split; [apply one_nearest|]. split; [apply zero_nearest; left; reflexivity|].
        split; [intro Hzp; exfalso; exact (proj2 (proj2 (value_signed_one _)) Hzp) | intros _; reflexivity].
      * split; [apply zero_nearest; destruct (Z.testbit p 31); [right | left]; reflexivity|].
        split; [apply one_nearest|].
        split; [intros _; reflexivity | intro Hzp; exfalso; exact (proj2 (proj2 (value_signed_one _)) Hzp)].
    + (* a class: the two series, the kernel's error, the clearance *)
      destruct (class_small un k Hcls) as (Hk & Hun & Hcase2 & Hu0 & Hu8).
      assert (Hne : (un =? 0)%Z = false) by (apply Z.eqb_neq; lia).
      rewrite Hne.
      destruct (Hclear un k Hcls) as [Hcs Hcc].
      pose proof (kernel_sin_err un k Hk Hun Hcase2 Hu8) as Hes.
      pose proof (kernel_cos_err un k Hk Hun Hcase2 Hu8) as Hec.
      destruct (sin_mag_range un k Hcls) as [HPs Hrs].
      destruct (cos_mag_range un k Hcls) as (HPc & Hrc1 & Hrc2).
      fold (turn un k) in Hes, Hec.
      set (Ps := (un * Z.shiftr (horner CRQ_A (kernW un k)) 24)%Z) in *.
      set (h := horner CRQ_B (kernW un k)) in *.
      assert (Ms : forall b : bool,
        nearest_rounding32 (round32 Ps (-96 - k) + signbit b) (sgn_if b (sin (turn un k))) /\
        ~ is_zero32 (round32 Ps (-96 - k) + signbit b)).
      { intro b. apply mag_point with (err := IZR un * b2 (- k) * b2 (-95)); assumption. }
      assert (Mc : forall b : bool,
        nearest_rounding32 (round32 h (-120) + signbit b) (sgn_if b (cos (turn un k))) /\
        ~ is_zero32 (round32 h (-120) + signbit b)).
      { intro b. apply mag_point with (err := b2 (-106)); try assumption. left. split; assumption. }
      destruct (xorb sw (Z.odd q)); cbv beta iota delta [pick fst snd].
      * destruct (Mc (xorb (Z.testbit p 31) (q >=? 2)%Z)) as [A1 A2].
        destruct (Ms ((q =? 1)%Z || (q =? 2)%Z)%bool) as [B1 B2].
        split; [exact A1|]. split; [exact B1|]. split; intro Hzp; contradiction.
      * destruct (Ms (xorb (Z.testbit p 31) (q >=? 2)%Z)) as [A1 A2].
        destruct (Mc ((q =? 1)%Z || (q =? 2)%Z)%bool) as [B1 B2].
        split; [exact A1|]. split; [exact B1|]. split; intro Hzp; contradiction.
Qed.

(* ---- the statement of record: the finite check gives the four clauses ---- *)

Theorem SINCOS32_CR_OF_CLEAR_proved : SINCOS32_CR_OF_CLEAR.
Proof.
  intro Hclear. split; [|split; [|split]].
  - (* CRQ_RANGE: every pattern gives two patterns *)
    intros p Hw. destruct (Z.eq_dec (biased32 p) 255) as [HE|HE].
    + unfold crq_sin, crq_cos. rewrite (crq_nan p Hw HE). cbn [fst snd]. unfold pattern32, NAN32. lia.
    + destruct (crq_point Hclear p (conj Hw HE)) as ([[H1 _] _] & [[H2 _] _] & _).
      split; [exact H1 | exact H2].
  - (* CRQ_NEAREST: at a finite input both results are the nearest patterns, strictly *)
    intros p Hf. destruct (crq_point Hclear p Hf) as (H1 & H2 & _). split; assumption.
  - (* CRQ_ZERO: the sign of a zero *)
    intros p s Hw. destruct (Z.eq_dec (biased32 p) 255) as [HE|HE].
    + unfold crq_sin, crq_cos. rewrite (crq_nan p Hw HE). cbn [fst snd].
      unfold zero32, NAN32. split; intro H; exfalso; destruct s; cbv beta iota in H; lia.
    + destruct (crq_point Hclear p (conj Hw HE)) as (_ & _ & H3 & H4). split.
      * intro Hz.
        assert (Hzp : is_zero32 (crq_sin p)).
        { rewrite Hz. unfold is_zero32, zero32. destruct s; [right | left]; reflexivity. }
        specialize (H3 Hzp). rewrite Hz in H3. unfold zero32 in H3. unfold negative32.
        revert H3. destruct s, (Z.testbit p 31); intro H3; cbv beta iota in H3;
          first [reflexivity | exfalso; lia].
      * intro Hz.
        assert (Hzp : is_zero32 (crq_cos p)).
        { rewrite Hz. unfold is_zero32, zero32. destruct s; [right | left]; reflexivity. }
        specialize (H4 Hzp). rewrite Hz in H4. unfold zero32 in H4.
        destruct s; cbv beta iota in H4; first [reflexivity | exfalso; lia].
  - (* CRQ_NONFINITE: every infinity and every NaN *)
    intros p Hw HE. unfold crq_sin, crq_cos. rewrite (crq_nan p Hw HE). cbn [fst snd].
    unfold NAN32. split; reflexivity.
Qed.

Print Assumptions SINCOS32_CR_OF_CLEAR_proved.
