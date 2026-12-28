(* SFA_Pairs.v: what the steps of SFW_Model.v on pairs of words do to the number that the pair holds. Ruling ZS-7 (a) of
   2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). SFW_Model.v is imported unchanged. These are
   proofs about the model and not about the C text. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model.
Open Scope Z_scope.

(* ---- the value of a run, without what it writes down ---- *)

Lemma fst_bind {A B} (m : M A) (f : A -> M B) : fst (bind m f) = fst (f (fst m)).
Proof. unfold bind. destruct m as [x l]. cbn [fst]. destruct (f x) as [y k]. reflexivity. Qed.
Lemma fst_ret {A} (x : A) : fst (ret x) = x. Proof. reflexivity. Qed.
Lemma fst_ex (line v : Z) : fst (ex line v) = v. Proof. reflexivity. Qed.
Lemma fst_shl (w line v n : Z) : fst (shl w line v n) = Z.shiftl v n mod 2 ^ w. Proof. reflexivity. Qed.
Lemma fst_shr (line v n : Z) : fst (shr line v n) = Z.shiftr v n. Proof. reflexivity. Qed.

Ltac run := repeat (first [rewrite fst_bind | rewrite fst_ex | rewrite fst_shl | rewrite fst_shr | rewrite fst_ret];
                    cbv beta iota).

(* the pair that the goal takes apart is known by E, up to the way its type is written *)
Ltac take E := lazymatch goal with |- context [let (_, _) := ?t in _] =>
  lazymatch type of E with _ = ?v => replace t with v by (symmetry; exact E) end end; cbv beta iota.

(* ---- powers of two, and "or" of numbers that do not meet ---- *)

Lemma pow_pos (n : Z) : 0 <= n -> 0 < 2 ^ n.
Proof. intro H. apply Z.pow_pos_nonneg; lia. Qed.

Lemma pow_split (a b : Z) : 0 <= a <= b -> 2 ^ b = 2 ^ (b - a) * 2 ^ a.
Proof. intro H. rewrite <- Z.pow_add_r by lia. f_equal. lia. Qed.

Lemma lor_disj (a b k : Z) : 0 <= k -> 0 <= b < 2 ^ k -> Z.lor (a * 2 ^ k) b = a * 2 ^ k + b.
Proof.
  intros Hk Hb.
  assert (L : Z.land (a * 2 ^ k) b = 0).
  { apply Z.bits_inj'. intros n Hn. rewrite Z.land_spec, Z.bits_0.
    destruct (Z_lt_le_dec n k) as [C | C].
    - rewrite Z.mul_pow2_bits_low by lia. reflexivity.
    - rewrite <- (Z.mod_small b (2 ^ k)) by exact Hb. rewrite Z.mod_pow2_bits_high by lia. apply andb_false_r. }
  rewrite <- Z.lxor_lor by exact L. rewrite <- Z.add_nocarry_lxor by exact L. reflexivity.
Qed.

Lemma lor_1 (x : Z) : Z.lor x 1 = 2 * (x / 2) + 1.
Proof.
  pose proof (Z.div_mod x 2 ltac:(lia)) as D. pose proof (Z.mod_pos_bound x 2 ltac:(lia)) as R.
  assert (E : x = Z.lor (x / 2 * 2 ^ 1) (x mod 2)) by (rewrite lor_disj; change (2 ^ 1) with 2; lia).
  rewrite E at 1. rewrite <- Z.lor_assoc.
  assert (F : Z.lor (x mod 2) 1 = 1).
  { assert (C : x mod 2 = 0 \/ x mod 2 = 1) by lia. destruct C as [-> | ->]; reflexivity. }
  rewrite F, lor_disj; change (2 ^ 1) with 2; lia.
Qed.

(* a digit a of m above a digit b of n is a number below m * n *)
Lemma digits (a b m n : Z) : 0 <= a < m -> 0 <= b < n -> 0 <= a * n + b < m * n.
Proof. intros Ha Hb. split; [nia |]. apply Z.lt_le_trans with (a * n + n); [lia | nia]. Qed.
Lemma digit_0 (a m n : Z) : 0 <= a < m -> 0 < n -> 0 <= a * n < m * n.
Proof. intros Ha Hn. pose proof (digits a 0 m n Ha ltac:(lia)). lia. Qed.

(* a remainder of a remainder, when one divisor divides the other *)
Lemma mod_part (a b c : Z) : 0 < b -> 0 < c -> (a mod (c * b)) mod b = a mod b.
Proof.
  intros Hb Hc. rewrite (Z.mul_comm c b), Z.rem_mul_r by lia.
  rewrite (Z.mul_comm b), Z.mod_add, Z.mod_mod by lia. reflexivity.
