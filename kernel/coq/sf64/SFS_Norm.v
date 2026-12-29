(* SFS_Norm.v: the pattern of a number that Flocq's binary_normalize rounds, when the number is a whole number of units
    of
   2^-j of the format's smallest step. SFA_Flocq.v has it for j = 0 only. Ruling PO-3 (a). Scratch, private; the lead
   (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq.
From MKF.sf64 Require Import SFS_Vals SFS_Conv.
Open Scope Z_scope.

Lemma round_fine (eb fb : Z) (Heb : 0 < eb) (a j : Z) : 0 < a -> 0 <= j -> let k := kept (fb + j) a in
  round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE (IZR a * bpow radix2 ((SFA_Flocq.EMN eb fb) - j)) =
    (IZR (ne a (j + k) * 2 ^ k) * bpow radix2 (SFA_Flocq.EMN eb fb))%R.
Proof.
  intros Ha Hj k. assert (K0 : 0 <= k) by (unfold k, kept; lia).
  assert (MG : Raux.mag_val radix2 (IZR a) (Raux.mag radix2 (IZR a)) = Z.log2 a + 1).
  { apply mag_unique_pos. destruct (Z.log2_spec a Ha) as [A C]. pose proof (Z.log2_nonneg a) as N.
    replace (Z.log2 a + 1 - 1) with (Z.log2 a) by lia. rewrite !bp by lia.
    split; [apply IZR_le | apply IZR_lt]; [exact A |].
    replace (Z.log2 a + 1) with (Z.succ (Z.log2 a)) by lia. exact C. }
  assert (CX : cexp radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) (IZR a * bpow radix2 ((SFA_Flocq.EMN eb fb) - j)) =
    (SFA_Flocq.EMN eb fb) + k).
  { unfold cexp. rewrite mag_mult_bpow by (apply eq_IZR_contrapositive; lia).
    rewrite MG, fx_eq. unfold k, kept. lia. }
  unfold round, scaled_mantissa. rewrite CX. unfold F2R. cbn [Fnum Fexp].
  replace (IZR a * bpow radix2 ((SFA_Flocq.EMN eb fb) - j) * bpow radix2 (- ((SFA_Flocq.EMN eb fb) + k)))%R with (IZR a
    / IZR (2 ^ (j + k)))%R.
  - rewrite nearest_ne by lia. rewrite mult_IZR, bpow_plus, <- (bp k) by exact K0. ring.
  - rewrite <- bp by lia. unfold Rdiv. rewrite <- bpow_opp, Rmult_assoc, <- bpow_plus. do 2 f_equal. lia.
Qed.

(* the kept part of a fine number *)
Lemma kept_part (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (a j : Z) : 0 < a -> 0 <= j -> let k := kept (fb + j) a in
  0 <= k /\ 0 <= ne a (j + k) <= 2 * 2 ^ fb /\ (0 < k -> 2 ^ fb <= ne a (j + k)).
Proof.
  intros Ha Hj k. assert (K0 : 0 <= k) by (unfold k, kept; lia). split; [exact K0 |].
  destruct (Z.log2_spec a Ha) as [A C].
  assert (D : 2 * 2 ^ fb = 2 ^ (fb + 1)) by (rewrite Z.pow_add_r by lia; ring).
  split.
  - rewrite D. apply ne_bounds; [lia |]. rewrite Z.mul_0_l, <- Z.pow_add_r by lia. split; [lia |].
    apply Z.lt_le_incl, Z.lt_le_trans with (1 := C). apply Z.pow_le_mono_r; [lia |]. unfold k, kept. lia.
  - intro P. apply (ne_bounds a (j + k) (2 ^ fb) (2 ^ (fb + 1))); [lia |]. rewrite <- !Z.pow_add_r by lia.
    replace (fb + (j + k)) with (Z.log2 a) by (unfold k, kept in *; lia).
    replace (fb + 1 + (j + k)) with (Z.succ (Z.log2 a)) by (unfold k, kept in *; lia). lia.
Qed.

Lemma inf_reached_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (M
  k : Z) : 0 <= k -> 0 <= M <= 2 * 2 ^ fb -> (0 < k -> 2 ^ fb <= M) ->
  2 ^ ((2 ^ (eb - 1)) - (SFA_Flocq.EMN eb fb)) <= M * 2 ^ k -> inf_mag eb fb <= k * 2 ^ fb + M.
Proof.
  intros K0 N1 N2 H. destruct (ffacts w eb fb L) as (F1 & _ & F2 & F4). unfold inf_mag.
  replace ((2 ^ (eb - 1)) - (SFA_Flocq.EMN eb fb)) with (fb + (2 ^ eb - 2)) in H by (unfold SFA_Flocq.EMN; lia).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos k K0) as PK.
  destruct (Z_lt_le_dec k (2 ^ eb - 3)) as [Y | Y]; [exfalso |].
  - assert (T : 2 * 2 ^ fb * 2 ^ k < 2 ^ (fb + (2 ^ eb - 2))).
    { change 2 with (2 ^ 1) at 1. rewrite <- !Z.pow_add_r by lia. apply Z.pow_lt_mono_r; lia. }
    nia.
  - destruct (Z.eq_dec k (2 ^ eb - 3)) as [Q | Q].
    + assert (T : 2 * 2 ^ fb * 2 ^ k = 2 ^ (fb + (2 ^ eb - 2))).
      { change 2 with (2 ^ 1) at 1. rewrite <- !Z.pow_add_r by lia. f_equal. lia. }
      assert (2 * 2 ^ fb <= M) by nia. nia.
    + specialize (N2 ltac:(lia)). nia.
Qed.

Theorem norm_pat (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (s :
  bool) (m : positive) (e a j : Z) : 0 < a -> 0 <= j ->
  (IZR (Z.pos m) * bpow radix2 e = IZR a * bpow radix2 ((SFA_Flocq.EMN eb fb) - j))%R ->
  (enc eb fb) (@BinarySingleNaN.binary_normalize (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax
    BinarySingleNaN.mode_NE (cond_Zopp s (Z.pos m)) e s)
  = (SFA_Flocq.sgp eb fb) s + Z.min (enc_at fb j a) (inf_mag eb fb).
Proof.
  intros Ha Hj EQ. destruct (ffacts w eb fb L) as (F1 & _ & F2 & F4).
  pose proof (@BinarySingleNaN.binary_normalize_correct (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax
    BinarySingleNaN.mode_NE
                (cond_Zopp s (Z.pos m)) e s) as C.
  set (z := BinarySingleNaN.binary_normalize _ _ _ _ _ _ _ _) in *.
  destruct (kept_part eb fb Hfb Heb a j Ha Hj) as (K0 & N1 & N2). pose proof (round_fine eb fb Heb a j Ha Hj) as RF. cbv
    zeta in RF.
  unfold enc_at. set (k := kept (fb + j) a) in *. set (M := ne a (j + k)) in *.
  pose proof (bpow_gt_0 radix2 (SFA_Flocq.EMN eb fb)) as PB. pose proof (bpow_gt_0 radix2 ((SFA_Flocq.EMN eb fb) - j))
    as PJ.
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos k K0) as PK.
  assert (PA : (0 < IZR a)%R) by (apply IZR_lt; exact Ha).
  assert (VX : F2R (Float radix2 (cond_Zopp s (Z.pos m)) e)
               = (if s then - (IZR a * bpow radix2 ((SFA_Flocq.EMN eb fb) - j)) else IZR a * bpow radix2 ((SFA_Flocq.EMN
                 eb fb) - j))%R).
  { unfold F2R. cbn [Fnum Fexp]. rewrite <- EQ. destruct s; cbn [cond_Zopp]; [rewrite opp_IZR; ring | reflexivity]. }
  assert (RX : round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE (F2R (Float radix2 (cond_Zopp s (Z.pos
    m)) e))
               = (IZR (cond_Zopp s (M * 2 ^ k)) * bpow radix2 (SFA_Flocq.EMN eb fb))%R).
  { rewrite VX. destruct s; cbn [cond_Zopp]; [rewrite round_NE_opp, RF, opp_IZR; ring | exact RF]. }
  assert (POS : (0 < IZR a * bpow radix2 ((SFA_Flocq.EMN eb fb) - j))%R) by (apply Rmult_lt_0_compat; assumption).
  cbn [BinarySingleNaN.round_mode] in C. rewrite RX in C.
  assert (MP : 0 <= M * 2 ^ k) by nia.
  assert (AB : (Rabs (IZR (cond_Zopp s (M * 2 ^ k)) * bpow radix2 (SFA_Flocq.EMN eb fb)) = IZR (M * 2 ^ k) * bpow radix2
    (SFA_Flocq.EMN eb fb))%R).
  { rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 (SFA_Flocq.EMN eb fb))) by lra. f_equal. rewrite <- abs_IZR. f_equal.
    destruct s; cbn [cond_Zopp]; lia. }
  rewrite AB in C.
  destruct (Rlt_bool_spec (IZR (M * 2 ^ k) * bpow radix2 (SFA_Flocq.EMN eb fb)) (bpow radix2 (2 ^ (eb - 1)))) as [O |
    O].
  - (* in range *)
    destruct C as (C1 & C2 & C3).
    assert (S0 : BinarySingleNaN.Bsign z = s).
    { rewrite C3, VX. destruct s; [rewrite Rcompare_Lt by lra | rewrite Rcompare_Gt by lra]; reflexivity. }
    destruct z as [s1 | s1 | | s1 m1 e1 H1]; try discriminate C2; cbn [BinarySingleNaN.Bsign] in S0; subst s1.
    + (* rounded to zero *)
      cbn [BinarySingleNaN.B2R] in C1. symmetry in C1. apply Rmult_integral in C1. destruct C1 as [C1 | C1]; [| lra].
      apply eq_IZR in C1. assert (M0 : M = 0) by (destruct s; cbn [cond_Zopp] in C1; nia).
      assert (k = 0) by (destruct (Z.eq_dec k 0); [assumption | specialize (N2 ltac:(lia)); lia]).
      unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb), M0. subst k.
      replace (kept (fb + j) a) with 0 by congruence. rewrite Z.min_l; [ring |]. unfold inf_mag. nia.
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
  - (* too large *)
    assert (Z1 : z = BinarySingleNaN.B754_infinity s).
    { assert (T : Rlt_bool (F2R (Float radix2 (cond_Zopp s (Z.pos m)) e)) 0 = s).
      { rewrite VX. destruct s; [apply Rlt_bool_true | apply Rlt_bool_false]; lra. }
      rewrite T in C. destruct z as [s1 | s1 | | s1 m1 e1 H1]; cbn in C; try discriminate C. inversion C. reflexivity. }
    rewrite Z1. unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). rewrite Z.min_r; [unfold inf_mag; ring
      |].
    apply (inf_reached_at w eb fb L Hfb Heb Hmax); [exact K0 | exact N1 | exact N2 |].
    apply le_IZR. rewrite <- bp by (unfold SFA_Flocq.EMN; lia).
    apply (Rmult_le_reg_r (bpow radix2 (SFA_Flocq.EMN eb fb))); [exact PB |]. rewrite <- bpow_plus.
    replace ((2 ^ (eb - 1)) - (SFA_Flocq.EMN eb fb) + (SFA_Flocq.EMN eb fb)) with (2 ^ (eb - 1)) by lia. exact O.
