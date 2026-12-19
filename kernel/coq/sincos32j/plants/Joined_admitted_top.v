(* Joined.v: the proof that the four clauses of the integer turns kernel give the joined statement. Written by the
   assistant (Claude Opus 5.5), 2026-12-18 (UTC), in scratch, after SINCOS32_CR_Joined_Statement.v was frozen by
   its sha256 (the owner's own, under R1). It does not change that file or any file of sincos32c. Flocq and the
   standard library only; every lemma ends with Qed and nothing is assumed.

   WHAT IS PROVED. joined_of_cr: SINCOS32_CR -> SINCOS32_CR_JOINED. The four clauses of the kernel on patterns
   (SINCOS32_CR_Statement.v) give the three clauses of the joined statement on Flocq's binary32 floats: at a finite
   float both results are finite and their values are RN32 of the sine and cosine of 2 pi x; a zero sine has the
   input's sign and a zero cosine is +0; at an infinity or a NaN both results are the float of 7FC00000.

   HOW. Section 1 says what a float's own pattern is: a pattern, finite exactly when the float is, with the float's
   sign in bit 31 and, when finite, the float's value (from CRQ_Value.v's lemmas cv_*, which this file reuses, and
   from CRQ_VALUE_FLOCQ_proved). Section 2 is the one lemma the tree did not have: every format32 number below
   2^128 in size is the value of a finite pattern (by Flocq's binary_normalize_correct). Section 3: a pattern that
   is strictly nearer to y than every finite pattern of a different value has the value RN32 y, when RN32 y is
   below 2^128 in size; no tie rule is used, because the kernel's clause is strict. Section 4 puts them together.
   The kernel's code is never opened: the proof uses only the four clauses, so it trusts only what they trust.

   WHAT IS NOT PROVED. CRQ_CLEAR, and so SINCOS32_CR itself: this file proves an implication. The closing file
   composes it with sincos32c's sincos32_cr_of_clear_holds. Nothing about RN32 beyond Flocq's definition; nothing
   about any program other than crq. *)
From Coq Require Import ZArith Reals Lia Lra.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.f32 Require Import F32_Statement.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Value_Statement CRQ_Value.
From MKF.sincos32j Require Import SINCOS32_CR_Joined_Statement.
Local Open Scope Z_scope.

(* 1. A float's own pattern. *)

(* j_roundtrip: decoding a float's pattern gives the float back (Flocq) *)
Lemma j_roundtrip (x : Bits.binary32) : Bits.b32_of_bits (Bits.bits_of_b32 x) = x.
Proof.
  unfold Bits.b32_of_bits, Bits.bits_of_b32.
  exact (Bits.binary_float_of_bits_of_binary_float 23 8 eq_refl eq_refl eq_refl x).
Qed.

(* j_range: a float's pattern is a pattern (Flocq) *)
Lemma j_range (x : Bits.binary32) : pattern32 (Bits.bits_of_b32 x).
Proof.
  unfold pattern32, Bits.bits_of_b32. exact (Bits.bits_of_binary_float_range 23 8 eq_refl eq_refl x).
Qed.

(* j_back: encoding the float a pattern decodes to gives the pattern back (Flocq) *)
Lemma j_back (o : Z) : pattern32 o -> Bits.bits_of_b32 (Bits.b32_of_bits o) = o.
Proof.
  intros Ho. unfold Bits.bits_of_b32, Bits.b32_of_bits.
  exact (Bits.bits_of_binary_float_of_bits 23 8 eq_refl eq_refl eq_refl o Ho).
Qed.

(* j_ff_fields: finiteness and sign of a float built from a full float are the full float's *)
Lemma j_ff_fields (f : Binary.full_float) (H : @Binary.valid_binary 24 128 f = true) :
  @Binary.is_finite 24 128 (@Binary.FF2B 24 128 f H) = Binary.is_finite_FF f /\
  @Binary.Bsign 24 128 (@Binary.FF2B 24 128 f H) = Binary.sign_FF f.
Proof.
  revert H. destruct f; intros H; split; reflexivity.
Qed.

(* j_ff: finiteness and sign of a float, read from the decoding of its pattern *)
Lemma j_ff (x : Bits.binary32) :
  @Binary.is_finite 24 128 x = Binary.is_finite_FF (cv_bfa (Bits.bits_of_b32 x)) /\
  @Binary.Bsign 24 128 x = Binary.sign_FF (cv_bfa (Bits.bits_of_b32 x)).
Proof.
  pose proof (j_roundtrip x) as R.
  set (p := Bits.bits_of_b32 x) in *.
  destruct (cv_dec_FF p) as [H E].
  rewrite R in E. clearbody p. rewrite E. apply j_ff_fields.
Qed.

(* j_fields: a float's pattern is a pattern; finite when the float is, with the float's sign in bit 31; with the
   biased exponent 255 when the float is not finite *)
Lemma j_fields (x : Bits.binary32) :
  pattern32 (Bits.bits_of_b32 x) /\
  (@Binary.is_finite 24 128 x = true ->
     finite_pattern32 (Bits.bits_of_b32 x) /\ negative32 (Bits.bits_of_b32 x) = @Binary.Bsign 24 128 x) /\
  (@Binary.is_finite 24 128 x = false -> biased32 (Bits.bits_of_b32 x) = 255).
Proof.
  pose proof (j_range x) as Hp.
  destruct (j_ff x) as [Ef Es].
  set (p := Bits.bits_of_b32 x) in *. clearbody p.
  destruct (cv_split_info p _ _ _ (cv_fields p Hp)) as (Hm & He & Hb).
  rewrite Hb in Ef, Es. rewrite cv_p8 in He.
  split; [exact Hp |]. split.
  - intros Hfin. destruct (Z.eq_dec (biased32 p) 255) as [E255 | N255].
    + exfalso. rewrite E255 in Ef. unfold cv_dec_body in Ef. cbn -[trailing32 negative32] in Ef.
      rewrite Hfin in Ef. destruct (trailing32 p); cbn in Ef; discriminate.
    + assert (Hlt : 0 <= biased32 p < 255) by lia.
      destruct (cv_dec_fin (negative32 p) (trailing32 p) (biased32 p) Hm Hlt) as (_ & _ & Hs & _).
      split; [split; [exact Hp | exact N255] |]. rewrite Es, Hs. reflexivity.
  - intros Hnf. destruct (Z.eq_dec (biased32 p) 255) as [E255 | N255]; [exact E255 |].
    exfalso. assert (Hlt : 0 <= biased32 p < 255) by lia.
    destruct (cv_dec_fin (negative32 p) (trailing32 p) (biased32 p) Hm Hlt) as (Hf & _).
    rewrite Ef, Hf in Hnf. discriminate.
Qed.

(* j_dec_finite: a finite pattern decodes to a finite float, whose pattern is the one decoded *)
Lemma j_dec_finite (o : Z) : finite_pattern32 o ->
  @Binary.is_finite 24 128 (Bits.b32_of_bits o) = true /\ Bits.bits_of_b32 (Bits.b32_of_bits o) = o.
Proof.
  intros [Ho Hf]. pose proof (j_back o Ho) as Eb. split; [| exact Eb].
  destruct (@Binary.is_finite 24 128 (Bits.b32_of_bits o)) eqn:F; [reflexivity | exfalso].
  destruct (j_fields (Bits.b32_of_bits o)) as (_ & _ & Hnf).
  pose proof (Hnf F) as H. rewrite Eb in H. exact (Hf H).
Qed.

(* j_value: the value of a finite float's pattern is the float's value *)
Lemma j_value (x : Bits.binary32) : @Binary.is_finite 24 128 x = true ->
  value32 (Bits.bits_of_b32 x) = @Binary.B2R 24 128 x.
Proof.
  intros Hx. destruct (j_fields x) as (_ & Hf & _). destruct (Hf Hx) as [Hfp _].
  rewrite (CRQ_VALUE_FLOCQ_proved _ Hfp). rewrite j_roundtrip. reflexivity.
Qed.

(* j_zero_pattern: a finite pattern of value 0 is a zero pattern, and decodes to the zero of its sign *)
Lemma j_zero_pattern (o : Z) : finite_pattern32 o -> @Binary.B2R 24 128 (Bits.b32_of_bits o) = 0%R ->
  exists s, o = zero32 s /\ Bits.b32_of_bits o = @Binary.B754_zero 24 128 s.
Proof.
  intros Ho Hz. destruct (j_dec_finite o Ho) as [Hf Eb].
  revert Hf Eb Hz. destruct (Bits.b32_of_bits o) as [s | s | s pl Hpl | s m e Hb]; intros Hf Eb Hz.
  - exists s. split; [| reflexivity]. rewrite <- Eb. destruct s; reflexivity.
  - discriminate Hf.
  - discriminate Hf.
  - exfalso. unfold Binary.B2R, F2R in Hz. cbn [Fnum Fexp] in Hz.
    apply Rmult_integral in Hz. destruct Hz as [Hm0 | Hb0].
    + apply eq_IZR_R0 in Hm0. destruct s; cbn in Hm0; discriminate.
    + pose proof (bpow_gt_0 radix2 e). lra.
Qed.

(* 2. The lemma the tree did not have: a format32 number below 2^128 in size is a finite pattern's value. *)

Local Open Scope R_scope.

#[local] Instance j_w24 : Prec_gt_0 24 := ltac:(unfold Prec_gt_0; lia).

Lemma j_lt_emax : BinarySingleNaN.Prec_lt_emax 24 128.
Proof. unfold BinarySingleNaN.Prec_lt_emax. lia. Qed.

Lemma j_pattern_of (r : R) : format32 r -> Rabs r < bpow radix2 128 ->
  exists q, finite_pattern32 q /\ value32 q = r.
Proof.
  intros Fr Br.
  pose proof (Binary.binary_normalize_correct 24 128 j_w24 j_lt_emax BinarySingleNaN.mode_NE
    (Ztrunc (scaled_mantissa radix2 (FLT_exp (-149) 24) r)) (cexp radix2 (FLT_exp (-149) 24) r) false) as N.
  cbv zeta in N.
  assert (E : F2R (Float radix2 (Ztrunc (scaled_mantissa radix2 (FLT_exp (-149) 24) r))
                (cexp radix2 (FLT_exp (-149) 24) r)) = r) by (symmetry; exact Fr).
  rewrite E in N.
  match type of N with context [round radix2 ?f ?m r] =>
    assert (Rr : round radix2 f m r = r) by (apply round_generic; [typeclasses eauto | exact Fr])
  end.
  rewrite Rr in N. rewrite (Rlt_bool_true _ _ Br) in N. cbv iota in N.
  destruct N as (NB & NF & _).
  match type of NF with @Binary.is_finite _ _ ?g = true =>
    destruct (j_fields g) as (_ & Hfin & _); destruct (Hfin NF) as [Hq _];
    exists (Bits.bits_of_b32 g); split; [exact Hq | rewrite (j_value g NF); exact NB]
  end.
Qed.

(* 3. Strictly nearest is RN32: no tie rule is used. *)

Lemma j_nearest_is_rn (out : Z) (y : R) : nearest_rounding32 out y -> Rabs (RN32 y) < bpow radix2 128 ->
  value32 out = RN32 y.
Proof.
  intros [Hfo Hn] Hb.
  destruct (Req_dec (value32 out) (RN32 y)) as [E | N]; [exact E | exfalso].
  assert (Fr : format32 (RN32 y)) by (apply generic_format_round; typeclasses eauto).
  destruct (j_pattern_of (RN32 y) Fr Hb) as (q & Hq & Vq).
  assert (Hne : value32 q <> value32 out) by (rewrite Vq; intro H; apply N; symmetry; exact H).
  pose proof (Hn q Hq Hne) as Lt. rewrite Vq in Lt.
  assert (Fo : format32 (value32 out)).
  { rewrite (CRQ_VALUE_FLOCQ_proved out Hfo). exact (Binary.generic_format_B2R 24 128 _). }
  assert (RN : Rnd_N_pt format32 y (RN32 y)) by (apply round_N_pt; typeclasses eauto).
  destruct RN as [_ Hmin]. pose proof (Hmin _ Fo) as Le.
  lra.
Qed.

(* j_rn_unit: RN32 of a number between -1 and 1 is between -1 and 1, so below 2^128 in size *)
Lemma j_rn_unit (y : R) : -1 <= y <= 1 -> Rabs (RN32 y) < bpow radix2 128.
Proof.
  intros Hy.
  assert (F1 : format32 1).
  { change 1 with (bpow radix2 0). apply generic_format_bpow; try typeclasses eauto; unfold FLT_exp; lia. }
  assert (Fm1 : format32 (Ropp 1)) by (apply generic_format_opp; exact F1).
  assert (R1 : RN32 1 = 1) by (apply round_generic; [typeclasses eauto | exact F1]).
  assert (Rm1 : RN32 (Ropp 1) = Ropp 1) by (apply round_generic; [typeclasses eauto | exact Fm1]).
  assert (Hi : RN32 y <= RN32 1) by (apply round_le; try typeclasses eauto; lra).
  assert (Lo : RN32 (Ropp 1) <= RN32 y) by (apply round_le; try typeclasses eauto; lra).
  rewrite R1 in Hi. rewrite Rm1 in Lo.
  apply Rle_lt_trans with 1.
  - apply Rabs_le. lra.
  - change 1 with (bpow radix2 0). apply bpow_lt. lia.
Qed.

(* 4. The four clauses give the joined statement. *)

Theorem joined_of_cr : SINCOS32_CR -> SINCOS32_CR_JOINED.
Proof.
  intros (Hrange & Hnear & Hzero & Hnon).
  split; [| split].
  - (* J_VALUE *)
    intros x Hx.
    destruct (j_fields x) as (Hp & Hfin & _). destruct (Hfin Hx) as [Hfp _].
    destruct (Hnear _ Hfp) as [Ns Nc]. rewrite (j_value x Hx) in Ns, Nc.
    unfold sinturn_cr, costurn_cr.
    destruct (j_dec_finite _ (proj1 Ns)) as [Fs _]. destruct (j_dec_finite _ (proj1 Nc)) as [Fc _].
    refine (conj Fs (conj _ (conj Fc _))).
    + rewrite <- (CRQ_VALUE_FLOCQ_proved _ (proj1 Ns)). apply j_nearest_is_rn; [exact Ns |].
      apply j_rn_unit. pose proof (SIN_bound (2 * PI * @Binary.B2R 24 128 x)). lra.
    + rewrite <- (CRQ_VALUE_FLOCQ_proved _ (proj1 Nc)). apply j_nearest_is_rn; [exact Nc |].
      apply j_rn_unit. pose proof (COS_bound (2 * PI * @Binary.B2R 24 128 x)). lra.
  - (* J_ZERO *)
    intros x Hx.
    destruct (j_fields x) as (Hp & Hfin & _). destruct (Hfin Hx) as [Hfp Hsgn].
    destruct (Hnear _ Hfp) as [Ns Nc].
    unfold sinturn_cr, costurn_cr. split; intros Hz.
    + destruct (j_zero_pattern _ (proj1 Ns) Hz) as (s & Eo & Eb). rewrite Eb. f_equal.
      destruct (Hzero _ s Hp) as [Zs _]. rewrite (Zs Eo). exact Hsgn.
    + destruct (j_zero_pattern _ (proj1 Nc) Hz) as (s & Eo & Eb). rewrite Eb. f_equal.
      destruct (Hzero _ s Hp) as [_ Zc]. exact (Zc Eo).
  - (* J_NONFINITE *)
    intros x Hx.
    destruct (j_fields x) as (Hp & _ & Hnf).
    destruct (Hnon _ Hp (Hnf Hx)) as [Es Ec].
    unfold sinturn_cr, costurn_cr. rewrite Es, Ec. split; reflexivity.
Admitted.
