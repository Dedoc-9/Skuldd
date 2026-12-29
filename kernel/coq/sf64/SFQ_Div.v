(* SFQ_Div.v: the division of two finite numbers. After i turns the first number times 2^i is twice the quotient so far
   times the second plus the remainder; the rest is only marked. For SFQ_Statement.v (the owner's sha256 8f4d0dd4...).
   Ruling PO-3 (a). About the model and not about the C text. Scratch, private; the lead (Claude Opus 5.6), 2026-12-23.
     *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFP_Proof SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64 Require Import SFR_Real SFR_Two.
From MKF.sf64 Require Import SFQ_Model SFQ_Statement.
From MKF.sf64 Require Import SFQ_Steps SFQ_Out.
Open Scope Z_scope.

(* a pair that is known by E goes where it stands, up to the way its type is written *)
Ltac put E := first [rewrite E; cbv beta iota | take E].

(* the true quotient lies in the step of the found one, and at its start only when nothing is left *)
Lemma quot_real (R0 D q r n m x dx : Z) : 0 < D -> 0 <= n -> 0 <= m -> R0 * 2 ^ n = 2 * q * D + r -> 0 <= r < 2 * D ->
  x + m = dx + 1 - n -> let y := (IZR R0 / IZR D * bpow radix2 dx)%R in
  (IZR (q * 2 ^ m) * bpow radix2 x <= y < IZR ((q + 1) * 2 ^ m) * bpow radix2 x)%R
  /\ (y = (IZR (q * 2 ^ m) * bpow radix2 x)%R <-> r = 0).
Proof.
  intros HD Hn Hm E Hr Hx y. assert (PD : (0 < IZR D)%R) by (apply IZR_lt; lia).
  assert (U : forall c, (IZR (c * 2 ^ m) * bpow radix2 x = IZR c * bpow radix2 (dx + 1 - n))%R).
  { intro c. rewrite mult_IZR, <- bp by lia. rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal. lia. }
  rewrite !U, plus_IZR. clear U. pose proof (bpow_gt_0 radix2 (dx + 1 - n)) as PB. pose proof (bpow_gt_0 radix2 n) as
    PN.
  assert (S : bpow radix2 dx = (bpow radix2 (dx + 1 - n) * bpow radix2 n * / 2)%R).
  { change (/ 2)%R with (bpow radix2 (-1)). rewrite <- !bpow_plus. f_equal. lia. }
  assert (K : (IZR R0 * bpow radix2 n = 2 * IZR q * IZR D + IZR r)%R).
  { rewrite bp by lia. rewrite <- mult_IZR, E, plus_IZR, !mult_IZR. ring. }
  assert (Y : (y = (IZR q + IZR r / (2 * IZR D)) * bpow radix2 (dx + 1 - n))%R).
  { unfold y. rewrite S. set (u := bpow radix2 (dx + 1 - n)) in *. set (b := bpow radix2 n) in *.
    replace (IZR R0 / IZR D * (u * b * / 2))%R with ((IZR R0 * b) / (2 * IZR D) * u)%R by (field; lra).
    rewrite K. field. lra. }
  rewrite Y. set (u := bpow radix2 (dx + 1 - n)) in *.
  assert (T0 : (0 <= IZR r / (2 * IZR D))%R) by (apply Rmult_le_pos; [apply IZR_le; lia | apply Rlt_le,
    Rinv_0_lt_compat; lra]).
  assert (T1 : (IZR r / (2 * IZR D) < 1)%R).
  { apply (Rmult_lt_reg_r (2 * IZR D)); [lra |]. unfold Rdiv. rewrite Rmult_assoc, Rinv_l, Rmult_1_r, Rmult_1_l by lra.
    rewrite <- mult_IZR. apply IZR_lt. lia. }
  split; [split; [apply Rmult_le_compat_r; lra | apply Rmult_lt_compat_r; lra] |]. split; intro H.
  - apply Rmult_eq_reg_r in H; [| lra]. assert (Z0 : (IZR r / (2 * IZR D) = 0)%R) by lra.
    unfold Rdiv in Z0. apply Rmult_integral in Z0. destruct Z0 as [Z0 | Z0]; [apply eq_IZR; exact Z0 |].
    exfalso. apply (Rinv_neq_0_compat (2 * IZR D)); [lra | exact Z0].
  - rewrite H. f_equal. unfold Rdiv. rewrite Rmult_0_l. ring.
Qed.

(* ---- the loop ---- *)

Definition inv (w : Z) (R0 D : Z) (i : Z) (s : Z * Z * Z * Z) : Prop :=
  let '(rh, rl, qh, ql) := s in
  pair w (rh, rl) /\ pair w (qh, ql) /\ val w (rh, rl) < 2 * D
  /\ exists q, 0 <= q < 2 ^ i /\ val w (qh, ql) = q * 2 ^ (2 * w - i) /\ R0 * 2 ^ i = 2 * q * D + val w (rh, rl).

Lemma turn (w eb : Z) (Heb : 0 < eb) (dh dl R0 D : Z) (Hw : 4 <= w) (Hdh : word w dh) (Hdl : word w dl) (VD : val w (dh,
  dl) = D) (HD : 0 < D < 2 ^ (2 * w - 2)) (i : Z) (s : Z * Z * Z * Z) : 0 <= i < 2 * w -> inv w R0 D i s -> inv w R0 D
  (i + 1) (fst (div_step w dh dl i s)).
Proof.
  intros Hi H. destruct s as [[[rh rl] qh] ql]. destruct H as ([H1 H2] & [H3 H4] & HR & q & Hq & VQ & E). cbn [fst snd]
    in *.
  assert (D2 : 2 ^ (2 * w - 1) = 2 * 2 ^ (2 * w - 2)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  destruct (sub_top w ltac:(lia) rh rl dh dl H1 H2 Hdh Hdl ltac:(lia) ltac:(lia)) as (th & tl & ES & [T1 T2] & TB & TV).
  cbn [fst snd] in T1, T2. rewrite VD in TB, TV. unfold div_step. rewrite ES. rewrite TB. clear ES TB. cbv beta iota.
  assert (PI : 2 ^ (i + 1) = 2 * 2 ^ i) by (rewrite Z.pow_add_r by lia; ring).
  assert (PQ : 2 ^ (2 * w - i) = 2 * 2 ^ (2 * w - (i + 1))) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  destruct (pair_val w ltac:(lia) (rh, rl) (conj H1 H2)) as [R1 _]. set (R := val w (rh, rl)) in *.
  destruct (Z.leb_spec D R) as [C | C]; cbv beta iota.
  - specialize (TV C).
    assert (VQ2 : val w (qh, ql) = q * 2 ^ (2 * w - 1 - i + 1)) by (rewrite VQ; do 2 f_equal; lia).
    assert (BITS : exists qh' ql', fst (if i <? w then let! t := shr 672 (2 ^ (w - 1)) i in ret (th, tl, Z.lor qh t, ql)
         else let! n := ex 672 (i - w) in let! t := shr 672 (2 ^ (w - 1)) n in ret (th, tl, qh, Z.lor ql t)) = (th, tl,
           qh', ql')
       /\ pair w (qh', ql') /\ val w (qh', ql') = val w (qh, ql) + 2 ^ (2 * w - 1 - i)).
    { destruct (Z.ltb_spec i w) as [K | K]; run; rewrite shr_pow by lia.
      - replace (w - 1 - i) with (2 * w - 1 - i - w) by lia.
        destruct (bit_high w ltac:(lia) qh ql q (2 * w - 1 - i) H3 H4 ltac:(lia) VQ2) as [P1 P2].
        eexists. eexists. split; [reflexivity |]. split; [split; assumption | exact P2].
      - replace (w - 1 - (i - w)) with (2 * w - 1 - i) by lia.
        destruct (bit_low w ltac:(lia) qh ql q (2 * w - 1 - i) H3 H4 ltac:(lia) VQ2) as [P1 P2].
        eexists. eexists. split; [reflexivity |]. split; [split; assumption | exact P2]. }
    destruct BITS as (qh' & ql' & EB & PB & VB). rewrite fst_bind. take EB. rewrite fst_bind.
    destruct (twice_val w ltac:(lia) 674 675 th tl T1 T2 ltac:(lia)) as (h' & l' & ET & PT & VT). put ET.
    rewrite fst_ret. unfold inv. split; [exact PT |]. split; [exact PB |]. rewrite VT, TV. split; [lia |].
    exists (2 * q + 1). split; [lia |]. split; [| rewrite PI; lia].
    rewrite VB, VQ, PQ. replace (2 * w - 1 - i) with (2 * w - (i + 1)) by lia. ring.
  - rewrite fst_bind, fst_ret. cbv beta iota. rewrite fst_bind.
    destruct (twice_val w ltac:(lia) 674 675 rh rl H1 H2 ltac:(lia)) as (h' & l' & ET & PT & VT). put ET.
    rewrite fst_ret. unfold inv. split; [exact PT |]. split; [split; assumption |]. rewrite VT. fold R. split; [lia |].
    exists (2 * q). split; [lia |]. split; [rewrite VQ, PQ; ring | rewrite PI; lia].
Qed.

Lemma loop (w eb : Z) (Heb : 0 < eb) (dh dl R0 D : Z) (Hw : 4 <= w) (Hdh : word w dh) (Hdl : word w dl) (VD : val w (dh,
  dl) = D) (HD : 0 < D < 2 ^ (2 * w - 2)) (n rh rl : Z) : 0 <= n <= 2 * w -> word w rh -> word w rl -> val w (rh, rl) =
  R0 -> R0 < 2 * D ->
  exists rh' rl' qh ql q, fst (turns (Z.to_nat n) 0 (div_step w dh dl) (rh, rl, 0, 0)) = (rh', rl', qh, ql)
    /\ pair w (rh', rl') /\ pair w (qh, ql) /\ 0 <= val w (rh', rl') < 2 * D /\ 0 <= q < 2 ^ n
    /\ val w (qh, ql) = q * 2 ^ (2 * w - n) /\ R0 * 2 ^ n = 2 * q * D + val w (rh', rl').
Proof.
  intros Hn W1 W2 V R1.
  pose proof (turns_inv (div_step w dh dl) (inv w R0 D) (Z.to_nat n) 0 (rh, rl, 0, 0)) as T. rewrite Z2Nat.id, Z.add_0_l
    in T by lia.
  assert (T2 : inv w R0 D n (fst (turns (Z.to_nat n) 0 (div_step w dh dl) (rh, rl, 0, 0)))).
  { apply T; [intros j t Hj; apply (turn w eb Heb dh dl R0 D Hw Hdh Hdl VD HD); lia |]. pose proof (pow_pos w
    ltac:(lia)) as PW. unfold inv. split; [split; assumption |].
    split; [split; unfold word; cbn [fst snd]; lia |]. rewrite V. split; [exact R1 |]. exists 0. change (2 ^ 0) with 1.
    split; [lia |]. split; [reflexivity | lia]. }
  destruct (fst (turns (Z.to_nat n) 0 (div_step w dh dl) (rh, rl, 0, 0))) as [[[rh' rl'] qh] ql].
  destruct T2 as (P1 & P2 & R2 & q & Hq & VQ & E). exists rh', rl', qh, ql, q. split; [reflexivity |].
  split; [exact P1 |]. split; [exact P2 |]. pose proof (pair_val w ltac:(lia) (rh', rl') P1). split; [lia |].
  split; [exact Hq |]. split; [exact VQ | exact E].
Qed.

(* ---- the quotient of two finite numbers ---- *)

(* after the loop: the quotient fills the top bit or goes one place to the left *)
Lemma div_end (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g : cfg)
  (G : fair w g) (z : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (sg : bool) (sh sl qh ql q ta tb x dx : Z)
  (y : R) :
  word w sh -> word w sl -> word w qh -> word w ql -> 0 <= val w (sh, sl) < 2 * tb ->
  val w (qh, ql) = q * 2 ^ (2 * w - (fb + 3)) -> ta * 2 ^ (fb + 3) = 2 * q * tb + val w (sh, sl) -> 0 < tb < 2 * ta ->
  1 <= x -> x = dx + 16384 -> y = (IZR ta / IZR tb * bpow radix2 dx)%R -> result eb fb z sg y ->
  let r := fst (let (p, ql) := fst (if qh <? 2 ^ (w - 1) then
       let! (qh, ql) := twice w 679 680 qh ql in let! xe := ex 681 (x - 1) in ret (xe, qh, ql) else ret (x, qh, ql)) in
     let (xe, qh) := p in round_pack g w eb fb (bit sg) xe qh (stick fair_q ql sh sl)) in pair w r /\ val w r = (enc eb
       fb) z.
Proof.
  intros S1 S2 Q1 Q2 RS VQ EQ PT X0 X1 YY HR. destruct (facts w eb fb L) as (Feb & Few & Ffb & _). cbv zeta.
  assert (ST : forall lo, stick fair_q lo sh sl = Z.lor lo (b2z (negb (val w (sh, sl) =? 0)))).
  { intro lo. apply (stick_mark w eb fb L); assumption. }
  set (s := val w (sh, sl)) in *. set (t := negb (s =? 0)) in *. set (n := fb + 3) in *. set (m := 2 * w - n) in *.
  assert (Tt : t = false <-> s = 0) by (unfold t; rewrite negb_false_iff; apply Z.eqb_eq).
  destruct (Z.ltb_spec qh (2 ^ (w - 1))) as [C | C]; run.
  - (* one place to the left *)
    assert (QT : val w (qh, ql) < 2 ^ (2 * w - 1)).
    { apply Z.nle_gt. intro K. apply (top_half w ltac:(lia) (qh, ql) 1) in K; [| lia | split; assumption]. cbn [fst] in
      K. lia. }
    destruct (twice_val w ltac:(lia) 679 680 qh ql Q1 Q2 QT) as (a & l & ET & [Pa Pl] & VT). cbn [fst snd] in Pa, Pl.
    rewrite ET. cbv beta iota. run. rewrite ST.
    assert (VT2 : val w (a, l) = q * 2 ^ (m + 1)) by (rewrite VT, VQ, Z.pow_add_r by lia; ring).
    destruct (quot_real ta tb q s n (m + 1) (x - 1 - BASE w) dx) as [QR1 QR2];
      [lia | lia | lia | exact EQ | exact RS | unfold m, BASE; lia |]. cbv zeta in QR1, QR2. rewrite <- YY in QR1, QR2.
    apply (mark_out w eb fb L Hfb Heb Hmax g G z sg _ _ a l q (m + 1) t y);
      [reflexivity | lia | exact Pa | exact Pl | lia | exact VT2 | | exact QR1 | rewrite Tt, QR2; reflexivity | exact
        HR].
    rewrite VT2, Z.pow_add_r by lia. change (2 ^ 1) with 2.
    assert (K : 2 ^ (2 * w - 1) = 2 * 2 ^ (n - 2) * 2 ^ m) by (rewrite <- Z.pow_succ_r, <- Z.pow_add_r by lia; f_equal;
      lia).
    assert (K2 : 2 ^ n = 4 * 2 ^ (n - 2)) by (change 4 with (2 ^ 2); rewrite <- Z.pow_add_r by lia; f_equal; lia).
    pose proof (pow_pos (n - 2) ltac:(lia)) as K3. pose proof (pow_pos m ltac:(lia)) as K4. rewrite K, Z.mul_assoc,
      (Z.mul_comm _ 2), Z.mul_assoc.
    apply Z.mul_le_mono_nonneg_r; [lia |]. apply Z.mul_le_mono_nonneg_l; [lia |]. apply Z.nlt_ge. intro K5.
    rewrite K2 in EQ. set (c := 2 ^ (n - 2)) in *. clear - EQ K5 PT RS K3.
    assert (K6 : 2 * (q + 1) * tb <= 2 * c * tb) by (apply Z.mul_le_mono_nonneg_r; lia).
    assert (K7 : 2 * c * tb < 2 * c * (2 * ta)) by (apply Z.mul_lt_mono_pos_l; lia). lia.
  - (* the quotient fills the top bit *)
    rewrite ST.
    assert (QT : 2 ^ (2 * w - 1) <= val w (qh, ql)) by (apply (top_half w ltac:(lia) (qh, ql) 1); [lia | split;
      assumption | exact C]).
    destruct (quot_real ta tb q s n m (x - BASE w) dx) as [QR1 QR2];
      [lia | lia | lia | exact EQ | exact RS | unfold m, BASE; lia |]. cbv zeta in QR1, QR2. rewrite <- YY in QR1, QR2.
    apply (mark_out w eb fb L Hfb Heb Hmax g G z sg _ _ qh ql q m t y);
      [reflexivity | lia | exact Q1 | exact Q2 | lia | exact VQ | exact QT | exact QR1 | rewrite Tt, QR2; reflexivity |
        exact HR].
Qed.

Lemma div_fin_right (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g :
  cfg) (G : fair w g) (z : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (sg : bool) (ua ub : unp) (y1 y2 : R)
  (ta tb : Z) :
  word w (u_hi ua) -> word w (u_lo ua) -> 2 ^ (2 * w - 1) <= val w (u_hi ua, u_lo ua) < 2 ^ (2 * w) ->
  word w (u_hi ub) -> word w (u_lo ub) -> 2 ^ (2 * w - 1) <= val w (u_hi ub, u_lo ub) < 2 ^ (2 * w) ->
  val w (u_hi ua, u_lo ua) = 4 * ta -> val w (u_hi ub, u_lo ub) = 4 * tb ->
  1 <= u_xe ua + 16384 - u_xe ub ->
  y1 = (IZR (val w (u_hi ua, u_lo ua)) * bpow radix2 (u_xe ua - BASE w))%R ->
  y2 = (IZR (val w (u_hi ub, u_lo ub)) * bpow radix2 (u_xe ub - BASE w))%R ->
  result eb fb z sg (y1 / y2) ->
  let r := fst (div_fin g fair_q w eb fb (bit sg) ua ub) in pair w r /\ val w r = (enc eb fb) z.
Proof.
  intros A1 A2 A3 B1 B2 B3 Ta Tb X Y1 Y2 HR r. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  unfold r. clear r. unfold div_fin. run. destruct (G) as (G1 & _). rewrite G1.
  destruct (right_mid w ltac:(lia) (u_hi ua) (u_lo ua) 2 A1 A2 ltac:(lia)) as [Pa Va].
  destruct (right_mid w ltac:(lia) (u_hi ub) (u_lo ub) 2 B1 B2 ltac:(lia)) as [Pb Vb]. cbv zeta in Pa, Va, Pb, Vb.
  set (rh := Z.shiftr (u_hi ua) 2) in *. set (rl := Z.lor (Z.shiftr (u_lo ua) 2) (Z.shiftl (u_hi ua) (w - 2) mod 2 ^ w))
    in *.
  set (dh := Z.shiftr (u_hi ub) 2) in *. set (dl := Z.lor (Z.shiftr (u_lo ub) 2) (Z.shiftl (u_hi ub) (w - 2) mod 2 ^ w))
    in *.
  change (2 ^ 2) with 4 in Va, Vb. rewrite Ta, Z.mul_comm, Z.div_mul in Va by lia. rewrite Tb, Z.mul_comm, Z.div_mul in
    Vb by lia.
  rewrite Ta in A3, Y1. rewrite Tb in B3, Y2.
  assert (D1 : 2 ^ (2 * w - 1) = 4 * 2 ^ (2 * w - 3)) by (change 4 with (2 ^ 2); rewrite <- Z.pow_add_r by lia; f_equal;
    lia).
  assert (D2 : 2 ^ (2 * w - 2) = 2 * 2 ^ (2 * w - 3)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  assert (D3 : 2 ^ (2 * w) = 4 * 2 ^ (2 * w - 2)) by (change 4 with (2 ^ 2); rewrite <- Z.pow_add_r by lia; f_equal;
    lia).
  destruct Pa as [Pa1 Pa2]. destruct Pb as [Pb1 Pb2]. cbn [fst snd] in Pa1, Pa2, Pb1, Pb2.
  change (count fair_q (fb + 3)) with (Z.to_nat (fb + 3)).
  destruct (loop w eb Heb dh dl ta tb ltac:(lia) Pb1 Pb2 Vb ltac:(lia) (fb + 3) rh rl ltac:(lia) Pa1 Pa2 Va ltac:(lia))
    as (sh & sl & qh & ql & q & E & [S1 S2] & [Q1 Q2] & RS & RQ & VQ & EQ). cbn [fst snd] in S1, S2, Q1, Q2.
  rewrite E. clear E. cbv beta iota. run.
  set (dx := u_xe ua - u_xe ub).
  assert (YY : (y1 / y2 = IZR ta / IZR tb * bpow radix2 dx)%R).
  { rewrite Y1, Y2, !mult_IZR. unfold dx. replace (u_xe ua - u_xe ub) with (u_xe ua - BASE w + - (u_xe ub - BASE w)) by
    lia.
    rewrite bpow_plus, bpow_opp. pose proof (bpow_gt_0 radix2 (u_xe ub - BASE w)).
    assert (0 < IZR tb)%R by (apply IZR_lt; lia). field. lra. }
  assert (PT : 0 < tb < 2 * ta) by lia.
  clear Va Vb Pa1 Pa2 Pb1 Pb2 rh rl dh dl Ta Tb A1 A2 A3 B1 B2 B3 Y1 Y2 D1 D2 D3.
  apply (div_end w eb fb L Hfb Heb Hmax g G z sg sh sl qh ql q ta tb (u_xe ua + 16384 - u_xe ub) dx (y1 / y2)); try
    assumption. unfold dx. lia.
Qed.

(* Flocq's quotient of two finite numbers, in the form of the core *)
Lemma div_result (eb fb : Z) (Hfb : 0 < fb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x y : (BinarySingleNaN.binary_float (fb + 1)
  (2 ^ (eb - 1)))) (sx sy : bool) (y1 y2 : R) :
  BinarySingleNaN.is_finite x = true ->
  BinarySingleNaN.Bsign x = sx -> BinarySingleNaN.Bsign y = sy ->
  BinarySingleNaN.B2R x = signed_r sx y1 -> BinarySingleNaN.B2R y = signed_r sy y2 -> (0 < y2)%R ->
  result eb fb (@BinarySingleNaN.Bdiv (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE x
    y)
    (xorb sx sy) (y1 / y2).
Proof.
  intros Fx Sx Sy Vx Vy P2.
  assert (N : BinarySingleNaN.B2R y <> 0%R) by (rewrite Vy; destruct sy; cbn [signed_r]; lra).
  pose proof (@BinarySingleNaN.Bdiv_correct (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax
    BinarySingleNaN.mode_NE x y N) as C.
  unfold result. set (z := BinarySingleNaN.Bdiv _ _ _) in *. rewrite Sx, Sy, Fx, Vx, Vy in C.
  assert (E : (signed_r sx y1 / signed_r sy y2 = signed_r (xorb sx sy) (y1 / y2))%R)
    by (destruct sx, sy; cbn [signed_r xorb]; field; lra).
  rewrite E in C. cbn [BinarySingleNaN.round_mode] in C. destruct (Rlt_bool _ _).
  - destruct C as (C1 & C2 & C3). split; [exact C1 |]. split; [exact C2 |]. apply C3.
    destruct z; try discriminate C2; reflexivity.
  - exact C.
Qed.
