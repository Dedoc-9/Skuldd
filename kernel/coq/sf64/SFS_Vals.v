(* SFS_Vals.v: what the six small steps of SFS_Model.v do to the value of a pair of words: the flipped sign bit, the
    cleared
   sign bit, the sign, and the comparison. Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Unp.
From MKF.sf64 Require Import SFS_Model.
Open Scope Z_scope.

(* ---- one bit of a number ---- *)

Lemma low_nocarry (r n : Z) : 0 <= n -> 0 <= r < 2 ^ n -> Z.lxor r (2 ^ n) = r + 2 ^ n.
Proof.
  intros Hn Hr. symmetry. apply Z.add_nocarry_lxor. apply Z.bits_inj'. intros i Hi.
  rewrite Z.land_spec, Z.bits_0, Z.pow2_bits_eqb by exact Hn. destruct (Z.eqb_spec n i) as [E | E]; [subst i |].
  - rewrite <- (Z.mod_small r (2 ^ n)) by exact Hr. rewrite Z.mod_pow2_bits_high by lia. reflexivity.
  - apply andb_false_r.
Qed.

Lemma flip_bit (x n : Z) : 0 <= n -> 0 <= x < 2 * 2 ^ n ->
  Z.lxor x (2 ^ n) = if x / 2 ^ n =? 0 then x + 2 ^ n else x - 2 ^ n.
Proof.
  intros Hn Hx. pose proof (pow_pos n Hn) as P. destruct (Z_lt_le_dec x (2 ^ n)) as [C | C].
  - rewrite Z.div_small by lia. cbn [Z.eqb]. apply low_nocarry; lia.
  - assert (Q : x / 2 ^ n = 1) by (symmetry; apply (Z.div_unique _ _ _ (x - 2 ^ n)); lia).
    rewrite Q. cbn [Z.eqb]. replace x with (Z.lxor (x - 2 ^ n) (2 ^ n)) at 1 by (rewrite low_nocarry; lia).
    rewrite Z.lxor_assoc, Z.lxor_nilpotent, Z.lxor_0_r. reflexivity.
Qed.

Lemma clear_bits (x n : Z) : 0 <= n -> Z.land x (2 ^ n - 1) = x mod 2 ^ n.
Proof. intro H. replace (2 ^ n - 1) with (Z.ones n) by (rewrite Z.ones_equiv; lia). apply Z.land_ones. exact H. Qed.

Local Ltac fmt w eb fb L := destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).

(* the two words of a pattern, and where its sign bit is *)
Lemma words (w eb fb : Z) (L : limits w eb fb) (a : Z) : pattern eb fb a ->
  word w (a / (2 ^ w)) /\ word w (a mod (2 ^ w)) /\ val w (a / (2 ^ w), a mod (2 ^ w)) = a /\ 0 < 2 ^ (eb + fb) /\ 0 <=
    a < 2 * 2 ^ (eb + fb)
  /\ (w <= (eb + fb) -> a / (2 ^ w) < 2 * 2 ^ ((eb + fb) - w) /\ 2 ^ (eb + fb) = 2 ^ ((eb + fb) - w) * (2 ^ w) /\ (a /
    (2 ^ w)) / 2 ^ ((eb + fb) - w) = a / 2 ^ (eb + fb)
      /\ a mod 2 ^ (eb + fb) = (a / (2 ^ w)) mod 2 ^ ((eb + fb) - w) * (2 ^ w) + a mod (2 ^ w))
  /\ ((eb + fb) < w -> a / (2 ^ w) = 0 /\ a mod (2 ^ w) = a).
