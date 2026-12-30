(* DOT32_Proof.v: the statement of record, DOT32. A whole number D of units of 2^-298, rounded once on whole numbers as
   DotEnd.v has it, is Flocq's rounding of the real number (rn_dot), and the pattern built from it is that number
   (tail_worth). With the columns of DotSum.v this gives DOT_RIGHT and DOT_BAD. About the model of the text and not
   about the C text. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.sf64 Require Import SFA_Pairs SFA_Round.
From MKF.sf64 Require SFA_Flocq.
From MKF.every32 Require Import EV_Model EVERY32_Statement DOT_Model DOT32_Statement Number Convert Dot16 DotTerm DotSum
  DotEnd.
Import ListNotations.
Open Scope R_scope.

(* ---- a pattern by its number without the sign ---- *)

Lemma at_plain (e : Z) : (0 <= e < PINF32)%Z -> fin32 e /\ real32 e = worth e /\ neg32 e = false.
Proof.
  intro H. unfold PINF32 in H. assert (W : word32 e) by (apply is_word; lia).
  destruct (kinds e W) as [_ R | R _ | R _ | _ F V S | a E A _ _ _]; unfold PINF32, NINF32 in *; try (exfalso; lia).
  split; [exact (conj W F) | split; assumption].
Qed.
Lemma at_minus (e : Z) : (0 <= e < PINF32)%Z ->
  fin32 (2147483648 + e) /\ real32 (2147483648 + e) = - worth e /\ neg32 (2147483648 + e) = true.
Proof.
  intro H. unfold PINF32 in H. assert (W : word32 (2147483648 + e)) by (apply is_word; lia).
  destruct (kinds _ W) as [_ R | R _ | R _ | R _ _ _ | a E _ F V S]; unfold PINF32, NINF32 in *; try (exfalso; lia).
  replace a with e in V by lia. split; [exact (conj W F) | split; assumption].
Qed.

(* ---- the one rounding ---- *)

Lemma rn_dot (D : Z) : (0 < D)%Z ->
  RN32 (IZR D * bpow radix2 (-298)) = IZR (ne D (low_of D)) * bpow radix2 (low_of D - 298).
Proof.
  intro P. pose proof (Z.log2_nonneg D) as N. assert (K : (149 <= low_of D)%Z) by (unfold low_of; lia).
  assert (MG : mag_val radix2 (IZR D) (Raux.mag radix2 (IZR D)) = (Z.log2 D + 1)%Z).
  { apply mag_unique_pos. destruct (Z.log2_spec D P) as [A C]. replace (Z.log2 D + 1 - 1)%Z with (Z.log2 D) by lia.
    rewrite <- !two_pow by lia. split; [apply IZR_le; exact A | apply IZR_lt; exact C]. }
  assert (CX : cexp radix2 fexp32 (IZR D * bpow radix2 (-298)) = (low_of D - 298)%Z).
  { unfold cexp. rewrite mag_mult_bpow by (apply eq_IZR_contrapositive; lia). rewrite MG.
    unfold fexp32, FLT_exp, low_of. lia. }
  unfold round, scaled_mantissa. rewrite CX. unfold F2R. cbn [Fnum Fexp]. do 2 f_equal.
  rewrite <- SFA_Flocq.nearest_ne by lia. f_equal. unfold Rdiv. rewrite two_pow, <- bpow_opp, Rmult_assoc, <- bpow_plus
    by lia.
  do 2 f_equal. lia.
Qed.

Lemma worth_inf : worth PINF32 = bpow radix2 128.
Proof.
  rewrite (worth_is PINF32 8388608 254 ltac:(discriminate) eq_refl). change 8388608 with (bpow radix2 23).
  rewrite <- bpow_plus. reflexivity.
Qed.
Lemma tail_worth (D : Z) : (0 < D)%Z -> (Z.log2 D < 426)%Z -> worth (tail_pat D) = RN32 (IZR D * bpow radix2 (-298)).
Proof.
  intros P L. rewrite (rn_dot D P). destruct (tail_range D P L) as (A & B & K). unfold tail_pat.
  destruct (Z.leb_spec 426 (Z.log2 D)) as [C | _]; [exfalso; lia |]. set (M := ne D (low_of D)) in *.
    set (k := low_of D) in *.
  clearbody M k. replace (k - 298)%Z with (k - 149 - 149)%Z by ring. apply worth_is; [lia |]. unfold size.
  assert (C : (M < 8388608 \/ 8388608 <= M < 16777216 \/ M = 16777216)%Z) by lia. destruct C as [C | [C | C]].
  - assert (E : k = 149%Z) by lia. subst k. change ((149 - 149) * 8388608 + M)%Z with M.
    rewrite Z.div_small, Z.mod_small by lia.
    change (2 ^ (149 - 149))%Z with 1%Z. cbn [Z.eqb]. ring.
  - replace ((k - 149) * 8388608 + M)%Z with ((k - 148) * 8388608 + (M - 8388608))%Z by ring.
    rewrite Z.div_add_l, (Z.div_small (M - 8388608)) by lia.
    rewrite (Z.add_comm _ (M - 8388608)), Z_mod_plus_full, Z.mod_small by lia.
    destruct (Z.eqb_spec (k - 148 + 0) 0) as [X | X]; [exfalso; lia |].
    replace (k - 148 + 0 - 1)%Z with (k - 149)%Z by ring. ring.
  - subst M. replace ((k - 149) * 8388608 + 16777216)%Z with ((k - 147) * 8388608 + 0)%Z by ring.
    rewrite Z.div_add_l, (Z.div_small 0) by lia. rewrite (Z.add_comm ((k - 147) * 8388608) 0), Z_mod_plus_full,
      Z.mod_small by lia.
    destruct (Z.eqb_spec (k - 147 + 0) 0) as [X | X]; [exfalso; lia |].
    replace (k - 147 + 0 - 1)%Z with (Z.succ (k - 149)) by ring. rewrite Z.pow_succ_r by lia. ring.
Qed.

Lemma ovf_below : OVF32 < bpow radix2 128.
Proof. unfold OVF32. pose proof (bpow_gt_0 radix2 103). lra. Qed.
Lemma ovf_pos : 0 < OVF32.
Proof. unfold OVF32. pose proof (bpow_lt radix2 103 128 eq_refl). lra. Qed.

(* the pattern is an infinity exactly from the threshold on, and else the rounded number *)
Lemma tail_two (D : Z) : (0 < D)%Z -> let m := IZR D * bpow radix2 (-298) in
  ((tail_pat D < PINF32)%Z /\ m < OVF32 /\ worth (tail_pat D) = RN32 m) \/ (tail_pat D = PINF32 /\ OVF32 <= m).
Proof.
  intros P m. pose proof (tail_small D P) as S. destruct (Z_lt_le_dec (Z.log2 D) 426) as [L | L].
  - pose proof (tail_worth D P L) as W. fold m in W. destruct (Z.eq_dec (tail_pat D) PINF32) as [E | E].
    + right. split; [exact E |]. rewrite E, worth_inf in W. destruct (Rlt_or_le m OVF32) as [C | C]; [| exact C].
      exfalso. pose proof (rn32_below m C) as Q. pose proof fmax_lt. lra.
    + left. unfold PINF32 in *. split; [lia | split; [| exact W]]. destruct (Rlt_or_le m OVF32) as [C | C]; [exact C |].
      exfalso. apply rn_le in C. rewrite ovf_up, <- W, <- worth_inf in C.
      pose proof (worth_lt (tail_pat D) PINF32 ltac:(unfold PINF32; lia)). lra.
  - right. unfold tail_pat. destruct (Z.leb_spec 426 (Z.log2 D)) as [_ | C]; [| exfalso; lia]. split; [reflexivity |].
    left. apply Rlt_le_trans with (1 := ovf_below). unfold m. destruct (Z.log2_spec D P) as [A _].
    assert (B : bpow radix2 426 <= IZR D).
    { rewrite <- two_pow by lia. apply IZR_le. apply Z.le_trans with (2 := A). apply Z.pow_le_mono_r; lia. }
    change 128%Z with (426 + -298)%Z. rewrite bpow_plus. apply Rmult_le_compat_r; [apply bpow_ge_0 | exact B].
Qed.

Lemma right_end (P N : Z) : let r := IZR (P - N) * bpow radix2 (-298) in
  right32 r (below_zero r)
    (if (P =? N)%Z then 0%Z else ((if P <? N then 2147483648 else 0) + tail_pat (Z.abs (P - N)))%Z).
Proof.
  intro r. pose proof (bpow_gt_0 radix2 (-298)) as B0. destruct (Z.eqb_spec P N) as [E | E].
  - assert (R : r = 0) by (unfold r; rewrite E, Z.sub_diag; ring). rewrite R. unfold below_zero.
    rewrite Rlt_bool_false by apply Rle_refl. destruct (at_plain 0 ltac:(unfold PINF32; lia)) as ([W F] & V & S).
    split; [exact W | rewrite Rabs_R0; split].
    + intros _. split; [exact F | split; [| intros _; exact S]]. rewrite V, worth_zero. symmetry.
      exact (rn_same 0 zero32).
    + intro C. exfalso. pose proof ovf_pos. lra.
  - set (D := Z.abs (P - N)). assert (PD : (0 < D)%Z) by (unfold D; lia). set (m := IZR D * bpow radix2 (-298)).
    assert (M0 : 0 < m) by (apply Rmult_lt_0_compat; [apply IZR_lt; exact PD | exact B0]).
    pose proof (tail_small D PD) as T0. destruct (tail_two D PD) as [(T & Lm & Wm) | (T & Lm)]; fold m in Lm;
      try fold m in Wm.
    + destruct (Z.ltb_spec P N) as [L | L].
      * assert (R : r = - m) by (unfold r, m, D; rewrite Z.abs_neq, opp_IZR by lia; ring).
        assert (BZ : below_zero r = true) by (apply Rlt_bool_true; rewrite R; lra). rewrite BZ, R.
        destruct (at_minus (tail_pat D) ltac:(lia)) as ([W F] & V & S).
        split; [exact W | rewrite Rabs_Ropp, Rabs_pos_eq by lra; split; [intros _ | intro C; exfalso; lra]].
        split; [exact F | split; [| intros _; exact S]]. rewrite V, Wm. symmetry. apply round_NE_opp.
      * assert (R : r = m) by (unfold r, m, D; rewrite Z.abs_eq by lia; reflexivity).
        assert (BZ : below_zero r = false) by (apply Rlt_bool_false; rewrite R; lra). rewrite BZ, R.
        destruct (at_plain (tail_pat D) ltac:(lia)) as ([W F] & V & S). change (0 + tail_pat D)%Z with (tail_pat D).
        split; [exact W | rewrite Rabs_pos_eq by lra; split; [intros _ | intro C; exfalso; lra]].
        split; [exact F | split; [rewrite V; exact Wm | intros _; exact S]].
    + rewrite T. destruct (Z.ltb_spec P N) as [L | L].
      * assert (R : r = - m) by (unfold r, m, D; rewrite Z.abs_neq, opp_IZR by lia; ring). rewrite R.
        split; [apply is_word; unfold PINF32; lia | rewrite Rabs_Ropp, Rabs_pos_eq by lra; split; [intro C; exfalso;
          lra | intros _]].
        rewrite Rlt_bool_true by lra. vm_compute. reflexivity.
      * assert (R : r = m) by (unfold r, m, D; rewrite Z.abs_eq by lia; reflexivity). rewrite R.
        split; [apply is_word; unfold PINF32; lia | rewrite Rabs_pos_eq by lra; split; [intro C; exfalso; lra |
          intros _]].
        rewrite Rlt_bool_false by lra. vm_compute. reflexivity.
Qed.

(* ---- the statement ---- *)

(* the words of a short list hold the plain sums *)
Lemma word_plain (l : terms) (i : Z) : words32 l -> short l -> (0 <= i < 75)%Z ->
  at_word (d32_sum l) i = cnt l i /\ (0 <= cnt l i <= 4294836225)%Z.
Proof.
  intros W S H. pose proof (cnt_range l i W) as R. unfold short in S. rewrite word_is by exact H.
  assert (B : (0 <= cnt l i <= 4294836225)%Z) by lia. split; [apply cut_small; lia | exact B].
Qed.

Theorem DOT_RIGHT_proved : DOT_RIGHT.
Proof.
  intros l F S. pose proof (all_words l F) as W. destruct (halves_are l F) as (BP & BN & V). rewrite V.
  unfold W_dot32.
  assert (HB : forall c : Z, c = 0%Z \/ c = 37%Z -> half l c = ds (fun i => at_word (d32_sum l) (c + i)) 37).
  { intros c Hc. unfold half. apply ds_ext. intros j Hj. change (Z.of_nat 37) with 37%Z in Hj. symmetry.
    apply word_plain; [exact W | exact S | lia]. }
  assert (LIM : (Z.of_nat (length l) * (TOP * TOP) < U 37)%Z).
  { unfold short in S. apply Z.le_lt_trans with (65535 * (TOP * TOP))%Z; [| vm_compute; reflexivity].
    apply Z.mul_le_mono_nonneg_r; [vm_compute; discriminate | exact S]. }
  rewrite (end_is (d32_sum l) (half l 0) (half l 37)); [apply right_end | | | apply HB; left; reflexivity |
    apply HB; right; reflexivity | lia | lia].
  - rewrite (proj1 (word_plain l 74 W S ltac:(lia))). apply (bad_count l W). exact F.
  - intros i Hi. destruct (word_plain l i W S ltac:(lia)) as [E R]. unfold column. rewrite E. exact R.
Qed.

Axiom DOT_BAD_proved : DOT_BAD.
Theorem DOT_BAD_real : DOT_BAD.
Proof.
  intros l W S N. unfold W_dot32. rewrite round_form. rewrite (proj1 (word_plain l 74 W S ltac:(lia))).
  destruct (Z.eqb_spec (cnt l 74) 0) as [E | E]; [exfalso; apply N; apply (bad_count l W); exact E | reflexivity].
Qed.

Theorem DOT32_proved : DOT32.
Proof.
  exact (conj DOT_RIGHT_proved (conj DOT_BAD_proved (conj DOT_ORDER_proved (conj DOT_SPLIT_proved DOT_NOWRAP_proved)))).
Qed.