Qed.

(* x with its lowest bit set if t is true *)
Definition mark (x : Z) (t : bool) : Z := Z.lor x (b2z t).

Lemma mark_eq (x : Z) (t : bool) : mark x t = if t then 2 * (x / 2) + 1 else x.
Proof. unfold mark. destruct t; cbn [b2z]; [apply lor_1 | apply Z.lor_0_r]. Qed.

Lemma mark_range (x m : Z) (t : bool) : 0 <= x < 2 * m -> 0 <= mark x t < 2 * m.
Proof.
  intro H. rewrite mark_eq. destruct t; [|exact H].
  pose proof (Z.div_mod x 2 ltac:(lia)). pose proof (Z.mod_pos_bound x 2 ltac:(lia)). lia.
Qed.

Lemma mark_low (h l m : Z) (t : bool) : h * (2 * m) + mark l t = mark (h * (2 * m) + l) t.
Proof.
  rewrite !mark_eq. destruct t; [|reflexivity].
  replace (h * (2 * m) + l) with (l + (h * m) * 2) by ring. rewrite Z.div_add by lia. ring.
Qed.

Lemma lor_zero (a b : Z) : (Z.lor a b =? 0) = (a =? 0) && (b =? 0).
Proof.
  destruct (Z.eqb_spec (Z.lor a b) 0) as [E | E].
  - apply Z.lor_eq_0_iff in E. destruct E as [-> ->]. reflexivity.
  - symmetry. apply andb_false_iff. destruct (Z.eqb_spec a 0) as [->|]; [|left; reflexivity].
    right. apply Z.eqb_neq. intro F. apply E. rewrite F. reflexivity.
Qed.

(* ---- pairs ---- *)

Definition word (w : Z) (x : Z) : Prop := 0 <= x < 2 ^ w.
Definition val (w : Z) (p : Z * Z) : Z := fst p * 2 ^ w + snd p.
Definition pair (w : Z) (p : Z * Z) : Prop := word w (fst p) /\ word w (snd p).

Lemma B_pos (w : Z) (Hw : 1 <= w) : 0 < (2 ^ w). Proof. apply pow_pos. lia. Qed.
Lemma B_half (w : Z) (Hw : 1 <= w) : (2 ^ w) = 2 * 2 ^ (w - 1).
Proof. rewrite (pow_split 1 w) by lia. change (2 ^ 1) with 2. ring. Qed.
Lemma BB (w : Z) (Hw : 1 <= w) : 2 ^ (2 * w) = (2 ^ w) * (2 ^ w).
Proof. rewrite <- Z.pow_add_r by lia. f_equal. lia. Qed.

Lemma pair_val (w : Z) (Hw : 1 <= w) (p : Z * Z) : pair w p -> 0 <= val w p < 2 ^ (2 * w).
Proof. intros [[A1 A2] [B1 B2]]. rewrite (BB w Hw). unfold val. pose proof (B_pos w Hw). nia. Qed.

Lemma val_high (w : Z) (Hw : 1 <= w) (p : Z * Z) : pair w p -> val w p / (2 ^ w) = fst p.
Proof.
  intros [_ H]. unfold val. rewrite Z.add_comm, Z.div_add by (pose proof (B_pos w Hw); lia).
  rewrite Z.div_small by exact H. reflexivity.
Qed.
Lemma val_low (w : Z) (Hw : 1 <= w) (p : Z * Z) : pair w p -> val w p mod (2 ^ w) = snd p.
Proof.
  intros [_ H]. unfold val. rewrite Z.add_comm, Z.mod_add by (pose proof (B_pos w Hw); lia). apply Z.mod_small. exact H.
Qed.

Lemma low_of (w : Z) (Hw : 1 <= w) (a b : Z) : word w a -> word w b -> val w (a, b) mod (2 ^ w) = b.
Proof. intros Ha Hb. rewrite (val_low w Hw) by (split; assumption). reflexivity. Qed.
Lemma high_of (w : Z) (Hw : 1 <= w) (a b : Z) : word w a -> word w b -> val w (a, b) / (2 ^ w) = a.
Proof. intros Ha Hb. rewrite (val_high w Hw) by (split; assumption). reflexivity. Qed.

