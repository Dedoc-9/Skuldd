(* SFA_Pack.v: the rounding core of SFW_Model.v rounds once, to nearest with ties to even, and writes the right pattern.
   Whole numbers only. Ruling ZS-7 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). About the
   model and not about the C text. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin.
Open Scope Z_scope.

Local Ltac fmt w eb fb L := destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).

(* ---- the rounding core ---- *)

Lemma sits_size (g0 e v x k : Z) : 0 <= g0 <= k -> sits g0 e v x ->
  (v < 2 ^ k -> e < 2 ^ k * 2 ^ x) /\ (2 ^ k <= v -> 2 ^ k * 2 ^ x <= e).
Proof.
  intros Hk H. destruct (H (2 ^ (k - g0))) as [A _]. rewrite <- (pow_split g0 k) in A by lia.
  split; intro K; [apply A; exact K |].
  destruct (Z_lt_le_dec e (2 ^ k * 2 ^ x)) as [Q | Q]; [apply A in Q; lia | exact Q].
Qed.

Lemma round_pack_val (w eb fb : Z) (L : limits w eb fb) (g : cfg) (G : fair w g) (g0 s xe hi lo S : Z) :
  0 <= s <= 1 -> 0 <= xe -> word w hi -> word w lo -> 0 < S -> 0 <= g0 <= 2 ->
  2 ^ (2 * w - 1) <= val w (hi, lo) -> sits g0 (S * 2 ^ (SFA_Fin.SC w eb fb)) (val w (hi, lo)) xe ->
  val w (fst (round_pack g w eb fb s xe hi lo)) = s * 2 ^ (eb + fb) + Z.min (enc_mag fb S) (inf_mag eb fb).
