(* CRQF_NsinOk.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   THE FIRST TIER'S TWO CHECKS. crqf_nsin and crqf_ncos (CRQF_Fast_Statement.v) are the C text's forms of
   CRQ_NDefs.v's nsin and ncos. crqf_nsin_ok and crqf_ncos_ok: on a row of the plan (the facts of
   CRQF_Tables.row_prop), 0 < un <= 2^26 and 24 <= k <= 149, each passes every guard, and it says no, or says yes
   with the pattern of the candidate e_cand of the 48-bit evaluator, where nsin (ncos) is true. So a yes of the C
   check is a yes of the check whose soundness CRQ_Narrow.v proves (nsin_sound, ncos_sound). Integers and lists
   only; nothing assumed. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_FoldInt CRQ_NoWrap_Statement CRQ_NoWrap.
From MKF.sincos32c Require Import CRQL_Limb_Statement.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
From MKF.sincos32c_fast Require Import CRQ_NDefs.
From MKF.sincos32c_fast Require Import CRQF_Words CRQF_Tables CRQF_HornerOk CRQF_ChkOk.
Import ListNotations.
Local Open Scope Z_scope.

Local Notation T64 := 18446744073709551616.

Lemma crqf_pre_ok : forall j un k : Z, 0 <= j <= 100 -> 0 <= un < 2147483648 -> 0 <= k <= 1000 ->
  crqf_pre j un k = Some ((0 <=? k - 3 - j) && (un <=? Z.shiftl 1 (k - 3 - j))).
Proof.
  intros j un k Hj Hu Hk. unfold crqf_pre.
  rewrite (crqf_int_ok j) by lia. cbn [bind]. rewrite (crqf_int_ok (k - 3)) by lia. cbn [bind].
  rewrite (crqf_int_ok (k - 3 - j)) by lia. cbn [bind].
  destruct (Z.ltb_spec (k - 3 - j) 0) as [H0|H0].
  - destruct (Z.leb_spec 0 (k - 3 - j)); [lia|]. reflexivity.
  - destruct (Z.leb_spec 0 (k - 3 - j)) as [_|H1]; [|lia]. cbn [andb].
    destruct (Z.geb_spec (k - 3 - j) 31) as [H2|H2]; cbn [bind].
    + rewrite Z.shiftl_1_l. f_equal. symmetry. apply Z.leb_le.
      assert (H3 : 2 ^ 31 <= 2 ^ (k - 3 - j)) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 31) with 2147483648 in H3. lia.
    + assert (Hp : 0 < 2 ^ (k - 3 - j) <= 1073741824).
      { split; [apply pow2_pos; lia | change 1073741824 with (2 ^ 30); apply Z.pow_le_mono_r; lia]. }
      rewrite (shl_mul 32 1 (k - 3 - j)) by (try lia; change (Z.shiftl 1 32) with 4294967296; lia).
      cbn [bind]. rewrite Z.shiftl_1_l, Z.mul_1_l. reflexivity.
Qed.

Lemma w48_range : forall un k : Z, 0 <= un < 4294967296 -> 24 <= k -> 0 <= w48 un k < T64.
Proof.
  intros un k Hu Hk. unfold w48. rewrite Z.shiftr_div_pow2 by lia.
  pose proof (mul32_lt un un Hu Hu) as Hq. pose proof (pow2_pos (2 * k - 48) ltac:(lia)) as P.
  split; [apply Z.div_pos; lia|].
  apply Z.le_lt_trans with (un * un); [|lia].
  apply Z.div_le_upper_bound; [lia | nia].
Qed.

Lemma crqf_w48_ok : forall un k : Z, 0 <= un < 4294967296 -> 24 <= k <= 1000 -> crqf_w48 un k = Some (w48 un k).
Proof.
  intros un k Hu Hk. unfold crqf_w48.
  rewrite (crqf_int_ok (2 * k)) by lia. cbn [bind]. rewrite (crqf_int_ok (2 * k - 48)) by lia. cbn [bind].
  pose proof (mul32_lt un un Hu Hu) as Hq.
  rewrite (word64_some (un * un)) by lia. cbn [bind].
  unfold w48. rewrite Z.shiftr_div_pow2 by lia.
  destruct (Z.geb_spec (2 * k - 48) 64) as [H|H]; cbn [bind].
  - f_equal. symmetry. apply Z.div_small. split; [lia|].
    assert (H2 : 2 ^ 64 <= 2 ^ (2 * k - 48)) by (apply Z.pow_le_mono_r; lia).
    change (2 ^ 64) with T64 in H2. lia.
  - rewrite shr_div by lia. reflexivity.
Qed.

Lemma A48_word : forall c : Z, In c A48 -> 0 <= c < T64.
Proof. intros c H. apply tables_in_word. rewrite A48_plan. apply in_or_app. left. exact H. Qed.

Lemma B48_word : forall c : Z, In c B48 -> 0 <= c < T64.
Proof. intros c H. apply tables_in_word. rewrite B48_plan. apply in_or_app. right. exact H. Qed.