Lemma val_zero (w : Z) (Hw : 1 <= w) (a b : Z) : word w a -> word w b -> (a =? 0) && (b =? 0) = (val w (a, b) =? 0).
Proof.
  intros [A _] [C _]. pose proof (B_pos w Hw) as BP. unfold val. cbn [fst snd].
  destruct (Z.eqb_spec a 0) as [K1 | K1]; [destruct (Z.eqb_spec b 0) as [K2 | K2] |]; cbn [andb].
  - rewrite K1, K2. reflexivity.
  - symmetry. apply Z.eqb_neq. rewrite K1. lia.
  - symmetry. apply Z.eqb_neq. pose proof (Z.mul_pos_pos a (2 ^ w) ltac:(lia) BP). lia.
Qed.

(* a word moved left by n places inside a word, and what it loses *)
Lemma left_in (w : Z) (x n : Z) : word w x -> 0 <= n <= w ->
  Z.shiftl x n mod (2 ^ w) = (x mod 2 ^ (w - n)) * 2 ^ n.
Proof.
  intros Hx Hn. rewrite Z.shiftl_mul_pow2 by lia. rewrite (pow_split n w) by lia.
  rewrite Z.mul_mod_distr_r; [reflexivity | |]; apply Z.pow_nonzero; lia.
Qed.

(* two words moved left together by n places, 0 < n < w *)
Lemma left_mid (w : Z) (Hw : 1 <= w) (hi lo n : Z) : word w hi -> word w lo -> 0 < n < w ->
  let p := (Z.lor (Z.shiftl hi n mod (2 ^ w)) (Z.shiftr lo (w - n)), Z.shiftl lo n mod (2 ^ w)) in
  (pair w) p /\ val w p = (val w (hi, lo) * 2 ^ n) mod 2 ^ (2 * w).
Proof.
  intros Hh Hl Hn p.
  set (P := 2 ^ (w - n)). set (Q := 2 ^ n).
  assert (HP : 0 < P) by (apply pow_pos; lia). assert (HQ : 0 < Q) by (apply pow_pos; lia).
  assert (E : (2 ^ w) = P * Q) by (apply pow_split; lia).
  pose proof (Z.div_mod hi P ltac:(lia)) as D1. pose proof (Z.mod_pos_bound hi P HP) as R1.
  pose proof (Z.div_mod lo P ltac:(lia)) as D2. pose proof (Z.mod_pos_bound lo P HP) as R2.
  assert (L1 : 0 <= lo / P < Q).
  { split; [apply Z.div_pos; unfold word in Hl; lia |]. apply Z.div_lt_upper_bound; [exact HP |].
    rewrite <- E. apply Hl. }
  assert (F : p = ((hi mod P) * Q + lo / P, (lo mod P) * Q)).
  { unfold p. rewrite !(left_in w) by (assumption || lia). fold P Q. rewrite Z.shiftr_div_pow2 by lia. fold P.
    unfold Q. rewrite lor_disj; [reflexivity | lia | exact L1]. }
  pose proof (digits (hi mod P) (lo / P) P Q R1 L1) as W1. pose proof (digit_0 (lo mod P) P Q R2 HQ) as W2.
  rewrite F. unfold pair, val, word. cbn [fst snd]. rewrite (BB w Hw), E. split; [split; assumption |].
  assert (V : (hi * (P * Q) + lo) * Q
            = (hi / P) * (P * Q * (P * Q)) + (((hi mod P) * Q + lo / P) * (P * Q) + lo mod P * Q)).
  { rewrite D1 at 1. rewrite D2 at 1. ring. }
  rewrite V, (Z.add_comm (hi / P * (P * Q * (P * Q)))), Z.mod_add by nia. symmetry. apply Z.mod_small.
  apply digits; assumption.
Qed.

(* two words moved right together by n places, 0 < n < w *)
Lemma right_mid (w : Z) (Hw : 1 <= w) (hi lo n : Z) : word w hi -> word w lo -> 0 < n < w ->
  let p := (Z.shiftr hi n, Z.lor (Z.shiftr lo n) (Z.shiftl hi (w - n) mod (2 ^ w))) in
  (pair w) p /\ val w p = val w (hi, lo) / 2 ^ n.