Proof.
  intro Ha. fmt w eb fb L. unfold pattern in Ha. pose proof (pow_pos w ltac:(lia)) as PB. pose proof (pow_pos (eb + fb)
    ltac:(lia)) as PS.
  assert (D : 2 ^ (1 + eb + fb) = 2 * 2 ^ (eb + fb)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia). rewrite D in Ha.
  assert (T : 2 * 2 ^ (eb + fb) <= (2 ^ w) * (2 ^ w)).
  { rewrite <- D, <- Z.pow_add_r by lia. apply Z.pow_le_mono_r; lia. }
  assert (V : val w (a / (2 ^ w), a mod (2 ^ w)) = a) by (unfold val; cbn [fst snd]; pose proof (Z.div_mod a (2 ^ w)
    ltac:(lia)); lia).
  split; [unfold word; split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia] |].
  split; [unfold word; apply Z.mod_pos_bound; exact PB |]. split; [exact V |]. split; [exact PS |].
  split; [exact Ha |]. split.
  - intro C. assert (Q : 2 ^ (eb + fb) = 2 ^ ((eb + fb) - w) * (2 ^ w)) by (apply pow_split; lia).
    pose proof (pow_pos ((eb + fb) - w) ltac:(lia)) as PN.
    split; [apply Z.div_lt_upper_bound; lia |]. split; [exact Q |].
    split; [rewrite Z.div_div by lia; rewrite Q; f_equal; ring |].
    rewrite Q, (Z.mul_comm (2 ^ ((eb + fb) - w))), Z.rem_mul_r by lia. ring.
  - intro C. assert (Q : 2 * 2 ^ (eb + fb) <= (2 ^ w)).
    { rewrite <- Z.pow_succ_r by lia. apply Z.pow_le_mono_r; lia. }
    split; [apply Z.div_small; lia | apply Z.mod_small; lia].
Qed.

Lemma flip_val (w eb fb : Z) (L : limits w eb fb) (a : Z) : pattern eb fb a -> let p := fst (flip w eb fb (a / (2 ^ w))
  (a mod (2 ^ w))) in
  pair w p /\ val w p = if sgf eb fb a =? 0 then a + 2 ^ (eb + fb) else a - 2 ^ (eb + fb).
Proof.
  intros Ha p. fmt w eb fb L. destruct (words w eb fb L a Ha) as (Wh & Wl & V & PS & Ra & HI & LO). unfold p, flip, sgf.
    run.
  rewrite (Z.add_comm fb eb). pose proof (pow_pos w ltac:(lia)) as PB. unfold val in V. cbn [fst snd] in V.
  destruct (Z.leb_spec w (eb + fb)) as [C | C]; run.
  - destruct (HI C) as (H1 & H2 & H3 & _). rewrite (SFA_Fin.one_shl w) by lia. pose proof (pow_pos ((eb + fb) - w)
      ltac:(lia)) as PN.
    rewrite flip_bit by (unfold word in Wh; lia). rewrite H3.
    assert (Two : 2 * 2 ^ ((eb + fb) - w) <= (2 ^ w)) by (rewrite <- Z.pow_succ_r by lia; apply Z.pow_le_mono_r; lia).
    assert (Q : a / (2 ^ w) < 2 ^ ((eb + fb) - w) <-> a / 2 ^ (eb + fb) = 0).
    { rewrite <- H3. split; intro Y.
      - apply Z.div_small. unfold word in Wh. lia.
      - apply Z.div_small_iff in Y; lia. }
    unfold pair, val, word in *. cbn [fst snd]. destruct (Z.eqb_spec (a / 2 ^ (eb + fb)) 0) as [E | E].
    + apply Q in E. split; [lia |]. rewrite H2. lia.
    + assert (~ a / (2 ^ w) < 2 ^ ((eb + fb) - w)) by tauto. split; [lia |]. rewrite H2. lia.
  - destruct (LO C) as (H1 & H2). rewrite (SFA_Fin.one_shl w) by lia. rewrite H1, H2. rewrite flip_bit by lia.
    assert (Q : 2 * 2 ^ (eb + fb) <= (2 ^ w)) by (rewrite <- Z.pow_succ_r by lia; apply Z.pow_le_mono_r; lia).
    unfold pair, val, word. cbn [fst snd]. destruct (Z.eqb_spec (a / 2 ^ (eb + fb)) 0) as [E | E].
    + apply Z.div_small_iff in E; lia.
    + assert (~ a < 2 ^ (eb + fb)) by (intro Y; apply E; apply Z.div_small; lia). lia.
Qed.

Lemma mag_val (w eb fb : Z) (L : limits w eb fb) (a : Z) : pattern eb fb a -> let p := fst (mag_words w eb fb (a / (2 ^
  w)) (a mod (2 ^ w))) in
  pair w p /\ val w p = a mod 2 ^ (eb + fb).
