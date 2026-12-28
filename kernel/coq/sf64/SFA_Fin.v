(* SFA_Fin.v: the parts of a pattern, the limits, and what SFW_Model.v writes for zero, infinity and NaN. No real number
   and no Flocq here. Ruling ZS-7 (a) of 2026-12-23. Scratch, private. Written by the lead
   (Claude Opus 5.6). SFW_Model.v and SFW_Statement.v are imported unchanged. About the model, not about the C text. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round.
Open Scope Z_scope.

(* the parts of a pattern: sign, exponent field, fraction; and its magnitude in units of the smallest number *)
Definition sgf (eb fb x : Z) : Z := x / 2 ^ (eb + fb).
Definition exf (eb fb x : Z) : Z := (x / 2 ^ fb) mod 2 ^ eb.
Definition frf (fb x : Z) : Z := x mod 2 ^ fb.
Definition mag (eb fb x : Z) : Z :=
  if exf eb fb x =? 0 then frf fb x else (2 ^ fb + frf fb x) * 2 ^ (exf eb fb x - 1).

(* a sign bit and a magnitude as one number, and the pattern of a sum *)
Definition signed (s m : Z) : Z := if s =? 0 then m else - m.
Definition inf_mag (eb fb : Z) : Z := (2 ^ eb - 1) * 2 ^ fb.
Definition sum_pat (eb fb t : Z) : Z :=
  if t =? 0 then 0
  else (if t <? 0 then 2 ^ (eb + fb) else 0) + Z.min (enc_mag fb (Z.abs t)) (inf_mag eb fb).

(* what the proofs need of a setting: the offset, no wrong version switched on, and a count that is right *)
Definition fair (w : Z) (g : cfg) : Prop :=
  xoff g = 16384 /\ tie_away g = false /\ sticky_off g = false /\ mark_off g = false /\ no_case_w g = false
  /\ forall x, 0 < x < 2 ^ w -> fst (clz g x) = w - 1 - Z.log2 x.

Lemma even_split (x : Z) : x mod 2 = 0 -> x = (x / 2) * 2 ^ 1.
Proof. intro H. pose proof (Z.div_mod x 2 ltac:(lia)). change (2 ^ 1) with 2. lia. Qed.

Lemma facts (w eb fb : Z) (L : limits w eb fb) : 3 <= eb <= 13 /\ eb + 1 <= w /\ 2 <= fb <= 2 * w - 6 /\ 1 + eb + fb <=
  2 * w
  /\ 2 ^ eb = 2 * (2 ^ (eb - 1)) /\ fb + 1 < (2 ^ (eb - 1)) <= 4096.
Proof.
  destruct (L) as (F & E & W & T & Q).
  assert (E3 : 3 <= eb).
  { destruct (Z_lt_le_dec eb 3) as [S | S]; [exfalso | exact S].
    assert (K : 2 ^ (eb - 1) <= 2 ^ 1) by (apply Z.pow_le_mono_r; lia). change (2 ^ 1) with 2 in K. lia. }
  assert (K : 2 ^ (eb - 1) <= 2 ^ 12) by (apply Z.pow_le_mono_r; lia). change (2 ^ 12) with 4096 in K.
  assert (D : 2 ^ eb = 2 * 2 ^ (eb - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  repeat split; try exact D; lia.
Qed.
Local Ltac fmt w eb fb L := destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).

(* the lowest exponent of a normal number inside the text, and the common scale: a magnitude m is the number V 2^xe with
   V 2^xe = m 2^SC *)
Definition LOW (eb : Z) : Z := 16386 - 2 ^ (eb - 1).
Definition SC (w eb fb : Z) : Z := LOW eb + (2 * w - 1 - fb).
Lemma LOW_big (w eb fb : Z) (L : limits w eb fb) : 12290 <= LOW eb. Proof. fmt w eb fb L. unfold LOW. lia. Qed.

Lemma one_shl (w : Z) (n : Z) : 0 <= n < w -> Z.shiftl 1 n mod (2 ^ w) = 2 ^ n.
Proof.
  intro H. rewrite Z.shiftl_mul_pow2, Z.mul_1_l by lia. apply Z.mod_small. split; [apply Z.lt_le_incl, pow_pos; lia |].
  apply Z.pow_lt_mono_r; lia.
Qed.

Lemma word_0 (w eb fb : Z) (L : limits w eb fb) : word w 0. Proof. fmt w eb fb L. unfold word. pose proof (pow_pos w
  ltac:(lia)). lia. Qed.

Lemma eb_word (w eb fb : Z) (L : limits w eb fb) : 2 ^ (eb + 1) <= (2 ^ w). Proof. fmt w eb fb L. apply Z.pow_le_mono_r;
  lia. Qed.

(* ---- packing ---- *)

Lemma put (w eb fb : Z) (L : limits w eb fb) (x n : Z) : word w x -> 0 <= n -> x * 2 ^ n < 2 ^ (2 * w) ->
  pair w (fst (shl64 w 0 x n)) /\ val w (fst (shl64 w 0 x n)) = x * 2 ^ n.
Proof.
  intros Hx Hn H. fmt w eb fb L. destruct (shl64_val w ltac:(lia) 0 x n (word_0 w eb fb L) Hx Hn) as [P V]. split;
    [exact P |].
  rewrite V. unfold val. cbn [fst snd]. rewrite Z.mul_0_l, Z.add_0_l. apply Z.mod_small. split; [|exact H].
  apply Z.mul_nonneg_nonneg; [apply Hx | apply Z.lt_le_incl, pow_pos; lia].
Qed.

Lemma field_bound (w eb fb : Z) (L : limits w eb fb) (s e : Z) : 0 <= s <= 1 -> 0 <= e < 2 ^ eb -> (s * 2 ^ eb + e + 1)
  * 2 ^ fb <= 2 ^ (2 * w).
Proof.
  intros Hs He. fmt w eb fb L. apply Z.le_trans with (2 ^ (1 + eb) * 2 ^ fb).
  - apply Z.mul_le_mono_nonneg_r; [apply Z.lt_le_incl, pow_pos; lia |]. rewrite Z.pow_add_r by lia.
    change (2 ^ 1) with 2. nia.
  - rewrite <- Z.pow_add_r by lia. apply Z.pow_le_mono_r; lia.
Qed.

Lemma sign_word (w eb fb : Z) (L : limits w eb fb) (s : Z) : 0 <= s <= 1 -> Z.shiftl s eb mod (2 ^ w) = s * 2 ^ eb.
Proof.
  intro Hs. fmt w eb fb L. rewrite Z.shiftl_mul_pow2 by lia. apply Z.mod_small. pose proof (eb_word w eb fb L) as E.
  rewrite Z.pow_add_r in E by lia. change (2 ^ 1) with 2 in E. pose proof (pow_pos eb ltac:(lia)). nia.
Qed.

Lemma pack_zero_val (w eb fb : Z) (L : limits w eb fb) (s : Z) : 0 <= s <= 1 -> val w (fst (pack_zero w eb fb s)) = s *
  2 ^ (eb + fb).
Proof.
  intro Hs. fmt w eb fb L. unfold pack_zero. run. rewrite (Z.add_comm fb eb). apply (put w eb fb L); [| lia |].
  - unfold word. pose proof (eb_word w eb fb L). rewrite Z.pow_add_r in H by lia. change (2 ^ 1) with 2 in H.
    pose proof (pow_pos eb ltac:(lia)). lia.
  - pose proof (field_bound w eb fb L s 0 Hs ltac:(pose proof (pow_pos eb ltac:(lia)); lia)) as F.
    pose proof (pow_pos fb ltac:(lia)). rewrite Z.pow_add_r by lia. nia.
Qed.

Lemma pack_inf_val (w eb fb : Z) (L : limits w eb fb) (s : Z) : 0 <= s <= 1 ->
  val w (fst (pack_inf w eb fb s)) = s * 2 ^ (eb + fb) + inf_mag eb fb.
Proof.
  intro Hs. fmt w eb fb L. pose proof (pow_pos eb ltac:(lia)) as PE. unfold pack_inf. run.
  rewrite (sign_word w eb fb L) by exact Hs. rewrite (one_shl w) by lia. rewrite lor_disj by lia.
  destruct (put w eb fb L (s * 2 ^ eb + (2 ^ eb - 1)) fb) as [_ V].
  - unfold word. pose proof (eb_word w eb fb L) as E. rewrite Z.pow_add_r in E by lia. change (2 ^ 1) with 2 in E. nia.
  - lia.
  - pose proof (field_bound w eb fb L s (2 ^ eb - 1) Hs ltac:(lia)) as F. pose proof (pow_pos fb ltac:(lia)). nia.
  - rewrite V. unfold inf_mag. rewrite Z.pow_add_r by lia. ring.
Qed.

Lemma pack_qnan_val (w eb fb : Z) (L : limits w eb fb) : val w (fst (pack_qnan w eb fb)) = inf_mag eb fb + 2 ^ (fb - 1).
Proof.
  fmt w eb fb L. pose proof (pow_pos eb ltac:(lia)) as PE. pose proof (eb_word w eb fb L) as E.
  assert (D : 2 ^ (eb + 1) = 2 * 2 ^ eb) by (rewrite Z.pow_add_r by lia; ring).
  assert (F : 2 ^ fb = 2 * 2 ^ (fb - 1)) by (rewrite (pow_split 1 fb) by lia; ring).
  unfold pack_qnan. run. rewrite (one_shl w) by lia.
  rewrite (Z.shiftl_mul_pow2 _ 1) by lia. rewrite Z.mod_small by (change (2 ^ 1) with 2; lia).
  rewrite lor_disj by (change (2 ^ 1) with 2; lia). change (2 ^ 1) with 2.
  destruct (put w eb fb L ((2 ^ eb - 1) * 2 + 1) (fb - 1)) as [_ V].
  - unfold word. lia.
  - lia.
  - pose proof (field_bound w eb fb L 0 (2 ^ eb - 1) ltac:(lia) ltac:(lia)) as K. pose proof (pow_pos (fb - 1)
      ltac:(lia)). nia.
  - rewrite V. unfold inf_mag. rewrite F. ring.
Qed.
