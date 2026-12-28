(* SFA_Flocq.v: Flocq's sum of two finite numbers, read as whole numbers, has the pattern sum_pat of SFA_Fin.v. Ruling
   ZS-7 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). This file and the files that use it
   rest on the four axioms that Flocq's real numbers bring in. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Unp.
Open Scope Z_scope.

(* ---- rounding a whole number of units, by Flocq's rounding function ---- *)

Lemma nearest_ne (a k : Z) : 0 <= k -> ZnearestE (IZR a / IZR (2 ^ k)) = ne a k.
Proof.
  intro Hk. pose proof (pow_pos k Hk) as P. set (u := 2 ^ k) in *.
  assert (PR : (0 < IZR u)%R) by (apply IZR_lt; exact P).
  assert (F : Zfloor (IZR a / IZR u) = a / u) by (apply Zfloor_div; lia).
  pose proof (Z.div_mod a u ltac:(lia)) as D. pose proof (Z.mod_pos_bound a u P) as R.
  assert (FR : (IZR a / IZR u - IZR (a / u) = IZR (a mod u) / IZR u)%R).
  { rewrite D at 1. rewrite plus_IZR, mult_IZR. field. lra. }
  unfold Znearest. rewrite F, FR. unfold ne. fold u. set (q := a / u) in *. set (r := a mod u) in *.
  assert (CE : r <> 0 -> Zceil (IZR a / IZR u) = q + 1).
  { intro N. rewrite Zceil_floor_neq; [rewrite F; reflexivity |]. rewrite F. intro E.
    assert (Z0 : (IZR r / IZR u = 0)%R) by (rewrite <- FR; lra).
    assert (Z1 : (IZR r = 0)%R) by (apply (Rmult_eq_reg_r (/ IZR u)); [unfold Rdiv in Z0; lra |];
      apply Rinv_neq_0_compat; lra).
    apply N. apply eq_IZR. exact Z1. }
  destruct (Rcompare_spec (IZR r / IZR u) (/ 2)) as [C | C | C].
  - assert (K : 2 * r < u).
    { apply lt_IZR. rewrite mult_IZR. apply (Rmult_lt_compat_r (IZR u)) in C; [|exact PR].
      unfold Rdiv in C. rewrite Rmult_assoc, Rinv_l, Rmult_1_r in C by lra. lra. }
    rewrite (proj2 (Z.ltb_ge u (2 * r))), (proj2 (Z.eqb_neq (2 * r) u)) by lia. reflexivity.
  - assert (K : 2 * r = u).
    { apply eq_IZR. rewrite mult_IZR. apply (f_equal (fun z => z * IZR u)%R) in C.
      unfold Rdiv in C. rewrite Rmult_assoc, Rinv_l, Rmult_1_r in C by lra. lra. }
    rewrite (proj2 (Z.ltb_ge u (2 * r))), (proj2 (Z.eqb_eq (2 * r) u)) by lia. cbn [orb andb].
    rewrite Z.negb_even. destruct (Z.odd q); [apply CE; lia | reflexivity].
  - assert (K : u < 2 * r).
    { apply lt_IZR. rewrite mult_IZR. apply Rgt_lt in C. apply (Rmult_lt_compat_r (IZR u)) in C; [|exact PR].
      unfold Rdiv in C. rewrite Rmult_assoc, Rinv_l, Rmult_1_r in C by lra. lra. }
    rewrite (proj2 (Z.ltb_lt u (2 * r))) by lia. cbn [orb]. apply CE. lia.
Qed.

Lemma zeq (x y : Z) : Zeq_bool x y = (x =? y).
Proof. destruct (Z.eqb_spec x y) as [E | E]; [apply Zeq_bool_true | apply Zeq_bool_false]; exact E. Qed.

Lemma bp (n : Z) : 0 <= n -> bpow radix2 n = IZR (2 ^ n).
Proof. intro H. symmetry. apply (IZR_Zpower radix2). exact H. Qed.

(* two ways to write one number, both with fb + 1 bits or at the bottom, have the same pattern *)
Lemma canon_one (fb m j M k : Z) : 0 <= fb -> 0 <= j -> 0 <= k -> 0 < m < 2 ^ (fb + 1) -> (j = 0 \/ 2 ^ fb <= m) ->
  (k = 0 /\ 0 < M < 2 ^ (fb + 1) \/ 2 ^ fb <= M <= 2 ^ (fb + 1)) -> m * 2 ^ j = M * 2 ^ k ->
  j * 2 ^ fb + m = k * 2 ^ fb + M.
Proof.
  intros Hf Hj Hk Hm Cm CM E. assert (D : 2 ^ (fb + 1) = 2 * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
  pose proof (pow_pos fb Hf) as PF. rewrite D in *. set (F := 2 ^ fb) in *.
  destruct (Z.lt_trichotomy j k) as [C | [C | C]].
  - exfalso. rewrite (pow_split j k) in E by lia. pose proof (pow_pos j Hj) as PJ.
    assert (E2 : m = M * 2 ^ (k - j)) by nia.
    assert (P2 : 2 ^ 1 <= 2 ^ (k - j)) by (apply Z.pow_le_mono_r; lia). change (2 ^ 1) with 2 in P2. nia.
  - subst k. pose proof (pow_pos j Hj) as PJ. nia.
  - rewrite (pow_split k j) in E by lia. pose proof (pow_pos k Hk) as PK.
    assert (E2 : m * 2 ^ (j - k) = M) by nia.
    assert (G1 : 2 ^ fb <= m) by (destruct Cm; [lia | assumption]). fold F in G1.
    assert (J : j - k = 1).
    { destruct (Z_lt_le_dec 1 (j - k)) as [Y | Y]; [exfalso | lia].
      assert (P2 : 2 ^ 2 <= 2 ^ (j - k)) by (apply Z.pow_le_mono_r; lia). change (2 ^ 2) with 4 in P2. nia. }
    rewrite J in E2. change (2 ^ 1) with 2 in E2. nia.
Qed.

Definition EMN (eb fb : Z) : Z := 3 - (2 ^ (eb - 1)) - (fb + 1).

Lemma ffacts (w eb fb : Z) (L : limits w eb fb) : 2 ^ eb = 2 * (2 ^ (eb - 1)) /\ 3 <= eb /\ 2 <= fb /\ 4 <= (2 ^ (eb -
  1)).
Proof. destruct (facts w eb fb L) as (A & C & D & E & F & K). repeat split; try exact F; lia. Qed.

Lemma fx_eq (eb fb : Z) (e : Z) : (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) e = Z.max (e - (fb + 1)) (EMN eb fb).
Proof. reflexivity. Qed.

Lemma round_units (w eb fb : Z) (L : limits w eb fb) (Heb : 0 < eb) (a : Z) : 0 < a ->
  round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE (IZR a * bpow radix2 (EMN eb fb)) = (IZR (ne a (kept
    fb a) * 2 ^ kept fb a) * bpow radix2 (EMN eb fb))%R.
Proof.
  intro Ha. destruct (ffacts w eb fb L) as (_ & _ & F2 & _). assert (K0 : 0 <= kept fb a) by (unfold kept; lia).
  assert (MG : mag_val radix2 (IZR a) (Raux.mag radix2 (IZR a)) = Z.log2 a + 1).
  { apply mag_unique_pos. destruct (Z.log2_spec a Ha) as [A C]. pose proof (Z.log2_nonneg a) as N.
    replace (Z.log2 a + 1 - 1) with (Z.log2 a) by lia. rewrite !bp by lia.
    split; [apply IZR_le | apply IZR_lt]; [exact A |].
    replace (Z.log2 a + 1) with (Z.succ (Z.log2 a)) by lia. exact C. }
  assert (CX : cexp radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) (IZR a * bpow radix2 (EMN eb fb)) = EMN eb fb + kept
    fb a).
  { unfold cexp. rewrite mag_mult_bpow by (apply eq_IZR_contrapositive; lia). rewrite MG, (fx_eq eb fb). unfold kept.
    lia. }
  unfold round, scaled_mantissa. rewrite CX. unfold F2R. cbn [Fnum Fexp].
  replace (IZR a * bpow radix2 (EMN eb fb) * bpow radix2 (- (EMN eb fb + kept fb a)))%R with (IZR a / IZR (2 ^ kept fb
    a))%R.
  - rewrite nearest_ne by exact K0. rewrite mult_IZR, bpow_plus, <- (bp (kept fb a)) by exact K0. ring.
  - rewrite <- bp by exact K0. unfold Rdiv. rewrite <- bpow_opp, Rmult_assoc, <- bpow_plus.
    do 2 f_equal. lia.
Qed.

Definition sgn1 (t m : Z) : Z := if t <? 0 then - m else m.

Lemma round_signed (w eb fb : Z) (L : limits w eb fb) (Heb : 0 < eb) (t : Z) : t <> 0 -> let a := Z.abs t in
  round radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) ZnearestE (IZR t * bpow radix2 (EMN eb fb))
  = (IZR (sgn1 t (ne a (kept fb a) * 2 ^ kept fb a)) * bpow radix2 (EMN eb fb))%R.
