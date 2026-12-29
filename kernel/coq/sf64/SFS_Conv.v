(* SFS_Conv.v: the rounding core on a number that need not be a multiple of the format's smallest unit, and the two
   conversions. SFA_Pack.v proves the core for multiples only, which is all that an addition needs; a conversion to a
   smaller format brings finer numbers. Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Unp.
From MKF.sf64 Require Import SFS_Vals.
Open Scope Z_scope.

(* the pattern, without sign, of E units of 2^-j of the smallest step: k kept places, then the nearest number *)
Definition enc_at (fb j E : Z) : Z := kept (fb + j) E * 2 ^ fb + ne E (j + kept (fb + j) E).

Local Ltac fmt w eb fb L := destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).

Lemma round_pack_at (w eb fb : Z) (L : limits w eb fb) (g : cfg) (G : fair w g) (s xe hi lo : Z) :
  0 <= s <= 1 -> 0 <= xe -> word w hi -> word w lo -> 2 ^ (2 * w - 1) <= val w (hi, lo) ->
  let r := fst (round_pack g w eb fb s xe hi lo) in
  pair w r /\ val w r = s * 2 ^ (eb + fb) + Z.min (enc_at fb (SFA_Fin.SC w eb fb) (val w (hi, lo) * 2 ^ xe)) (inf_mag eb
    fb).