Theorem crqf_nsin_ok : forall n j bs un k : Z,
  1 <= n <= 7 -> 0 <= j <= 100 -> 0 <= bs < 2097152 -> bs = 525 + rem48 A48 (Z.to_nat n) j ->
  0 < un <= 67108864 -> 24 <= k <= 149 ->
  crqf_nsin n j bs un k = Some None \/
  (crqf_nsin n j bs un k =
     Some (Some (cpat (e_cand (un * hornerE 48 (firstn (Z.to_nat n) A48) (w48 un k)) (-48 - k)))) /\
   nsin (Z.to_nat n) j un k = true).
Proof.
  intros n j bs un k Hn Hj Hb Hbs Hu Hk.
  remember (Z.to_nat n) as N eqn:EN. try (rewrite <- EN in Hbs). try (rewrite <- EN in Hbc).
  assert (En : n = Z.of_nat N) by (subst N; rewrite Z2Nat.id by lia; reflexivity).
  assert (LA : length A48 = 14%nat) by reflexivity.
  unfold crqf_nsin.
  rewrite (crqf_pre_ok j un k) by lia. cbn [bind].
  destruct ((0 <=? k - 3 - j) && (un <=? Z.shiftl 1 (k - 3 - j))) eqn:Hp; cbn [negb];
    [|left; reflexivity].
  apply andb_true_iff in Hp. destruct Hp as [Hp1 Hp2].
  rewrite (crqf_w48_ok un k) by lia. cbn [bind].
  pose proof (w48_range un k ltac:(lia) ltac:(lia)) as Hw.
  rewrite A48_plan. rewrite En.
  destruct (crqf_horner_ok A48 N (w48 un k) ltac:(lia) ltac:(lia) ltac:(lia) A48_word Hw)
    as [Eh|(g & Eh & Eg & Hg)].
  - rewrite Eh. left. reflexivity.
  - rewrite Eh. cbn [bind].
    rewrite (crqf_mul_ok un g) by lia. cbn [bind].
    rewrite (crqf_int_ok (-48 - k)) by lia. cbn [bind].
    rewrite (word64_some (un * bs)) by nia. cbn [bind].
    rewrite (word64_some (2 * (un * bs))) by nia. cbn [bind].
    destruct (crqf_chk_ok (un * g) (-48 - k) (2 * (un * bs)) ltac:(nia) ltac:(nia) ltac:(lia)) as [Ec|[Ec Hk2]].
    + left. exact Ec.
    + right. rewrite Ec. split; [rewrite Eg; reflexivity|].
      unfold nsin.
      replace (0 <=? j) with true by (symmetry; apply Z.leb_le; lia).
      rewrite Hp1, Hp2. cbn [andb].
      rewrite <- Hbs. rewrite <- Eg. exact Hk2.
Qed.

Theorem crqf_ncos_ok : forall n j bc un k : Z,
  1 <= n <= 7 -> 0 <= j <= 100 -> 0 <= bc < 2097152 -> bc = 525 + rem48 B48 (Z.to_nat n) j ->
  0 < un <= 67108864 -> 24 <= k <= 149 ->
  crqf_ncos n j bc un k = Some None \/
  (crqf_ncos n j bc un k = Some (Some (cpat (e_cand (hornerE 48 (firstn (Z.to_nat n) B48) (w48 un k)) (-48)))) /\
   ncos (Z.to_nat n) j un k = true).
Proof.
  intros n j bc un k Hn Hj Hb Hbc Hu Hk.
  remember (Z.to_nat n) as N eqn:EN. try (rewrite <- EN in Hbs). try (rewrite <- EN in Hbc).
  assert (En : n = Z.of_nat N) by (subst N; rewrite Z2Nat.id by lia; reflexivity).
  assert (LB : length B48 = 15%nat) by reflexivity.
  unfold crqf_ncos.
  rewrite (crqf_pre_ok j un k) by lia. cbn [bind].
  destruct ((0 <=? k - 3 - j) && (un <=? Z.shiftl 1 (k - 3 - j))) eqn:Hp; cbn [negb];
    [|left; reflexivity].
  apply andb_true_iff in Hp. destruct Hp as [Hp1 Hp2].
  rewrite (crqf_w48_ok un k) by lia. cbn [bind].
  pose proof (w48_range un k ltac:(lia) ltac:(lia)) as Hw.
  rewrite B48_plan. rewrite En.
  destruct (crqf_horner_ok B48 N (w48 un k) ltac:(lia) ltac:(lia) ltac:(lia) B48_word Hw)
    as [Eh|(h & Eh & Eg & Hg)].
  - rewrite Eh. left. reflexivity.
  - rewrite Eh. cbn [bind].
    rewrite (word64_some (2 * bc)) by lia. cbn [bind].
    replace (0, h) with (h / T64, h mod T64)
      by (rewrite (Z.div_small h T64) by lia; rewrite (Z.mod_small h T64) by lia; reflexivity).
    destruct (crqf_chk_ok h (-48) (2 * bc) ltac:(lia) ltac:(lia) ltac:(lia)) as [Ec|[Ec Hk2]].
    + left. exact Ec.
    + right. rewrite Ec. split; [rewrite Eg; reflexivity|].
      unfold ncos.
      replace (0 <=? j) with true by (symmetry; apply Z.leb_le; lia).
      rewrite Hp1, Hp2. cbn [andb].
      rewrite <- Hbc. rewrite <- Eg. exact Hk2.
Qed.

Print Assumptions crqf_nsin_ok.
Print Assumptions crqf_ncos_ok.