Proof.
  intros Ht a. unfold sgn1, a. destruct (Z.ltb_spec t 0) as [C | C].
  - rewrite Z.abs_neq, opp_IZR, Ropp_mult_distr_l_reverse, <- (round_units w eb fb L Heb) by lia.
    rewrite <- round_NE_opp. f_equal. rewrite opp_IZR. ring.
  - rewrite Z.abs_eq by lia. apply (round_units w eb fb L Heb). lia.
Qed.

(* ---- the pattern of a number, through Flocq's plain form of it ---- *)

Definition sgp (eb fb : Z) (s : bool) : Z := if s then 2 ^ (eb + fb) else 0.

Lemma join_eq (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (s : bool) (m e : Z) : Bits.join_bits fb
  eb s m e = sgp eb fb s + e * 2 ^ fb + m.
Proof.
  destruct (ffacts w eb fb L) as (_ & E3 & F2 & _). unfold Bits.join_bits, sgp. rewrite Z.shiftl_mul_pow2 by lia.
  rewrite Z.pow_add_r by lia. change (Zpower 2 eb) with (2 ^ eb). destruct s; ring.
Qed.

(* what a finite number's fields are, from the condition that Flocq carries with it *)
Lemma fields (w eb fb : Z) (L : limits w eb fb) (Heb : 0 < eb) (m : positive) (e : Z) : SpecFloat.bounded (fb + 1) (2 ^
  (eb - 1)) m e = true ->
  EMN eb fb <= e <= (2 ^ (eb - 1)) - (fb + 1) /\ Z.pos m < 2 ^ (fb + 1) /\ (e = EMN eb fb \/ 2 ^ fb <= Z.pos m).
Proof.
  intro H. destruct (ffacts w eb fb L) as (_ & _ & F2 & _).
  unfold SpecFloat.bounded in H. apply andb_true_iff in H. destruct H as [H1 H2]. apply Zle_bool_imp_le in H2.
  unfold SpecFloat.canonical_mantissa in H1. apply Zeq_bool_eq in H1. rewrite (fx_eq eb fb) in H1.
  rewrite Digits.Zpos_digits2_pos in H1.
  pose proof (Digits.Zdigits_correct radix2 (Z.pos m)) as [D1 D2]. rewrite Z.abs_eq in D1, D2 by lia.
  pose proof (Digits.Zdigits_ge_0 radix2 (Z.pos m)) as DN.
  set (d := Digits.Zdigits radix2 (Z.pos m)) in *. change (Zpower radix2 d) with (2 ^ d) in D2.
  change (Zpower radix2 (d - 1)) with (2 ^ (d - 1)) in D1.
  assert (DP : d <= fb + 1) by lia.
  split; [lia |]. split.
  - apply Z.lt_le_trans with (1 := D2). apply Z.pow_le_mono_r; lia.
  - destruct (Z.eq_dec e (EMN eb fb)) as [Y | Y]; [left; exact Y | right]. assert (d = fb + 1) by lia.
    replace (d - 1) with fb in D1 by lia. exact D1.
Qed.

Lemma enc_finite (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (s : bool) (m : positive) (e : Z) (H :
  SpecFloat.bounded (fb + 1) (2 ^ (eb - 1)) m e = true) :
  (enc eb fb) (BinarySingleNaN.B754_finite s m e H) = sgp eb fb s + (e - EMN eb fb) * 2 ^ fb + Z.pos m.
Proof.
  destruct (fields w eb fb L Heb m e H) as (E & M & C). unfold SFW_Statement.enc.
  change (3 - (2 ^ (eb - 1)) - (fb + 1)) with (EMN eb fb). destruct (Z.leb_spec (2 ^ fb) (Z.pos m)) as [Q | Q]; rewrite
    (join_eq w eb fb L Hfb Heb).
  - ring.
  - destruct C as [C | C]; [rewrite C; ring | lia].
Qed.

(* ---- the sum of two finite numbers ---- *)

Lemma inf_reached (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (a :
  Z) : 0 < a -> 2 ^ ((2 ^ (eb - 1)) - EMN eb fb) <= ne a (kept fb a) * 2 ^ kept fb a ->
  inf_mag eb fb <= enc_mag fb a.
Proof.
  intros Ha H. destruct (ffacts w eb fb L) as (F1 & _ & F2 & F4). unfold inf_mag, enc_mag.
  replace ((2 ^ (eb - 1)) - EMN eb fb) with (fb + (2 ^ eb - 2)) in H by (unfold EMN; lia).
  set (k := kept fb a) in *. assert (K0 : 0 <= k) by (unfold k, kept; lia).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos k K0) as PK.
  assert (N : ne a k <= 2 * 2 ^ fb /\ (0 < k -> 2 ^ fb <= ne a k)).
  { assert (D : 2 ^ (fb + 1) = 2 * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring). split.
    - destruct (Z.eq_dec k 0) as [Y | Y].
      + rewrite Y, ne_0. unfold k, kept in Y. destruct (Z.log2_spec a Ha) as [_ C].
        assert (2 ^ Z.succ (Z.log2 a) <= 2 ^ (fb + 1)) by (apply Z.pow_le_mono_r; lia). lia.
      + rewrite <- D. apply ne_kept; [lia | exact Ha | fold k; lia].
    - intro Y. apply ne_kept; [lia | exact Ha | exact Y]. }
  destruct N as [N1 N2].
  destruct (Z_lt_le_dec k (2 ^ eb - 3)) as [Y | Y]; [exfalso |].
  - assert (T : 2 * 2 ^ fb * 2 ^ k < 2 ^ (fb + (2 ^ eb - 2))).
    { change 2 with (2 ^ 1) at 1. rewrite <- !Z.pow_add_r by lia. apply Z.pow_lt_mono_r; lia. }
    nia.
  - destruct (Z.eq_dec k (2 ^ eb - 3)) as [Q | Q].
    + assert (T : 2 * 2 ^ fb * 2 ^ k = 2 ^ (fb + (2 ^ eb - 2))).
      { change 2 with (2 ^ 1) at 1. rewrite <- !Z.pow_add_r by lia. f_equal. lia. }
      assert (2 * 2 ^ fb <= ne a k) by nia. nia.
    + specialize (N2 ltac:(lia)). nia.
Qed.

Lemma sign_of (eb fb : Z) (Heb : 0 < eb) (x : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (t : Z) :
  BinarySingleNaN.is_finite x = true ->
  BinarySingleNaN.B2R x = (IZR t * bpow radix2 (EMN eb fb))%R -> if BinarySingleNaN.Bsign x then t <= 0 else 0 <= t.
Proof.
  intros Fx Vx. pose proof (bpow_gt_0 radix2 (EMN eb fb)) as P.
  destruct x as [s | s | | s m e H]; try discriminate Fx; cbn [BinarySingleNaN.B2R BinarySingleNaN.Bsign] in *.
  - assert (T : IZR t = 0%R) by nra. apply eq_IZR in T. destruct s; lia.
  - unfold F2R in Vx. cbn [Fnum Fexp] in Vx. pose proof (bpow_gt_0 radix2 e) as Q.
    destruct s; cbn [cond_Zopp] in Vx.
    + assert (N : (IZR (- Z.pos m) < 0)%R) by (apply IZR_lt; lia). apply le_IZR. nra.
    + assert (N : (0 < IZR (Z.pos m))%R) by (apply IZR_lt; lia). apply le_IZR. nra.
Qed.

Theorem plus_pat (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x y :
  (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (tx ty : Z) :
  BinarySingleNaN.is_finite x = true -> BinarySingleNaN.is_finite y = true ->
  BinarySingleNaN.B2R x = (IZR tx * bpow radix2 (EMN eb fb))%R -> BinarySingleNaN.B2R y = (IZR ty * bpow radix2 (EMN eb
    fb))%R ->
  tx + ty <> 0 \/ BinarySingleNaN.Bsign x <> BinarySingleNaN.Bsign y ->
  (enc eb fb) (@BinarySingleNaN.Bplus (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE x
    y) = sum_pat eb fb (tx + ty).
Proof.
  intros Fx Fy Vx Vy NZ. destruct (ffacts w eb fb L) as (F1 & _ & F2 & F4).
  pose proof (@BinarySingleNaN.Bplus_correct (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax
    BinarySingleNaN.mode_NE x y Fx Fy) as C.
  set (z := BinarySingleNaN.Bplus BinarySingleNaN.mode_NE x y) in *.
  rewrite Vx, Vy, <- Rmult_plus_distr_r, <- plus_IZR in C. set (t := tx + ty) in *.
  pose proof (bpow_gt_0 radix2 (EMN eb fb)) as PB.
  cbn [BinarySingleNaN.round_mode] in C.
  destruct (Z.eq_dec t 0) as [T0 | T0].
  { (* an exact zero from unlike signs is +0 *)
    destruct NZ as [NZ | NZ]; [contradiction |]. rewrite T0, Rmult_0_l, round_0, Rabs_R0 in C by apply valid_rnd_N.
    rewrite Rlt_bool_true in C by apply bpow_gt_0. rewrite Rcompare_Eq in C by reflexivity.
    destruct C as (C1 & C2 & C3).
    assert (S0 : BinarySingleNaN.Bsign z = false).
    { rewrite C3. destruct (BinarySingleNaN.Bsign x), (BinarySingleNaN.Bsign y); try reflexivity.
      contradiction NZ; reflexivity. }
    rewrite T0. change (sum_pat eb fb 0) with 0.
    destruct z as [s | s | | s m e H]; try discriminate C2; cbn [BinarySingleNaN.Bsign] in S0; subst s.
    - unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). reflexivity.
    - exfalso. cbn [BinarySingleNaN.B2R cond_Zopp] in C1. apply eq_0_F2R in C1. discriminate C1. }
  rewrite (round_signed w eb fb L Heb) in C by exact T0. set (a := Z.abs t) in *. assert (Ha : 0 < a) by (unfold a;
    lia).
  set (k := kept fb a) in *. set (M := ne a k) in *.
  assert (K0 : 0 <= k) by (unfold k, kept; lia).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos k K0) as PK.
  assert (CM : k = 0 /\ 0 < M < 2 ^ (fb + 1) \/ 2 ^ fb <= M <= 2 ^ (fb + 1)).
  { destruct (Z.eq_dec k 0) as [Y | Y].
    - left. split; [exact Y |]. unfold M. rewrite Y, ne_0. split; [exact Ha |]. unfold k, kept in Y.
      destruct (Z.log2_spec a Ha) as [_ Q]. apply Z.lt_le_trans with (1 := Q). apply Z.pow_le_mono_r; lia.
    - right. unfold M. apply ne_kept; [lia | exact Ha | fold k; lia]. }
  assert (MP : 0 < M * 2 ^ k) by (destruct CM as [[_ CM] | CM]; nia).
  assert (AB : (Rabs (IZR (sgn1 t (M * 2 ^ k)) * bpow radix2 (EMN eb fb)) = IZR (M * 2 ^ k) * bpow radix2 (EMN eb
    fb))%R).
  { rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 (EMN eb fb))) by lra. f_equal. rewrite <- abs_IZR. f_equal. unfold
    sgn1.
    destruct (t <? 0); lia. }
  rewrite AB in C.
  assert (SP : sum_pat eb fb t = (if t <? 0 then 2 ^ (eb + fb) else 0) + Z.min (k * 2 ^ fb + M) (inf_mag eb fb)).
  { unfold sum_pat. rewrite (proj2 (Z.eqb_neq _ _)) by exact T0. reflexivity. }
  assert (RC : Rcompare (IZR t * bpow radix2 (EMN eb fb)) 0 = Z.compare t 0).
  { rewrite <- (Rmult_0_l (bpow radix2 (EMN eb fb))), Rcompare_mult_r by exact PB. apply Rcompare_IZR. }
  destruct (Rlt_bool_spec (IZR (M * 2 ^ k) * bpow radix2 (EMN eb fb)) (bpow radix2 (2 ^ (eb - 1)))) as [O | O].
  - (* in range *)
    destruct C as (C1 & C2 & C3). rewrite RC in C3.
    assert (S0 : BinarySingleNaN.Bsign z = (t <? 0)).
    { rewrite C3. unfold Z.ltb. destruct (Z.compare_spec t 0); [contradiction | reflexivity | reflexivity]. }
    destruct z as [s | s | | s m e H]; try discriminate C2; cbn [BinarySingleNaN.Bsign] in S0.
    + exfalso. cbn [BinarySingleNaN.B2R] in C1. symmetry in C1. apply Rmult_integral in C1.
      destruct C1 as [C1 | C1]; [|lra].
      apply eq_IZR in C1. unfold sgn1 in C1. destruct (t <? 0); lia.
    + rewrite (enc_finite w eb fb L Hfb Heb). destruct (fields w eb fb L Heb m e H) as (E & Mm & Cm). cbn
        [BinarySingleNaN.B2R] in C1.
      assert (EQ : Z.pos m * 2 ^ (e - EMN eb fb) = M * 2 ^ k).
      { assert (T : cond_Zopp s (Z.pos m) * 2 ^ (e - EMN eb fb) = sgn1 t (M * 2 ^ k)).
        { apply eq_IZR. apply (Rmult_eq_reg_r (bpow radix2 (EMN eb fb))); [|lra]. rewrite <- C1. unfold F2R. cbn [Fnum
          Fexp].
          rewrite mult_IZR, <- bp by lia. rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal. lia. }
        unfold sgn1 in T. rewrite S0 in T. destruct (t <? 0); cbn [cond_Zopp] in T; lia. }
      pose proof (canon_one fb (Z.pos m) (e - EMN eb fb) M k ltac:(lia) ltac:(lia) K0 ltac:(lia) ltac:(lia) CM EQ) as U.
      rewrite SP, <- U. unfold sgp. rewrite S0. rewrite Z.min_l; [ring |].
      unfold inf_mag. assert (D : 2 ^ (fb + 1) = 2 * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
      assert (E3 : e - EMN eb fb <= 2 ^ eb - 3) by (unfold EMN in *; lia). nia.
  - (* too large *)
    destruct C as [C1 C2].
    assert (S0 : BinarySingleNaN.Bsign x = (t <? 0)).
    { pose proof (sign_of eb fb Heb x tx Fx Vx) as S1. pose proof (sign_of eb fb Heb y ty Fy Vy) as S2. rewrite <- C2 in
      S2.
      destruct (BinarySingleNaN.Bsign x); symmetry; [apply Z.ltb_lt | apply Z.ltb_ge]; unfold t in *; lia. }
    assert (Z1 : z = BinarySingleNaN.B754_infinity (t <? 0)).
    { rewrite S0 in C1. destruct z as [s | s | | s m e H]; cbn in C1; try discriminate C1. inversion C1. reflexivity. }
    rewrite Z1. unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb), SP. rewrite Z.min_r; [unfold sgp,
      inf_mag; ring |].
    apply (inf_reached w eb fb L Hfb Heb Hmax a Ha). fold k M.
    apply le_IZR. rewrite <- bp by (unfold EMN; lia).
    apply (Rmult_le_reg_r (bpow radix2 (EMN eb fb))); [exact PB |]. rewrite <- bpow_plus.
    replace ((2 ^ (eb - 1)) - EMN eb fb + EMN eb fb) with (2 ^ (eb - 1)) by lia. exact O.
Qed.

(* ---- reading a pattern ---- *)

Definition sb (eb fb : Z) (x : Z) : bool := negb (sgf eb fb x =? 0).

Lemma dec_sf (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x : Z) :
  pattern eb fb x ->
  BinarySingleNaN.B2SF ((dec eb fb Hfb Heb Hmax) x)
  = if exf eb fb x =? 2 ^ eb - 1 then (if frf fb x =? 0 then S754_infinity (sb eb fb x) else S754_nan)
    else if exf eb fb x =? 0 then (if frf fb x =? 0 then S754_zero (sb eb fb x)
                                   else S754_finite (sb eb fb x) (Z.to_pos (frf fb x)) (EMN eb fb))
    else S754_finite (sb eb fb x) (Z.to_pos (2 ^ fb + frf fb x)) (exf eb fb x + EMN eb fb - 1).
Proof.
  intro Hx. destruct (ffacts w eb fb L) as (F1 & E3 & F2 & F4). destruct (parts w eb fb L x Hx) as (Rs & Re & Rf & Dx).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE.
  unfold SFW_Statement.dec. rewrite Binary.B2SF_B2BSN. unfold Bits.binary_float_of_bits.
  rewrite Binary.B2SF_FF2B. unfold Bits.binary_float_of_bits_aux, Bits.split_bits.
  change (Zpower 2 fb) with (2 ^ fb). change (Zpower 2 eb) with (2 ^ eb).
  fold (frf fb x). fold (exf eb fb x).
  assert (SB : Zle_bool (2 ^ fb * 2 ^ eb) x = sb eb fb x).
  { unfold sb. assert (P : 2 ^ (eb + fb) = 2 ^ fb * 2 ^ eb) by (rewrite Z.pow_add_r by lia; ring). rewrite P in Dx.
    assert (C : sgf eb fb x = 0 \/ sgf eb fb x = 1) by lia. destruct C as [C | C]; rewrite C in *; cbn [Z.eqb negb].
    - apply Z.leb_gt. nia.
    - apply Z.leb_le. nia. }
  rewrite SB. set (e := exf eb fb x) in *. set (f := frf fb x) in *.
  rewrite !zeq. clearbody e f. destruct (Z.eqb_spec e 0) as [E0 | E0].
  - rewrite (proj2 (Z.eqb_neq e (2 ^ eb - 1))) by lia. destruct f as [| p | p]; [reflexivity | reflexivity | lia].
  - destruct (Z.eqb_spec e (2 ^ eb - 1)) as [E1 | E1].
    + destruct f as [| p | p]; [reflexivity | reflexivity | lia].
    + rewrite (Z.add_comm f). destruct (2 ^ fb + f) as [| p | p] eqn:S; [lia | reflexivity | lia].
Qed.
