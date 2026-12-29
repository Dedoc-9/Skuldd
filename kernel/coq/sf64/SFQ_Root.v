(* SFQ_Root.v: the square root of a finite number. The whole number N is the kept bits times 2^(fb+1); after each turn
    the
   root so far is the largest number of its places whose square is not above N, and the remainder is the rest of N; what
     is
   left at the end is only marked. For SFQ_Statement.v (the owner's sha256 8f4d0dd4...). Ruling PO-3 (a). About the
     model
   and not about the C text. Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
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

(* the true root lies in the step of the found one, and at its start only for a square *)
Lemma root_real (N r m x e : Z) : 0 <= r -> r * r <= N < (r + 1) * (r + 1) -> 0 <= m -> x + m = e ->
  let y := (sqrt (IZR N) * bpow radix2 e)%R in
  (IZR (r * 2 ^ m) * bpow radix2 x <= y < IZR ((r + 1) * 2 ^ m) * bpow radix2 x)%R
  /\ (y = (IZR (r * 2 ^ m) * bpow radix2 x)%R <-> N = r * r).
Proof.
  intros Hr HN Hm Hx y.
  assert (U : forall c, (IZR (c * 2 ^ m) * bpow radix2 x = IZR c * bpow radix2 e)%R).
  { intro c. rewrite mult_IZR, <- bp by lia. rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal. lia. }
  rewrite !U. clear U. pose proof (bpow_gt_0 radix2 e) as PB. unfold y. set (u := bpow radix2 e) in *.
  assert (SQ : forall c, 0 <= c -> sqrt (IZR (c * c)) = IZR c) by (intros c Hc; rewrite mult_IZR; apply sqrt_square,
    IZR_le; exact Hc).
  assert (P0 : (0 <= IZR (r * r))%R) by (apply IZR_le; nia).
  split; [split |].
  - apply Rmult_le_compat_r; [lra |]. rewrite <- (SQ r) by exact Hr. apply sqrt_le_1_alt, IZR_le. lia.
  - apply Rmult_lt_compat_r; [exact PB |]. rewrite <- (SQ (r + 1)) by lia. apply sqrt_lt_1_alt.
    split; [apply Rle_trans with (1 := P0), IZR_le; lia | apply IZR_lt; lia].
  - split; intro H.
    + apply Rmult_eq_reg_r in H; [| lra]. apply eq_IZR. rewrite mult_IZR, <- H. symmetry. apply sqrt_sqrt.
      apply Rle_trans with (1 := P0), IZR_le. lia.
    + rewrite H, SQ by exact Hr. reflexivity.
Qed.

(* a finite number's words hold only fb + 1 bits, at the top *)
Lemma top_bits (w eb fb : Z) (L : limits w eb fb) (x : Z) (u : unp) : pattern eb fb x -> finite_as w eb fb u (mag eb fb
  x) ->
  exists c, val w (u_hi u, u_lo u) = c * 2 ^ (2 * w - 1 - fb).
Proof.
  intros Hx (W1 & W2 & V1 & X0 & E & _). destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  destruct (parts w eb fb L x Hx) as (_ & Re & Rf & _). pose proof (pow_pos fb ltac:(lia)) as PF.
  pose proof (LOW_big w eb fb L) as HL. assert (S0 : 0 <= (SFA_Fin.SC w eb fb)) by (unfold SFA_Fin.SC; lia).
  assert (M : exists m0 k, 0 <= k /\ 0 <= m0 < 2 ^ (fb + 1) /\ mag eb fb x = m0 * 2 ^ k).
  { assert (D : 2 ^ (fb + 1) = 2 * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring). unfold mag.
    destruct (Z.eqb_spec (exf eb fb x) 0) as [K | K].
    - exists (frf fb x), 0. rewrite Z.pow_0_r. lia.
    - exists (2 ^ fb + frf fb x), (exf eb fb x - 1). lia. }
  destruct M as (m0 & k & K0 & M0 & M). rewrite M in E. set (v := val w (u_hi u, u_lo u)) in *. set (x0 := u_xe u) in *.
  rewrite <- Z.mul_assoc, <- Z.pow_add_r in E by lia. pose proof (pow_pos x0 X0) as PX. pose proof (pow_pos (k +
    (SFA_Fin.SC w eb fb)) ltac:(lia)) as PK.
  assert (K1 : 2 ^ (2 * w - 1 + x0) < 2 ^ (fb + 1 + (k + (SFA_Fin.SC w eb fb)))).
  { rewrite (Z.pow_add_r 2 (2 * w - 1)), (Z.pow_add_r 2 (fb + 1)) by lia. nia. }
  apply Z.pow_lt_mono_r_iff in K1; [| lia | lia]. exists (m0 * 2 ^ (k + (SFA_Fin.SC w eb fb) - x0 - (2 * w - 1 - fb))).
  apply Z.mul_reg_r with (2 ^ x0); [lia |]. rewrite E, <- !Z.mul_assoc, <- !Z.pow_add_r by lia. do 2 f_equal. lia.
Qed.

(* ---- the loop ---- *)

(* e places of the root are still open; the root so far is k 2^e *)
Definition rinv (w fb : Z) (N : Z) (i : Z) (s : Z * Z * Z * Z) : Prop :=
  let '(wh, wl, qh, ql) := s in let e := fb + 2 - i in
  pair w (wh, wl) /\ pair w (qh, ql)
  /\ exists k, 0 <= k < 2 ^ i /\ val w (qh, ql) = 2 * (k * 2 ^ e)
     /\ k * 2 ^ e * (k * 2 ^ e) <= N < (k * 2 ^ e + 2 ^ e) * (k * 2 ^ e + 2 ^ e)
     /\ val w (wh, wl) * 2 ^ e = 2 * (N - k * 2 ^ e * (k * 2 ^ e)).

Lemma rturn (w eb fb : Z) (L : limits w eb fb) (N : Z) (i : Z) (s : Z * Z * Z * Z) : 0 <= i < fb + 2 -> rinv w fb N i s
  -> rinv w fb N (i + 1) (fst (root_step w fb i s)).
Proof.
  intros Hi H. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  destruct s as [[[wh wl] qh] ql]. destruct H as ([H1 H2] & [H3 H4] & k & Hk & VQ & HN & E). cbn [fst snd] in *.
  set (e := fb + 2 - i) in *. replace (fb + 2 - (i + 1)) with (e - 1) by lia.
  assert (PI : 2 ^ (i + 1) = 2 * 2 ^ i) by (rewrite Z.pow_add_r by lia; ring).
  pose proof (pow_pos (e - 1) ltac:(lia)) as PP. assert (PE : 2 ^ e = 2 * 2 ^ (e - 1)) by (rewrite <- Z.pow_succ_r by
    lia; f_equal; lia).
  assert (TOPK : k * 2 ^ e + 2 ^ e <= 2 ^ (fb + 2)).
  { replace (fb + 2) with (i + e) by lia. rewrite Z.pow_add_r by lia. replace (k * 2 ^ e + 2 ^ e) with ((k + 1) * 2 ^ e)
    by ring.
    apply Z.mul_le_mono_nonneg_r; lia. }
  assert (F2 : 2 ^ (2 * w - 2) = 2 ^ (2 * w - 6 - fb) * (4 * 2 ^ (fb + 2))).
  { change 4 with (2 ^ 2). rewrite <- !Z.pow_add_r by lia. f_equal. lia. }
  assert (F3 : 2 ^ (2 * w - 1) = 2 * 2 ^ (2 * w - 2)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  pose proof (pow_pos (2 * w - 6 - fb) ltac:(lia)) as PF6. pose proof (pow_pos (fb + 2) ltac:(lia)) as PF2.
  assert (F4 : 4 * 2 ^ (fb + 2) <= 2 ^ (2 * w - 2)) by (rewrite F2; nia).
  destruct (pair_val w ltac:(lia) (wh, wl) (conj H1 H2)) as [S0 _].
  unfold root_step. run. replace (fb + 1 - i) with (e - 1) by lia.
  destruct (set_bit_val w ltac:(lia) 718 qh ql (2 * k) (e - 1) H3 H4 ltac:(lia)) as (th & tl & ET & [T1 T2] & VT).
  { rewrite VQ. replace (e - 1 + 1) with e by lia. ring. }
  put ET. cbn [fst snd] in T1, T2. clear ET.
  set (S := val w (wh, wl)) in *. set (r := k * 2 ^ e) in *. set (p := 2 ^ (e - 1)) in *. rewrite PE in HN, E, TOPK.
  assert (R0 : 0 <= r) by (unfold r; apply Z.mul_nonneg_nonneg; lia).
  assert (SU : S < 4 * r + 4 * p)
    by (apply Z.mul_lt_mono_pos_r with (2 * p); [lia |]; rewrite E;
        replace ((4 * r + 4 * p) * (2 * p)) with (2 * ((r + 2 * p) * (r + 2 * p) - r * r)) by ring; lia).
  destruct (sub_top w ltac:(lia) wh wl th tl H1 H2 T1 T2 ltac:(fold S; lia) ltac:(rewrite VT, VQ; lia))
    as (dh & dl & ES & [D1 D2] & DB & DV).
  rewrite ES, DB. clear ES DB. cbn [fst snd] in D1, D2. fold S in DV |- *. rewrite VT, VQ in DV |- *. cbv beta iota.
  assert (KEY : 2 * r + p <= S <-> (r + p) * (r + p) <= N).
  { rewrite (Z.mul_le_mono_pos_r _ _ (2 * p)) by lia. rewrite E.
    replace ((2 * r + p) * (2 * p)) with (2 * ((r + p) * (r + p) - r * r)) by ring. split; intro; lia. }
  destruct (Z.leb_spec (2 * r + p) S) as [C | C]; cbv beta iota.
  - specialize (DV C). rewrite fst_bind.
    destruct (set_bit_val w ltac:(lia) 724 qh ql k (e - 1 + 1) H3 H4 ltac:(lia)) as (q1 & q2 & EQ & [Q1 Q2] & VQ2).
    { rewrite VQ. unfold r. replace (e - 1 + 1 + 1) with (1 + e) by lia. rewrite (Z.pow_add_r 2 1 e) by lia. change (2 ^
      1) with 2. ring. }
    rewrite fst_bind. put EQ. rewrite fst_ret. cbv beta iota. rewrite fst_bind.
    destruct (twice_val w ltac:(lia) 726 727 dh dl D1 D2 ltac:(rewrite DV; lia)) as (a & b & EA & PA & VA). put EA.
    rewrite fst_ret. unfold rinv. replace (fb + 2 - (i + 1)) with (e - 1) by lia. fold p.
    split; [exact PA |]. split; [split; assumption |]. exists (2 * k + 1). split; [lia |].
    assert (RK : (2 * k + 1) * p = r + p) by (unfold r; rewrite PE; ring). rewrite RK.
    split; [| split; [split; [apply KEY; exact C |] |]].
    + rewrite VQ2, VQ. replace (e - 1 + 1) with e by lia. rewrite PE. ring.
    + replace (r + p + p) with (r + 2 * p) by ring. apply HN.
    + rewrite VA, DV. replace (2 * (S - (2 * r + p)) * p) with (S * (2 * p) - 2 * (2 * r + p) * p) by ring. rewrite E.
        ring.
  - rewrite fst_bind, fst_ret. cbv beta iota. rewrite fst_bind.
    destruct (twice_val w ltac:(lia) 726 727 wh wl H1 H2 ltac:(fold S; lia)) as (a & b & EA & PA & VA). put EA.
    rewrite fst_ret. unfold rinv. replace (fb + 2 - (i + 1)) with (e - 1) by lia. fold p.
    split; [exact PA |]. split; [split; assumption |]. exists (2 * k). split; [lia |].
    assert (RK : 2 * k * p = r) by (unfold r; rewrite PE; ring). rewrite RK.
    split; [exact VQ |]. split; [split; [apply HN | apply Z.nle_gt; intro K; apply KEY in K; lia] |].
    rewrite VA. fold S. replace (2 * S * p) with (S * (2 * p)) by ring. exact E.
Qed.

Lemma rloop (w eb fb : Z) (L : limits w eb fb) (N : Z) (HN : 0 <= N < 2 ^ (2 * (fb + 2))) (wh wl : Z) : word w wh ->
  word w wl -> val w (wh, wl) * 2 ^ (fb + 1) = N ->
  exists sh sl qh ql r, fst (turns (Z.to_nat (fb + 2)) 0 (root_step w fb) (wh, wl, 0, 0)) = (sh, sl, qh, ql)
    /\ pair w (sh, sl) /\ pair w (qh, ql) /\ 0 <= r < 2 ^ (fb + 2) /\ val w (qh, ql) = 2 * r
    /\ r * r <= N < (r + 1) * (r + 1) /\ val w (sh, sl) = 2 * (N - r * r).
Proof.
  intros W1 W2 V. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  pose proof (turns_inv (root_step w fb) (rinv w fb N) (Z.to_nat (fb + 2)) 0 (wh, wl, 0, 0)) as T. rewrite Z2Nat.id,
    Z.add_0_l in T by lia.
  assert (T2 : rinv w fb N (fb + 2) (fst (turns (Z.to_nat (fb + 2)) 0 (root_step w fb) (wh, wl, 0, 0)))).
  { apply T; [intros j t Hj; apply (rturn w eb fb L N); lia |]. pose proof (pow_pos w ltac:(lia)) as PW. unfold rinv.
    split; [split; assumption |].
    split; [split; unfold word; cbn [fst snd]; lia |]. exists 0. change (2 ^ 0) with 1. replace (fb + 2 - 0) with (fb +
      2) by lia.
    split; [lia |]. split; [reflexivity |]. rewrite Z.mul_0_l. split.
    - replace (2 * (fb + 2)) with (fb + 2 + (fb + 2)) in HN by lia. rewrite Z.pow_add_r in HN by lia. lia.
    - replace (fb + 2) with (1 + (fb + 1)) by lia. rewrite Z.pow_add_r by lia. change (2 ^ 1) with 2. lia. }
  destruct (fst (turns (Z.to_nat (fb + 2)) 0 (root_step w fb) (wh, wl, 0, 0))) as [[[sh sl] qh] ql].
  destruct T2 as (P1 & P2 & k & Hk & VQ & KN & E). replace (fb + 2 - (fb + 2)) with 0 in * by lia.
  change (2 ^ 0) with 1 in *. rewrite !Z.mul_1_r in *. exists sh, sl, qh, ql, k. split; [reflexivity |].
  split; [exact P1 |]. split; [exact P2 |]. split; [exact Hk |]. split; [exact VQ |]. split; [exact KN | exact E].
Qed.

(* ---- the root of a finite number ---- *)

Lemma root_fin_right (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g
  : cfg) (G : fair w g) (z : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (ua : unp) (y1 : R) (c : Z) :
  word w (u_hi ua) -> word w (u_lo ua) -> 2 ^ (2 * w - 1) <= val w (u_hi ua, u_lo ua) < 2 ^ (2 * w) ->
  val w (u_hi ua, u_lo ua) = c * 2 ^ (2 * w - 1 - fb) -> 0 <= u_xe ua ->
  y1 = (IZR (val w (u_hi ua, u_lo ua)) * bpow radix2 (u_xe ua - BASE w))%R ->
  result eb fb z false (sqrt y1) ->
  let r := fst (root_fin g fair_q w eb fb ua) in pair w r /\ val w r = (enc eb fb) z.
Proof.
  intros A1 A2 A3 Vc X Y1 HR r. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  unfold r. clear r. unfold root_fin. run. destruct (G) as (G1 & _). rewrite G1.
  set (m := 2 * w - 2 - fb) in *. set (v := val w (u_hi ua, u_lo ua)) in *. set (x := u_xe ua) in *.
  destruct (shr64_val w ltac:(lia) (u_hi ua) (u_lo ua) m A1 A2 ltac:(lia)) as [P0 V0]. fold v in V0.
  destruct (fst (shr64 w (u_hi ua) (u_lo ua) m)) as [h0 l0]. destruct P0 as [P1 P2]. cbn [fst snd] in P1, P2. cbv beta
    iota.
  assert (W0 : v = 2 * c * 2 ^ m).
  { rewrite Vc. replace (2 * w - 1 - fb) with (1 + m) by lia. rewrite Z.pow_add_r by lia. change (2 ^ 1) with 2. ring. }
  pose proof (pow_pos m ltac:(lia)) as PM. rewrite W0, Z.div_mul in V0 by lia.
  assert (B1 : 2 ^ (2 * w - 1) = 2 ^ (fb + 1) * 2 ^ m) by (rewrite <- Z.pow_add_r by lia; f_equal; lia).
  assert (B2 : 2 ^ (2 * w) = 2 * 2 ^ (fb + 1) * 2 ^ m) by (rewrite <- Z.mul_assoc, <- B1, <- Z.pow_succ_r by lia;
    f_equal; lia).
  assert (C1 : 2 ^ (fb + 1) <= 2 * c < 2 * 2 ^ (fb + 1)) by (rewrite W0, B1, B2 in A3; nia).
  set (o := x mod 2). pose proof (Z.div_mod x 2 ltac:(lia)) as DX. pose proof (Z.mod_pos_bound x 2 ltac:(lia)) as OR.
    fold o in DX, OR.
  assert (F1 : 4 * 2 ^ (fb + 1) <= 2 ^ (2 * w - 1)).
  { change 4 with (2 ^ 2). rewrite <- Z.pow_add_r by lia. apply Z.pow_le_mono_r; lia. }
  assert (EO : exists wh wl, fst (if Z.odd x then twice w 709 710 h0 l0 else ret (h0, l0)) = (wh, wl) /\ word w wh /\
    word w wl
                 /\ val w (wh, wl) = 2 * c * 2 ^ o).
  { unfold o. rewrite Zmod_odd. destruct (Z.odd x).
    - destruct (twice_val w ltac:(lia) 709 710 h0 l0 P1 P2 ltac:(rewrite V0; lia)) as (a & b & EA & [PA PB] & VA).
      exists a, b. split; [exact EA |]. split; [exact PA |]. split; [exact PB |]. rewrite VA, V0. change (2 ^ 1) with 2.
        ring.
    - exists h0, l0. rewrite fst_ret. split; [reflexivity |]. split; [exact P1 |]. split; [exact P2 |]. rewrite V0.
        change (2 ^ 0) with 1. ring. }
  destruct EO as (wh & wl & EO & W1 & W2 & VW). run. put EO. clear EO. run.
  change (count fair_q (fb + 2)) with (Z.to_nat (fb + 2)).
  set (N := 2 * c * 2 ^ o * 2 ^ (fb + 1)).
  assert (PO : 1 <= 2 ^ o <= 2) by (assert (C : o = 0 \/ o = 1) by lia; destruct C as [-> | ->]; cbn; lia).
  assert (PF : 0 < 2 ^ (fb + 1)) by (apply pow_pos; lia).
  assert (E4 : 2 ^ (2 * (fb + 2)) = 4 * (2 ^ (fb + 1) * 2 ^ (fb + 1))).
  { change 4 with (2 ^ 2). rewrite <- !Z.pow_add_r by lia. f_equal. lia. }
  assert (NB : 2 ^ (fb + 1) * 2 ^ (fb + 1) <= N < 2 ^ (2 * (fb + 2))).
  { rewrite E4. unfold N. replace (4 * (2 ^ (fb + 1) * 2 ^ (fb + 1))) with (4 * 2 ^ (fb + 1) * 2 ^ (fb + 1)) by ring.
    split; [apply Z.mul_le_mono_nonneg_r; nia | apply Z.mul_lt_mono_pos_r; [exact PF | nia]]. }
  destruct (rloop w eb fb L N ltac:(lia) wh wl W1 W2 ltac:(rewrite VW; reflexivity)) as (sh & sl & qh & ql & r & E & [S1
    S2] & [Q1 Q2] & Rr & VQ & RN & VS).
  cbn [fst snd] in S1, S2, Q1, Q2. put E. clear E. run.
  assert (RL : 2 ^ (fb + 1) <= r) by (apply Z.nlt_ge; intro K; nia).
  destruct (shl64_val w ltac:(lia) qh ql (2 * w - 3 - fb) Q1 Q2 ltac:(lia)) as [P3 V3]. rewrite VQ in V3.
  destruct (fst (shl64 w qh ql (2 * w - 3 - fb))) as [a l]. destruct P3 as [Pa Pl]. cbn [fst snd] in Pa, Pl. cbv beta
    iota. run.
  assert (E3 : 2 * r * 2 ^ (2 * w - 3 - fb) = r * 2 ^ m).
  { replace m with (1 + (2 * w - 3 - fb)) by lia. rewrite (Z.pow_add_r 2 1) by lia. change (2 ^ 1) with 2. ring. }
  assert (E5 : 2 ^ (fb + 2) = 2 * 2 ^ (fb + 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  rewrite E3, Z.mod_small in V3 by (rewrite B2; split; [nia | apply Z.mul_lt_mono_pos_r; lia]).
  rewrite (stick_mark w eb fb L) by assumption. set (t := negb (val w (sh, sl) =? 0)) in *.
  assert (Tt : t = false <-> N = r * r) by (unfold t; rewrite negb_false_iff, Z.eqb_eq, VS; lia).
  rewrite !Z.shiftr_div_pow2 by lia. change (2 ^ 1) with 2. change (16384 / 2) with 8192.
  set (e := x / 2 - fb - 8193).
  assert (YY : sqrt y1 = (sqrt (IZR N) * bpow radix2 e)%R).
  { assert (Y2 : y1 = (IZR N * (bpow radix2 e * bpow radix2 e))%R).
    { rewrite Y1, W0. unfold N. rewrite <- bpow_plus, !mult_IZR, <- !bp by lia. rewrite !Rmult_assoc, <- !bpow_plus.
      do 3 f_equal. unfold e, BASE, m. lia. }
    rewrite Y2, sqrt_mult; [| apply IZR_le; lia | apply Rle_0_sqr]. f_equal. apply sqrt_square, bpow_ge_0. }
  destruct (root_real N r m (x / 2 + 8192 - BASE w) e ltac:(lia) RN ltac:(lia) ltac:(unfold e, m, BASE; lia)) as [QR1
    QR2].
  cbv zeta in QR1, QR2. rewrite <- YY in QR1, QR2.
  apply (mark_out w eb fb L Hfb Heb Hmax g G z false _ _ a l r m t (sqrt y1));
    [reflexivity | | exact Pa | exact Pl | lia | exact V3 | | exact QR1 | rewrite Tt, QR2; reflexivity | exact HR].
  - pose proof (Z.div_pos x 2 X ltac:(lia)). lia.
  - rewrite V3, B1. apply Z.mul_le_mono_nonneg_r; lia.
Qed.

(* Flocq's root of a positive number, in the form of the core *)
Lemma root_result (eb fb : Z) (Hfb : 0 < fb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x : (BinarySingleNaN.binary_float (fb + 1)
  (2 ^ (eb - 1)))) (y1 : R) : BinarySingleNaN.is_finite x = true -> BinarySingleNaN.Bsign x = false ->
  BinarySingleNaN.B2R x = y1 ->
  result eb fb (@BinarySingleNaN.Bsqrt (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE x)
    false (sqrt y1).
Proof.
  intros Fx Sx Vx.
  pose proof (@BinarySingleNaN.Bsqrt_correct (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax
    BinarySingleNaN.mode_NE x) as (C1 & C2 & C3).
  set (z := BinarySingleNaN.Bsqrt _ _) in *. rewrite Vx in C1. cbn [BinarySingleNaN.round_mode] in C1.
  assert (F : BinarySingleNaN.is_finite z = true).
  { rewrite C2. destruct x as [s | s | | s m e H]; try discriminate Fx; [reflexivity |]. cbn [BinarySingleNaN.Bsign] in
    Sx. rewrite Sx. reflexivity. }
  unfold result. cbn [signed_r]. rewrite Rlt_bool_true.
  - split; [exact C1 |]. split; [exact F |]. rewrite C3; [exact Sx |]. destruct z; try discriminate F; reflexivity.
  - rewrite <- C1. apply BinarySingleNaN.abs_B2R_lt_emax.
Qed.