Qed.

(* every number's pattern fits the format *)
Lemma enc_range (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (z :
  (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) : 0 <= (enc eb fb) z < 2 ^ (1 + eb + fb).
Proof.
  destruct (ffacts w eb fb L) as (F1 & E3 & F2 & F4).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE.
  assert (D : 2 ^ (1 + eb + fb) = 2 * (2 ^ eb * 2 ^ fb)) by (rewrite !Z.pow_add_r by lia; ring).
  assert (D2 : 2 ^ (eb + fb) = 2 ^ eb * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
  assert (D3 : 2 ^ fb = 2 * 2 ^ (fb - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  assert (G : forall s e m, 0 <= e < 2 ^ eb -> 0 <= m < 2 ^ fb -> 0 <= (SFA_Flocq.sgp eb fb) s + e * 2 ^ fb + m < 2 ^ (1
    + eb + fb)).
  { intros s e m He Hm. rewrite D. unfold SFA_Flocq.sgp. rewrite D2. destruct s; nia. }
  destruct z as [s | s | | s m e H].
  - unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). apply G; lia.
  - unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). apply G; lia.
  - unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). apply G; lia.
  - rewrite (enc_finite w eb fb L Hfb Heb). destruct (fields w eb fb L Heb m e H) as (E & Mm & _).
    assert (D4 : 2 ^ (fb + 1) = 2 * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
    assert (E4 : 0 <= e - (SFA_Flocq.EMN eb fb) <= 2 ^ eb - 3) by (unfold SFA_Flocq.EMN in *; lia).
    rewrite D. unfold SFA_Flocq.sgp. rewrite D2. destruct s; nia.
Qed.