Proof.
  intros Hh Hl Hn p.
  set (P := 2 ^ (w - n)). set (Q := 2 ^ n).
  assert (HP : 0 < P) by (apply pow_pos; lia). assert (HQ : 0 < Q) by (apply pow_pos; lia).
  assert (E : (2 ^ w) = P * Q) by (apply pow_split; lia).
  pose proof (Z.div_mod hi Q ltac:(lia)) as D1. pose proof (Z.mod_pos_bound hi Q HQ) as R1.
  assert (L1 : 0 <= lo / Q < P).
  { split; [apply Z.div_pos; unfold word in Hl; lia |]. apply Z.div_lt_upper_bound; [exact HQ |].
    rewrite Z.mul_comm, <- E. apply Hl. }
  assert (L2 : 0 <= hi / Q < P).
  { split; [apply Z.div_pos; unfold word in Hh; lia |]. apply Z.div_lt_upper_bound; [exact HQ |].
    rewrite Z.mul_comm, <- E. apply Hh. }
  assert (F : p = (hi / Q, (hi mod Q) * P + lo / Q)).
  { unfold p. rewrite (left_in w) by (assumption || lia). rewrite !Z.shiftr_div_pow2 by lia.
    replace (w - (w - n)) with n by lia. fold P Q. rewrite Z.lor_comm.
    unfold P. rewrite lor_disj; [reflexivity | lia | exact L1]. }
  pose proof (digits (hi mod Q) (lo / Q) Q P R1 L1) as W1.
  rewrite F. unfold pair, val, word. cbn [fst snd].
  split; [rewrite E; split; [split; [apply L2 | nia] | rewrite (Z.mul_comm P Q); exact W1] |].
  rewrite E. replace (hi * (P * Q) + lo) with (lo + (hi * P) * Q) by ring. rewrite Z.div_add by lia.
  rewrite D1 at 3. ring.
Qed.

Lemma pow_past (w : Z) (Hw : 1 <= w) (n : Z) : 2 * w <= n -> 2 ^ n = 2 ^ (n - 2 * w) * 2 ^ (2 * w).
Proof. intro H. apply pow_split. lia. Qed.

Lemma shl64_val (w : Z) (Hw : 1 <= w) (hi lo n : Z) : word w hi -> word w lo -> 0 <= n ->
  pair w (fst (shl64 w hi lo n)) /\ val w (fst (shl64 w hi lo n)) = (val w (hi, lo) * 2 ^ n) mod 2 ^ (2 * w).
Proof.
  intros Hh Hl Hn. pose proof (B_pos w Hw) as BP. unfold shl64.
  destruct (n <? w) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A].
  - destruct (n =? 0) eqn:C; [apply Z.eqb_eq in C | apply Z.eqb_neq in C]; run.
    + subst n. split; [split; assumption |]. rewrite Z.pow_0_r, Z.mul_1_r. symmetry. apply Z.mod_small.
      apply (pair_val w Hw). split; assumption.
    + apply (left_mid w Hw); (assumption || lia).
  - destruct (n <? 2 * w) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C]; run.
    + split.
      * split; cbn [fst snd]; unfold word; [apply Z.mod_pos_bound; exact BP | lia].
      * unfold val. cbn [fst snd]. rewrite Z.shiftl_mul_pow2 by lia. rewrite (BB w Hw).
        rewrite (pow_split w n) by lia. set (T := 2 ^ (n - w)).
        replace ((hi * (2 ^ w) + lo) * (T * (2 ^ w))) with ((lo * T) * (2 ^ w) + (hi * T) * ((2 ^ w) * (2 ^ w))) by
          ring.
        rewrite Z.mod_add by nia. rewrite Z.mul_mod_distr_r by lia. ring.
    + split; [split; cbn [fst snd]; unfold word; lia |]. unfold val at 1. cbn [fst snd].
      rewrite (pow_past w Hw n) by lia. rewrite Z.mul_assoc, Z.mod_mul by (apply Z.pow_nonzero; lia). reflexivity.
Qed.

Lemma shr64_val (w : Z) (Hw : 1 <= w) (hi lo n : Z) : word w hi -> word w lo -> 0 <= n ->
  pair w (fst (shr64 w hi lo n)) /\ val w (fst (shr64 w hi lo n)) = val w (hi, lo) / 2 ^ n.
Proof.
  intros Hh Hl Hn. pose proof (B_pos w Hw) as BP. unfold shr64.
  destruct (n <? w) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A].
  - destruct (n =? 0) eqn:C; [apply Z.eqb_eq in C | apply Z.eqb_neq in C]; run.
    + subst n. split; [split; assumption |]. rewrite Z.pow_0_r, Z.div_1_r. reflexivity.
    + apply (right_mid w Hw); (assumption || lia).
  - assert (HV : 0 <= val w (hi, lo) < 2 ^ (2 * w)) by (apply (pair_val w Hw); split; assumption).
    destruct (n <? 2 * w) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C]; run.
    + assert (HT : 0 < 2 ^ (n - w)) by (apply pow_pos; lia).
      assert (Q : val w (hi, lo) / 2 ^ n = hi / 2 ^ (n - w)).
      { rewrite (pow_split w n), Z.mul_comm, <- Z.div_div by lia.
        rewrite (val_high w Hw) by (split; assumption). reflexivity. }
      rewrite Q, Z.shiftr_div_pow2 by lia. unfold word in Hh. split.
      * split; cbn [fst snd]; unfold word; [lia |]. split; [apply Z.div_pos; lia |].
        apply Z.div_lt_upper_bound; [exact HT | nia].
      * unfold val. cbn [fst snd]. ring.
    + split; [split; cbn [fst snd]; unfold word; lia |]. unfold val at 1. cbn [fst snd].
      symmetry. apply Z.div_small. split; [apply HV |]. apply Z.lt_le_trans with (2 ^ (2 * w)); [apply HV |].
      apply Z.pow_le_mono_r; lia.
