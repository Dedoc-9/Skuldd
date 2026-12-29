(* SFQ_Steps.v: what the loops of the division and of the square root share: turns with an invariant, one subtraction
   that may go below zero, a pair doubled, and one bit set in a pair. For SFQ_Model.v (the owner's sha256 5a4c8cf4...).
   Ruling PO-3 (a). About the model and not about the C text. Scratch, private; the lead (Claude Opus 5.6), 2026-12-23.
     *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model.
From MKF.sf64 Require Import SFP_Proof SFA_Pairs SFA_Fin.
From MKF.sf64 Require Import SFQ_Model.
Open Scope Z_scope.

Lemma turns_S {A : Type} (n : nat) (i : Z) (step : Z -> A -> M A) (s : A) :
  turns (S n) i step s = bind (step i s) (fun t => turns n (i + 1) step t).
Proof. reflexivity. Qed.
Lemma turns_inv {A : Type} (step : Z -> A -> M A) (P : Z -> A -> Prop) (n : nat) : forall (i : Z) (s : A),
  (forall j t, i <= j < i + Z.of_nat n -> P j t -> P (j + 1) (fst (step j t))) -> P i s ->
  P (i + Z.of_nat n) (fst (turns n i step s)).
Proof.
  induction n as [| n IH]; intros i s H P0; [change (turns 0 i step s) with (ret s) | rewrite turns_S].
  - rewrite fst_ret. replace (i + Z.of_nat 0) with i by lia. exact P0.
  - rewrite fst_bind. cbv beta. replace (i + Z.of_nat (S n)) with (i + 1 + Z.of_nat n) by lia.
    apply IH; [intros j t Hj; apply H; lia | apply H; [lia | exact P0]].
Qed.

Lemma turns_safe {A : Type} (step : Z -> A -> M A) (n : nat) : forall (i : Z) (s : A),
  (forall j t, i <= j < i + Z.of_nat n -> safe (step j t) any) -> safe (turns n i step s) any.
Proof.
  induction n as [| n IH]; intros i s H; [change (turns 0 i step s) with (ret s) | rewrite turns_S].
  - apply safe_ret. exact I.
  - apply (safe_bind any); [apply H; lia |]. intros t _. apply IH. intros j u Hj. apply H. lia.
Qed.

Lemma b2z_01 (t : bool) : 0 <= b2z t <= 1.
Proof. destruct t; cbn [b2z]; lia. Qed.

Lemma sub64_mod (w : Z) (Hw : 2 <= w) (ah al bh bl : Z) : word w ah -> word w al -> word w bh -> word w bl ->
  let p := sub64 w ah al bh bl in pair w p /\ val w p = (val w (ah, al) - val w (bh, bl)) mod 2 ^ (2 * w).
Proof.
  intros H1 H2 H3 H4 p. pose proof (B_pos w ltac:(lia)) as BP. unfold p, sub64. split.
  - split; apply Z.mod_pos_bound; exact BP.
  - unfold val. cbn [fst snd]. rewrite (BB w ltac:(lia)). unfold word in *.
    assert (C : (al - bl) mod (2 ^ w) = al - bl + b2z (al <? bl) * (2 ^ w)).
    { destruct (Z.ltb_spec al bl) as [D | D]; cbn [b2z].
      - replace (al - bl) with (al - bl + (2 ^ w) + (-1) * (2 ^ w)) at 1 by ring. rewrite Z.mod_add by lia.
        rewrite Z.mod_small by lia. ring.
      - rewrite Z.mod_small by lia. ring. }
    pose proof (Z.mod_pos_bound (al - bl) (2 ^ w) BP) as R. set (l := (al - bl) mod (2 ^ w)) in *. set (k := b2z (al <?
      bl)) in *.
    pose proof (Z.div_mod (ah - bh - k) (2 ^ w) ltac:(lia)) as D. pose proof (Z.mod_pos_bound (ah - bh - k) (2 ^ w) BP)
      as R2.
    set (q := (ah - bh - k) / (2 ^ w)) in *. set (r := (ah - bh - k) mod (2 ^ w)) in *. clearbody l k q r.
    apply (Z.mod_unique _ _ q); [left; apply digits; assumption |].
    replace al with (l + bl - k * (2 ^ w)) by lia. replace ah with ((2 ^ w) * q + r + bh + k) by lia. ring.
Qed.

(* the top bit of a difference tells which number is larger, when both leave it free *)
Lemma sub_top (w : Z) (Hw : 2 <= w) (ah al bh bl : Z) : word w ah -> word w al -> word w bh -> word w bl ->
  val w (ah, al) < 2 ^ (2 * w - 1) -> val w (bh, bl) < 2 ^ (2 * w - 1) ->
  exists th tl, sub64 w ah al bh bl = (th, tl) /\ pair w (th, tl)
    /\ (th <? 2 ^ (w - 1)) = (val w (bh, bl) <=? val w (ah, al))
    /\ (val w (bh, bl) <= val w (ah, al) -> val w (th, tl) = val w (ah, al) - val w (bh, bl)).
Proof.
  intros H1 H2 H3 H4 A C. destruct (sub64_mod w Hw ah al bh bl H1 H2 H3 H4) as [P V]. cbv zeta in P, V.
  destruct (sub64 w ah al bh bl) as [th tl]. exists th, tl. split; [reflexivity |]. split; [exact P |].
  pose proof (pair_val w ltac:(lia) (ah, al) (conj H1 H2)) as Ra. pose proof (pair_val w ltac:(lia) (bh, bl) (conj H3
    H4)) as Rb.
  pose proof (top_half w ltac:(lia) (th, tl) 1 ltac:(lia) P) as T. cbn [fst] in T.
  assert (D : 2 ^ (2 * w) = 2 * 2 ^ (2 * w - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  set (a := val w (ah, al)) in *. set (b := val w (bh, bl)) in *. set (v := val w (th, tl)) in *.
  destruct (Z.leb_spec b a) as [K | K].
  - rewrite Z.mod_small in V by lia. split; [| intros _; exact V]. apply Z.ltb_lt. apply Z.nle_gt. intro N. apply T in
      N. lia.
  - assert (V2 : v = a - b + 2 ^ (2 * w)).
    { rewrite V. symmetry. apply (Z.mod_unique _ _ (-1)); [left; lia | ring]. }
    split; [| lia]. apply Z.ltb_ge. apply T. lia.
Qed.

Lemma twice_val (w : Z) (Hw : 2 <= w) (l1 l2 h l : Z) : word w h -> word w l -> val w (h, l) < 2 ^ (2 * w - 1) ->
  exists h' l', fst (twice w l1 l2 h l) = (h', l') /\ pair w (h', l') /\ val w (h', l') = 2 * val w (h, l).
Proof.
  intros H1 H2 K. destruct (left_mid w ltac:(lia) h l 1 H1 H2 ltac:(lia)) as [P V].
  assert (E : fst (twice w l1 l2 h l) = (Z.lor (Z.shiftl h 1 mod (2 ^ w)) (Z.shiftr l (w - 1)), Z.shiftl l 1 mod (2 ^
    w))).
  { unfold twice. run. reflexivity. }
  eexists. eexists. split; [exact E |]. split; [exact P |]. rewrite V.
  pose proof (pair_val w ltac:(lia) (h, l) (conj H1 H2)) as R. change (2 ^ 1) with 2.
  assert (D : 2 ^ (2 * w) = 2 * 2 ^ (2 * w - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  rewrite Z.mod_small by lia. ring.
Qed.

(* one bit is set in a pair that has only zeros from this place down *)
Lemma bit_high (w : Z) (Hw : 2 <= w) (h l c p : Z) : word w h -> word w l -> w <= p < 2 * w -> val w (h, l) = c * 2 ^ (p
  + 1) ->
  word w (Z.lor h (2 ^ (p - w))) /\ val w (Z.lor h (2 ^ (p - w)), l) = val w (h, l) + 2 ^ p.
Proof.
  intros Hh Hl Hp V. pose proof (B_pos w ltac:(lia)) as BP. pose proof (pow_pos (p - w) ltac:(lia)) as PK.
  assert (E1 : 2 ^ (p - w + 1) = 2 * 2 ^ (p - w)) by (rewrite Z.pow_add_r by lia; ring).
  assert (E2 : 2 ^ (p + 1) = 2 ^ (p - w + 1) * (2 ^ w)) by (rewrite <- Z.pow_add_r by lia; f_equal; lia).
  assert (E3 : 2 ^ p = 2 ^ (p - w) * (2 ^ w)) by (rewrite <- Z.pow_add_r by lia; f_equal; lia).
  assert (E4 : (2 ^ w) = 2 ^ (w - (p - w + 1)) * 2 ^ (p - w + 1)) by (apply pow_split; lia).
  unfold val in *. cbn [fst snd] in *. unfold word in *. rewrite E2 in V.
  assert (HE : h = c * 2 ^ (p - w + 1)).
  { assert (T : l = (c * 2 ^ (p - w + 1) - h) * (2 ^ w)) by lia. set (z := c * 2 ^ (p - w + 1) - h) in *.
    assert (z = 0) by (destruct (Z.lt_trichotomy z 0) as [K | [K | K]]; [| exact K |]; exfalso; clear - K T Hl BP; nia).
      lia. }
  assert (OR : Z.lor h (2 ^ (p - w)) = h + 2 ^ (p - w)) by (rewrite HE; apply lor_disj; lia).
  rewrite OR, E3. split; [| ring]. split; [lia |].
  assert (T : c < 2 ^ (w - (p - w + 1))).
  { apply Z.mul_lt_mono_pos_r with (2 ^ (p - w + 1)); [lia |]. rewrite <- HE, <- E4. lia. }
  assert (T2 : (c + 1) * 2 ^ (p - w + 1) <= (2 ^ w)) by (rewrite E4 at 1; apply Z.mul_le_mono_nonneg_r; lia). lia.
Qed.

Lemma bit_low (w : Z) (Hw : 2 <= w) (h l c p : Z) : word w h -> word w l -> 0 <= p < w -> val w (h, l) = c * 2 ^ (p + 1)
  ->
  word w (Z.lor l (2 ^ p)) /\ val w (h, Z.lor l (2 ^ p)) = val w (h, l) + 2 ^ p.
Proof.
  intros Hh Hl Hp V. pose proof (pow_pos p ltac:(lia)) as PK.
  assert (E1 : 2 ^ (p + 1) = 2 * 2 ^ p) by (rewrite Z.pow_add_r by lia; ring).
  assert (E4 : (2 ^ w) = 2 ^ (w - (p + 1)) * 2 ^ (p + 1)) by (apply pow_split; lia).
  unfold val in *. cbn [fst snd] in *. unfold word in *.
  set (d := c - h * 2 ^ (w - (p + 1))).
  assert (HE : l = d * 2 ^ (p + 1)) by (unfold d; rewrite Z.mul_sub_distr_r, <- Z.mul_assoc, <- E4; lia).
  assert (OR : Z.lor l (2 ^ p) = l + 2 ^ p) by (rewrite HE; apply lor_disj; lia).
  rewrite OR. split; [| ring]. split; [lia |].
  assert (T : d < 2 ^ (w - (p + 1))).
  { apply Z.mul_lt_mono_pos_r with (2 ^ (p + 1)); [lia |]. rewrite <- HE, <- E4. lia. }
  assert (T2 : (d + 1) * 2 ^ (p + 1) <= (2 ^ w)) by (rewrite E4 at 1; apply Z.mul_le_mono_nonneg_r; lia). lia.
Qed.

Lemma set_bit_val (w : Z) (Hw : 2 <= w) (line h l c p : Z) : word w h -> word w l -> 0 <= p < 2 * w -> val w (h, l) = c
  * 2 ^ (p + 1) ->
  exists h' l', fst (set_bit w line h l p) = (h', l') /\ pair w (h', l') /\ val w (h', l') = val w (h, l) + 2 ^ p.
Proof.
  intros Hh Hl Hp V. unfold set_bit. destruct (Z.leb_spec w p) as [K | K]; run; rewrite (one_shl w) by lia.
  - destruct (bit_high w Hw h l c p Hh Hl ltac:(lia) V) as [P1 P2]. eexists. eexists. split; [reflexivity |].
    split; [split; assumption | exact P2].
  - destruct (bit_low w Hw h l c p Hh Hl ltac:(lia) V) as [P1 P2]. eexists. eexists. split; [reflexivity |].
    split; [split; assumption | exact P2].
Qed.

Lemma shr_pow (k i : Z) : 0 <= i <= k -> Z.shiftr (2 ^ k) i = 2 ^ (k - i).
Proof.
  intro H. rewrite Z.shiftr_div_pow2 by lia. rewrite (pow_split i k) by lia. apply Z.div_mul.
  pose proof (pow_pos i ltac:(lia)). lia.
Qed.
