(* SFA_Sum.v: add_fin of SFW_Model.v on two finite numbers gives the pattern of their exact sum, rounded once. Whole
   numbers only. Ruling ZS-7 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). About the model
   and not about the C text. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Pack SFA_Unp.
Open Scope Z_scope.

Lemma scale_big (w eb fb : Z) (L : limits w eb fb) : 2 * w <= (SC w eb fb) /\ 1 <= (SC w eb fb) - 2 * w.
Proof.
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh). unfold SFA_Fin.SC, LOW. lia.
Qed.

(* the text's comparison puts the larger magnitude first *)
Lemma order (w eb fb : Z) (L : limits w eb fb) (a b : unp) (ma mb : Z) : (finite_as w eb fb) a ma -> (finite_as w eb fb)
  b mb ->
  (if below a b
   then u_xe a <= u_xe b /\ ma <= mb /\ (u_xe a = u_xe b -> val w (u_hi a, u_lo a) <= val w (u_hi b, u_lo b))
   else u_xe b <= u_xe a /\ mb <= ma /\ (u_xe a = u_xe b -> val w (u_hi b, u_lo b) <= val w (u_hi a, u_lo a))).
Proof.
  intros (A1 & A2 & A3 & A4 & A5 & _) (C1 & C2 & C3 & C4 & C5 & _).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  assert (PS : 0 < 2 ^ (SC w eb fb)) by (apply pow_pos; pose proof (scale_big w eb fb L); lia).
  assert (A6 : val w (u_hi a, u_lo a) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  assert (C6 : val w (u_hi b, u_lo b) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  assert (LEX : forall (u v : unp) (mu mv : Z), 0 <= u_xe u -> 2 ^ (2 * w - 1) <= val w (u_hi v, u_lo v) ->
     val w (u_hi u, u_lo u) < 2 ^ (2 * w) -> val w (u_hi u, u_lo u) * 2 ^ u_xe u = mu * 2 ^ (SC w eb fb) ->
     val w (u_hi v, u_lo v) * 2 ^ u_xe v = mv * 2 ^ (SC w eb fb) -> u_xe u < u_xe v -> mu <= mv).
  { intros u v mu mv P1 P2 P3 P4 P5 P6. apply Z.mul_le_mono_pos_r with (2 ^ (SC w eb fb)); [exact PS |]. rewrite <- P4,
    <- P5.
    apply Z.le_trans with (2 ^ (2 * w) * 2 ^ u_xe u).
    - apply Z.mul_le_mono_nonneg_r; [apply Z.lt_le_incl, pow_pos; lia | lia].
    - apply Z.le_trans with (2 ^ (2 * w - 1) * 2 ^ u_xe v).
      + rewrite <- !Z.pow_add_r by lia. apply Z.pow_le_mono_r; lia.
      + apply Z.mul_le_mono_nonneg_r; [apply Z.lt_le_incl, pow_pos; lia | exact P2]. }
  assert (SAME : forall (u v : unp) (mu mv : Z), 0 <= u_xe u ->
     val w (u_hi u, u_lo u) * 2 ^ u_xe u = mu * 2 ^ (SC w eb fb) -> val w (u_hi v, u_lo v) * 2 ^ u_xe v = mv * 2 ^ (SC w
       eb fb) ->
     u_xe u = u_xe v -> val w (u_hi u, u_lo u) <= val w (u_hi v, u_lo v) -> mu <= mv).
  { intros u v mu mv P1 P2 P3 P4 P5. apply Z.mul_le_mono_pos_r with (2 ^ (SC w eb fb)); [exact PS |]. rewrite <- P2, <-
    P3, P4.
    apply Z.mul_le_mono_nonneg_r; [apply Z.lt_le_incl, pow_pos; lia | exact P5]. }
  pose proof (B_pos w ltac:(lia)) as BP. unfold word in *.
  unfold below. destruct (Z.ltb_spec (u_xe a) (u_xe b)) as [X | X]; cbn [orb].
  - split; [lia |]. split; [|lia]. apply (LEX a b); (assumption || lia).
  - destruct (Z.eqb_spec (u_xe a) (u_xe b)) as [Y | Y]; cbn [andb].
    + assert (V : if (u_hi a <? u_hi b) || (u_hi a =? u_hi b) && (u_lo a <? u_lo b)
                  then val w (u_hi a, u_lo a) <= val w (u_hi b, u_lo b)
                  else val w (u_hi b, u_lo b) <= val w (u_hi a, u_lo a)).
      { unfold val. cbn [fst snd]. destruct (Z.ltb_spec (u_hi a) (u_hi b)) as [Q | Q]; cbn [orb]; [nia |].
        destruct (Z.eqb_spec (u_hi a) (u_hi b)) as [R | R]; cbn [andb]; [|nia].
        rewrite R. destruct (Z.ltb_spec (u_lo a) (u_lo b)); lia. }
      destruct ((u_hi a <? u_hi b) || (u_hi a =? u_hi b) && (u_lo a <? u_lo b)).
      * split; [lia |]. split; [|intros _; exact V]. apply (SAME a b); (assumption || lia).
      * split; [lia |]. split; [|intros _; exact V]. apply (SAME b a); (assumption || lia).
    + split; [lia |]. split; [|lia]. apply (LEX b a); (assumption || lia).
Qed.

Lemma twice (k : Z) : 1 <= k -> 2 * 2 ^ (k - 1) = 2 ^ k.
Proof. intro H. rewrite (pow_split 1 k) by lia. change (2 ^ 1) with 2. ring. Qed.

(* a marked shift by n places stays below 2^k when the number is below 2^(k + n) *)
Lemma jam_below (v n k : Z) : 0 <= v < 2 ^ (k + n) -> 0 <= n -> 1 <= k -> 0 <= jam v n < 2 ^ k.
Proof.
  intros Hv Hn Hk. unfold jam. rewrite <- (twice k) by lia. apply mark_range. rewrite twice by lia.
  pose proof (pow_pos n Hn) as P. split; [apply Z.div_pos; lia |].
  apply Z.div_lt_upper_bound; [exact P |]. rewrite <- Z.pow_add_r by lia. rewrite (Z.add_comm n k). apply Hv.
Qed.

Lemma jam_small (v n k : Z) : 0 <= v < 2 ^ k -> 0 <= n -> 2 <= k -> 1 <= n -> 0 <= jam v n < 2 ^ (k - 1).
Proof.
  intros Hv Hn Hk Hn1. apply jam_below; [|lia | lia]. split; [apply Hv |].
  apply Z.lt_le_trans with (2 ^ k); [apply Hv |]. apply Z.pow_le_mono_r; lia.
Qed.

(* the larger one first: what the text gives *)
Definition total (s m : Z) : Z := if s =? 0 then m else - m.

Definition body (w eb fb : Z) (g : cfg) (big sm : unp) : M (Z * Z) :=
  let! d := ex 555 (u_xe big - u_xe sm) in
  let! xe := ex 556 (u_xe big) in
  if u_sg big =? u_sg sm then
    let! n := ex 559 (d + 1) in
    let! (sh, sl) := align g w (u_hi sm) (u_lo sm) n in
    let! ah := shr 560 (u_hi big) 1 in
    let! al := shr 560 (u_lo big) 1 in
    let! ac := shl w 560 (u_hi big) (w - 1) in
    let (zh, zl) := add64 w ah (Z.lor al ac) sh sl in
    if 2 ^ (w - 1) <=? zh then
      let! xe := ex 562 (xe + 1) in
      round_pack g w eb fb (u_sg big) xe zh zl
    else
      let! a := shl w 564 zh 1 in
      let! b := shr 564 zl (w - 1) in
      let! l := shl w 565 zl 1 in
      round_pack g w eb fb (u_sg big) xe (Z.lor a b) l
  else
    let! (sh, sl) := align g w (u_hi sm) (u_lo sm) d in
    let (zh, zl) := sub64 w (u_hi big) (u_lo big) sh sl in
    if zh <? 2 ^ (w - 1) then
      if Z.lor zh zl =? 0 then pack_zero w eb fb 0
      else if 2 ^ (w - 2) <=? zh then
        let! a := shl w 573 zh 1 in
        let! b := shr 573 zl (w - 1) in
        let! l := shl w 574 zl 1 in
        let! xe := ex 575 (xe - 1) in
        round_pack g w eb fb (u_sg big) xe (Z.lor a b) l
      else
        let! (h, l, n) := norm64 g w zh zl in
        let! xe := ex 580 (xe - n) in
        round_pack g w eb fb (u_sg big) xe h l
    else round_pack g w eb fb (u_sg big) xe zh zl.

Lemma add_fin_body (w eb fb : Z) (g : cfg) (a b : unp) :
  add_fin g w eb fb a b = if below a b then (body w eb fb g) b a else (body w eb fb g) a b.
Proof. unfold add_fin, body. destruct (below a b); reflexivity. Qed.

Lemma signed_pat (eb fb : Z) (s m : Z) : 0 <= s <= 1 -> 0 < m ->
  sum_pat eb fb (signed s m) = s * 2 ^ (eb + fb) + Z.min (enc_mag fb m) (inf_mag eb fb).
Proof.
  intros Hs Hm. unfold sum_pat, signed. assert (C : s = 0 \/ s = 1) by lia. destruct C as [-> | ->]; cbn [Z.eqb].
  - rewrite (proj2 (Z.eqb_neq m 0)), (proj2 (Z.ltb_ge m 0)) by lia. rewrite Z.abs_eq by lia. ring.
  - rewrite (proj2 (Z.eqb_neq (- m) 0)), (proj2 (Z.ltb_lt (- m) 0)) by lia.
    rewrite Z.abs_neq, Z.opp_involutive by lia. ring.
Qed.

Lemma double_pair (w eb fb : Z) (L : limits w eb fb) (zh zl : Z) : word w zh -> word w zl -> val w (zh, zl) < 2 ^ (2 * w
  - 1) ->
  let p := (Z.lor (Z.shiftl zh 1 mod (2 ^ w)) (Z.shiftr zl (w - 1)), Z.shiftl zl 1 mod (2 ^ w)) in
  pair w p /\ val w p = 2 * val w (zh, zl).
Proof.
  intros H1 H2 H3 p. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  destruct (left_mid w ltac:(lia) zh zl 1 H1 H2 ltac:(lia)) as [P V]. split; [exact P |]. unfold p. rewrite V.
  change (2 ^ 1) with 2. rewrite Z.mul_comm. apply Z.mod_small.
  pose proof (pair_val w ltac:(lia) (zh, zl) (conj H1 H2)) as R. rewrite (pow_split 1 (2 * w)) by lia.
  change (2 ^ 1) with 2. lia.
Qed.

Lemma body_val (w eb fb : Z) (L : limits w eb fb) (g : cfg) (G : fair w g) (big sm : unp) (mb ms : Z) :
  0 <= u_sg big <= 1 -> 0 <= u_sg sm <= 1 -> 0 < mb -> 0 < ms -> (finite_as w eb fb) big mb -> (finite_as w eb fb) sm ms
    ->
  u_xe sm <= u_xe big -> ms <= mb -> (u_xe sm = u_xe big -> val w (u_hi sm, u_lo sm) <= val w (u_hi big, u_lo big)) ->
  val w (fst (body w eb fb g big sm)) = sum_pat eb fb (signed (u_sg big) mb + signed (u_sg sm) ms).
Proof.
  intros Sb Ss Mb Ms (A1 & A2 & A3 & A4 & A5 & [ta A7]) (C1 & C2 & C3 & C4 & C5 & [tc C7]) OX OM OV.
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh). pose proof (scale_big w eb fb L) as SB.
  destruct (G) as (_ & _ & _ & G4 & G5 & G6).
  assert (PS : 0 < 2 ^ (SC w eb fb)) by (apply pow_pos; lia).
  assert (A6 : val w (u_hi big, u_lo big) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  assert (C6 : 0 <= val w (u_hi sm, u_lo sm) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  set (Vb := val w (u_hi big, u_lo big)) in *. set (Vs := val w (u_hi sm, u_lo sm)) in *.
  set (xb := u_xe big) in *. set (xs := u_xe sm) in *. set (s := u_sg big) in *.
  assert (P2 : 2 ^ (2 * w - 1) = 2 * 2 ^ (2 * w - 2)).
  { rewrite (pow_split (2 * w - 2) (2 * w - 1)) by lia. replace (2 * w - 1 - (2 * w - 2)) with 1 by lia. reflexivity. }
  assert (P3 : 2 ^ (2 * w) = 2 * 2 ^ (2 * w - 1)).
  { rewrite (pow_split (2 * w - 1) (2 * w)) by lia. replace (2 * w - (2 * w - 1)) with 1 by lia. reflexivity. }
  assert (Hxb : 1 <= xb).
  { destruct (Z_lt_le_dec xb 1) as [Y | Y]; [exfalso | exact Y].
    assert (E : xb = 0) by lia. rewrite E, Z.pow_0_r in A5.
    assert (2 ^ (2 * w) <= 2 ^ (SC w eb fb)) by (apply Z.pow_le_mono_r; lia). nia. }
  unfold body. run. fold xb xs s. unfold align. rewrite G4.
  destruct (Z.eqb_spec s (u_sg sm)) as [SS | SS].
  - (* like signs *)
    assert (T : signed s mb + signed (u_sg sm) ms = signed s (mb + ms)).
    { rewrite <- SS. unfold signed. destruct (s =? 0); ring. }
    rewrite T, (signed_pat eb fb) by lia. clear T. run.
    destruct (jam_val w ltac:(lia) g (u_hi sm) (u_lo sm) (xb - xs + 1) G5 C1 C2 ltac:(lia)) as [Pj Vj]. fold Vs in Vj.
    destruct (fst (shr64_jam g w (u_hi sm) (u_lo sm) (xb - xs + 1))) as [sh sl] eqn:Ej. clear Ej.
    destruct Pj as [Pj1 Pj2]. cbn [fst snd] in Pj1, Pj2. run.
    destruct (right_mid w ltac:(lia) (u_hi big) (u_lo big) 1 A1 A2 ltac:(lia)) as [[Pr1 Pr2] Vr]. fold Vb in Vr.
    cbn [fst snd] in Pr1, Pr2. change (2 ^ 1) with 2 in Vr.
    assert (Hb2 : Vb / 2 = ta * 2) by (rewrite A7; replace (4 * ta) with (ta * 2 * 2) by ring; apply Z.div_mul; lia).
    rewrite Hb2 in Vr.
    pose proof (jam_small Vs (xb - xs + 1) (2 * w) C6 ltac:(lia) ltac:(lia) ltac:(lia)) as Jb. rewrite <- Vj in Jb.
    destruct (add64_val w ltac:(lia) _ _ sh sl Pr1 Pr2 Pj1 Pj2) as [Pz Vz].
    { rewrite Vr. lia. }
    rewrite Vr in Vz.
    destruct (add64 w (Z.shiftr (u_hi big) 1) _ sh sl) as [zh zl] eqn:Ez. clear Ez.
    assert (XS : sits 1 ((mb + ms) * 2 ^ (SC w eb fb)) (val w (zh, zl)) (xb + 1)).
    { rewrite Vz, Vj. replace ((mb + ms) * 2 ^ (SC w eb fb)) with (ta * 2 ^ 1 * 2 ^ (xb + 1) + Vs * 2 ^ xs).
      - change (ta * 2) with (ta * 2 ^ 1). apply sits_plus. replace (xb + 1) with (xs + (xb - xs + 1)) by lia.
        apply sits_jam; lia.
      - rewrite Z.mul_add_distr_r, <- A5, <- C5, A7, Z.pow_add_r by lia. change (2 ^ 1) with 2. ring. }
    destruct Pz as [Pz1 Pz2]. cbn [fst snd] in Pz1, Pz2.
    pose proof (top_half w ltac:(lia) (zh, zl) 1 ltac:(lia) (conj Pz1 Pz2)) as TH. cbn [fst] in TH.
    destruct (Z.leb_spec (2 ^ (w - 1)) zh) as [Q | Q]; run.
    + apply (round_pack_val w eb fb L g G 1); try assumption; try lia; apply TH; exact Q.
    + assert (Q2 : val w (zh, zl) < 2 ^ (2 * w - 1)).
      { destruct (Z_lt_le_dec (val w (zh, zl)) (2 ^ (2 * w - 1))) as [Y | Y]; [exact Y | apply TH in Y; lia]. }
      destruct (double_pair w eb fb L zh zl Pz1 Pz2 Q2) as [[D1 D2] VD]. cbn [fst snd] in D1, D2.
      apply (round_pack_val w eb fb L g G 2); try assumption; try lia.
      rewrite VD. replace xb with (xb + 1 - 1) by lia. apply (sits_double 1); [lia | lia | exact XS].
  - (* unlike signs *)
    assert (T : signed s mb + signed (u_sg sm) ms = signed s (mb - ms)).
    { unfold signed. destruct (Z.eqb_spec s 0); destruct (Z.eqb_spec (u_sg sm) 0); lia. }
    rewrite T. clear T. run.
    destruct (jam_val w ltac:(lia) g (u_hi sm) (u_lo sm) (xb - xs) G5 C1 C2 ltac:(lia)) as [Pj Vj]. fold Vs in Vj.
    destruct (fst (shr64_jam g w (u_hi sm) (u_lo sm) (xb - xs))) as [sh sl] eqn:Ej. clear Ej.
    destruct Pj as [Pj1 Pj2]. cbn [fst snd] in Pj1, Pj2. run.
    assert (J0 : xb - xs = 0 -> jam Vs (xb - xs) = Vs).
    { intros ->. unfold jam. rewrite Z.pow_0_r, Z.div_1_r, Z.mod_1_r, mark_eq. reflexivity. }
    assert (Jb : val w (sh, sl) <= Vb).
    { rewrite Vj. destruct (Z.eq_dec xb xs) as [Y | Y].
      - rewrite J0 by lia. apply OV. lia.
      - pose proof (jam_small Vs (xb - xs) (2 * w) C6 ltac:(lia) ltac:(lia) ltac:(lia)). lia. }
    destruct (sub64_val w ltac:(lia) (u_hi big) (u_lo big) sh sl A1 A2 Pj1 Pj2 Jb) as [Pz Vz]. fold Vb in Vz.
    destruct (sub64 w (u_hi big) (u_lo big) sh sl) as [zh zl] eqn:Ez. clear Ez.
    destruct Pz as [Pz1 Pz2]. cbn [fst snd] in Pz1, Pz2.
    assert (XE : (mb - ms) * 2 ^ (SC w eb fb) = Vb * 2 ^ xb - Vs * 2 ^ xs)
      by (rewrite Z.mul_sub_distr_r, <- A5, <- C5; reflexivity).
    assert (XS : sits 1 ((mb - ms) * 2 ^ (SC w eb fb)) (val w (zh, zl)) xb).
    { rewrite Vz, Vj, XE. rewrite A7. replace (4 * ta) with (2 * ta * 2 ^ 1) by (change (2 ^ 1) with 2; ring).
      apply sits_minus. replace xb with (xs + (xb - xs)) at 2 by lia. apply sits_jam; lia. }
    pose proof (pair_val w ltac:(lia) (zh, zl) (conj Pz1 Pz2)) as Rz.
    pose proof (top_half w ltac:(lia) (zh, zl) 1 ltac:(lia) (conj Pz1 Pz2)) as TH. cbn [fst] in TH.
    pose proof (top_half w ltac:(lia) (zh, zl) 2 ltac:(lia) (conj Pz1 Pz2)) as TQ. cbn [fst] in TQ.
    assert (NZ : val w (zh, zl) = 0 <-> mb = ms).
    { destruct (XS 0) as [_ [N1 N2]]. rewrite !Z.mul_0_l in N1, N2. split; intro K.
      { apply N2 in K. apply Z.mul_eq_0 in K. destruct K; lia. }
      apply N1. rewrite K. ring. }
    destruct (Z.ltb_spec zh (2 ^ (w - 1))) as [Q | Q].
    + assert (Q2 : val w (zh, zl) < 2 ^ (2 * w - 1)).
      { destruct (Z_lt_le_dec (val w (zh, zl)) (2 ^ (2 * w - 1))) as [Y | Y]; [exact Y | apply TH in Y; lia]. }
      rewrite lor_zero, (val_zero w ltac:(clear - Few Feb; lia) zh zl Pz1 Pz2).
      destruct (Z.eqb_spec (val w (zh, zl)) 0) as [K | K].
      * apply NZ in K. rewrite (pack_zero_val w eb fb L) by lia. replace (mb - ms) with 0 by lia.
        unfold signed. destruct (s =? 0); reflexivity.
      * assert (MM : ms < mb) by (destruct (Z.eq_dec mb ms) as [Y | Y]; [exfalso; apply K, NZ, Y | lia]).
        rewrite (signed_pat eb fb); [| exact Sb | clear - MM; lia].
        destruct (Z.leb_spec (2 ^ (w - 2)) zh) as [R | R]; run.
        -- apply TQ in R. destruct (double_pair w eb fb L zh zl Pz1 Pz2 Q2) as [[D1 D2] VD]. cbn [fst snd] in D1, D2.
           apply (round_pack_val w eb fb L g G 2);
             [exact Sb | clear - Hxb; lia | exact D1 | exact D2 | clear - MM; lia | clear; lia
             | rewrite VD, P2; clear - R; lia |].
           rewrite VD. apply (sits_double 1); [clear; lia | exact Hxb | exact XS].
        -- assert (R2 : val w (zh, zl) < 2 ^ (2 * w - 2)).
           { destruct (Z_lt_le_dec (val w (zh, zl)) (2 ^ (2 * w - 2))) as [Y | Y]; [exact Y | apply TQ in Y; lia]. }
           (* so near a cancellation that no bit was lost *)
           assert (D : xb - xs <= 1).
           { destruct (Z_lt_le_dec 1 (xb - xs)) as [Y | Y]; [exfalso | exact Y].
             assert (J2 : jam Vs (xb - xs) < 2 ^ (2 * w - 2)).
             { apply jam_below; [|lia | lia]. split; [lia |]. apply Z.lt_le_trans with (2 ^ (2 * w)); [lia |].
               apply Z.pow_le_mono_r; lia. }
             lia. }
           assert (EXA : (mb - ms) * 2 ^ (SC w eb fb) = val w (zh, zl) * 2 ^ xb).
           { rewrite Vz, Vj, XE. assert (C : xb - xs = 0 \/ xb - xs = 1) by lia. destruct C as [C | C].
             - rewrite J0 by exact C. replace xs with xb by lia. ring.
             - rewrite C. unfold jam. change (2 ^ 1) with 2.
               assert (C8 : Vs = 2 * tc * 2) by (rewrite C7; ring).
               assert (H1 : Vs mod 2 = 0) by (rewrite C8; apply Z.mod_mul; lia).
               assert (H2 : Vs / 2 = 2 * tc) by (rewrite C8; apply Z.div_mul; lia).
               rewrite H1, H2, mark_eq. cbn [Z.eqb negb]. replace xb with (xs + 1) by lia.
               rewrite Z.pow_add_r by lia. change (2 ^ 1) with 2. rewrite C7. ring. }
           destruct (norm64_val w ltac:(lia) g zh zl Pz1 Pz2 ltac:(lia) G6)
             as (h0 & l0 & n & En & [Q3 Q4] & Hn & Vn & Tn).
           rewrite En. run. cbn [fst snd] in Q3, Q4.
           assert (Vlt : 0 <= val w (h0, l0) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
           assert (Nx : n <= xb).
           { destruct (Z_lt_le_dec xb n) as [Y | Y]; [exfalso | exact Y].
             assert (E1 : 2 ^ (2 * w) <= 2 ^ (SC w eb fb)) by (apply Z.pow_le_mono_r; lia).
             assert (E2 : 2 ^ xb <= 2 ^ n) by (apply Z.pow_le_mono_r; lia).
             pose proof (Z.mul_le_mono_nonneg_r 1 (mb - ms) (2 ^ (SC w eb fb)) ltac:(lia) ltac:(lia)) as E3. rewrite EXA
               in E3.
             pose proof (Z.mul_le_mono_nonneg_l _ _ (val w (zh, zl)) ltac:(lia) E2) as E4.
             rewrite Vn in Vlt. clear - E1 E3 E4 Vlt. lia. }
           apply (round_pack_val w eb fb L g G 0);
             [exact Sb | clear - Nx; lia | exact Q3 | exact Q4 | clear - MM; lia | clear; lia | exact Tn |].
           rewrite EXA. replace (val w (zh, zl) * 2 ^ xb) with (val w (h0, l0) * 2 ^ (xb - n)).
           ++ apply sits_exact. lia.
           ++ rewrite Vn. rewrite (pow_split n xb) by lia. ring.
    + assert (Q2 : 2 ^ (2 * w - 1) <= val w (zh, zl)) by (apply TH; exact Q).
      assert (MM : ms < mb).
      { destruct (Z.eq_dec mb ms) as [Y | Y]; [exfalso; apply NZ in Y | lia].
        pose proof (pow_pos (2 * w - 1) ltac:(lia)). lia. }
      rewrite (signed_pat eb fb); [| exact Sb | clear - MM; lia].
      apply (round_pack_val w eb fb L g G 1);
        [exact Sb | clear - Hxb; lia | exact Pz1 | exact Pz2 | clear - MM; lia | clear; lia | exact Q2 | exact XS].
Qed.

(* two finite numbers, in the order in which they come *)
Theorem add_fin_val (w eb fb : Z) (L : limits w eb fb) (g : cfg) (G : fair w g) (a b : unp) (ma mb : Z) :
  0 <= u_sg a <= 1 -> 0 <= u_sg b <= 1 -> 0 < ma -> 0 < mb -> (finite_as w eb fb) a ma -> (finite_as w eb fb) b mb ->
  val w (fst (add_fin g w eb fb a b)) = sum_pat eb fb (signed (u_sg a) ma + signed (u_sg b) mb).
Proof.
  intros Sa Sb Ma Mb Fa Fb. rewrite (add_fin_body w eb fb g). pose proof (order w eb fb L a b ma mb Fa Fb) as O.
  destruct (below a b); destruct O as (O1 & O2 & O3).
  - rewrite Z.add_comm. apply (body_val w eb fb L g G); assumption.
  - apply (body_val w eb fb L g G); try assumption. intro K. apply O3. symmetry. exact K.
Qed.