Qed.

(* the shift that marks lost bits *)
Definition jam (x n : Z) : Z := mark (x / 2 ^ n) (negb (x mod 2 ^ n =? 0)).

Lemma jam_val (w : Z) (Hw : 1 <= w) (g : cfg) (hi lo n : Z) : no_case_w g = false -> word w hi -> word w lo -> 0 <= n ->
  pair w (fst (shr64_jam g w hi lo n)) /\ val w (fst (shr64_jam g w hi lo n)) = jam (val w (hi, lo)) n.
Proof.
  intros Hg Hh Hl Hn. pose proof (B_pos w Hw) as BP. pose proof (B_half w Hw) as BH. unfold shr64_jam, jam.
  assert (HV : 0 <= val w (hi, lo) < 2 ^ (2 * w)) by (apply (pair_val w Hw); split; assumption).
  destruct (n <? w) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A].
  - destruct (n =? 0) eqn:C; [apply Z.eqb_eq in C | apply Z.eqb_neq in C]; run.
    + subst n. rewrite Z.pow_0_r, Z.div_1_r, Z.mod_1_r. split; [split; assumption |].
      rewrite mark_eq. reflexivity.
    + destruct (right_mid w Hw hi lo n Hh Hl ltac:(lia)) as [[P1 P2] V]. cbn [fst snd] in P1, P2.
      fold (mark (Z.lor (Z.shiftr lo n) (Z.shiftl hi (w - n) mod (2 ^ w))) (negb (Z.shiftl lo (w - n) mod (2 ^ w) =?
        0))).
      set (l := Z.lor (Z.shiftr lo n) (Z.shiftl hi (w - n) mod (2 ^ w))) in *. set (h := Z.shiftr hi n) in *.
      assert (T : (Z.shiftl lo (w - n) mod (2 ^ w) =? 0) = (val w (hi, lo) mod 2 ^ n =? 0)).
      { rewrite (left_in w) by (assumption || lia). replace (w - (w - n)) with n by lia.
        assert (M1 : val w (hi, lo) mod 2 ^ n = lo mod 2 ^ n).
        { unfold val. cbn [fst snd]. rewrite (pow_split n w) by lia.
          replace (hi * (2 ^ (w - n) * 2 ^ n) + lo) with (lo + (hi * 2 ^ (w - n)) * 2 ^ n) by ring.
          apply Z.mod_add. apply Z.pow_nonzero; lia. }
        rewrite M1. pose proof (pow_pos (w - n) ltac:(lia)) as PP.
        destruct (Z.eqb_spec (lo mod 2 ^ n) 0) as [Z0 | Z0]; [rewrite Z0; reflexivity |].
        apply Z.eqb_neq. nia. }
      rewrite T. set (t := negb (val w (hi, lo) mod 2 ^ n =? 0)). split.
      * split; cbn [fst snd]; [exact P1 |]. unfold word in *. rewrite BH in P2 |- *. apply mark_range. exact P2.
      * rewrite <- V. unfold val. cbn [fst snd]. rewrite BH. apply mark_low.
  - destruct (n <? 2 * w) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C].
    + assert (HT : 0 < 2 ^ (n - w)) by (apply pow_pos; lia).
      assert (Q : val w (hi, lo) / 2 ^ n = hi / 2 ^ (n - w)).
      { rewrite (pow_split w n), Z.mul_comm, <- Z.div_div by lia.
        rewrite (val_high w Hw) by (split; assumption). reflexivity. }
      assert (R : (val w (hi, lo) mod 2 ^ n =? 0) = (hi mod 2 ^ (n - w) =? 0) && (lo =? 0)).
      { rewrite (pow_split w n) by lia. rewrite Z.mul_comm. rewrite Z.rem_mul_r by lia.
        rewrite (val_high w Hw), (val_low w Hw) by (split; assumption). cbn [fst snd].
        pose proof (Z.mod_pos_bound hi (2 ^ (n - w)) HT) as R1. unfold word in Hl.
        destruct (Z.eqb_spec (hi mod 2 ^ (n - w)) 0) as [Z1 | Z1]; destruct (Z.eqb_spec lo 0) as [Z2 | Z2]; cbn [andb].
        - rewrite Z1, Z2. apply Z.eqb_eq. ring.
        - rewrite Z1. apply Z.eqb_neq. lia.
        - apply Z.eqb_neq. nia.
        - apply Z.eqb_neq. nia. }
      assert (Hq : 0 <= hi / 2 ^ (n - w) < (2 ^ w)).
      { unfold word in Hh. split; [apply Z.div_pos; lia |]. apply Z.div_lt_upper_bound; [exact HT | nia]. }
      rewrite Q, R, Hg. cbn [negb]. rewrite andb_true_r.
      destruct (n =? w) eqn:D; [apply Z.eqb_eq in D | apply Z.eqb_neq in D]; run.
      * subst n. rewrite Z.sub_diag, Z.pow_0_r, Z.div_1_r, Z.mod_1_r. cbn [Z.eqb andb].
        fold (mark hi (negb (lo =? 0))). split.
        -- split; cbn [fst snd]; unfold word in *; [lia |]. rewrite BH in Hh |- *. apply mark_range. exact Hh.
        -- unfold val. cbn [fst snd]. ring.
      * rewrite lor_zero, (left_in w) by (assumption || lia). replace (w - (2 * w - n)) with (n - w) by lia.
        assert (S : (hi mod 2 ^ (n - w) * 2 ^ (2 * w - n) =? 0) = (hi mod 2 ^ (n - w) =? 0)).
        { pose proof (pow_pos (2 * w - n) ltac:(lia)) as PP. pose proof (Z.mod_pos_bound hi (2 ^ (n - w)) HT) as R1.
          destruct (Z.eqb_spec (hi mod 2 ^ (n - w)) 0) as [Z0 | Z0]; [rewrite Z0; reflexivity |].
          apply Z.eqb_neq. nia. }
        rewrite S, Z.shiftr_div_pow2 by lia.
        fold (mark (hi / 2 ^ (n - w)) (negb ((hi mod 2 ^ (n - w) =? 0) && (lo =? 0)))). split.
        -- split; cbn [fst snd]; unfold word; [lia |]. rewrite BH in Hq |- *. apply mark_range. exact Hq.
        -- unfold val. cbn [fst snd]. ring.
    + run. assert (P : 2 ^ (2 * w) <= 2 ^ n) by (apply Z.pow_le_mono_r; lia).
      rewrite Z.div_small, Z.mod_small by lia. rewrite lor_zero.
      assert (E : (val w (hi, lo) =? 0) = (hi =? 0) && (lo =? 0)).
      { unfold val. cbn [fst snd]. unfold word in *.
        destruct (Z.eqb_spec hi 0) as [Z1 | Z1]; destruct (Z.eqb_spec lo 0) as [Z2 | Z2]; cbn [andb].
        - rewrite Z1, Z2. reflexivity.
        - rewrite Z1. apply Z.eqb_neq. lia.
        - apply Z.eqb_neq. nia.
        - apply Z.eqb_neq. nia. }
      rewrite E. unfold mark. rewrite Z.lor_0_l. split.
      * split; cbn [fst snd]; unfold word; [lia |]. rewrite BH. pose proof (pow_pos (w - 1) ltac:(lia)).
        destruct (negb _); cbn [b2z]; lia.
      * unfold val. cbn [fst snd]. ring.
