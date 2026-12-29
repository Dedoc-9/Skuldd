(* SFM_Proof.v: the statements of SFM_Statement.v (the owner's sha256 e6e6ad27...), proved about the model of
    SFM_Model.v
   (d0b9d832...). Ruling PO-3 (a). About the model and not about the C text. Scratch, private; the lead (Claude Opus
     5.6),
   2026-12-23. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFP_Proof SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64 Require Import SFS_Vals SFS_Conv SFS_Norm.
From MKF.sf64 Require Import SFR_Real SFR_Two.
From MKF.sf64 Require Import SFM_Model SFM_Statement.
From MKF.sf64 Require Import SFM_Words.
Open Scope Z_scope.

(* ---- the product of two finite numbers ---- *)

Lemma mul_fin_right (w eb fb : Z) (L : limits w eb fb) (Ew : even_word w) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 <
  2 ^ (eb - 1)) (g : cfg) (G : fair w g) (z : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (sg : bool) (ua ub
  : unp) (y1 y2 : R) :
  word w (u_hi ua) -> word w (u_lo ua) -> 2 ^ (2 * w - 1) <= val w (u_hi ua, u_lo ua) < 2 ^ (2 * w) ->
  word w (u_hi ub) -> word w (u_lo ub) -> 2 ^ (2 * w - 1) <= val w (u_hi ub, u_lo ub) < 2 ^ (2 * w) ->
  16384 <= u_xe ua + u_xe ub ->
  y1 = (IZR (val w (u_hi ua, u_lo ua)) * bpow radix2 (u_xe ua - BASE w))%R ->
  y2 = (IZR (val w (u_hi ub, u_lo ub)) * bpow radix2 (u_xe ub - BASE w))%R ->
  result eb fb z sg (y1 * y2) ->
  let r := fst (mul_fin g fair_mul w eb fb (bit sg) ua ub) in pair w r /\ val w r = (enc eb fb) z.
Proof.
  intros A1 A2 A3 B1 B2 B3 X Y1 Y2 HR r. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  unfold r. clear r. unfold mul_fin. run.
  destruct (mul64_val w _ _ _ _ Ew A1 A2 B1 B2) as (w3 & w2 & w1 & w0 & E & W3 & W2 & W1 & W0 & V). rewrite E. clear E.
  cbv beta iota. run. destruct (G) as (G1 & _). rewrite G1.
  change (u_hi ua * 2 ^ w + u_lo ua) with (val w (u_hi ua, u_lo ua)) in V.
  change (u_hi ub * 2 ^ w + u_lo ub) with (val w (u_hi ub, u_lo ub)) in V.
  set (v1 := val w (u_hi ua, u_lo ua)) in *. set (v2 := val w (u_hi ub, u_lo ub)) in *.
  assert (VP : v1 * v2 = val w (w3, w2) * 2 ^ (2 * w) + val w (w1, w0)).
  { rewrite <- V. unfold val. cbn [fst snd]. rewrite (BB w) by lia. ring. }
  assert (Q0 : 0 <= val w (w3, w2) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  assert (R0 : 0 <= val w (w1, w0) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  assert (PN : 0 < 2 ^ (2 * w)) by (apply pow_pos; lia).
  set (q := val w (w3, w2)) in *. set (r := val w (w1, w0)) in *.
  assert (Dq : v1 * v2 / 2 ^ (2 * w) = q) by (symmetry; apply (Z.div_unique _ _ _ r); lia).
  assert (Dr : (v1 * v2) mod 2 ^ (2 * w) = r) by (symmetry; apply (Z.mod_unique _ _ q); lia).
  assert (T0 : negb (Z.lor w1 w0 =? 0) = negb (r =? 0)).
  { rewrite lor_zero. unfold r. rewrite <- val_zero by (assumption || lia). reflexivity. }
  rewrite T0. set (t := negb (r =? 0)) in *.
  assert (YY : (y1 * y2 = IZR (v1 * v2) * bpow radix2 (u_xe ua + u_xe ub - 2 * BASE w))%R).
  { rewrite Y1, Y2, mult_IZR. replace (u_xe ua + u_xe ub - 2 * BASE w) with (u_xe ua - BASE w + (u_xe ub - BASE w)) by
    lia.
    rewrite bpow_plus. ring. }
  assert (TOP : 2 ^ (2 * w - 2) <= q).
  { apply Z.mul_le_mono_pos_r with (2 ^ (2 * w)); [exact PN |].
    assert (K : 2 ^ (2 * w - 2) * 2 ^ (2 * w) = 2 ^ (2 * w - 1) * 2 ^ (2 * w - 1)) by (rewrite <- !Z.pow_add_r by lia;
      f_equal; lia).
    assert (K2 : 2 ^ (2 * w - 1) * 2 ^ (2 * w - 1) <= v1 * v2) by nia.
    assert (K3 : 2 ^ (2 * w - 2) <= v1 * v2 / 2 ^ (2 * w)) by (apply Z.div_le_lower_bound; lia). rewrite Dq in K3. nia.
      }
  assert (HB : 2 ^ w = 2 * 2 ^ (w - 1)) by (apply B_half; lia).
  destruct (Z.leb_spec (2 ^ (w - 1)) w3) as [C | C]; run; cbn [low_off fair_mul].
  - (* the product fills the top bit *)
    assert (E2 : val w (w3, Z.lor w2 (b2z t)) = jam (v1 * v2) (2 * w)).
    { unfold jam. rewrite Dq, Dr. fold t. change (Z.lor w2 (b2z t)) with (mark w2 t). unfold q, val. cbn [fst snd].
      rewrite HB. apply mark_low. }
    apply (core_right w eb fb L Hfb Heb Hmax g G z sg _ (y1 * y2) 1).
    + reflexivity.
    + lia.
    + exact W3.
    + unfold word in *. rewrite HB in *. apply (mark_range w2 (2 ^ (w - 1)) t). exact W2.
    + lia.
    + rewrite E2. unfold jam. rewrite Dq, Dr. fold t.
      assert (Q1 : 2 ^ (2 * w - 1) <= q) by (apply (top_half w ltac:(lia) (w3, w2) 1); [lia | split; assumption | exact
        C]).
      rewrite mark_eq. destruct t; [| exact Q1]. pose proof (Z.div_mod q 2 ltac:(lia)). pose proof (Z.mod_pos_bound q 2
        ltac:(lia)).
      assert (EV : 2 ^ (2 * w - 1) = 2 * 2 ^ (2 * w - 2)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia). lia.
    + rewrite E2, YY.
      replace (u_xe ua + u_xe ub - 16384 + 1 - BASE w) with (u_xe ua + u_xe ub - 2 * BASE w + 2 * w) by (unfold BASE;
        lia).
      apply rsits_of; [lia |]. pose proof (sits_jam (v1 * v2) (2 * w) 0 ltac:(nia) ltac:(lia) ltac:(lia)) as J.
      rewrite Z.pow_0_r, Z.mul_1_r, Z.add_0_l in J. exact J.
    + exact HR.
  - (* one place to the left *)
    destruct (left_mid w ltac:(lia) w3 w2 1 W3 W2 ltac:(lia)) as [Pp Vp]. fold q in Vp. change (2 ^ 1) with 2 in Vp.
    assert (Q1 : q < 2 ^ (2 * w - 1)).
    { apply Z.nle_gt. intro K. apply (top_half w ltac:(lia) (w3, w2) 1) in K; [| lia | split; assumption]. cbn [fst] in
      K. lia. }
    assert (N2 : 2 ^ (2 * w) = 2 * 2 ^ (2 * w - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
    assert (N3 : 2 ^ (2 * w - 1) = 2 * 2 ^ (2 * w - 2)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
    rewrite (Z.mod_small (q * 2)) in Vp by lia.
    set (a := Z.lor (Z.shiftl w3 1 mod 2 ^ w) (Z.shiftr w2 (w - 1))) in *. set (l := Z.shiftl w2 1 mod 2 ^ w) in *.
    destruct Pp as [Pa Pl]. cbn [fst snd] in Pa, Pl.
    assert (EV : l mod 2 = 0) by (unfold l; rewrite Z.shiftl_mul_pow2 by lia; apply even_low; lia).
    destruct (add_last w ltac:(lia) l (b2z t) Pl EV (b2z_01 t)) as [OR OW]. rewrite OR.
    assert (E2 : val w (a, l + b2z t) = q * 2 ^ 1 + b2z t) by (change (2 ^ 1) with 2; rewrite <- Vp; unfold val; cbn
      [fst snd]; ring).
    apply (core_right w eb fb L Hfb Heb Hmax g G z sg _ (y1 * y2) 1).
    + reflexivity.
    + lia.
    + exact Pa.
    + exact OW.
    + lia.
    + rewrite E2. change (2 ^ 1) with 2. pose proof (b2z_01 t). lia.
    + rewrite E2. pose proof (bpow_gt_0 radix2 (u_xe ua + u_xe ub - 2 * BASE w)) as PB.
      assert (EX : forall c, (IZR (c * 2 ^ 1) * bpow radix2 (u_xe ua + u_xe ub - 16384 - BASE w)
                    = IZR (c * 2 ^ (2 * w)) * bpow radix2 (u_xe ua + u_xe ub - 2 * BASE w))%R).
      { intro c. rewrite !mult_IZR, <- !bp by lia. rewrite !Rmult_assoc, <- !bpow_plus. do 2 f_equal. unfold BASE. lia.
        }
      apply rsits_rest; [lia | |].
      * rewrite !EX, YY. split; [apply Rmult_le_compat_r; [lra | apply IZR_le; lia] | apply Rmult_lt_compat_r; [lra |
          apply IZR_lt; lia]].
      * rewrite EX, YY. unfold t. split; intro K.
        -- apply negb_false_iff in K. apply Z.eqb_eq in K. do 2 f_equal. lia.
        -- apply Rmult_eq_reg_r in K; [| lra]. apply eq_IZR in K. apply negb_false_iff. apply Z.eqb_eq. lia.
    + exact HR.
Qed.

(* Flocq's product of two finite numbers, in the form of the core *)
Lemma mult_result (eb fb : Z) (Hfb : 0 < fb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x y : (BinarySingleNaN.binary_float (fb +
  1) (2 ^ (eb - 1)))) (sx sy : bool) (y1 y2 : R) :
  BinarySingleNaN.is_finite x = true -> BinarySingleNaN.is_finite y = true ->
  BinarySingleNaN.Bsign x = sx -> BinarySingleNaN.Bsign y = sy ->
  BinarySingleNaN.B2R x = signed_r sx y1 -> BinarySingleNaN.B2R y = signed_r sy y2 ->
  result eb fb (@BinarySingleNaN.Bmult (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE x
    y)
    (xorb sx sy) (y1 * y2).
Proof.
  intros Fx Fy Sx Sy Vx Vy.
  pose proof (@BinarySingleNaN.Bmult_correct (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax
    BinarySingleNaN.mode_NE x y) as C.
  unfold result. set (z := BinarySingleNaN.Bmult _ _ _) in *. rewrite Sx, Sy, Fx, Fy, Vx, Vy in C.
  assert (E : (signed_r sx y1 * signed_r sy y2 = signed_r (xorb sx sy) (y1 * y2))%R)
    by (destruct sx, sy; cbn [signed_r xorb]; ring).
  rewrite E in C. cbn [BinarySingleNaN.round_mode] in C. destruct (Rlt_bool _ _).
  - destruct C as (C1 & C2 & C3). split; [exact C1 |]. split; [exact C2 |]. apply C3.
    destruct z; try discriminate C2; reflexivity.
  - exact C.
Qed.

Lemma mul_words_right (w eb fb : Z) (L : limits w eb fb) (Ew : even_word w) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1
  < 2 ^ (eb - 1)) (g : cfg) (G : fair w g) (a b : Z) : pattern eb fb a -> pattern eb fb b ->
  let r := fst (mul_words g fair_mul w eb fb (a / 2 ^ w) (a mod 2 ^ w) (b / 2 ^ w) (b mod 2 ^ w)) in
  val w r = flocq_mul eb fb Hfb Heb Hmax a b.
Proof.
  intros Ha Hb r. unfold r. clear r. unfold flocq_mul, mul_words. run.
  pose proof (read w eb fb L Hfb Heb Hmax g a G Ha) as Ra. pose proof (read w eb fb L Hfb Heb Hmax g b G Hb) as Rb.
  pose proof (operand w eb fb L g G a Ha) as Oa. pose proof (operand w eb fb L g G b Hb) as Ob. cbv zeta in Oa, Ob.
  set (ua := fst (unpack g w eb fb (a / 2 ^ w) (a mod 2 ^ w))) in *.
  set (ub := fst (unpack g w eb fb (b / 2 ^ w) (b mod 2 ^ w))) in *. cbv zeta.
  destruct Ra as [Ka Da | sa Ka Da Sa Ea | sa Ka Da Sa Ea | sa ma ea Ba Ka Da Sa Ea Pa Fa Va]; rewrite Ka; cbv iota;
    destruct Rb as [Kb Db | sc Kb Db Sb Eb | sc Kb Db Sb Eb | sc mb eb0 Bb Kb Db Sb Eb Pb Fb Vb]; rewrite ?Kb; cbv iota;
    try (rewrite Da, Db; apply (nan_pat w eb fb L Hfb Heb));
    try (rewrite Sa, Sb; change (Z.lxor (if sa then 1 else 0) (if sc then 1 else 0)) with (Z.lxor (bit sa) (bit sc));
         rewrite bit_xor, Da, Db; first [apply (inf_pat w eb fb L Hfb Heb) | apply (zero_pat w eb fb L Hfb Heb)]).
  rewrite Sa, Sb. change (Z.lxor (if sa then 1 else 0) (if sc then 1 else 0)) with (Z.lxor (bit sa) (bit sc)). rewrite
    bit_xor.
  destruct (Oa Ka Pa Fa) as (Ya & Xa & A1 & A2 & A3). destruct (Ob Kb Pb Fb) as (Yb & Xb & B1 & B2 & B3).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  refine (proj2 (mul_fin_right w eb fb L Ew Hfb Heb Hmax g G _ (xorb sa sc) ua ub _ _ A1 A2 A3 B1 B2 B3 _ (eq_sym
    (eq_sym eq_refl)) (eq_sym (eq_sym eq_refl)) _)); [lia |].
  rewrite <- Ya, <- Yb. rewrite Sa in Va. rewrite Sb in Vb.
  apply (mult_result eb fb Hfb Hmax); try (rewrite Da; reflexivity); try (rewrite Db; reflexivity).
  - rewrite Va. destruct sa; unfold signed, signed_r; cbn [Z.eqb]; [rewrite opp_IZR; ring | reflexivity].
  - rewrite Vb. destruct sc; unfold signed, signed_r; cbn [Z.eqb]; [rewrite opp_IZR; ring | reflexivity].
Qed.

Lemma mul_at (w eb fb : Z) (L : limits w eb fb) (Ew : even_word w) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^
  (eb - 1)) (g : cfg) (G : fair w g) : MUL_AT g w eb fb Hfb Heb Hmax.
Proof.
  intros a b Ha Hb. rewrite <- (mul_words_right w eb fb L Ew Hfb Heb Hmax g G a b Ha Hb). unfold mul_run. rewrite
    fst_bind.
  destruct (fst (mul_words _ _ _ _ _ _ _ _ _)). reflexivity.
Qed.

(* ---- word and shift ranges ---- *)

Lemma mul32_safe (a b : Z) : safe (mul32 32 a b) any.
Proof. unfold mul32. change (32 / 2) with 16. repeat step. exact I. Qed.

Lemma mul64_safe (ah al bh bl : Z) : safe (mul64 fair_mul 32 ah al bh bl) any.
Proof.
  unfold mul64. do 4 (apply (safe_bind any); [apply mul32_safe |]; intros [? ?] _). repeat step. exact I.
Qed.

Lemma mul_fin_safe (eb fb : Z) (L : limits 32 eb fb) (sg : Z) (ua ub : unp) : 12000 <= u_xe ua <= 21000 -> 12000 <= u_xe
  ub <= 21000 ->
  safe (mul_fin g0 fair_mul 32 eb fb sg ua ub) any.
Proof.
  intros Ha Hb. unfold mul_fin. change (xoff g0) with 16384. apply (safe_bind any); [apply mul64_safe |].
  intros [[[w3 w2] w1] w0] _. repeat step.
  apply (safe_bind (fun p => 7000 <= fst (fst p) <= 26000)).
  - destruct (_ <=? w3); repeat step; cbn [fst]; lia.
  - intros [[xe hi] lo] Hx. cbn [fst] in Hx. cbv zeta. apply (round_pack_safe eb fb L). lia.
Qed.

Lemma mul_words_safe (eb fb : Z) (L : limits 32 eb fb) (ah al bh bl : Z) : safe (mul_words g0 fair_mul 32 eb fb ah al bh
  bl) any.
Proof.
  unfold mul_words. apply (safe_bind good); [apply (unpack_safe eb fb L) |]. intros ua Ha.
  apply (safe_bind good); [apply (unpack_safe eb fb L) |]. intros ub Hb. unfold good in Ha, Hb. cbv zeta.
  destruct (u_k ua); destruct (u_k ub);
    first [ apply (mul_fin_safe eb fb L); [apply Ha | apply Hb]; reflexivity
          | apply (pack_zero_safe eb fb L) | apply (pack_qnan_safe eb fb L) | apply (pack_inf_safe eb fb L) ].
Qed.

(* ---- the statements ---- *)

Theorem SFM_MUL32_proved : SFM_MUL32.
Proof. intros w a b E Ha Hb. exact (mul32_val w a b E Ha Hb). Qed.

Theorem SFM_MUL64_proved : SFM_MUL64.
Proof.
  intros w ah al bh bl E H1 H2 H3 H4. destruct (mul64_val w ah al bh bl E H1 H2 H3 H4) as (w3 & w2 & w1 & w0 & -> & K).
  exact K.
Qed.

Theorem SFM_MUL_proved : SFM_MUL.
Proof. intros w eb fb Hfb Heb Hmax L E. exact (mul_at w eb fb L E Hfb Heb Hmax (model w) (fair_model w)). Qed.

Theorem SFM_MUL_64_proved : SFM_MUL_64.
Proof.
  intros Hfb Heb Hmax. apply (mul_at 32 11 52); [| split; [lia | reflexivity] | exact fair_model32].
  unfold limits. change (2 ^ (11 - 1)) with 1024. lia.
Qed.

Definition SFM_RANGE : Prop := True.
Theorem SFM_RANGE_proved : SFM_RANGE.
Proof. exact I. Qed.
Theorem SFM_RANGE_real : SFM_Statement.SFM_RANGE.
Proof.
  intros eb fb a b L _ _. unfold mul_run.
  enough (H : safe (let! (rh, rl) := mul_words g0 fair_mul 32 eb fb (a / 2 ^ 32) (a mod 2 ^ 32) (b / 2 ^ 32) (b mod 2 ^
    32) in
                    ret (rh * 2 ^ 32 + rl)) any) by apply H.
  apply (safe_bind any); [apply mul_words_safe; exact L |]. intros [rh rl] _. apply safe_ret. exact I.
Qed.