Proof.
  intros Ha p. fmt w eb fb L. destruct (words w eb fb L a Ha) as (Wh & Wl & V & PS & Ra & HI & LO). unfold p, mag_words.
    run.
  rewrite (Z.add_comm fb eb). destruct (Z.leb_spec w (eb + fb)) as [C | C]; run.
  - destruct (HI C) as (H1 & H2 & _ & H4). rewrite (SFA_Fin.one_shl w) by lia. rewrite clear_bits by lia. rewrite H4.
    pose proof (pow_pos ((eb + fb) - w) ltac:(lia)) as PN. pose proof (Z.mod_pos_bound (a / (2 ^ w)) _ PN) as M.
    assert (Two : 2 ^ ((eb + fb) - w) <= (2 ^ w)) by (apply Z.pow_le_mono_r; lia).
    unfold pair, val, word in *. cbn [fst snd]. lia.
  - destruct (LO C) as (H1 & H2). rewrite (SFA_Fin.one_shl w) by lia. rewrite clear_bits by lia. rewrite H1, H2.
    pose proof (Z.mod_pos_bound a _ PS) as M. assert (Q : 2 ^ (eb + fb) <= (2 ^ w)) by (apply Z.pow_le_mono_r; lia).
    unfold pair, val, word. cbn [fst snd]. lia.
Qed.

Lemma sign_val (w eb fb : Z) (L : limits w eb fb) (a : Z) : pattern eb fb a -> fst (sign_word w eb fb (a / (2 ^ w)) (a
  mod (2 ^ w))) = sgf eb fb a.
Proof.
  intro Ha. fmt w eb fb L. destruct (words w eb fb L a Ha) as (Wh & Wl & V & PS & Ra & HI & LO). unfold sign_word, sgf.
    run.
  rewrite (Z.add_comm fb eb).
  assert (Q : 0 <= a / 2 ^ (eb + fb) < 2) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  assert (E : forall t, 0 <= t < 2 -> Z.land t 1 = t).
  { intros t Ht. assert (T : t = 0 \/ t = 1) by lia. destruct T as [-> | ->]; reflexivity. }
  destruct (Z.leb_spec w (eb + fb)) as [C | C]; run; rewrite Z.shiftr_div_pow2 by lia.
  - destruct (HI C) as (_ & _ & H3 & _). rewrite H3. apply E. exact Q.
  - destruct (LO C) as (_ & H2). rewrite H2. apply E. exact Q.
Qed.

(* ---- two pairs in order ---- *)

Lemma under_val (w : Z) (ah al bh bl : Z) : word w al -> word w bl -> under ah al bh bl = (val w (ah, al) <? val w (bh,
  bl)).
Proof.
  intros A C. unfold under, val, word in *. cbn [fst snd]. destruct (Z.ltb_spec ah bh) as [X | X]; cbn [orb].
  - symmetry. apply Z.ltb_lt. nia.
  - destruct (Z.eqb_spec ah bh) as [E | E]; cbn [andb].
    + subst bh. destruct (Z.ltb_spec al bl); symmetry; [apply Z.ltb_lt | apply Z.ltb_ge]; lia.
    + symmetry. apply Z.ltb_ge. nia.
Qed.

Lemma above_val (w : Z) (ah al bh bl : Z) : word w al -> word w bl -> above ah al bh bl = (val w (bh, bl) <? val w (ah,
  al)).
Proof.
  intros A C. rewrite <- (under_val w) by assumption. unfold above, under. rewrite (Z.eqb_sym ah bh). reflexivity.
Qed.

Lemma differ_val (w : Z) (ah al bh bl : Z) : word w al -> word w bl ->
  negb (ah =? bh) || negb (al =? bl) = negb (val w (ah, al) =? val w (bh, bl)).
Proof.
  intros A C. unfold val, word in *. cbn [fst snd]. rewrite <- negb_andb. f_equal.
  destruct (Z.eqb_spec ah bh) as [E | E]; cbn [andb].
  - subst bh. destruct (Z.eqb_spec al bl) as [F | F]; symmetry; [apply Z.eqb_eq | apply Z.eqb_neq]; lia.
  - symmetry. apply Z.eqb_neq. nia.