Qed.

Lemma add64_val (w : Z) (Hw : 1 <= w) (ah al bh bl : Z) : word w ah -> word w al -> word w bh -> word w bl ->
  val w (ah, al) + val w (bh, bl) < 2 ^ (2 * w) ->
  pair w (add64 w ah al bh bl) /\ val w (add64 w ah al bh bl) = val w (ah, al) + val w (bh, bl).
Proof.
  intros H1 H2 H3 H4 S. pose proof (B_pos w Hw) as BP. rewrite (BB w Hw) in S. unfold val, word in *. cbn [fst snd] in
    S.
  unfold add64. set (l := (al + bl) mod (2 ^ w)).
  assert (C : l = al + bl - b2z (l <? al) * (2 ^ w) /\ 0 <= l < (2 ^ w)).
  { unfold l. destruct (Z_lt_le_dec (al + bl) (2 ^ w)) as [D | D].
    - rewrite Z.mod_small by lia. rewrite (proj2 (Z.ltb_ge _ _)) by lia. cbn [b2z]. lia.
    - assert (E : (al + bl) mod (2 ^ w) = al + bl - (2 ^ w))
        by (replace (al + bl) with (al + bl - (2 ^ w) + 1 * (2 ^ w)) at 1 by ring; rewrite Z.mod_add by lia;
            apply Z.mod_small; lia).
      rewrite E. rewrite (proj2 (Z.ltb_lt _ _)) by lia. cbn [b2z]. lia. }
  destruct C as [C R]. set (k := b2z (l <? al)) in *.
  assert (K : 0 <= k <= 1) by (unfold k; destruct (l <? al); cbn [b2z]; lia).
  assert (H : 0 <= ah + bh + k < (2 ^ w)) by nia.
  rewrite (Z.mod_small (ah + bh + k)) by exact H. unfold pair, word. cbn [fst snd].
  split; [split; assumption |]. rewrite C. ring.