Proof.
  intros Hs Hxe Hh Hl HV r. unfold r. clear r. fmt w eb fb L. destruct (G) as (G1 & G2 & G3 & _ & G5 & _).
  pose proof (SFA_Fin.LOW_big w eb fb L) as HL. pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb
    ltac:(lia)) as PE.
  assert (HV2 : 0 <= val w (hi, lo) < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  set (v := val w (hi, lo)) in *. set (E := v * 2 ^ xe). pose proof (pow_pos xe Hxe) as PX.
  assert (X1 : 2 ^ (2 * w - 1 + xe) <= E) by (unfold E; rewrite Z.pow_add_r by lia; nia).
  assert (X2 : E < 2 ^ (2 * w + xe)) by (unfold E; rewrite Z.pow_add_r by lia; nia).
  assert (SC0 : 0 <= (SFA_Fin.SC w eb fb)) by (unfold SFA_Fin.SC; lia).
  assert (BIG : (SFA_Fin.LOW eb) <= xe -> kept (fb + (SFA_Fin.SC w eb fb)) E = xe - (SFA_Fin.LOW eb)).
  { intro Q. apply kept_big; [lia | lia |]. unfold SFA_Fin.SC in *.
    replace (fb + ((SFA_Fin.LOW eb) + (2 * w - 1 - fb)) + (xe - (SFA_Fin.LOW eb))) with (2 * w - 1 + xe) by lia.
    replace (2 * w - 1 + xe + 1) with (2 * w + xe) by lia. lia. }
  assert (SMALL : xe < (SFA_Fin.LOW eb) -> kept (fb + (SFA_Fin.SC w eb fb)) E = 0).
  { intro Q. apply kept_small; [lia |]. split; [unfold E; nia |]. apply Z.lt_le_trans with (1 := X2).
    apply Z.pow_le_mono_r; [lia |]. unfold SFA_Fin.SC. lia. }
  unfold round_pack. run. rewrite G1. rewrite (SFA_Fin.one_shl w) by lia.
  replace (16384 + 2 - (2 ^ (eb - 1))) with (SFA_Fin.LOW eb) by (unfold SFA_Fin.LOW; lia).
  destruct (Z.ltb_spec (16384 + (2 ^ (eb - 1)) - 1) xe) as [OV | OV].
  { (* too large *)
    split; [apply (pack_inf_pair w eb fb L); exact Hs |].
    rewrite (SFA_Fin.pack_inf_val w eb fb L) by exact Hs. f_equal. symmetry. apply Z.min_r.
    assert (Q : 2 ^ eb - 2 <= xe - (SFA_Fin.LOW eb)) by (unfold SFA_Fin.LOW; lia).
    unfold enc_at. rewrite BIG by lia.
    assert (N : 2 ^ fb <= ne E ((SFA_Fin.SC w eb fb) + (xe - (SFA_Fin.LOW eb))) <= 2 ^ (fb + 1)).
    { apply ne_bounds; [lia |]. rewrite <- !Z.pow_add_r by lia. unfold SFA_Fin.SC in *.
      replace (fb + ((SFA_Fin.LOW eb) + (2 * w - 1 - fb) + (xe - (SFA_Fin.LOW eb)))) with (2 * w - 1 + xe) by lia.
      replace (fb + 1 + ((SFA_Fin.LOW eb) + (2 * w - 1 - fb) + (xe - (SFA_Fin.LOW eb)))) with (2 * w + xe) by lia. lia.
        }
    unfold inf_mag. pose proof (Z.mul_le_mono_nonneg_r _ _ (2 ^ fb) ltac:(lia) Q) as U. clear - U N. lia. }
  (* the shift, the kept part and the last bits *)
  assert (SH : exists sh eb1, fst (if (SFA_Fin.LOW eb) <=? xe then let! b := ex 481 (xe - (SFA_Fin.LOW eb)) in ret (2 *
    w - 3 - fb, b)
       else let! d := ex 484 ((SFA_Fin.LOW eb) - xe) in let! s0 := ex 484 (2 * w - 3 - fb + d) in
         let! s1 := (if 2 * w - 1 <? s0 then ex 485 (2 * w - 1) else ret s0) in ret (s1, 0)) = (sh, eb1)
       /\ 3 <= sh /\ 0 <= eb1 < 2 ^ eb
       /\ eb1 * 2 ^ fb + ne v (sh + 2) = Z.min (enc_at fb (SFA_Fin.SC w eb fb) E) (inf_mag eb fb)).
  { destruct (Z.leb_spec (SFA_Fin.LOW eb) xe) as [Q | Q]; run.
    - exists (2 * w - 3 - fb), (xe - (SFA_Fin.LOW eb)). split; [reflexivity |]. split; [lia |].
      split; [unfold SFA_Fin.LOW in *; lia |].
      assert (N : ne v (2 * w - 3 - fb + 2) <= 2 ^ (fb + 1)).
      { apply (ne_bounds v (2 * w - 3 - fb + 2) 0 (2 ^ (fb + 1))); [lia |]. rewrite Z.mul_0_l, <- Z.pow_add_r by lia.
        replace (fb + 1 + (2 * w - 3 - fb + 2)) with (2 * w) by lia. lia. }
      unfold enc_at. rewrite BIG by exact Q. unfold E.
      replace ((SFA_Fin.SC w eb fb) + (xe - (SFA_Fin.LOW eb))) with (2 * w - 3 - fb + 2 + xe) by (unfold SFA_Fin.SC;
        lia).
      rewrite ne_scale by lia. symmetry. apply Z.min_l.
      unfold inf_mag. rewrite Z.pow_add_r in N by lia. change (2 ^ 1) with 2 in N.
      assert (T : xe - (SFA_Fin.LOW eb) <= 2 ^ eb - 3) by (unfold SFA_Fin.LOW in *; lia).
      pose proof (Z.mul_le_mono_nonneg_r _ _ (2 ^ fb) ltac:(lia) T) as U. clear - U N. lia.
    - (* below the smallest normal number: the shift is held at 2 w - 1 *)
      set (s0 := 2 * w - 3 - fb + ((SFA_Fin.LOW eb) - xe)).
      exists (if 2 * w - 1 <? s0 then 2 * w - 1 else s0), 0.
      split; [destruct (2 * w - 1 <? s0); reflexivity |].
      split; [destruct (2 * w - 1 <? s0); unfold s0; lia |]. split; [lia |].
      assert (EQ : ne v ((if 2 * w - 1 <? s0 then 2 * w - 1 else s0) + 2) = ne E (SFA_Fin.SC w eb fb)).
      { unfold E. assert (Z0 : forall p, 2 * w + 1 <= p -> ne v p = 0).
        { intros p Hp. apply ne_is; [lia |]. assert (T : 2 * 2 ^ (2 * w) <= 2 ^ p).
          { rewrite <- Z.pow_succ_r by lia. apply Z.pow_le_mono_r; lia. }
          unfold near. split; [lia | intros [Y | Y]; [lia | reflexivity]]. }
        assert (SC1 : (SFA_Fin.SC w eb fb) = s0 + 2 + xe) by (unfold s0, SFA_Fin.SC; lia).
        rewrite SC1. rewrite ne_scale by (unfold s0; lia).
        destruct (Z.ltb_spec (2 * w - 1) s0) as [Y | Y]; [| reflexivity]. rewrite !Z0 by lia. reflexivity. }
      rewrite EQ. unfold enc_at. rewrite SMALL by exact Q. rewrite Z.add_0_r, !Z.mul_0_l, !Z.add_0_l. symmetry. apply
        Z.min_l.
      assert (N : ne E (SFA_Fin.SC w eb fb) <= 2 ^ fb).
      { apply (ne_bounds E (SFA_Fin.SC w eb fb) 0 (2 ^ fb)); [lia |]. rewrite Z.mul_0_l, <- Z.pow_add_r by lia. split;
        [unfold E; nia |].
        apply Z.lt_le_incl, Z.lt_le_trans with (1 := X2). apply Z.pow_le_mono_r; [lia |]. unfold SFA_Fin.SC. lia. }
      unfold inf_mag. pose proof (Z.mul_le_mono_nonneg_r 1 (2 ^ eb - 1) (2 ^ fb) ltac:(lia) ltac:(lia)) as U. clear - U
        N. lia. }
  destruct SH as (sh & eb1 & ESH & Hsh & Heb1 & GOAL). run. take ESH. clear ESH. run.
  destruct (jam_val w ltac:(lia) g hi lo sh G5 Hh Hl ltac:(lia)) as [Pt Vt]. fold v in Vt.
  destruct (fst (shr64_jam g w hi lo sh)) as [th tl] eqn:Et. clear Et. destruct Pt as [Pth Ptl].
  cbn [fst snd] in Pth, Ptl.
  run. rewrite G2, G3.
  set (t := val w (th, tl)) in *.
  assert (Ht : 0 <= t < 2 ^ (2 * w)) by (apply pair_val; [lia | split; assumption]).
  assert (BIT : forall i, 0 <= i < w -> Z.testbit tl i = Z.testbit t i).
  { intros i Hi. rewrite <- (low_of w ltac:(lia) th tl Pth Ptl). apply Z.mod_pow2_bits_low. lia. }
  rewrite inc_bits. rewrite !BIT by lia. set (inc := b2z (Z.testbit t 1 && (Z.testbit t 0 || Z.testbit t 2))).
  assert (NE : ne v (sh + 2) = t / 4 + inc).
  { unfold inc. rewrite <- ne_two by lia. rewrite Vt.
    pose proof (sits_jam v sh 0 ltac:(lia) ltac:(lia) ltac:(lia)) as J.
    rewrite Z.pow_0_r, Z.mul_1_r, Z.add_0_l in J. apply (ne_sits 1 _ _ sh 2); [lia | lia | exact J]. }
  assert (I01 : 0 <= inc <= 1) by (unfold inc; destruct (_ && _); cbn [b2z]; lia).
  destruct (shr64_val w ltac:(lia) th tl 2 Pth Ptl ltac:(lia)) as [Pk Vk].
  destruct (fst (shr64 w th tl 2)) as [kh kl] eqn:Ek. clear Ek. destruct Pk as [Pkh Pkl]. cbn [fst snd] in Pkh, Pkl.
  fold t in Vk. change (2 ^ 2) with 4 in Vk. run.
  rewrite (SFA_Fin.sign_word w eb fb L) by exact Hs. rewrite lor_disj by lia.
  destruct ((SFA_Fin.put w eb fb L) (s * 2 ^ eb + eb1) fb) as [Po Vo].
  { unfold word. pose proof (SFA_Fin.eb_word w eb fb L) as Q. rewrite Z.pow_add_r in Q by lia. change (2 ^ 1) with 2 in
    Q.
    assert (C : s = 0 \/ s = 1) by lia. clear - C Q Heb1. destruct C as [-> | ->]; lia. }
  { lia. }
  { pose proof ((SFA_Fin.field_bound w eb fb L) s eb1 Hs Heb1) as F. clear - F PF. lia. }
  destruct (fst (shl64 w 0 (s * 2 ^ eb + eb1) fb)) as [oh ol] eqn:Eo. clear Eo.
  destruct Po as [Poh Pol]. cbn [fst snd] in Poh, Pol. run.
  assert (EV : ol mod 2 = 0).
  { rewrite <- (low_of w ltac:(lia) oh ol Poh Pol). rewrite Vo. apply even_low; lia. }
  destruct (add_last w ltac:(lia) ol inc Pol EV I01) as [OR OW].
  rewrite OR.
  assert (VO : val w (oh, ol + inc) = (s * 2 ^ eb + eb1) * 2 ^ fb + inc).
  { rewrite <- Vo. unfold val. cbn [fst snd]. ring. }
  assert (TOT : val w (kh, kl) + val w (oh, ol + inc) = s * 2 ^ (eb + fb) + Z.min (enc_at fb (SFA_Fin.SC w eb fb) E)
    (inf_mag eb fb)).
  { rewrite VO, Vk, <- GOAL, NE. rewrite Z.pow_add_r by lia. ring. }
  destruct (add64_val w ltac:(lia) kh kl oh (ol + inc) Pkh Pkl Poh OW) as [PP V].
  { rewrite TOT. pose proof (Z.le_min_r (enc_at fb (SFA_Fin.SC w eb fb) E) (inf_mag eb fb)) as M. unfold inf_mag in *.
    pose proof ((SFA_Fin.field_bound w eb fb L) s (2 ^ eb - 1) Hs ltac:(lia)) as F. rewrite Z.pow_add_r by lia. clear -
      F M PF. lia. }
  split; [exact PP |]. rewrite V. exact TOT.
Qed.

Lemma pack_zero_pair (w eb fb : Z) (L : limits w eb fb) (s : Z) : 0 <= s <= 1 -> pair w (fst (pack_zero w eb fb s)).
Proof.
  intro Hs. fmt w eb fb L. unfold pack_zero. run. apply shl64_val; [lia | apply (word_0 w eb fb L) | | lia].
  unfold word. pose proof (SFA_Fin.eb_word w eb fb L) as Q. rewrite Z.pow_add_r in Q by lia. change (2 ^ 1) with 2 in Q.
  pose proof (pow_pos eb ltac:(lia)). lia.
Qed.

Lemma pack_qnan_pair (w eb fb : Z) (L : limits w eb fb) : pair w (fst (pack_qnan w eb fb)).
Proof.
  fmt w eb fb L. pose proof (pow_pos eb ltac:(lia)) as PE. pose proof (SFA_Fin.eb_word w eb fb L) as Q.
  assert (D : 2 ^ (eb + 1) = 2 * 2 ^ eb) by (rewrite Z.pow_add_r by lia; ring).
  unfold pack_qnan. run. rewrite (SFA_Fin.one_shl w) by lia.
  rewrite (Z.shiftl_mul_pow2 _ 1) by lia. rewrite Z.mod_small by (change (2 ^ 1) with 2; lia).
  rewrite lor_disj by (change (2 ^ 1) with 2; lia). change (2 ^ 1) with 2.
  apply shl64_val; [lia | apply (word_0 w eb fb L) | unfold word; lia | lia].
Qed.
