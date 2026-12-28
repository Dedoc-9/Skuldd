(* SFA_Unp.v: what SFW_Model.v's unpacking gives: the sign, the kind, and a magnitude in units of the smallest number.
   Whole numbers only. Ruling ZS-7 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). About the
   model and not about the C text. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin.
Open Scope Z_scope.

Local Ltac fmt w eb fb L := destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).

(* ---- unpacking ---- *)

Definition finite_as (w eb fb : Z) (u : unp) (m : Z) : Prop :=
  word w (u_hi u) /\ word w (u_lo u) /\ 2 ^ (2 * w - 1) <= val w (u_hi u, u_lo u) /\ 0 <= u_xe u
  /\ val w (u_hi u, u_lo u) * 2 ^ u_xe u = m * 2 ^ (SFA_Fin.SC w eb fb) /\ exists t, val w (u_hi u, u_lo u) = 4 * t.

Lemma parts (w eb fb : Z) (L : limits w eb fb) (x : Z) : pattern eb fb x ->
  0 <= sgf eb fb x <= 1 /\ 0 <= exf eb fb x < 2 ^ eb /\ 0 <= frf fb x < 2 ^ fb
  /\ x = sgf eb fb x * 2 ^ (eb + fb) + exf eb fb x * 2 ^ fb + frf fb x.
Proof.
  intros [H1 H2]. fmt w eb fb L. unfold sgf, exf, frf.
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE.
  assert (E : 2 ^ (eb + fb) = 2 ^ fb * 2 ^ eb) by (rewrite Z.pow_add_r by lia; ring).
  assert (E2 : 2 ^ (1 + eb + fb) = 2 * (2 ^ fb * 2 ^ eb)) by (rewrite !Z.pow_add_r by lia; ring).
  rewrite E, <- Z.div_div by lia. set (y := x / 2 ^ fb).
  pose proof (Z.div_mod x (2 ^ fb) ltac:(lia)) as D1. fold y in D1. pose proof (Z.mod_pos_bound x (2 ^ fb) PF) as R1.
  pose proof (Z.div_mod y (2 ^ eb) ltac:(lia)) as D2. pose proof (Z.mod_pos_bound y (2 ^ eb) PE) as R2.
  assert (Y : 0 <= y) by (apply Z.div_pos; lia).
  assert (Y2 : 0 <= y / 2 ^ eb) by (apply Z.div_pos; lia).
  split; [split; [exact Y2 |] | split; [exact R2 | split; [exact R1 |]]].
  - assert (y / 2 ^ eb < 2); [|lia]. apply Z.div_lt_upper_bound; [lia |]. apply Z.div_lt_upper_bound; [lia |]. lia.
  - rewrite D1 at 1. rewrite D2 at 1. ring.
Qed.

Lemma lor_top (w eb fb : Z) (L : limits w eb fb) (x : Z) : word w x -> Z.lor x (2 ^ (w - 1)) = 2 ^ (w - 1) + x mod 2 ^
  (w - 1).
Proof.
  intros [H1 H2]. fmt w eb fb L. pose proof (pow_pos (w - 1) ltac:(lia)) as P. rewrite (B_half w ltac:(lia)) in H2.
  pose proof (Z.div_mod x (2 ^ (w - 1)) ltac:(lia)) as D. pose proof (Z.mod_pos_bound x (2 ^ (w - 1)) P) as R.
  set (q := x / 2 ^ (w - 1)) in *. set (r := x mod 2 ^ (w - 1)) in *.
  assert (Q : q = 0 \/ q = 1) by nia.
  assert (T : Z.lor (2 ^ (w - 1)) r = 2 ^ (w - 1) + r).
  { rewrite <- (Z.mul_1_l (2 ^ (w - 1))). apply lor_disj; lia. }
  destruct Q as [Q | Q]; rewrite Q in D.
  - replace x with r by lia. rewrite Z.lor_comm. exact T.
  - replace x with (2 ^ (w - 1) + r) by lia. rewrite <- T at 1. rewrite Z.lor_comm, Z.lor_assoc, Z.lor_diag. exact T.
Qed.