Qed.

Lemma pack_inf_pair (w eb fb : Z) (L : limits w eb fb) (s : Z) : 0 <= s <= 1 -> pair w (fst (pack_inf w eb fb s)).
Proof.
  intro Hs. fmt w eb fb L. pose proof (pow_pos eb ltac:(lia)) as PE. unfold pack_inf. run.
  rewrite (SFA_Fin.sign_word w eb fb L) by exact Hs. rewrite (SFA_Fin.one_shl w) by lia. rewrite lor_disj by lia.
  apply shl64_val; [lia | apply (word_0 w eb fb L) | | lia].
  unfold word. pose proof (eb_word w eb fb L) as E. rewrite Z.pow_add_r in E by lia. change (2 ^ 1) with 2 in E. nia.
Qed.

(* the comparison, by the values of the two sizes *)
Definition cmp_sizes (eb fb : Z) (sa sb ma mb : Z) : Z :=
  if (inf_mag eb fb <? ma) || (inf_mag eb fb <? mb) then 3
  else if (ma =? 0) && (mb =? 0) then 1
  else if negb (sa =? sb) then (if negb (sa =? 0) then 0 else 2)
  else if ma <? mb then (if negb (sa =? 0) then 2 else 0)
  else if negb (ma =? mb) then (if negb (sa =? 0) then 0 else 2)
  else 1.

Lemma cmp_val (w eb fb : Z) (L : limits w eb fb) (a b : Z) : pattern eb fb a -> pattern eb fb b ->
  fst (cmp_run w eb fb a b) = cmp_sizes eb fb (sgf eb fb a) (sgf eb fb b) (a mod 2 ^ (eb + fb)) (b mod 2 ^ (eb + fb)).
Proof.
  intros Ha Hb. unfold cmp_run, cmp3. run.
  destruct (mag_val w eb fb L a Ha) as [Pa Va]. destruct (mag_val w eb fb L b Hb) as [Pb Vb].
  destruct (fst (mag_words w eb fb (a / (2 ^ w)) (a mod (2 ^ w)))) as [mah mal]. run.
  destruct (fst (mag_words w eb fb (b / (2 ^ w)) (b mod (2 ^ w)))) as [mbh mbl]. run.
  pose proof (pack_inf_pair w eb fb L 0 ltac:(lia)) as Pi. pose proof (pack_inf_val w eb fb L 0 ltac:(lia)) as Vi.
  destruct (fst (pack_inf w eb fb 0)) as [ph pl]. cbv beta iota. rewrite Z.mul_0_l, Z.add_0_l in Vi.
  destruct Pa as [Pa1 Pa2]. destruct Pb as [Pb1 Pb2]. destruct Pi as [_ Pi2]. cbn [fst snd] in *.
  rewrite !(above_val w) by assumption. rewrite Va, Vb, Vi. unfold cmp_sizes.
  destruct (_ || _); [reflexivity |].
  rewrite !lor_zero, <- andb_assoc.
  assert (W1 : (mah =? 0) && (mal =? 0) = (a mod 2 ^ (eb + fb) =? 0)) by (rewrite <- Va; fmt w eb fb L; apply val_zero;
    [lia | assumption..]).
  assert (W2 : (mbh =? 0) && (mbl =? 0) = (b mod 2 ^ (eb + fb) =? 0)) by (rewrite <- Vb; fmt w eb fb L; apply val_zero;
    [lia | assumption..]).
  rewrite W1, W2. clear W1 W2. destruct ((a mod 2 ^ (eb + fb) =? 0) && (b mod 2 ^ (eb + fb) =? 0)); cbn [negb];
    [reflexivity |]. run. rewrite !(sign_val w eb fb L) by assumption.
  destruct (negb (sgf eb fb a =? sgf eb fb b)); [reflexivity |].
  rewrite (under_val w), (differ_val w) by assumption. rewrite Va, Vb.
  destruct (_ <? _); [reflexivity |]. destruct (negb _); reflexivity.
Qed.
