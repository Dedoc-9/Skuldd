(* SFS_Range.v: with 32-bit words no exponent or count expression of the six small steps leaves a word and no shift is
    out of
   range. The steps of SFP_Proof.v carry over. Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6),
     2026-12-23. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFP_Proof.
From MKF.sf64 Require Import SFS_Model SFS_Statement.
Open Scope Z_scope.

Lemma pow31 (n : Z) : 0 <= n <= 31 -> 0 < 2 ^ n <= 2147483648 /\ Z.shiftl 1 n mod 2 ^ 32 = 2 ^ n.
Proof.
  intro H. assert (K : 2 ^ n <= 2 ^ 31) by (apply Z.pow_le_mono_r; lia). change (2 ^ 31) with 2147483648 in K.
  assert (P : 0 < 2 ^ n) by (apply Z.pow_pos_nonneg; lia). split; [lia |].
  rewrite shl_exact; [lia | lia | lia |]. change (2 ^ 32) with 4294967296. lia.
Qed.

Local Ltac facts eb fb L := destruct (format_facts eb fb L) as (Feb & Ffb & Fsum & Fpow & Fh).
Local Ltac bit E := match type of E with ?x = Z.shiftl 1 ?n mod 2 ^ 32 =>
  let P := fresh "P" in let Q := fresh "Q" in destruct (pow31 n ltac:(lia)) as [P Q]; rewrite Q in E; subst x end.

Lemma flip_safe (eb fb : Z) (L : limits 32 eb fb) (hi lo : Z) : safe (flip 32 eb fb hi lo) any.
Proof.
  facts eb fb L. unfold flip. step. destruct (Z.leb_spec 32 (fb + eb)) as [C | C]; repeat step; exact I.
Qed.

Lemma mag_safe (eb fb : Z) (L : limits 32 eb fb) (hi lo : Z) : safe (mag_words 32 eb fb hi lo) any.
Proof.
  facts eb fb L. unfold mag_words. step. destruct (Z.leb_spec 32 (fb + eb)) as [C | C].
  - step. step. bit E. repeat step. exact I.
  - step. bit E. repeat step. exact I.
Qed.

Lemma sign_safe (eb fb : Z) (L : limits 32 eb fb) (hi lo : Z) : safe (sign_word 32 eb fb hi lo) any.
Proof. facts eb fb L. unfold sign_word. step. destruct (Z.leb_spec 32 (fb + eb)) as [C | C]; repeat step; exact I. Qed.

Lemma sub_safe (eb fb : Z) (L : limits 32 eb fb) (ah al bh bl : Z) : safe (sub_words g0 32 eb fb ah al bh bl) any.
Proof.
  unfold sub_words. apply (safe_bind any); [apply (flip_safe eb fb L) |]. intros [nh nl] _. apply add_words_safe. exact
    L.
Qed.

Lemma cmp_safe (eb fb : Z) (L : limits 32 eb fb) (ah al bh bl : Z) : safe (cmp3 32 eb fb ah al bh bl) any.
Proof.
  unfold cmp3. apply (safe_bind any); [apply (mag_safe eb fb L) |]. intros [mah mal] _.
  apply (safe_bind any); [apply (mag_safe eb fb L) |]. intros [mbh mbl] _.
  apply (safe_bind any); [apply (pack_inf_safe eb fb L) |]. intros [ph pl] _.
  destruct (_ || _); [apply safe_ret; exact I |]. destruct (negb _); [| apply safe_ret; exact I].
  apply (safe_bind any); [apply (sign_safe eb fb L) |]. intros sa _. apply (safe_bind any); [apply (sign_safe eb fb L)
    |]. intros sb _.
  destruct (negb (sa =? sb)); [apply safe_ret; exact I |]. destruct (under _ _ _ _); [apply safe_ret; exact I |].
  destruct (_ || _); apply safe_ret; exact I.
Qed.

Lemma conv_safe (eb fb : Z) (L : limits 32 eb fb) (eb2 fb2 : Z) (L2 : limits 32 eb2 fb2) (hi lo : Z) : safe (conv_words
  g0 32 eb fb eb2 fb2 hi lo) any.
Proof.
  unfold conv_words. apply (safe_bind good); [apply unpack_safe; exact L |]. intros u Hu. unfold good in Hu.
  destruct (u_k u); [apply pack_zero_safe | apply round_pack_safe; [| specialize (Hu eq_refl); lia] | apply
    pack_inf_safe | apply pack_qnan_safe]; exact L2.
Qed.

Lemma pat2_safe (m : M (Z * Z)) : safe m any -> safe (pat2 32 m) any.
Proof. intro H. unfold pat2. apply (safe_bind any); [exact H |]. intros [h l] _. apply safe_ret. exact I. Qed.

Lemma range_all (eb fb a b : Z) : limits 32 eb fb -> pattern eb fb a -> pattern eb fb b ->
  Forall in_range (snd (sub_run g0 32 eb fb a b)) /\ Forall in_range (snd (neg_run 32 eb fb a)) /\
  Forall in_range (snd (abs_run 32 eb fb a)) /\ Forall in_range (snd (cmp_run 32 eb fb a b)) /\
  (forall eb2 fb2 : Z, limits 32 eb2 fb2 ->
   Forall in_range (snd (widen_run g0 32 eb fb eb2 fb2 a)) /\ Forall in_range (snd (narrow_run g0 32 eb fb eb2 fb2 a))).
Proof.
  intros L _ _. split; [apply pat2_safe, sub_safe; exact L |]. split; [apply pat2_safe, flip_safe; exact L |].
  split; [apply pat2_safe, mag_safe; exact L |]. split; [apply cmp_safe; exact L |]. intros eb2 fb2 L2.
  split; [apply pat2_safe, conv_safe; assumption |]. unfold narrow_run.
  enough (H : safe (let! (_, l) := conv_words g0 32 eb fb eb2 fb2 (a / 2 ^ 32) (a mod 2 ^ 32) in ret l) any) by apply H.
  apply (safe_bind any); [apply conv_safe; assumption |]. intros [h l] _. apply safe_ret. exact I.
Qed.

Theorem SFS_RANGE_proved : SFS_RANGE.
Proof. exact range_all. Qed.
