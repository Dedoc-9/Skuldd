(* SFR_Real.v: the rounding core gives the pattern of Flocq's rounding of any positive real number that the kept words
   stand for well enough: exact where a bit matters, and right in the order against the multiples of 2^g beneath.
     Product,
   quotient, root and whole number all go through this one lemma. Ruling PO-3 (a). Scratch, private; the lead
   (Claude Opus 5.6), 2026-12-23. About the model and not about the C text. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq.
From MKF.sf64 Require Import SFS_Vals SFS_Conv SFS_Norm.
Open Scope Z_scope.

(* the real number y against the whole number v of units 2^x: the same order at every multiple of 2^g units *)
Definition rsits (g : Z) (y : R) (v x : Z) : Prop := forall c : Z,
  ((y < IZR (c * 2 ^ g) * bpow radix2 x)%R <-> v < c * 2 ^ g) /\
  ((y = IZR (c * 2 ^ g) * bpow radix2 x)%R <-> v = c * 2 ^ g).

Lemma rsits_of (g e v n e0 : Z) : 0 <= n -> sits g e v n -> rsits g (IZR e * bpow radix2 e0) v (e0 + n).
Proof.
  intros Hn H c. destruct (H c) as [H1 H2]. pose proof (bpow_gt_0 radix2 e0) as P.
  assert (E : (IZR (c * 2 ^ g) * bpow radix2 (e0 + n) = IZR (c * 2 ^ g * 2 ^ n) * bpow radix2 e0)%R).
  { rewrite (mult_IZR (c * 2 ^ g)), <- (bp n) by exact Hn. rewrite bpow_plus. ring. }
  rewrite E. rewrite <- H1, <- H2. split; split; intro K.
  - apply lt_IZR. apply (Rmult_lt_reg_r (bpow radix2 e0)); assumption.
  - apply Rmult_lt_compat_r; [exact P | apply IZR_lt; exact K].
  - apply eq_IZR. apply (Rmult_eq_reg_r (bpow radix2 e0)); [exact K | lra].
  - rewrite K. reflexivity.
Qed.

(* a whole number q of steps of 2^m units and a rest below one step; the rest is only marked *)
Lemma rsits_rest (y : R) (q m x : Z) : 1 <= m ->
  (IZR (q * 2 ^ m) * bpow radix2 x <= y < IZR ((q + 1) * 2 ^ m) * bpow radix2 x)%R ->
  forall t : bool, (t = false <-> y = (IZR (q * 2 ^ m) * bpow radix2 x)%R) -> rsits m y (q * 2 ^ m + b2z t) x.
Proof.
  intros Hm [H1 H2] t Ht c. pose proof (bpow_gt_0 radix2 x) as P.
  assert (P2 : 2 <= 2 ^ m) by (change 2 with (2 ^ 1) at 1; apply Z.pow_le_mono_r; lia).
  assert (T : 0 <= b2z t <= 1) by (destruct t; cbn [b2z]; lia).
  assert (LE : forall a b, a <= b -> (IZR (a * 2 ^ m) * bpow radix2 x <= IZR (b * 2 ^ m) * bpow radix2 x)%R).
  { intros a b K. apply Rmult_le_compat_r; [lra |]. apply IZR_le. nia. }
  destruct (Z_lt_le_dec q c) as [C | C].
  - pose proof (LE (q + 1) c ltac:(lia)) as K. split; split; intro U; try nia; try lra.
  - pose proof (LE c q C) as K. split; split; intro U; try lra; try nia.
    + assert (Q : c = q). { destruct (Z.eq_dec c q); [assumption | exfalso].
        pose proof (LE (c + 1) q ltac:(lia)) as K2.
        assert (IZR (c * 2 ^ m) * bpow radix2 x < IZR ((c + 1) * 2 ^ m) * bpow radix2 x)%R.
        { apply Rmult_lt_compat_r; [exact P |]. apply IZR_lt. nia. } lra. }
      subst c. apply Ht in U. rewrite U. cbn [b2z]. lia.
    + assert (Q : c = q) by nia. subst c. apply Ht. destruct t; [cbn [b2z] in U; lia | reflexivity].
Qed.

(* the same number with half the unit and twice the count *)
Lemma rsits_twice (g : Z) (y : R) (v x : Z) : 0 <= g -> rsits g y v x -> rsits (g + 1) y (2 * v) (x - 1).
Proof.
  intros Hg H c. destruct (H c) as [H1 H2].
  assert (E : c * 2 ^ (g + 1) = 2 * (c * 2 ^ g)) by (rewrite Z.pow_add_r by lia; ring).
  assert (E2 : (IZR (c * 2 ^ (g + 1)) * bpow radix2 (x - 1) = IZR (c * 2 ^ g) * bpow radix2 x)%R).
  { rewrite E, mult_IZR. replace x with (1 + (x - 1)) at 2 by lia. rewrite (bpow_plus radix2 1).
    change (bpow radix2 1) with 2%R. ring. }
  rewrite E2, E. rewrite H1, H2. split; split; lia.
Qed.

Lemma rsits_up (g k : Z) (y : R) (v x : Z) : 0 <= g <= k -> rsits g y v x -> rsits k y v x.
Proof.
  intros Hg H c. specialize (H (c * 2 ^ (k - g))).
  replace (c * 2 ^ (k - g) * 2 ^ g) with (c * 2 ^ k) in H by (rewrite (pow_split g k) by lia; ring). exact H.
Qed.

(* the nearest whole number is the same for both *)
Lemma rsits_ne (g : Z) (y : R) (v x p : Z) : 0 <= g < p -> rsits g y v x ->
  ZnearestE (y * bpow radix2 (- (x + p))) = ne v p.
Proof.
  intros Hg H. set (z := (y * bpow radix2 (- (x + p)))%R).
  pose proof (pow_pos p ltac:(lia)) as PP. pose proof (Z.div_mod v (2 ^ p) ltac:(lia)) as D.
  pose proof (Z.mod_pos_bound v (2 ^ p) PP) as R. unfold ne. cbv zeta.
  set (q := v / 2 ^ p) in *. set (r := v mod 2 ^ p) in *.
  assert (AT : forall c, ((z < IZR c * bpow radix2 (-1))%R <-> 2 * v < c * 2 ^ p)
                         /\ ((z = IZR c * bpow radix2 (-1))%R <-> 2 * v = c * 2 ^ p)).
  { intro c. destruct (H (c * 2 ^ (p - 1 - g))) as [H1 H2].
    assert (E : c * 2 ^ (p - 1 - g) * 2 ^ g = c * 2 ^ (p - 1)) by (rewrite (pow_split g (p - 1)) by lia; ring).
    rewrite E in H1, H2. assert (E2 : 2 ^ p = 2 * 2 ^ (p - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
    pose proof (bpow_gt_0 radix2 (- (x + p))) as Q.
    assert (F : (IZR c * bpow radix2 (-1) = IZR (c * 2 ^ (p - 1)) * bpow radix2 x * bpow radix2 (- (x + p)))%R).
    { rewrite mult_IZR, <- bp by lia. rewrite !Rmult_assoc, <- !bpow_plus. do 2 f_equal. lia. }
    unfold z. rewrite F. split; split; intro K.
    - apply Rmult_lt_reg_r in K; [| exact Q]. apply H1 in K. lia.
    - apply Rmult_lt_compat_r; [exact Q |]. apply H1. lia.
    - apply Rmult_eq_reg_r in K; [| lra]. apply H2 in K. lia.
    - f_equal. apply H2. lia. }
  assert (HF : forall c, (IZR (2 * c) * bpow radix2 (-1) = IZR c)%R).
  { intro c. rewrite mult_IZR. change (bpow radix2 (-1)) with (/ 2)%R. lra. }
  assert (FL : Zfloor z = q).
  { apply Zfloor_imp. split.
    - rewrite <- HF. apply Rnot_lt_le. intro K. apply AT in K. nia.
    - rewrite <- HF. apply AT. nia. }
  assert (HALF : (IZR q + / 2 = IZR (2 * q + 1) * bpow radix2 (-1))%R).
  { rewrite plus_IZR, Rmult_plus_distr_r, HF. change (bpow radix2 (-1)) with (/ 2)%R. lra. }
  assert (NI : r <> 0 -> Zceil z = q + 1).
  { intro N. rewrite <- FL. apply Zceil_floor_neq. rewrite FL. intro K. symmetry in K. rewrite <- HF in K.
    apply AT in K. nia. }
  unfold Znearest. rewrite FL. destruct (Rcompare_spec (z - IZR q) (/ 2)) as [C | C | C].
  - assert (K : (z < IZR (2 * q + 1) * bpow radix2 (-1))%R) by (rewrite <- HALF; lra). apply AT in K.
    rewrite (proj2 (Z.ltb_ge _ _)) by nia. rewrite (proj2 (Z.eqb_neq (2 * r) _)) by nia. reflexivity.
  - assert (K : (z = IZR (2 * q + 1) * bpow radix2 (-1))%R) by (rewrite <- HALF; lra). apply AT in K.
    rewrite (proj2 (Z.ltb_ge _ _)) by nia. rewrite (proj2 (Z.eqb_eq (2 * r) _)) by nia. cbn [orb andb].
    rewrite Z.negb_even. destruct (Z.odd q); [apply NI; nia | reflexivity].
  - assert (K : ~ (z < IZR (2 * q + 1) * bpow radix2 (-1))%R) by (rewrite <- HALF; lra).
    assert (K2 : ~ (z = IZR (2 * q + 1) * bpow radix2 (-1))%R) by (rewrite <- HALF; lra).
    rewrite (proj1 (AT _)) in K. rewrite (proj2 (AT _)) in K2.
    rewrite (proj2 (Z.ltb_lt _ _)) by nia. cbn [orb]. apply NI. nia.
Qed.

(* a pair with the value v and the exponent field xe inside the text stands for v 2^(xe - BASE) *)
Definition BASE (w : Z) : Z := 16383 + 2 * w.
Definition held (eb : Z) (xe : Z) : Z := Z.max 0 (xe - (SFA_Fin.LOW eb)).
Definition cut (w eb fb : Z) (xe : Z) : Z := 2 * w - 1 - fb + Z.max 0 ((SFA_Fin.LOW eb) - xe).

Lemma round_pack_int (w eb fb : Z) (L : limits w eb fb) (g : cfg) (G : fair w g) (s xe hi lo : Z) :
  0 <= s <= 1 -> 0 <= xe -> word w hi -> word w lo -> 2 ^ (2 * w - 1) <= val w (hi, lo) ->
  let r := fst (round_pack g w eb fb s xe hi lo) in
  pair w r /\ val w r = s * 2 ^ (eb + fb)
     + Z.min (held eb xe * 2 ^ fb + ne (val w (hi, lo)) (cut w eb fb xe)) (inf_mag eb fb).
Proof.
  intros Hs Hxe Hh Hl HV r. destruct (round_pack_at w eb fb L g G s xe hi lo Hs Hxe Hh Hl HV) as [P V].
  split; [exact P |]. unfold r. rewrite V. f_equal. f_equal.
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh). pose proof (LOW_big w eb fb L) as HL.
  assert (HV2 : 0 <= val w (hi, lo) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  set (v := val w (hi, lo)) in *. pose proof (pow_pos xe Hxe) as PX.
  assert (X1 : 2 ^ (2 * w - 1 + xe) <= v * 2 ^ xe) by (rewrite Z.pow_add_r by lia; nia).
  assert (X2 : v * 2 ^ xe < 2 ^ (2 * w + xe)) by (rewrite Z.pow_add_r by lia; nia).
  assert (K : kept (fb + (SFA_Fin.SC w eb fb)) (v * 2 ^ xe) = held eb xe).
  { unfold held. destruct (Z_lt_le_dec xe (SFA_Fin.LOW eb)) as [Q | Q].
    - rewrite Z.max_l by lia. apply kept_small; [unfold SFA_Fin.SC; lia |]. split; [nia |].
      apply Z.lt_le_trans with (1 := X2). apply Z.pow_le_mono_r; [lia |]. unfold SFA_Fin.SC. lia.
    - rewrite Z.max_r by lia. apply kept_big; [unfold SFA_Fin.SC; lia | lia |]. unfold SFA_Fin.SC in *.
      replace (fb + ((SFA_Fin.LOW eb) + (2 * w - 1 - fb)) + (xe - (SFA_Fin.LOW eb))) with (2 * w - 1 + xe) by lia.
      replace (2 * w - 1 + xe + 1) with (2 * w + xe) by lia. lia. }
  unfold enc_at. rewrite K. f_equal.
  replace ((SFA_Fin.SC w eb fb) + held eb xe) with (cut w eb fb xe + xe) by (unfold cut, held, SFA_Fin.SC; lia).
  apply ne_scale; [unfold cut; lia | exact Hxe].
Qed.

Definition signed_r (s : bool) (y : R) : R := if s then (- y)%R else y.

(* what Flocq says of a result z that stands for the number with sign s and size y *)
Definition result (eb fb : Z) (z : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (s : bool) (y : R) : Prop :=
  if Rlt_bool (Rabs (round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE (signed_r s y))) (bpow radix2 (2 ^
    (eb - 1))) then
    BinarySingleNaN.B2R z = round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE (signed_r s y) /\
      BinarySingleNaN.is_finite z = true
    /\ BinarySingleNaN.Bsign z = s
  else BinarySingleNaN.B2SF z = S754_infinity s.

Theorem real_pat (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (z :
  (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (s : bool) (y : R) (g0 v xe : Z) : 0 <= g0 <= 2 * w - 2 - fb
  ->
  2 ^ (2 * w - 1) <= v < 2 ^ (2 * w) -> rsits g0 y v (xe - BASE w) -> result eb fb z s y ->
  (enc eb fb) z = (SFA_Flocq.sgp eb fb) s + Z.min (held eb xe * 2 ^ fb + ne v (cut w eb fb xe)) (inf_mag eb fb).
Proof.
  intros Hg0 Hv HY C. destruct (ffacts w eb fb L) as (F1 & _ & F2 & F4).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh). pose proof (LOW_big w eb fb L) as HL.
  pose proof (bpow_gt_0 radix2 (SFA_Flocq.EMN eb fb)) as PB. pose proof (pow_pos fb ltac:(lia)) as PF.
  (* the size of y *)
  assert (Y1 : (bpow radix2 (2 * w - 1 + (xe - BASE w)) <= y)%R).
  { destruct (HY (2 ^ (2 * w - 1 - g0))) as [H1 _]. rewrite <- Z.pow_add_r in H1 by lia.
    replace (2 * w - 1 - g0 + g0) with (2 * w - 1) in H1 by lia. rewrite <- bp, <- bpow_plus in H1 by lia.
    apply Rnot_lt_le. intro K. apply H1 in K. lia. }
  assert (Y2 : (y < bpow radix2 (2 * w + (xe - BASE w)))%R).
  { destruct (HY (2 ^ (2 * w - g0))) as [H1 _]. rewrite <- Z.pow_add_r in H1 by lia.
    replace (2 * w - g0 + g0) with (2 * w) in H1 by lia. rewrite <- bp, <- bpow_plus in H1 by lia. apply H1. lia. }
  assert (POS : (0 < y)%R) by (pose proof (bpow_gt_0 radix2 (2 * w - 1 + (xe - BASE w))); lra).
  assert (MG : Raux.mag_val radix2 y (Raux.mag radix2 y) = 2 * w + (xe - BASE w)).
  { apply mag_unique_pos. replace (2 * w + (xe - BASE w) - 1) with (2 * w - 1 + (xe - BASE w)) by lia. lra. }
  set (k := held eb xe) in *. set (p := cut w eb fb xe) in *. set (M := ne v p) in *.
  assert (K0 : 0 <= k) by (unfold k, held; lia). assert (P0 : 2 * w - 1 - fb <= p) by (unfold p, cut; lia).
  assert (CX : cexp radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) y = (SFA_Flocq.EMN eb fb) + k).
  { unfold cexp. rewrite MG, fx_eq. unfold k, held, BASE, SFA_Fin.LOW, SFA_Flocq.EMN. lia. }
  assert (PK : (SFA_Flocq.EMN eb fb) + k = xe - BASE w + p) by (unfold k, p, held, cut, BASE, SFA_Fin.LOW,
    SFA_Flocq.EMN; lia).
  assert (RF : round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE y = (IZR (M * 2 ^ k) * bpow radix2
    (SFA_Flocq.EMN eb fb))%R).
  { unfold round, scaled_mantissa. rewrite CX. unfold F2R. cbn [Fnum Fexp]. rewrite PK.
    rewrite (rsits_ne g0 y v (xe - BASE w) p) by (assumption || lia). fold M. rewrite <- PK.
    rewrite mult_IZR, <- (bp k), bpow_plus by exact K0. ring. }
  (* the kept part *)
  assert (N1 : 0 <= M <= 2 * 2 ^ fb).
  { assert (D : 2 * 2 ^ fb = 2 ^ (fb + 1)) by (rewrite Z.pow_add_r by lia; ring). rewrite D.
    apply ne_bounds; [lia |]. rewrite Z.mul_0_l, <- Z.pow_add_r by lia.
    assert (2 ^ (2 * w) <= 2 ^ (fb + 1 + p)) by (apply Z.pow_le_mono_r; lia).
    pose proof (pow_pos (2 * w - 1) ltac:(lia)). lia. }
  assert (N2 : 0 < k -> 2 ^ fb <= M).
  { intro Q. assert (p = 2 * w - 1 - fb) by (unfold k, p, held, cut in *; lia).
    apply (ne_bounds v p (2 ^ fb) (2 ^ (fb + 1))); [lia |]. rewrite <- !Z.pow_add_r by lia.
    replace (fb + p) with (2 * w - 1) by lia. replace (fb + 1 + p) with (2 * w) by lia. lia. }
  pose proof (pow_pos k K0) as PK2.
  assert (RX : round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE (signed_r s y) = (IZR (cond_Zopp s (M * 2
    ^ k)) * bpow radix2 (SFA_Flocq.EMN eb fb))%R).
  { destruct s; cbn [signed_r cond_Zopp]; [rewrite round_NE_opp, RF, opp_IZR; ring | exact RF]. }
  unfold result in C. rewrite RX in C. assert (MP : 0 <= M * 2 ^ k) by nia.
  assert (AB : (Rabs (IZR (cond_Zopp s (M * 2 ^ k)) * bpow radix2 (SFA_Flocq.EMN eb fb)) = IZR (M * 2 ^ k) * bpow radix2
    (SFA_Flocq.EMN eb fb))%R).
  { rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 (SFA_Flocq.EMN eb fb))) by lra. f_equal. rewrite <- abs_IZR. f_equal.
    destruct s; cbn [cond_Zopp]; lia. }
  rewrite AB in C.
  destruct (Rlt_bool_spec (IZR (M * 2 ^ k) * bpow radix2 (SFA_Flocq.EMN eb fb)) (bpow radix2 (2 ^ (eb - 1)))) as [O |
    O].
  - destruct C as (C1 & C2 & S0).
    destruct z as [s1 | s1 | | s1 m1 e1 H1]; try discriminate C2; cbn [BinarySingleNaN.Bsign] in S0; subst s1.
    + cbn [BinarySingleNaN.B2R] in C1. symmetry in C1. apply Rmult_integral in C1. destruct C1 as [C1 | C1]; [| lra].
      apply eq_IZR in C1. assert (M0 : M = 0) by (destruct s; cbn [cond_Zopp] in C1; nia).
      assert (Z0 : k = 0) by (destruct (Z.eq_dec k 0); [assumption | specialize (N2 ltac:(lia)); lia]).
      unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb), M0, Z0. rewrite Z.min_l; [ring |].
      unfold inf_mag. nia.
    + rewrite (enc_finite w eb fb L Hfb Heb). destruct (fields w eb fb L Heb m1 e1 H1) as (E & Mm & Cm).
      cbn [BinarySingleNaN.B2R] in C1.
      assert (EQ2 : Z.pos m1 * 2 ^ (e1 - (SFA_Flocq.EMN eb fb)) = M * 2 ^ k).
      { assert (T : cond_Zopp s (Z.pos m1) * 2 ^ (e1 - (SFA_Flocq.EMN eb fb)) = cond_Zopp s (M * 2 ^ k)).
        { apply eq_IZR. apply (Rmult_eq_reg_r (bpow radix2 (SFA_Flocq.EMN eb fb))); [|lra]. rewrite <- C1. unfold F2R.
          cbn [Fnum Fexp].
          rewrite mult_IZR, <- bp by lia. rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal. lia. }
        destruct s; cbn [cond_Zopp] in T; lia. }
      assert (D : 2 ^ (fb + 1) = 2 * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
      assert (M1 : 0 < M).
      { destruct (Z.eq_dec M 0) as [Y | Y]; [exfalso | lia]. rewrite Y, Z.mul_0_l in EQ2.
        pose proof (pow_pos (e1 - (SFA_Flocq.EMN eb fb)) ltac:(lia)). nia. }
      assert (CM : k = 0 /\ 0 < M < 2 ^ (fb + 1) \/ 2 ^ fb <= M <= 2 ^ (fb + 1)).
      { rewrite D. destruct (Z_lt_le_dec M (2 ^ fb)) as [Y | Y]; [left | right; lia].
        split; [| lia]. destruct (Z.eq_dec k 0); [assumption | specialize (N2 ltac:(lia)); lia]. }
      pose proof (canon_one fb (Z.pos m1) (e1 - (SFA_Flocq.EMN eb fb)) M k ltac:(lia) ltac:(lia) K0 ltac:(lia)
        ltac:(lia) CM EQ2) as U.
      rewrite <- U. rewrite Z.min_l; [ring |]. unfold inf_mag.
      assert (E3 : e1 - (SFA_Flocq.EMN eb fb) <= 2 ^ eb - 3) by (unfold SFA_Flocq.EMN in *; lia). nia.
  - assert (Z1 : z = BinarySingleNaN.B754_infinity s).
    { destruct z as [s1 | s1 | | s1 m1 e1 H1]; cbn in C; try discriminate C. inversion C. reflexivity. }
    rewrite Z1. unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). rewrite Z.min_r; [unfold inf_mag; ring
      |].
    refine (inf_reached_at w eb fb L Hfb Heb Hmax M k K0 N1 N2 _).
    apply le_IZR. rewrite <- bp by (unfold SFA_Flocq.EMN; lia).
    apply (Rmult_le_reg_r (bpow radix2 (SFA_Flocq.EMN eb fb))); [exact PB |]. rewrite <- bpow_plus.
    replace ((2 ^ (eb - 1)) - (SFA_Flocq.EMN eb fb) + (SFA_Flocq.EMN eb fb)) with (2 ^ (eb - 1)) by lia. exact O.
Qed.

(* the core's answer is the pattern of the result *)
Theorem core_right (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g :
  cfg) (G : fair w g) (z : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (sg : bool) (s : Z) (y : R) (g0 xe hi
  lo : Z) :
  s = (if sg then 1 else 0) -> 0 <= xe -> word w hi -> word w lo -> 0 <= g0 <= 2 * w - 2 - fb ->
  2 ^ (2 * w - 1) <= val w (hi, lo) -> rsits g0 y (val w (hi, lo)) (xe - BASE w) -> result eb fb z sg y ->
  let r := fst (round_pack g w eb fb s xe hi lo) in pair w r /\ val w r = (enc eb fb) z.
Proof.
  intros Es Hxe Hh Hl Hg0 HV HY HR r. destruct (facts w eb fb L) as (Feb & Few & _).
  destruct (round_pack_int w eb fb L g G s xe hi lo ltac:(destruct sg; lia) Hxe Hh Hl HV) as [P V]. split; [exact P |].
  unfold r. rewrite V. assert (HV2 : 0 <= val w (hi, lo) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  rewrite (real_pat w eb fb L Hfb Heb Hmax z sg y g0 (val w (hi, lo)) xe Hg0 ltac:(lia) HY HR). unfold SFA_Flocq.sgp.
    rewrite Es.
  destruct sg; ring.
Qed.

(* the size of an unpacked number and the room its exponent leaves *)
Lemma unpacked (w eb fb : Z) (L : limits w eb fb) (u : unp) (m : Z) : 0 < m -> m < 2 ^ (fb + (2 ^ eb - 2)) -> finite_as
  w eb fb u m ->
  (IZR m * bpow radix2 (SFA_Flocq.EMN eb fb) = IZR (val w (u_hi u, u_lo u)) * bpow radix2 (u_xe u - BASE w))%R
  /\ 16388 - 2 * (2 ^ (eb - 1)) <= u_xe u <= 16383 + (2 ^ (eb - 1)).
Proof.
  intros Hm Hm2 (W1 & W2 & V1 & X0 & E & _). destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  pose proof (LOW_big w eb fb L) as HL. assert (S0 : 0 <= (SFA_Fin.SC w eb fb)) by (unfold SFA_Fin.SC; lia).
  assert (V2 : 0 <= val w (u_hi u, u_lo u) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  set (v := val w (u_hi u, u_lo u)) in *. set (x := u_xe u) in *. split.
  - replace (SFA_Flocq.EMN eb fb) with ((SFA_Fin.SC w eb fb) + (- BASE w)) by (unfold SFA_Fin.SC, SFA_Fin.LOW, BASE,
      SFA_Flocq.EMN; lia).
    replace (x - BASE w) with (x + (- BASE w)) by lia. rewrite !bpow_plus, <- !Rmult_assoc. f_equal.
    rewrite !bp by assumption. rewrite <- !mult_IZR. f_equal. lia.
  - pose proof (pow_pos (SFA_Fin.SC w eb fb) S0) as PS. pose proof (pow_pos x X0) as PX. split.
    + assert (K : 2 ^ (SFA_Fin.SC w eb fb) < 2 ^ (2 * w + x)) by (rewrite Z.pow_add_r by lia; nia).
      apply Z.pow_lt_mono_r_iff in K; [| lia | lia]. unfold SFA_Fin.SC, SFA_Fin.LOW in K. lia.
    + assert (K : 2 ^ (2 * w - 1 + x) < 2 ^ (fb + (2 ^ eb - 2) + (SFA_Fin.SC w eb fb))).
      { rewrite (Z.pow_add_r 2 (2 * w - 1)), (Z.pow_add_r 2 (fb + _)) by lia. nia. }
      apply Z.pow_lt_mono_r_iff in K; [| lia | lia]. unfold SFA_Fin.SC, SFA_Fin.LOW in K. lia.
Qed.

Lemma mag_top (w eb fb : Z) (L : limits w eb fb) (x : Z) : pattern eb fb x -> exf eb fb x <> 2 ^ eb - 1 -> mag eb fb x <
  2 ^ (fb + (2 ^ eb - 2)).
Proof.
  intros Hx N. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  destruct (parts w eb fb L x Hx) as (_ & Re & Rf & _). pose proof (pow_pos fb ltac:(lia)) as PF. unfold mag.
  destruct (Z.eqb_spec (exf eb fb x) 0) as [E | E].
  - apply Z.lt_le_trans with (2 ^ fb); [lia |]. apply Z.pow_le_mono_r; lia.
  - set (e := exf eb fb x) in *. pose proof (pow_pos (e - 1) ltac:(lia)) as PE.
    apply Z.lt_le_trans with (2 ^ (fb + 1 + (e - 1))).
    + rewrite !Z.pow_add_r by lia. change (2 ^ 1) with 2. nia.
    + apply Z.pow_le_mono_r; lia.
Qed.