Lemma unpack_val (w eb fb : Z) (L : limits w eb fb) (g : cfg) (G : fair w g) (x : Z) : pattern eb fb x ->
  let u := fst (unpack g w eb fb (x / (2 ^ w)) (x mod (2 ^ w))) in
  u_sg u = sgf eb fb x /\
  if exf eb fb x =? 2 ^ eb - 1 then u_k u = (if frf fb x =? 0 then KInf else KNan)
  else if (exf eb fb x =? 0) && (frf fb x =? 0) then u_k u = KZero
  else u_k u = KFin /\ 0 < mag eb fb x /\ finite_as w eb fb u (mag eb fb x).
Proof.
  intros Hx u. subst u. fmt w eb fb L. destruct (G) as (G1 & _ & _ & _ & _ & G6).
  destruct (parts w eb fb L x Hx) as (Rs & Re & Rf & Dx).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE.
  pose proof (B_pos w ltac:(lia)) as BP.
  destruct Hx as [Hx1 Hx2].
  assert (Hx3 : x < 2 ^ (2 * w)) by (apply Z.lt_le_trans with (1 := Hx2); apply Z.pow_le_mono_r; lia).
  assert (Wh : word w (x / (2 ^ w))).
  { split; [apply Z.div_pos; lia |]. apply Z.div_lt_upper_bound; [lia |]. rewrite <- BB by lia. exact Hx3. }
  assert (Wl : word w (x mod (2 ^ w))) by (apply Z.mod_pos_bound; lia).
  assert (Vx : val w (x / (2 ^ w), x mod (2 ^ w)) = x) by (unfold val; cbn [fst snd]; pose proof (Z.div_mod x (2 ^ w)
    ltac:(lia)); lia).
  unfold unpack. run. rewrite (SFA_Fin.one_shl w) by lia.
  (* the exponent field *)
  destruct (shr64_val w ltac:(lia) _ _ fb Wh Wl ltac:(lia)) as [P1 V1]. rewrite Vx in V1.
  destruct (fst (shr64 w (x / (2 ^ w)) (x mod (2 ^ w)) fb)) as [q0 sel] eqn:E1. clear E1. run.
  assert (EX : Z.land sel (2 ^ eb - 1) = exf eb fb x).
  { rewrite <- (low_of w ltac:(lia) q0 sel (proj1 P1) (proj2 P1)). rewrite V1.
    replace (2 ^ eb - 1) with (Z.ones eb) by (rewrite Z.ones_equiv; lia). rewrite Z.land_ones by lia. unfold exf.
    rewrite (pow_split eb w) by lia. apply mod_part; [lia | apply pow_pos; lia]. }
  rewrite EX. clear EX P1 V1 q0 sel. set (e := exf eb fb x) in *. set (f := frf fb x) in *.
  (* the sign *)
  destruct (shr64_val w ltac:(lia) _ _ (fb + eb) Wh Wl ltac:(lia)) as [P1 V1]. rewrite Vx in V1.
  destruct (fst (shr64 w (x / (2 ^ w)) (x mod (2 ^ w)) (fb + eb))) as [q0 ssl] eqn:E1. clear E1. run.
  assert (SG : Z.land ssl 1 = sgf eb fb x).
  { rewrite <- (low_of w ltac:(lia) q0 ssl (proj1 P1) (proj2 P1)). rewrite V1. rewrite (Z.add_comm fb eb).
    fold (sgf eb fb x).
    assert (B2 : 2 <= (2 ^ w)) by (rewrite (B_half w ltac:(lia)); pose proof (pow_pos (w - 1) ltac:(lia)); lia).
    rewrite Z.mod_small by lia. assert (C : sgf eb fb x = 0 \/ sgf eb fb x = 1) by lia.
    destruct C as [-> | ->]; reflexivity. }
  rewrite SG. clear SG P1 V1 q0 ssl. set (s := sgf eb fb x) in *.
  (* the fraction moved to the top, under the lowest bit of the exponent *)
  set (nm := 2 * w - 1 - fb). assert (Hnm : 5 <= nm) by (unfold nm; lia).
  destruct (shl64_val w ltac:(lia) _ _ nm Wh Wl ltac:(lia)) as [P1 V1]. rewrite Vx in V1.
  destruct (fst (shl64 w (x / (2 ^ w)) (x mod (2 ^ w)) nm)) as [mh ml] eqn:E1. clear E1. run.
  pose proof (pow_pos nm ltac:(lia)) as PN.
  assert (TW : 2 ^ (2 * w - 1) = 2 ^ fb * 2 ^ nm)
    by (rewrite <- Z.pow_add_r by (unfold nm; lia); f_equal; unfold nm; lia).
  assert (VM : val w (mh, ml) = f * 2 ^ nm + (e mod 2) * 2 ^ (2 * w - 1)).
  { rewrite V1. replace (2 ^ (2 * w)) with (2 ^ fb * 2 * 2 ^ nm).
    - rewrite Z.mul_mod_distr_r by lia. rewrite Z.rem_mul_r by lia.
      replace ((x / 2 ^ fb) mod 2) with (e mod 2).
      + fold f. unfold f, frf. rewrite TW. ring.
      + unfold e, exf. rewrite (pow_split 1 eb) by lia. change (2 ^ 1) with 2.
        apply mod_part; [lia | apply pow_pos; lia].
    - rewrite (pow_split (2 * w - 1) (2 * w)) by lia. replace (2 * w - (2 * w - 1)) with 1 by lia.
      change (2 ^ 1) with 2. rewrite TW. ring. }
  destruct P1 as [Pmh Pml]. cbn [fst snd] in Pmh, Pml. clear V1.
  pose proof (Z.mod_pos_bound e 2 ltac:(lia)) as Re2.
  assert (FN : 0 <= f * 2 ^ nm < 2 ^ (2 * w - 1)) by (rewrite TW; nia).
  assert (PT : 0 < 2 ^ (2 * w - 1)) by (apply pow_pos; lia).
  assert (W1 : 0 < 2 ^ (w - 1)) by (apply pow_pos; lia).
  assert (TW2 : 2 ^ (2 * w - 1) = (2 ^ w) * 2 ^ (w - 1)) by (rewrite <- Z.pow_add_r by lia; f_equal; lia).
  (* the part below the top bit *)
  assert (LOWP : ml + (2 ^ w) * (mh mod 2 ^ (w - 1)) = f * 2 ^ nm).
  { transitivity (val w (mh, ml) mod 2 ^ (2 * w - 1)).
    - rewrite TW2. rewrite Z.rem_mul_r by lia. rewrite high_of, low_of by (assumption || lia). reflexivity.
    - rewrite VM. rewrite Z.mod_add by lia. apply Z.mod_small. exact FN. }
  destruct (Z.eqb_spec e (2 ^ eb - 1)) as [EM | EM].
  { (* infinity or NaN *)
    run. cbn [u_sg u_k]. split; [reflexivity |]. rewrite lor_zero, left_in by (assumption || lia).
    change (2 ^ 1) with 2. unfold word in Pml. pose proof (Z.mod_pos_bound mh (2 ^ (w - 1)) W1) as RM.
    destruct (Z.eqb_spec f 0) as [F0 | F0].
    - rewrite F0 in LOWP. assert (T1 : mh mod 2 ^ (w - 1) = 0) by nia. assert (T2 : ml = 0) by nia.
      rewrite T1, T2. reflexivity.
    - destruct (Z.eqb_spec (mh mod 2 ^ (w - 1) * 2) 0) as [T1 | T1]; [|reflexivity].
      destruct (Z.eqb_spec ml 0) as [T2 | T2]; [exfalso; nia | reflexivity]. }
  destruct (Z.eqb_spec e 0) as [E0 | E0]; cbn [andb].
  { (* zero or subnormal *)
    assert (V0 : val w (mh, ml) = f * 2 ^ nm) by (rewrite VM, E0; change (0 mod 2) with 0; ring).
    rewrite lor_zero.
    assert (Z0 : (mh =? 0) && (ml =? 0) = (f =? 0)).
    { unfold val in V0. cbn [fst snd] in V0. unfold word in *.
      destruct (Z.eqb_spec f 0) as [F0 | F0].
      - rewrite F0 in V0. assert (T1 : mh = 0) by nia. assert (T2 : ml = 0) by nia. rewrite T1, T2. reflexivity.
      - destruct (Z.eqb_spec mh 0) as [T1 | T1]; [|reflexivity].
        destruct (Z.eqb_spec ml 0) as [T2 | T2]; [|reflexivity].
        exfalso. nia. }
    rewrite Z0. destruct (Z.eqb_spec f 0) as [F0 | F0]; run; cbn [u_sg u_k]; [split; reflexivity |].
    pose proof (pow_pos nm ltac:(unfold nm; lia)) as Pnm.
    assert (F1 : 1 <= f) by lia.
    assert (V1 : 0 < val w (mh, ml)) by (rewrite V0; apply Z.mul_pos_pos; [lia | exact Pnm]).
    destruct (norm64_val w ltac:(lia) g mh ml Pmh Pml V1 G6) as (h0 & l0 & n & En & [Q1 Q2] & Hn & Vn & Tn).
    rewrite En. run. cbn [u_sg u_k]. rewrite (SFA_Fin.one_shl w), G1 by lia. cbn [fst snd] in Q1, Q2.
    split; [reflexivity |]. split; [reflexivity |]. unfold mag. fold e f. rewrite E0. cbn [Z.eqb].
    split; [lia |]. unfold finite_as. cbn [u_hi u_lo u_xe].
    replace (16384 + 2 - (2 ^ (eb - 1))) with (SFA_Fin.LOW eb) by (unfold SFA_Fin.LOW; lia).
    assert (Vlt : 0 <= val w (h0, l0) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
    assert (Nb : n <= fb).
    { destruct (Z_lt_le_dec fb n) as [Y | Y]; [exfalso | exact Y].
      assert (T1 : 2 ^ (2 * w) <= 1 * 2 ^ nm * 2 ^ n).
      { rewrite Z.mul_1_l, <- Z.pow_add_r by lia. apply Z.pow_le_mono_r; unfold nm; lia. }
      rewrite Vn, V0 in Vlt. pose proof (pow_pos n ltac:(lia)) as Pn.
      assert (T2 : 1 * (2 ^ nm * 2 ^ n) <= f * (2 ^ nm * 2 ^ n)).
      { apply Z.mul_le_mono_nonneg_r; [apply Z.mul_nonneg_nonneg; lia | exact F1]. }
      rewrite !Z.mul_assoc in T2. lia. }
    pose proof (SFA_Fin.LOW_big w eb fb L) as HL. pose proof (pow_pos n Hn) as PNn.
    repeat (split; [first [assumption | lia] |]). split.
    - rewrite Vn, V0. unfold SFA_Fin.SC. fold nm. rewrite Z.pow_add_r by lia.
      rewrite (pow_split n (SFA_Fin.LOW eb)) by lia. ring.
    - exists (f * 2 ^ (nm - 2) * 2 ^ n). rewrite Vn, V0, (pow_split 2 nm) by lia. change (2 ^ 2) with 4. ring. }
  (* a normal number *)
  run. cbn [u_sg u_k]. rewrite (SFA_Fin.one_shl w), G1 by lia. split; [reflexivity |]. split; [reflexivity |].
  assert (Ev : mag eb fb x = (2 ^ fb + f) * 2 ^ (e - 1)).
  { unfold mag. fold e f. rewrite (proj2 (Z.eqb_neq _ _)) by exact E0. reflexivity. }
  rewrite Ev. pose proof (pow_pos (e - 1) ltac:(lia)) as PE1. split; [nia |].
  unfold finite_as. cbn [u_hi u_lo u_xe]. rewrite (lor_top w eb fb L) by exact Pmh.
  pose proof (Z.mod_pos_bound mh (2 ^ (w - 1)) W1) as RM.
  assert (V2 : val w (2 ^ (w - 1) + mh mod 2 ^ (w - 1), ml) = (2 ^ fb + f) * 2 ^ nm).
  { unfold val. cbn [fst snd]. rewrite Z.mul_add_distr_r. rewrite Z.mul_add_distr_r, <- TW, TW2, <- LOWP. ring. }
  rewrite V2. replace (e + (16384 + 1 - (2 ^ (eb - 1)))) with ((SFA_Fin.LOW eb) + (e - 1)) by (unfold SFA_Fin.LOW; lia).
  pose proof (SFA_Fin.LOW_big w eb fb L) as HL.
  split; [unfold word; rewrite (B_half w ltac:(lia)); lia |]. split; [exact Pml |]. split; [rewrite TW; nia |].
  split; [lia |]. split.
  - unfold SFA_Fin.SC. fold nm. rewrite !Z.pow_add_r by lia. ring.
  - exists ((2 ^ fb + f) * 2 ^ (nm - 2)). rewrite (pow_split 2 nm) by lia. change (2 ^ 2) with 4. ring.
Qed.