Qed.

Lemma sub64_val (w : Z) (Hw : 1 <= w) (ah al bh bl : Z) : word w ah -> word w al -> word w bh -> word w bl ->
  val w (bh, bl) <= val w (ah, al) ->
  pair w (sub64 w ah al bh bl) /\ val w (sub64 w ah al bh bl) = val w (ah, al) - val w (bh, bl).
Proof.
  intros H1 H2 H3 H4 S. pose proof (B_pos w Hw) as BP. unfold val, word in *. cbn [fst snd] in S. unfold sub64.
  assert (C : (al - bl) mod (2 ^ w) = al - bl + b2z (al <? bl) * (2 ^ w) /\ 0 <= (al - bl) mod (2 ^ w) < (2 ^ w)).
  { split; [|apply Z.mod_pos_bound; exact BP]. destruct (Z.ltb_spec al bl) as [D | D]; cbn [b2z].
    - replace (al - bl) with (al - bl + (2 ^ w) + (-1) * (2 ^ w)) at 1 by ring. rewrite Z.mod_add by lia.
      rewrite Z.mod_small by lia. ring.
    - rewrite Z.mod_small by lia. ring. }
  destruct C as [C R]. set (l := (al - bl) mod (2 ^ w)) in *. set (k := b2z (al <? bl)) in *.
  assert (K : 0 <= k <= 1) by (unfold k; destruct (al <? bl); cbn [b2z]; lia).
  assert (H : 0 <= ah - bh - k < (2 ^ w)) by nia.
  rewrite (Z.mod_small (ah - bh - k)) by exact H. unfold pair, word. cbn [fst snd].
  split; [split; assumption |]. rewrite C. ring.
Qed.

(* a number that ends in zeros, and its low word: one more can be added in the last bit *)
Lemma even_low (w : Z) (Hw : 1 <= w) (x k : Z) : 1 <= k -> ((x * 2 ^ k) mod (2 ^ w)) mod 2 = 0.
Proof.
  intro Hk. rewrite (pow_split 1 w) by lia. change (2 ^ 1) with 2.
  rewrite mod_part by (try apply pow_pos; lia).
  rewrite (pow_split 1 k) by lia. change (2 ^ 1) with 2. rewrite Z.mul_assoc. apply Z.mod_mul. lia.
Qed.

Lemma add_last (w : Z) (Hw : 1 <= w) (x i : Z) : word w x -> x mod 2 = 0 -> 0 <= i <= 1 -> Z.lor x i = x + i /\ word w
  (x + i).
Proof.
  intros Hx H Hi. pose proof (Z.div_mod x 2 ltac:(lia)) as D. rewrite H in D.
  assert (E : x = x / 2 * 2 ^ 1) by (change (2 ^ 1) with 2; lia). split.
  - rewrite E at 1. rewrite lor_disj by (change (2 ^ 1) with 2; lia). rewrite <- E. reflexivity.
  - unfold word in *. rewrite (B_half w Hw) in *. lia.
Qed.

(* ---- moving the highest bit to the top ---- *)

Lemma top_half (w : Z) (Hw : 1 <= w) (p : Z * Z) (k : Z) : 0 <= k <= w -> pair w p -> (2 ^ (w - k) <= fst p <-> 2 ^ (2 *
  w - k) <= val w p).
Proof.
  intros Hk [H1 H2]. unfold word in *. unfold val.
  assert (E : 2 ^ (2 * w - k) = 2 ^ (w - k) * (2 ^ w)) by (rewrite <- Z.pow_add_r by lia; f_equal; lia).
  rewrite E. pose proof (B_pos w Hw). split; nia.
Qed.

Lemma norm64_val (w : Z) (Hw : 1 <= w) (g : cfg) (hi lo : Z) : word w hi -> word w lo -> 0 < val w (hi, lo) ->
  (forall x, 0 < x < (2 ^ w) -> fst (clz g x) = w - 1 - Z.log2 x) ->
  exists h l n, fst (norm64 g w hi lo) = (h, l, n) /\ pair w (h, l) /\ 0 <= n
    /\ val w (h, l) = val w (hi, lo) * 2 ^ n /\ 2 ^ (2 * w - 1) <= val w (h, l).
