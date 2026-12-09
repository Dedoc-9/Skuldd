(* CRQ_Round.v, for version 2 of the statements: lemma L1 of the proof plan for SINCOS32_CR. The kernel's
   round32 P Q (CRQ_Kernel.v) is a finite pattern with its sign bit clear, and its value is at least as near to
   P * 2^Q as any pattern's value. Two cases, as the kernel has them: the normal one (P of at least 25 bits, the
   result's exponent from -126 to 126) and the subnormal one (Q at most -150). Ties are not excluded here: this is
   the weak statement; strictness comes from CRQ_Format.clear_nearest.
   Ported from version 1's CRQ_Round.v (sha256 b632578e2d72c1a042bad30c62e6d2fff894cb308c48ea1a5c967666def8f98a)
   by gen/port.py. What changed: the import lines, and the outside reviewer's words for a finite pattern and
   for its value, which are the statement's finite_pattern32 and value32. Every other line is version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Format.
Local Open Scope Z_scope.
Local Open Scope R_scope.

(* ---- cut: division by a power of two, to the nearest whole number, halves upward ---- *)

Lemma pow2_double : forall sh : Z, (1 <= sh)%Z -> (2 ^ sh = 2 * 2 ^ (sh - 1))%Z.
Proof.
  intros sh H. replace (2 ^ sh)%Z with (2 ^ (1 + (sh - 1)))%Z by (f_equal; lia).
  rewrite Z.pow_add_r by lia. reflexivity.
Qed.

Lemma cut_bounds : forall P sh : Z, (0 <= P)%Z -> (1 <= sh)%Z ->
  (2 ^ sh * cut P sh - 2 ^ (sh - 1) <= P < 2 ^ sh * cut P sh + 2 ^ (sh - 1))%Z.
Proof.
  intros P sh HP Hsh. unfold cut. cbv zeta.
  rewrite Z.shiftr_div_pow2, Z.land_ones, Z.shiftl_mul_pow2 by lia.
  rewrite Z.mul_1_l, (pow2_double sh Hsh).
  assert (Hd : (0 < 2 ^ (sh - 1))%Z) by (apply Z.pow_pos_nonneg; lia).
  set (d := (2 ^ (sh - 1))%Z) in *.
  pose proof (Z.div_mod P (2 * d) ltac:(lia)) as Hdm.
  pose proof (Z.mod_pos_bound P (2 * d) ltac:(lia)) as Hmb.
  set (q := (P / (2 * d))%Z) in *. set (r := (P mod (2 * d))%Z) in *.
  rewrite Z.geb_leb. destruct (Z.leb_spec d r); cbv beta iota; nia.
Qed.

Lemma cut_real : forall P sh Q : Z, (0 <= P)%Z -> (1 <= sh)%Z ->
  Rabs (IZR P * b2 Q - IZR (cut P sh) * b2 (sh + Q)) <= b2 (sh - 1 + Q).
Proof.
  intros P sh Q HP Hsh.
  destruct (cut_bounds P sh HP Hsh) as [H1 H2].
  rewrite (bpow_plus radix2 sh Q), (bpow_plus radix2 (sh - 1) Q).
  rewrite <- (IZR_pow2 sh), <- (IZR_pow2 (sh - 1)) by lia.
  apply IZR_le in H1. apply IZR_lt in H2.
  rewrite minus_IZR, mult_IZR in H1. rewrite plus_IZR, mult_IZR in H2.
  assert (Hq : 0 <= b2 Q) by apply bpow_ge_0.
  replace (IZR P * b2 Q - IZR (cut P sh) * (IZR (2 ^ sh) * b2 Q))
    with ((IZR P - IZR (2 ^ sh) * IZR (cut P sh)) * b2 Q) by ring.
  apply Rabs_le. split.
  - replace (- (IZR (2 ^ (sh - 1)) * b2 Q)) with ((- IZR (2 ^ (sh - 1))) * b2 Q) by ring.
    apply Rmult_le_compat_r; lra.
  - apply Rmult_le_compat_r; lra.
Qed.

Lemma cut_normal : forall P sh : Z, (0 < P)%Z -> sh = (Z.log2 P - 23)%Z -> (1 <= sh)%Z ->
  (8388608 <= cut P sh <= 16777216)%Z.
Proof.
  intros P sh HP Esh Hsh.
  pose proof (cut_bounds P sh ltac:(lia) Hsh) as Hc.
  destruct (Z.log2_spec P HP) as [Hl1 Hl2].
  replace (Z.succ (Z.log2 P)) with (24 + sh)%Z in Hl2 by lia.
  replace (Z.log2 P) with (23 + sh)%Z in Hl1 by lia.
  rewrite Z.pow_add_r in Hl1, Hl2 by lia.
  change (2 ^ 23)%Z with 8388608%Z in Hl1. change (2 ^ 24)%Z with 16777216%Z in Hl2.
  rewrite (pow2_double sh Hsh) in Hc, Hl1, Hl2.
  assert (Hd : (0 < 2 ^ (sh - 1))%Z) by (apply Z.pow_pos_nonneg; lia).
  set (d := (2 ^ (sh - 1))%Z) in *. set (m := cut P sh) in *.
  split; nia.
Qed.

(* ---- round32, its two branches as equations ---- *)

Lemma round32_normal_eq : forall P Q : Z, (-126 <= Z.log2 P + Q)%Z ->
  round32 P Q =
    if (cut P (Z.log2 P - 23) =? 16777216)%Z
    then Z.shiftl (Z.log2 P + Q + 128) 23
    else (Z.shiftl (Z.log2 P + Q + 127) 23 + (cut P (Z.log2 P - 23) - 8388608))%Z.
Proof.
  intros P Q H. unfold round32. cbv zeta.
  replace (Z.log2 P + 1 - 1 + Q)%Z with (Z.log2 P + Q)%Z by lia.
  replace (Z.log2 P + 1 - 24)%Z with (Z.log2 P - 23)%Z by lia.
  rewrite Z.geb_leb. destruct (Z.leb_spec (-126) (Z.log2 P + Q)); [reflexivity | exfalso; lia].
Qed.

Lemma round32_sub_eq : forall P Q : Z, (Z.log2 P + Q < -126)%Z -> round32 P Q = cut P (-149 - Q).
Proof.
  intros P Q H. unfold round32. cbv zeta.
  replace (Z.log2 P + 1 - 1 + Q)%Z with (Z.log2 P + Q)%Z by lia.
  rewrite Z.geb_leb. destruct (Z.leb_spec (-126) (Z.log2 P + Q)); [exfalso; lia | reflexivity].
Qed.

Lemma shift_enc : forall E F : Z, (0 <= E)%Z -> (Z.shiftl E 23 + F)%Z = enc32 false E F.
Proof.
  intros E F HE. unfold enc32. rewrite Z.shiftl_mul_pow2 by lia.
  change (2 ^ 23)%Z with 8388608%Z. lia.
Qed.

Lemma shift_enc0 : forall E : Z, (0 <= E)%Z -> Z.shiftl E 23 = enc32 false E 0.
Proof. intros E HE. rewrite <- (shift_enc E 0 HE). lia. Qed.

(* a whole number from 0 to 2^23, read as a pattern, is that many steps of 2^-149 *)
Lemma small_word : forall m : Z, (0 <= m <= 8388608)%Z ->
  finite_pattern32 m /\ Z.testbit m 31 = false /\ value32 m = IZR m * b2 (-149).
Proof.
  intros m Hm. destruct (Z.eq_dec m 8388608) as [Heq|Hne].
  - subst m.
    destruct (enc32_normal false 1 0 ltac:(lia) ltac:(lia)) as (Hf & Hs & Hv).
    change (enc32 false 1 0) with 8388608%Z in Hf, Hs, Hv.
    split; [exact Hf|]. split; [exact Hs|]. rewrite Hv. cbv beta iota.
    change (0 + 8388608)%Z with 8388608%Z. change (1 - 150)%Z with (-149)%Z. ring.
  - destruct (enc32_sub false m ltac:(lia)) as (Hf & Hs & Hv).
    change (enc32 false 0 m) with m in Hf, Hs, Hv.
    split; [exact Hf|]. split; [exact Hs|]. rewrite Hv. cbv beta iota. ring.
Qed.

(* ---- round32, the normal branch ---- *)

Lemma round32_normal : forall P Q : Z,
  (0 < P)%Z -> (24 <= Z.log2 P)%Z -> (-126 <= Z.log2 P + Q <= 126)%Z ->
  exists N : Z, (8388608 <= N <= 16777216)%Z /\
    finite_pattern32 (round32 P Q) /\ Z.testbit (round32 P Q) 31 = false /\
    value32 (round32 P Q) = IZR N * b2 (Z.log2 P + Q - 23) /\
    Rabs (IZR P * b2 Q - IZR N * b2 (Z.log2 P + Q - 23)) <= b2 (Z.log2 P + Q - 24).
Proof.
  intros P Q HP HL He.
  set (sh := (Z.log2 P - 23)%Z).
  assert (Hsh : (1 <= sh)%Z) by (unfold sh; lia).
  pose proof (cut_normal P sh HP eq_refl Hsh) as Hm.
  pose proof (cut_real P sh Q ltac:(lia) Hsh) as Hr.
  replace (sh + Q)%Z with (Z.log2 P + Q - 23)%Z in Hr by (unfold sh; lia).
  replace (sh - 1 + Q)%Z with (Z.log2 P + Q - 24)%Z in Hr by (unfold sh; lia).
  exists (cut P sh). split; [exact Hm|].
  rewrite round32_normal_eq by lia. fold sh.
  set (e2 := (Z.log2 P + Q)%Z) in *.
  set (m := cut P sh) in *.
  destruct (Z.eqb_spec m 16777216) as [Hm24|Hm24]; cbv beta iota.
  - rewrite (shift_enc0 (e2 + 128)) by lia.
    destruct (enc32_normal false (e2 + 128) 0 ltac:(lia) ltac:(lia)) as (Hf & Hs & Hv).
    split; [exact Hf|]. split; [exact Hs|]. split; [|exact Hr].
    rewrite Hv, Hm24. cbv beta iota.
    change (0 + 8388608)%Z with 8388608%Z.
    replace (e2 + 128 - 150)%Z with (e2 - 22)%Z by lia.
    rewrite (b2_step (e2 - 22)). replace (e2 - 22 - 1)%Z with (e2 - 23)%Z by lia.
    lra.
  - rewrite (shift_enc (e2 + 127) (m - 8388608)) by lia.
    destruct (enc32_normal false (e2 + 127) (m - 8388608) ltac:(lia) ltac:(lia)) as (Hf & Hs & Hv).
    split; [exact Hf|]. split; [exact Hs|]. split; [|exact Hr].
    rewrite Hv. cbv beta iota.
    replace (m - 8388608 + 8388608)%Z with m by lia.
    replace (e2 + 127 - 150)%Z with (e2 - 23)%Z by lia. ring.
Qed.

(* ---- round32, the subnormal branch ---- *)

Lemma round32_sub : forall P Q : Z,
  (0 < P)%Z -> (Z.log2 P + Q < -126)%Z -> (Q <= -150)%Z ->
  exists N : Z, (0 <= N <= 8388608)%Z /\
    finite_pattern32 (round32 P Q) /\ Z.testbit (round32 P Q) 31 = false /\
    value32 (round32 P Q) = IZR N * b2 (-149) /\
    Rabs (IZR P * b2 Q - IZR N * b2 (-149)) <= b2 (-150).
Proof.
  intros P Q HP He HQ.
  set (sh := (-149 - Q)%Z).
  assert (Hsh : (1 <= sh)%Z) by (unfold sh; lia).
  pose proof (cut_bounds P sh ltac:(lia) Hsh) as Hc.
  pose proof (cut_real P sh Q ltac:(lia) Hsh) as Hr.
  replace (sh + Q)%Z with (-149)%Z in Hr by (unfold sh; lia).
  replace (sh - 1 + Q)%Z with (-150)%Z in Hr by (unfold sh; lia).
  assert (Hm : (0 <= cut P sh <= 8388608)%Z).
  { destruct (Z.log2_spec P HP) as [_ Hl2].
    assert (Hp : (2 ^ Z.succ (Z.log2 P) <= 2 ^ (23 + sh))%Z)
      by (apply Z.pow_le_mono_r; [lia | unfold sh; lia]).
    rewrite Z.pow_add_r in Hp by lia. change (2 ^ 23)%Z with 8388608%Z in Hp.
    rewrite (pow2_double sh Hsh) in Hc, Hp.
    assert (Hd : (0 < 2 ^ (sh - 1))%Z) by (apply Z.pow_pos_nonneg; lia).
    set (d := (2 ^ (sh - 1))%Z) in *. set (m := cut P sh) in *.
    split; nia. }
  exists (cut P sh). split; [exact Hm|].
  rewrite round32_sub_eq by lia. fold sh.
  destruct (small_word (cut P sh) Hm) as (Hf & Hs & Hv).
  split; [exact Hf|]. split; [exact Hs|]. split; [exact Hv | exact Hr].
Qed.

(* ---- nearest on a grid, then among all patterns ---- *)

Lemma int_nearest : forall (N z : Z) (b x : R), 0 < b -> Rabs (x - IZR N * b) <= b / 2 ->
  Rabs (IZR N * b - x) <= Rabs (IZR z * b - x).
Proof.
  intros N z b x Hb H.
  destruct (Z.eq_dec z N) as [Heq|Hne]; [subst z; apply Rle_refl|].
  assert (Hz : IZR z * b <= IZR N * b - b \/ IZR N * b + b <= IZR z * b).
  { destruct (Z_lt_le_dec z N) as [Hlt|Hge].
    - left. assert (H1 : IZR z <= IZR N - 1) by (rewrite <- minus_IZR; apply IZR_le; lia). nra.
    - right. assert (H1 : IZR N + 1 <= IZR z) by (rewrite <- plus_IZR; apply IZR_le; lia). nra. }
  revert H. unfold Rabs.
  destruct (Rcase_abs (x - IZR N * b)), (Rcase_abs (IZR N * b - x)), (Rcase_abs (IZR z * b - x));
    intros; lra.
Qed.

Lemma grid_nearest_weak : forall (N e : Z) (x : R) (q : Z),
  Rabs (x - IZR N * b2 e) <= b2 (e - 1) ->
  (b2 (e + 23) <= x /\ (8388608 <= N)%Z) \/ e = (-149)%Z ->
  Rabs (IZR N * b2 e - x) <= Rabs (value32 q - x).
Proof.
  intros N e x q Hx Hcase.
  assert (Hb : 0 < b2 e) by apply bpow_gt_0.
  assert (Hx' : Rabs (x - IZR N * b2 e) <= b2 e / 2).
  { apply Rle_trans with (b2 (e - 1)); [exact Hx|]. rewrite (b2_step e). lra. }
  assert (Hgrid : (exists z : Z, value32 q = IZR z * b2 e) ->
                  Rabs (IZR N * b2 e - x) <= Rabs (value32 q - x)).
  { intros [z Hz]. rewrite Hz. apply int_nearest; assumption. }
  destruct Hcase as [[Hx1 HN] | He].
  - destruct (Rlt_le_dec (value32 q) (b2 (e + 23))) as [Hlt|Hge].
    + rewrite bpow_plus in Hx1, Hlt. change (b2 23) with 8388608 in Hx1, Hlt.
      assert (Hint : Rabs (IZR N * b2 e - x) <= Rabs (IZR 8388608 * b2 e - x))
        by (apply int_nearest; assumption).
      revert Hint. unfold Rabs.
      destruct (Rcase_abs (IZR N * b2 e - x)), (Rcase_abs (8388608 * b2 e - x)),
        (Rcase_abs (value32 q - x)); intros; lra.
    + apply Hgrid. apply finite_grid.
      apply Rle_trans with (value32 q); [exact Hge | apply Rle_abs].
  - apply Hgrid. rewrite He. apply grid_of_expo. apply expo32_ge.
Qed.

(* ---- L1: round32 is a finite pattern, sign bit clear, at least as near to P * 2^Q as any pattern ---- *)

Theorem round32_nearest : forall P Q : Z,
  (0 < P)%Z ->
  ((24 <= Z.log2 P)%Z /\ (-126 <= Z.log2 P + Q <= 126)%Z) \/
  ((Z.log2 P + Q < -126)%Z /\ (Q <= -150)%Z) ->
  finite_pattern32 (round32 P Q) /\ Z.testbit (round32 P Q) 31 = false /\
  forall q : Z,
    Rabs (value32 (round32 P Q) - IZR P * b2 Q) <= Rabs (value32 q - IZR P * b2 Q).
Proof.
  intros P Q HP [[HL He] | [He HQ]].
  - destruct (round32_normal P Q HP HL He) as (N & HN & Hf & Hs & Hv & Hr).
    split; [exact Hf|]. split; [exact Hs|]. intro q. rewrite Hv.
    apply grid_nearest_weak.
    + replace (Z.log2 P + Q - 23 - 1)%Z with (Z.log2 P + Q - 24)%Z by lia. exact Hr.
    + left. split; [|lia].
      replace (Z.log2 P + Q - 23 + 23)%Z with (Z.log2 P + Q)%Z by lia.
      rewrite bpow_plus, <- (IZR_pow2 (Z.log2 P)) by (apply Z.log2_nonneg).
      apply Rmult_le_compat_r; [apply bpow_ge_0|].
      apply IZR_le. apply (proj1 (Z.log2_spec P HP)).
  - destruct (round32_sub P Q HP He HQ) as (N & HN & Hf & Hs & Hv & Hr).
    split; [exact Hf|]. split; [exact Hs|]. intro q. rewrite Hv.
    apply grid_nearest_weak.
    + change (-149 - 1)%Z with (-150)%Z. exact Hr.
    + right. reflexivity.
Qed.
