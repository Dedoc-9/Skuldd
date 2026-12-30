(* Raised.v: exp32d, log32c, sin32c and cos32c on every 32-bit pattern.
   raise32 says what the binary64 expressions give in
   their ranges; Same.v carries that to steps on whole numbers; the tables answer the rest. Two things are new. The ends
   of the ranges as patterns (exp_top to cos_top), so that a row of a table is a statement about the number. And that
   the rounded true value is a zero only where the statement names its sign: e^x never in the range (exp_low), ln x only
   at 1 (ln_low), sin x only at a zero (sin_low), cos x never (cos_low). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps RAISE32_Statement.
From MKF.raise32 Require Final Sums TrigSums CosProof.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFS_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Proof.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert Plain.
From MKF.every32 Require Same.
Open Scope R_scope.

(* ---- the four in their ranges ---- *)

(* the pattern that the core gives, by the binary64 expression *)
Lemma core_is (dom : R -> Prop) (G : forall T : Type, STEPS T -> T -> T) (u : Z) : Same.same_on dom G -> fin32 u ->
  dom (real32 u) -> path1 (G Z whole_steps) u = down32 (G b64 ieee_steps (up32 u)).
Proof.
  intros S [W F] D. destruct (up_ok u F) as (U1 & U2 & _). apply s_down. apply S; [exact (s_up u W) | exact U1 |].
  rewrite U2. exact D.
Qed.

(* in the range: beside the true value; right where it is clear, if the sign of a zero is as stated *)
Lemma in_range (range : R -> Prop) (e : R) (f : R -> R) (G : forall T : Type, STEPS T -> T -> T) (u : Z) (s : bool) :
  Same.same_on range G -> raised range e f (G b64 ieee_steps) -> lands range (G b64 ieee_steps) -> fin32 u ->
  range (real32 u) -> (RN32 (f (real32 u)) = 0 -> neg32 (path1 (G Z whole_steps) u) = s) ->
  beside32 (f (real32 u)) (path1 (G Z whole_steps) u) /\
  (clear32 e (f (real32 u)) -> right32 (f (real32 u)) s (path1 (G Z whole_steps) u)).
Proof.
  intros S A L F D N. pose proof (core_is range G u S F D) as E. rewrite E in *. destruct F as [W F].
  destruct (up_ok u F) as (U1 & U2 & _). rewrite <- U2 in D. destruct (A _ U1 D) as (A1 & A2 & A3).
  pose proof (L _ U1 D) as I. rewrite U2 in A2, A3. split; [exact (beside_of _ _ A1 I A2) |].
  intro C. exact (right_of _ s _ A1 (A3 C) I N).
Qed.

(* ---- the ends of the ranges as patterns ---- *)

Lemma exp_top : worth 1118925335 = 11629079 * bpow radix2 (-17).
Proof. exact (worth_is 1118925335 11629079 132 ltac:(discriminate) eq_refl). Qed.
Lemma exp_bottom : worth 1120924084 = 13627828 * bpow radix2 (-17).
Proof. exact (worth_is 1120924084 13627828 132 ltac:(discriminate) eq_refl). Qed.
Lemma sin_top : worth 1070141403 = 13176795 * bpow radix2 (-23).
Proof. exact (worth_is 1070141403 13176795 126 ltac:(discriminate) eq_refl). Qed.
Lemma cos_top : worth 1078530010 = 13176794 * bpow radix2 (-22).
Proof. exact (worth_is 1078530010 13176794 127 ltac:(discriminate) eq_refl). Qed.
Lemma small_top : worth 964689920 = bpow radix2 (-12).
Proof. rewrite (worth_is 964689920 8388608 114 ltac:(discriminate) eq_refl). change 8388608 with (bpow radix2 23).
  rewrite <- bpow_plus. reflexivity. Qed.
Lemma one_is : worth 1065353216 = 1.
Proof. rewrite (worth_is 1065353216 8388608 126 ltac:(discriminate) eq_refl). change 8388608 with (bpow radix2 23).
  rewrite <- bpow_plus. reflexivity. Qed.

(* a finite pattern and an end given as the pattern t: within the end or beyond it, on either side *)
Lemma sides (u t : Z) : fin32 u -> (0 <= t < PINF32)%Z ->
  (Rabs (real32 u) <= worth t /\ (0 <= u <= t \/ 2147483648 <= u <= 2147483648 + t)%Z) \/
  (worth t < Rabs (real32 u) /\ (t < u < PINF32 \/ 2147483648 + t < u < NINF32)%Z).
Proof.
  intros F T. unfold PINF32, NINF32 in *.
  destruct (fin_form u F) as (a & Ha & [(-> & V & _) | (-> & V & _)]); unfold PINF32 in Ha;
    pose proof (worth_0 a ltac:(lia)) as A0; rewrite V, ?Rabs_Ropp, Rabs_pos_eq by exact A0;
    destruct (Z_le_gt_dec a t) as [L | L].
  - left. split; [apply worth_le; lia | left; lia].
  - right. split; [apply worth_lt; lia | left; lia].
  - left. split; [apply worth_le; lia | right; lia].
  - right. split; [apply worth_lt; lia | right; lia].
Qed.

(* ---- where the rounded true value is a zero ---- *)

Lemma exp_low (x : R) : exp_range x -> bpow radix2 (-150) < exp x.
Proof.
  intros [_ [H _]]. rewrite (bpow_exp radix2 (-150)). change (IZR radix2) with 2. apply exp_increasing.
  apply Rlt_le_trans with (2 := H). pose proof Sums.ln2_box as [B _]. change (bpow radix2 (-17)) with (/ 131072). lra.
Qed.
Lemma exp_not_zero (x : R) : exp_range x -> RN32 (exp x) <> 0.
Proof.
  intros H Q. pose proof (exp_low x H) as L. apply rn_zero in Q. rewrite Rabs_pos_eq in Q by (left; apply exp_pos). lra.
Qed.

Lemma ln_low (x : R) : 0 < x -> x <= 1 - bpow radix2 (-24) \/ 1 + bpow radix2 (-23) <= x ->
  bpow radix2 (-24) <= Rabs (ln x).
Proof.
  intros P H. change (bpow radix2 (-24)) with (/ 16777216) in *. change (bpow radix2 (-23)) with (/ 8388608) in *.
  destruct H as [H | H].
  - pose proof (exp_ineq1_le (ln x)) as E. rewrite exp_ln in E by exact P. rewrite Rabs_left1 by lra. lra.
  - pose proof (exp_ineq1_le (- ln x)) as E. rewrite exp_Ropp, exp_ln in E by exact P.
    assert (I : / x <= / (1 + / 8388608)) by (apply Rinv_le; lra).
    assert (J : / (1 + / 8388608) <= 1 - / 16777216).
    { apply Rmult_le_reg_l with (1 + / 8388608); [lra |]. rewrite Rinv_r by lra. lra. }
    rewrite Rabs_pos_eq by lra. lra.
Qed.
Lemma one_below : worth 1065353215 = 1 - bpow radix2 (-24).
Proof. rewrite (worth_is 1065353215 16777215 125 ltac:(discriminate) eq_refl).
  change (bpow radix2 (125 - 149)) with (/ 16777216). change (bpow radix2 (-24)) with (/ 16777216). lra. Qed.
Lemma one_above : worth 1065353217 = 1 + bpow radix2 (-23).
Proof. rewrite (worth_is 1065353217 8388609 126 ltac:(discriminate) eq_refl).
  change (bpow radix2 (126 - 149)) with (/ 8388608). change (bpow radix2 (-23)) with (/ 8388608). lra. Qed.
Lemma ln_zero (u : Z) : fin32 u -> 0 < real32 u -> RN32 (ln (real32 u)) = 0 -> u = 1065353216%Z.
Proof.
  intros F P Q. destruct (positive u F P) as [R V]. unfold PINF32 in R. destruct (Z.eq_dec u 1065353216) as [E | N];
    [exact E |].
  exfalso. apply (not_zero _ (-24) eq_refl (ln_low _ P ltac:(rewrite V, <- one_below, <- one_above;
    destruct (Z_lt_le_dec u 1065353216); [left | right]; apply worth_le; lia)) Q).
Qed.

Lemma floor_26 (t : R) : 29 / 10 * bpow radix2 (-26) <= Rabs t <= 1572 / 1000 -> bpow radix2 (-26) <= Rabs (sin t).
Proof.
  intro H. pose proof (CosProof.sine_floor _ H) as S. pose proof (bpow_gt_0 radix2 (-26)) as B.
  destruct (Rle_or_lt 0 t) as [L | L].
  - rewrite (Rabs_pos_eq t L) in S. rewrite Rabs_pos_eq by lra. lra.
  - rewrite (Rabs_left t L), sin_neg in S. rewrite Rabs_left1 by lra. lra.
Qed.
Lemma sin_low (x : R) : sine_range x -> bpow radix2 (-12) < Rabs x -> RN32 (sin x) <> 0.
Proof.
  intros [_ H] L. apply (not_zero _ (-26) eq_refl). apply floor_26. revert H L.
  change (bpow radix2 (-23)) with (/ 8388608). change (bpow radix2 (-26)) with (/ 67108864).
  change (bpow radix2 (-12)) with (/ 4096). lra.
Qed.
Lemma cos_low (x : R) : cosine_range x -> RN32 (cos x) <> 0.
Proof.
  intros [F H]. apply (not_zero _ (-26) eq_refl).
  assert (C : cos x = sin (PI / 2 - Rabs x)).
  { rewrite sin_shift. unfold Rabs. destruct (Rcase_abs x); [rewrite cos_neg |]; reflexivity. }
  rewrite C. apply floor_26. pose proof CosProof.half_pi as P. apply Rabs_le_inv in P.
    unfold CosProof.HP, CosProof.LP in P.
  assert (Fa : format32 (Rabs x)) by (apply generic_format_abs; exact F). pose proof (Rabs_pos x) as X0.
  set (y := Rabs x) in *. revert P H. change (bpow radix2 (-26)) with (/ 67108864).
  change (bpow radix2 (-82)) with (/ 4835703278458516698824704).
  change (bpow radix2 (-85)) with (/ 38685626227668133590597632). change (bpow radix2 (-22)) with (/ 4194304).
  intros P H. destruct (Rle_or_lt (1 / 16) y) as [Y | Y].
  - pose proof (CosProof.far y Fa Y) as D. unfold CosProof.HP in D. revert D.
    change (bpow radix2 (-26)) with (/ 67108864).
    intro D. destruct (Rle_or_lt 0 (105414357 * / 67108864 - y)) as [S | S].
    + rewrite Rabs_pos_eq in D by exact S. rewrite Rabs_pos_eq by lra. lra.
    + rewrite Rabs_left in D by exact S. rewrite Rabs_left1 by lra. lra.
  - rewrite Rabs_pos_eq by lra. lra.
Qed.

(* ---- exp32d ---- *)

Lemma exp_in (u : Z) : fin32 u -> (0 <= u <= 1118925335 \/ 2147483648 <= u <= 3268407732)%Z -> exp_range (real32 u).
Proof.
  intros F H. split; [exact (proj1 (real_in u)) |]. rewrite <- exp_top, <- exp_bottom.
  pose proof (worth_0 1118925335 ltac:(discriminate)). pose proof (worth_0 1120924084 ltac:(discriminate)).
  destruct (fin_form u F) as (a & Ha & [(-> & V & _) | (-> & V & _)]); unfold PINF32 in Ha; rewrite V;
    pose proof (worth_0 a ltac:(lia)).
  - pose proof (worth_le a 1118925335 ltac:(lia)). lra.
  - pose proof (worth_le a 1120924084 ltac:(lia)). lra.
Qed.

Lemma exp_or_not (x : R) : format32 x -> exp_range x \/ ~ exp_range x.
Proof.
  intro F. unfold exp_range. destruct (Rle_dec (- (13627828 * bpow radix2 (-17))) x) as [A | A];
    destruct (Rle_dec x (11629079 * bpow radix2 (-17))) as [B | B]; [left; tauto | right; tauto ..].
Qed.

Theorem EV_EXP_proved : EV_EXP.
Proof.
  destruct Final.RAISE32_proved as (A & _ & _ & _ & _ & (E1 & E2) & (L & _) & _).
  split; [split; [exact (nan_text _ _) | split; reflexivity] |]. intros u F _.
  destruct (fin_form u F) as (a & Ha & C). unfold PINF32 in Ha.
  assert (K : (0 <= u <= 1118925335 \/ 2147483648 <= u <= 3268407732)%Z \/
              (1118925336 <= u < 2139095040)%Z \/ (3268407733 <= u < 4286578688)%Z)
    by (destruct C as [(-> & _) | (-> & _)]; lia).
  destruct K as [K | [K | K]].
  - pose proof (exp_in u F K) as D. unfold W_exp32d. rewrite by_core by asked.
    destruct (in_range exp_range exp_clear exp (@G_exp32d) u false Same.same_exp32d A L F D) as [B R].
    + intro Q. exfalso. exact (exp_not_zero _ D Q).
    + split; [intros _; exact B | intro H; exact (R (H D))].
  - assert (E : W_exp32d u = PINF32) by (apply by_row; asked). rewrite E.
    destruct C as [(-> & V & _) | (-> & _)]; [| exfalso; lia].
    assert (X : 11629079 * bpow radix2 (-17) < real32 a) by (rewrite V, <- exp_top; apply worth_lt; lia). split.
    + intros [_ [_ H]]. exfalso. lra.
    + intros _. apply right_over. left. exact (E1 _ (proj1 (real_in a)) X).
  - assert (E : W_exp32d u = 0%Z) by (apply by_row; asked). rewrite E.
    destruct C as [(-> & _) | (-> & V & _)]; [exfalso; lia |]. set (u := (2147483648 + a)%Z) in *.
    assert (X : real32 u < - (13627828 * bpow radix2 (-17)))
      by (rewrite V, <- exp_bottom; apply Ropp_lt_contravar, worth_lt; lia). split.
    + intros [_ [H _]]. exfalso. lra.
    + intros _. pose proof (E2 _ (proj1 (real_in u)) X) as S. pose proof (exp_pos (real32 u)) as S0.
      split; [apply is_word; lia | rewrite Rabs_pos_eq by lra; split].
      * intros _. split; [vm_compute; reflexivity | split; [| intros _; vm_compute; reflexivity]].
        rewrite (rn_tiny _ (conj S0 S)). vm_compute. reflexivity.
      * intro O. exfalso. unfold OVF32 in O. pose proof (bpow_lt radix2 (-150) 103 eq_refl).
        assert (2 * bpow radix2 103 <= bpow radix2 128); [| lra]. change 2 with (bpow radix2 1).
        rewrite <- bpow_plus. apply bpow_le. discriminate.
Qed.

(* ---- log32c ---- *)

Lemma ln_in (u : Z) : 0 < real32 u -> ln_range (real32 u).
Proof.
  intro P. destruct (real_in u) as [Fm Bd]. split; [exact Fm | split; [exact P |]].
  apply Rle_lt_trans with (2 := fmax_lt). apply Rle_trans with (2 := Bd). apply Rle_abs.
Qed.

Theorem EV_LOG_proved : EV_LOG.
Proof.
  destruct Final.RAISE32_proved as (_ & A & _ & _ & _ & _ & (_ & L & _) & _).
  split; [split; [exact (nan_text _ _) | split; reflexivity] | split; [| split; [reflexivity | split;
    [reflexivity |]]]].
  - intros u F P. pose proof (negative u F P) as R. apply by_row. asked.
  - intros u F P. destruct (positive u F P) as [K _].
    pose proof (ln_in u P) as D.
    assert (E : W_log32c u = path1 (G_log32c whole_steps) u) by (apply by_core; asked).
    assert (N : RN32 (ln (real32 u)) = 0 -> neg32 (path1 (G_log32c whole_steps) u) = false).
    { intro Q. rewrite (ln_zero u F P Q). vm_compute. reflexivity. }
    rewrite E. destruct (in_range ln_range log_clear ln (@G_log32c) u false Same.same_log32c A L F D N) as [B R].
    split; [intros _; exact B | intro H; exact (R (H D))].
Qed.

(* ---- sin32c ---- *)

Lemma sin_in (u : Z) : fin32 u -> (0 <= u <= 1070141403 \/ 2147483648 <= u <= 3217625051)%Z <-> sine_range (real32 u).
Proof.
  intro F. destruct (sides u 1070141403 F ltac:(unfold PINF32; lia)) as [[B K] | [B K]]; rewrite sin_top in B.
  - split; [intros _; exact (conj (proj1 (real_in u)) B) | intros _; lia].
  - unfold PINF32, NINF32 in K. split; [intro H; exfalso; lia | intros [_ H]; exfalso; lra].
Qed.
Lemma sin_core (u : Z) : fin32 u -> sine_range (real32 u) -> W_sin32c u = path1 (G_sin32c whole_steps) u.
Proof. intros F D. apply (sin_in u F) in D. apply by_core. asked. Qed.

Lemma sin_small (u : Z) : fin32 u -> Rabs (real32 u) <= bpow radix2 (-12) -> W_sin32c u = u.
Proof.
  intros F S. destruct Final.RAISE32_proved as (_ & _ & A & _ & T & _ & (_ & _ & L & _) & _).
  assert (D : sine_range (real32 u)).
  { split; [exact (proj1 (real_in u)) |]. apply Rle_trans with (1 := S). rewrite <- small_top, <- sin_top.
    apply worth_le. lia. }
  destruct (Req_dec (real32 u) 0) as [Z0 | N0].
  - destruct (zeros u F Z0) as [-> | ->]; vm_compute; reflexivity.
  - rewrite (sin_core u F D), (core_is sine_range (@G_sin32c) u Same.same_sin32c F D). pose proof F as [W Fi].
    destruct (up_ok u Fi) as (U1 & U2 & _). destruct (T (up32 u) U1) as [T1 _]; [rewrite U2; exact (proj1 D) |
      rewrite U2; exact S |]. rewrite U2 in T1. rewrite <- U2 in D. destruct (A _ U1 D) as (A1 & _).
    destruct (down_ok _ A1 (L _ U1 D)) as (E1 & E2 & _). rewrite T1 in E2.
    apply (one_fin _ _ E1 F E2). intro Q. exfalso. apply N0. rewrite <- E2. exact Q.
Qed.

Lemma sin_or_not (x : R) : format32 x -> sine_range x \/ ~ sine_range x.
Proof.
  intro F. unfold sine_range. destruct (Rle_dec (Rabs x) (13176795 * bpow radix2 (-23))); [left | right]; tauto.
Qed.

Theorem EV_SIN_proved : EV_SIN.
Proof.
  destruct Final.RAISE32_proved as (_ & _ & A & _ & T & _ & (_ & _ & L & _) & _).
  split; [split; [exact (nan_text _ _) | split; reflexivity] | split; [| split; [exact sin_small |]]].
  - intros u F N. destruct (sides u 1070141403 F ltac:(unfold PINF32; lia)) as [[B K] | [B K]].
    + exfalso. apply N. apply (sin_in u F). lia.
    + unfold PINF32, NINF32 in K. apply by_row. asked.
  - intros u F D. destruct (Rle_or_lt (Rabs (real32 u)) (bpow radix2 (-12))) as [S | S].
    + split; [intros [_ H]; exfalso; lra |]. intros _. rewrite (sin_small u F S). pose proof F as [W Fi].
      destruct (up_ok u Fi) as (U1 & U2 & _). destruct (T (up32 u) U1) as [_ T2]; [rewrite U2; exact (proj1 D) |
        rewrite U2; exact S |]. rewrite U2 in T2.
      split; [exact W | split; [intros _; split; [exact Fi | split; [symmetry; exact T2 | reflexivity]] |]].
      intro O. exfalso. pose proof (rn_small (sin (real32 u))) as R. rewrite T2 in R. specialize (R (real_in u)). lra.
    + rewrite (sin_core u F D).
      destruct (in_range sine_range wave_clear sin (@G_sin32c) u (neg32 u) Same.same_sin32c A L F D) as [B R].
      * intro Q. exfalso. exact (sin_low _ D S Q).
      * split; [intros _; exact B | intro H; exact (R (H (conj D S)))].
Qed.

(* ---- cos32c ---- *)

Lemma cos_in (u : Z) : fin32 u -> (0 <= u <= 1078530010 \/ 2147483648 <= u <= 3226013658)%Z <-> cosine_range (real32 u).
Proof.
  intro F. destruct (sides u 1078530010 F ltac:(unfold PINF32; lia)) as [[B K] | [B K]]; rewrite cos_top in B.
  - split; [intros _; exact (conj (proj1 (real_in u)) B) | intros _; lia].
  - unfold PINF32, NINF32 in K. split; [intro H; exfalso; lia | intros [_ H]; exfalso; lra].
Qed.
Lemma cos_core (u : Z) : fin32 u -> cosine_range (real32 u) -> W_cos32c u = path1 (G_cos32c whole_steps) u.
Proof. intros F D. apply (cos_in u F) in D. apply by_core. asked. Qed.

Lemma cos_or_not (x : R) : format32 x -> cosine_range x \/ ~ cosine_range x.
Proof.
  intro F. unfold cosine_range. destruct (Rle_dec (Rabs x) (13176794 * bpow radix2 (-22))); [left | right]; tauto.
Qed.

Theorem EV_COS_proved : EV_COS.
Proof.
  destruct Final.RAISE32_proved as (_ & _ & _ & A & _ & _ & (_ & _ & _ & L) & _).
  split; [split; [exact (nan_text _ _) | split; reflexivity] | split].
  - intros u F N. destruct (sides u 1078530010 F ltac:(unfold PINF32; lia)) as [[B K] | [B K]].
    + exfalso. apply N. apply (cos_in u F). lia.
    + unfold PINF32, NINF32 in K. apply by_row. asked.
  - intros u F D. rewrite (cos_core u F D).
    destruct (in_range cosine_range wave_clear cos (@G_cos32c) u false Same.same_cos32c A L F D) as [B R].
    + intro Q. exfalso. exact (cos_low _ D Q).
    + split; [intros _; exact B | intro H; exact (R (H D))].
Qed.