Proof.
  intros Hh Hl Hv Hc. pose proof (B_pos w Hw) as BP. unfold norm64. run.
  assert (S : exists h l n, fst (if hi =? 0 then let! n := ex 187 w in ret (lo, 0, n) else ret (hi, lo, 0)) = (h, l, n)
              /\ word w h /\ word w l /\ 0 < h /\ 0 <= n /\ val w (h, l) = val w (hi, lo) * 2 ^ n).
  { unfold val in *. cbn [fst snd] in *. unfold word in *.
    destruct (hi =? 0) eqn:E; [apply Z.eqb_eq in E | apply Z.eqb_neq in E]; run.
    - exists lo, 0, w. subst hi. repeat split; try lia; ring.
    - exists hi, lo, 0. rewrite Z.pow_0_r. repeat split; try lia; ring. }
  destruct S as (h & l & n & E & H1 & H2 & H3 & H4 & V). take E.
  rewrite fst_bind. rewrite Hc by (unfold word in H1; lia). cbv beta.
  set (c := w - 1 - Z.log2 h).
  pose proof (Z.log2_spec h H3) as [G1 G2]. pose proof (Z.log2_nonneg h) as G3.
  assert (G4 : Z.log2 h <= w - 1).
  { assert (Z.log2 h < w) by (apply Z.log2_lt_pow2; [exact H3 | apply H1]). lia. }
  assert (Hcr : 0 <= c <= w - 1) by (unfold c; lia).
  assert (K1 : 2 ^ (w - 1) <= h * 2 ^ c).
  { apply Z.le_trans with (2 ^ Z.log2 h * 2 ^ c).
    - rewrite <- Z.pow_add_r by lia. apply Z.eq_le_incl. f_equal. unfold c. lia.
    - apply Z.mul_le_mono_nonneg_r; [apply Z.lt_le_incl, pow_pos; lia | exact G1]. }
  assert (K2 : h * 2 ^ c + 2 ^ c <= (2 ^ w)).
  { apply Z.le_trans with (2 ^ Z.succ (Z.log2 h) * 2 ^ c).
    - pose proof (pow_pos c ltac:(lia)). nia.
    - rewrite <- Z.pow_add_r by lia. apply Z.eq_le_incl. f_equal. unfold c. lia. }
  assert (K3 : 0 <= val w (h, l) * 2 ^ c < 2 ^ (2 * w)).
  { rewrite (BB w Hw). unfold val. cbn [fst snd]. unfold word in H2. pose proof (pow_pos c ltac:(lia)). split; [nia |].
    apply Z.lt_le_trans with ((h * 2 ^ c + 2 ^ c) * (2 ^ w)); [nia | apply Z.mul_le_mono_nonneg_r; lia]. }
  assert (T : exists h' l', fst (if c =? 0 then ret (h, l) else
              let! a := shl w 190 h c in let! m := ex 190 (w - c) in let! b := shr 190 l m in
              let! l' := shl w 191 l c in ret (Z.lor a b, l')) = (h', l')
              /\ pair w (h', l') /\ val w (h', l') = val w (h, l) * 2 ^ c).
  { destruct (c =? 0) eqn:D; [apply Z.eqb_eq in D | apply Z.eqb_neq in D]; run.
    - exists h, l. rewrite D, Z.pow_0_r. repeat split; try apply H1; try apply H2. ring.
    - destruct (left_mid w Hw h l c H1 H2 ltac:(lia)) as [P W]. eexists. eexists. split; [reflexivity |].
      split; [exact P |]. rewrite W. apply Z.mod_small. exact K3. }
  destruct T as (h' & l' & F & P & W). rewrite fst_bind. take F. run.
  exists h', l', (n + c). split; [reflexivity |]. split; [exact P |]. split; [lia |]. split.
  - rewrite W, V, Z.pow_add_r by lia. ring.
  - rewrite W. unfold val. cbn [fst snd].
    assert (E2 : 2 ^ (2 * w - 1) = 2 ^ (w - 1) * (2 ^ w)) by (rewrite <- Z.pow_add_r by lia; f_equal; lia).
    rewrite E2. unfold word in H2. pose proof (pow_pos c ltac:(lia)).
    apply Z.le_trans with (h * 2 ^ c * (2 ^ w)); [apply Z.mul_le_mono_nonneg_r; lia | nia].
Qed.