Proof.
  intros Hs Hxe Hh Hl HS Hg0 HV HX. fmt w eb fb L. destruct (G) as (G1 & G2 & G3 & _ & G5 & _).
  pose proof (SFA_Fin.LOW_big w eb fb L) as HL. pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb
    ltac:(lia)) as PE.
  assert (HV2 : 0 <= val w (hi, lo) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  destruct (sits_size g0 _ _ _ (2 * w - 1) ltac:(lia) HX) as [_ X1]. specialize (X1 HV).
  destruct (sits_size g0 _ _ _ (2 * w) ltac:(lia) HX) as [X2 _]. specialize (X2 (proj2 HV2)).
  rewrite <- Z.pow_add_r in X1, X2 by lia.
  assert (PS : 0 < 2 ^ (SFA_Fin.SC w eb fb)) by (apply pow_pos; unfold SFA_Fin.SC; lia).
  unfold round_pack. run. rewrite G1. rewrite (SFA_Fin.one_shl w) by lia.
  replace (16384 + 2 - (2 ^ (eb - 1))) with (SFA_Fin.LOW eb) by (unfold SFA_Fin.LOW; lia).
  (* the size of S when the exponent is at least LOW *)
  assert (BIG : (SFA_Fin.LOW eb) <= xe -> 2 ^ (fb + (xe - (SFA_Fin.LOW eb))) <= S < 2 ^ (fb + (xe - (SFA_Fin.LOW eb)) +
    1)).
  { intro Q. split.
    - apply Z.mul_le_mono_pos_r with (2 ^ (SFA_Fin.SC w eb fb)); [exact PS |]. rewrite <- Z.pow_add_r by (unfold
        SFA_Fin.SC; lia).
      replace (fb + (xe - (SFA_Fin.LOW eb)) + (SFA_Fin.SC w eb fb)) with (2 * w - 1 + xe) by (unfold SFA_Fin.SC; lia).
        exact X1.
    - apply Z.mul_lt_mono_pos_r with (2 ^ (SFA_Fin.SC w eb fb)); [exact PS |]. rewrite <- Z.pow_add_r by (unfold
        SFA_Fin.SC; lia).
      replace (fb + (xe - (SFA_Fin.LOW eb)) + 1 + (SFA_Fin.SC w eb fb)) with (2 * w + xe) by (unfold SFA_Fin.SC; lia).
        exact X2. }
  destruct (Z.ltb_spec (16384 + (2 ^ (eb - 1)) - 1) xe) as [OV | OV].
  { (* too large *)
    rewrite (SFA_Fin.pack_inf_val w eb fb L) by exact Hs. f_equal. symmetry. apply Z.min_r.
    assert (Q : 2 ^ eb - 2 <= xe - (SFA_Fin.LOW eb)) by (unfold SFA_Fin.LOW; lia).
    assert (K : kept fb S = xe - (SFA_Fin.LOW eb)) by (apply kept_big; [lia | lia | apply BIG; lia]).
    pose proof (ne_kept fb S ltac:(lia) HS ltac:(lia)) as N. unfold inf_mag, enc_mag. rewrite K in *.
    pose proof (Z.mul_le_mono_nonneg_r _ _ (2 ^ fb) ltac:(lia) Q) as U. clear - U N. lia. }
  (* the shift, the kept part and the last bits *)
  assert (SH : exists sh eb1, fst (if (SFA_Fin.LOW eb) <=? xe then let! b := ex 481 (xe - (SFA_Fin.LOW eb)) in ret (2 *
    w - 3 - fb, b)
       else let! d := ex 484 ((SFA_Fin.LOW eb) - xe) in let! s0 := ex 484 (2 * w - 3 - fb + d) in
         let! s1 := (if 2 * w - 1 <? s0 then ex 485 (2 * w - 1) else ret s0) in ret (s1, 0)) = (sh, eb1)
       /\ 3 <= sh /\ 0 <= eb1 < 2 ^ eb
       /\ s * 2 ^ (eb + fb) + (eb1 * 2 ^ fb + ne (val w (hi, lo)) (sh + 2))
          = s * 2 ^ (eb + fb) + Z.min (enc_mag fb S) (inf_mag eb fb)).
  { destruct (Z.leb_spec (SFA_Fin.LOW eb) xe) as [Q | Q]; run.
    - exists (2 * w - 3 - fb), (xe - (SFA_Fin.LOW eb)). split; [reflexivity |]. split; [lia |].
      split; [unfold SFA_Fin.LOW in *; lia |]. f_equal.
      assert (K : kept fb S = xe - (SFA_Fin.LOW eb)) by (apply kept_big; [lia | lia | apply BIG; lia]).
      rewrite <- (ne_sits g0 (S * 2 ^ (SFA_Fin.SC w eb fb)) (val w (hi, lo)) xe (2 * w - 3 - fb + 2) ltac:(lia) Hxe HX).
      replace (xe + (2 * w - 3 - fb + 2)) with (xe - (SFA_Fin.LOW eb) + (SFA_Fin.SC w eb fb)) by (unfold SFA_Fin.SC;
        lia).
      rewrite ne_scale by (unfold SFA_Fin.SC; lia). symmetry. unfold enc_mag. rewrite K. apply Z.min_l.
      unfold inf_mag. assert (N : ne S (xe - (SFA_Fin.LOW eb)) <= 2 ^ (fb + 1)).
      { apply (ne_bounds S (xe - (SFA_Fin.LOW eb)) 0 (2 ^ (fb + 1))); [lia |]. rewrite Z.mul_0_l, <- Z.pow_add_r by lia.
        replace (fb + 1 + (xe - (SFA_Fin.LOW eb))) with (fb + (xe - (SFA_Fin.LOW eb)) + 1) by lia. specialize (BIG Q).
          lia. }
      rewrite Z.pow_add_r in N by lia. change (2 ^ 1) with 2 in N.
      assert (T : xe - (SFA_Fin.LOW eb) <= 2 ^ eb - 3) by (unfold SFA_Fin.LOW in *; lia).
      pose proof (Z.mul_le_mono_nonneg_r _ _ (2 ^ fb) ltac:(lia) T) as U. clear - U N. lia.
    - assert (CAP : 2 * w - 3 - fb + ((SFA_Fin.LOW eb) - xe) <= 2 * w - 3).
      { destruct (Z_lt_le_dec (2 * w - 3) (2 * w - 3 - fb + ((SFA_Fin.LOW eb) - xe))) as [Y | Y]; [exfalso | exact Y].
        assert (Z1 : 2 ^ (2 * w + xe) <= 2 ^ (SFA_Fin.SC w eb fb)) by (apply Z.pow_le_mono_r; unfold SFA_Fin.SC; lia).
        pose proof (Z.mul_le_mono_nonneg_r 1 S (2 ^ (SFA_Fin.SC w eb fb)) ltac:(lia) ltac:(lia)) as U. clear - U Z1 X2.
          lia. }
      rewrite (proj2 (Z.ltb_ge _ _)) by lia. run.
      exists (2 * w - 3 - fb + ((SFA_Fin.LOW eb) - xe)), 0. split; [reflexivity |]. split; [lia |]. split; [lia |].
        f_equal.
      assert (S1 : S < 2 ^ fb).
      { apply Z.mul_lt_mono_pos_r with (2 ^ (SFA_Fin.SC w eb fb)); [exact PS |]. rewrite <- Z.pow_add_r by (unfold
        SFA_Fin.SC; lia).
        apply Z.lt_le_trans with (2 ^ (2 * w + xe)); [exact X2 |]. apply Z.pow_le_mono_r; unfold SFA_Fin.SC; lia. }
      assert (K : kept fb S = 0) by (apply kept_small; [lia |]; rewrite Z.pow_add_r by lia; change (2 ^ 1) with 2; lia).
      rewrite <- (ne_sits g0 (S * 2 ^ (SFA_Fin.SC w eb fb)) (val w (hi, lo)) xe (2 * w - 3 - fb + ((SFA_Fin.LOW eb) -
        xe) + 2) ltac:(lia) Hxe HX).
      replace (xe + (2 * w - 3 - fb + ((SFA_Fin.LOW eb) - xe) + 2)) with (0 + (SFA_Fin.SC w eb fb)) by (unfold
        SFA_Fin.SC; lia).
      rewrite ne_scale by (unfold SFA_Fin.SC; lia). unfold enc_mag. rewrite K, !ne_0.
      symmetry. rewrite Z.min_l; [ring |]. unfold inf_mag.
      pose proof (Z.mul_le_mono_nonneg_r 1 (2 ^ eb - 1) (2 ^ fb) ltac:(lia) ltac:(lia)) as U. clear - U S1. lia. }
  destruct SH as (sh & eb1 & ESH & Hsh & Heb1 & GOAL). run. take ESH. clear ESH. run.
  destruct (jam_val w ltac:(lia) g hi lo sh G5 Hh Hl ltac:(lia)) as [Pt Vt].
  destruct (fst (shr64_jam g w hi lo sh)) as [th tl] eqn:Et. clear Et. destruct Pt as [Pth Ptl].
  cbn [fst snd] in Pth, Ptl.
  run. rewrite G2, G3.
  set (t := val w (th, tl)) in *.
  assert (Ht : 0 <= t < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  assert (BIT : forall i, 0 <= i < w -> Z.testbit tl i = Z.testbit t i).
  { intros i Hi. rewrite <- (low_of w ltac:(lia) th tl Pth Ptl). apply Z.mod_pow2_bits_low. lia. }
  rewrite inc_bits. rewrite !BIT by lia. set (inc := b2z (Z.testbit t 1 && (Z.testbit t 0 || Z.testbit t 2))).
  assert (NE : ne (val w (hi, lo)) (sh + 2) = t / 4 + inc).
  { unfold inc. rewrite <- ne_two by lia. rewrite Vt.
    pose proof (sits_jam (val w (hi, lo)) sh 0 ltac:(lia) ltac:(lia) ltac:(lia)) as J.
    rewrite Z.pow_0_r, Z.mul_1_r, Z.add_0_l in J. apply (ne_sits 1 _ _ sh 2); [lia | lia | exact J]. }
  assert (I01 : 0 <= inc <= 1) by (unfold inc; destruct (_ && _); cbn [b2z]; lia).
  destruct (shr64_val w ltac:(lia) th tl 2 Pth Ptl ltac:(lia)) as [Pk Vk].
  destruct (fst (shr64 w th tl 2)) as [kh kl] eqn:Ek. clear Ek. destruct Pk as [Pkh Pkl]. cbn [fst snd] in Pkh, Pkl.
  fold t in Vk. change (2 ^ 2) with 4 in Vk. run.
  rewrite (SFA_Fin.sign_word w eb fb L) by exact Hs. rewrite lor_disj by lia.
  destruct ((SFA_Fin.put w eb fb L) (s * 2 ^ eb + eb1) fb) as [Po Vo].
  { unfold word. pose proof (SFA_Fin.eb_word w eb fb L) as E. rewrite Z.pow_add_r in E by lia. change (2 ^ 1) with 2 in
    E.
    assert (C : s = 0 \/ s = 1) by lia. clear - C E Heb1. destruct C as [-> | ->]; lia. }
  { lia. }
  { pose proof ((SFA_Fin.field_bound w eb fb L) s eb1 Hs Heb1) as F. clear - F PF. lia. }
  destruct (fst (shl64 w 0 (s * 2 ^ eb + eb1) fb)) as [oh ol] eqn:Eo. clear Eo.
  destruct Po as [Poh Pol]. cbn [fst snd] in Poh, Pol. run.
  (* the low word of the sign and exponent is even, so the last bit is simply added *)
  assert (EV : ol mod 2 = 0).
  { rewrite <- (low_of w ltac:(lia) oh ol Poh Pol). rewrite Vo. apply even_low; lia. }
  destruct (add_last w ltac:(lia) ol inc Pol EV I01) as [OR OW].
  rewrite OR.
  assert (VO : val w (oh, ol + inc) = (s * 2 ^ eb + eb1) * 2 ^ fb + inc).
  { rewrite <- Vo. unfold val. cbn [fst snd]. ring. }
  assert (TOT : val w (kh, kl) + val w (oh, ol + inc) = s * 2 ^ (eb + fb) + Z.min (enc_mag fb S) (inf_mag eb fb)).
  { rewrite VO, Vk, <- GOAL, NE. rewrite Z.pow_add_r by lia. ring. }
  destruct (add64_val w ltac:(lia) kh kl oh (ol + inc) Pkh Pkl Poh OW) as [_ V].
  { rewrite TOT. pose proof (Z.le_min_r (enc_mag fb S) (inf_mag eb fb)) as M. unfold inf_mag in *.
    pose proof ((SFA_Fin.field_bound w eb fb L) s (2 ^ eb - 1) Hs ltac:(lia)) as F. rewrite Z.pow_add_r by lia. clear -
      F M PF. lia. }
  rewrite V. exact TOT.
Qed.
