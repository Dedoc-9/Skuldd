(* CRQF_MagOk.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   A FIRST-TIER YES IS CRQ'S MAGNITUDE (one class, for each of the two series).
     sin_first_yes  where nsin says yes at (mm, kk), mm * 2^-kk = un * 2^-k, the candidate's pattern is crq's
                    sine magnitude round32 (un * (horner CRQ_A W >> 24)) (-96 - k) at the class (un, k);
     cos_first_yes  the same for ncos and the cosine magnitude round32 (horner CRQ_B W) (-120).
   The route, symbolic, with no computation over classes: the 48-bit evaluator is within (525 + rem48) units of
   the true value (nsin_err, ncos_err: the first half of CRQ_Narrow.v's nsin_sound and ncos_sound, repeated up to
   their error bound); the check's yes puts the true value between the candidate's two ties with that allowance to
   spare (first_yes_round); crq's own number is within the kernel's proved bound of the true value
   (CRQ_KErr.kernel_sin_err, kernel_cos_err), which is smaller than the allowance, so it lies between the same two
   ties, and round32 there is the candidate's pattern (CRQF_Ties.round32_ties). The flocq tier's four axioms come
   in through the real numbers (Print Assumptions below). *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool List.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Format CRQ_Horner.
From MKF.sincos32c Require Import CRQ_Pi CRQ_Series CRQ_KErr CRQ_Fold CRQ_Main.
From MKF.sincos32c_fast Require Import CRQ_Check CRQ_NDefs CRQ_Narrow.
From MKF.sincos32c_fast Require Import CRQF_ChkOk CRQF_Ties.
Import ListNotations.
Local Open Scope Z_scope.
Local Open Scope R_scope.

(* ---- the error bounds of the two 48-bit checks (the first half of nsin_sound and ncos_sound) ---- *)

Lemma nsin_err : forall (n : nat) (j un k : Z), n <> O -> (24 <= k <= 149)%Z -> (0 < un)%Z ->
  nsin n j un k = true ->
  e_chk (un * hornerE 48 (firstn n A48) (w48 un k)) (-48 - k) (2 * (un * (525 + rem48 A48 n j))) = true /\
  Rabs (IZR (un * hornerE 48 (firstn n A48) (w48 un k)) * b2 (-48 - k) - sin (2 * PI * (IZR un * b2 (- k))))
    <= IZR (un * (525 + rem48 A48 n j)) * b2 (-48 - k) /\
  IZR un * b2 (- k) * b2 (-95) <= IZR (un * (525 + rem48 A48 n j)) * b2 (-48 - k).
Proof.
  intros n j un k Hn Hk Hun H. unfold nsin in H.
  apply andb_prop in H. destruct H as [H Hchk]. apply andb_prop in H. destruct H as [H Hle].
  apply andb_prop in H. destruct H as [Hj Hkj].
  apply Z.leb_le in Hj. apply Z.leb_le in Hkj. apply Z.leb_le in Hle. rewrite Z.shiftl_1_l in Hle.
  destruct (small_u j un k Hj Hkj Hun Hle) as (Hu0 & Hu8 & Hwj).
  destruct (w48_spec un k ltac:(lia) ltac:(lia)) as (HW0 & HW1 & HW2).
  pose proof (narrow_horner CRQ_A sinR n j (w48 un k) _ close_A alt_A Hn ltac:(unfold CRQ_A; discriminate)
                Hj HW0 HW1 HW2 Hwj) as Hg.
  rewrite <- A48_eq in Hg.
  set (u := IZR un * b2 (- k)) in *.
  set (g := hornerE 48 (firstn n A48) (w48 un k)) in *.
  set (Rm := rem48 A48 n j) in *.
  set (Gw := hornerR sinR (u * u)) in *.
  assert (Hpi : 0 < PI) by apply PI_RGT_0.
  assert (Ha0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Ha1 : 2 * PI * u <= PI / 2).
  { apply Rle_trans with (2 * PI * / 8); [apply Rmult_le_compat_l; lra | lra]. }
  pose proof (sin_bracket (2 * PI * u) Ha0 Ha1) as [Hb1 Hb2].
  pose proof (sin_rem u ltac:(lra) Hu8) as Hrem.
  rewrite <- (sin_series u) in Hb1, Hb2. fold Gw in Hb1, Hb2.
  assert (HR0 : 0 <= IZR (524 + Rm)) by (apply Rle_trans with (2 := Hg); apply Rabs_pos).
  rewrite plus_IZR in Hg, HR0. apply Rabs_le_inv in Hg.
  assert (Hb48 : 0 < b2 (-48)) by apply bpow_gt_0.
  assert (E48 : b2 48 * b2 (-48) = 1) by (rewrite <- bpow_plus; reflexivity).
  set (y := IZR g * b2 (-48)).
  assert (Hy : - ((524 + IZR Rm) * b2 (-48)) <= y - Gw <= (524 + IZR Rm) * b2 (-48)).
  { replace (y - Gw) with ((IZR g - b2 48 * Gw) * b2 (-48)).
    2:{ unfold y. transitivity (IZR g * b2 (-48) - (b2 48 * b2 (-48)) * Gw); [ring | rewrite E48; ring]. }
    split.
    - replace (- ((524 + IZR Rm) * b2 (-48))) with (- (524 + IZR Rm) * b2 (-48)) by ring.
      apply Rmult_le_compat_r; lra.
    - apply Rmult_le_compat_r; lra. }
  assert (EV : IZR (un * g) * b2 (-48 - k) = u * y).
  { unfold u, y. rewrite mult_IZR. replace (-48 - k)%Z with (-48 + - k)%Z by lia.
    rewrite bpow_plus. ring. }
  assert (EF : IZR (un * (525 + Rm)) * b2 (-48 - k) = u * ((525 + IZR Rm) * b2 (-48))).
  { unfold u. rewrite mult_IZR, plus_IZR. replace (-48 - k)%Z with (-48 + - k)%Z by lia.
    rewrite bpow_plus. ring. }
  assert (Hu1 : u * (y - Gw) <= u * ((524 + IZR Rm) * b2 (-48))) by (apply Rmult_le_compat_l; lra).
  assert (Hu2 : u * (- ((524 + IZR Rm) * b2 (-48))) <= u * (y - Gw)) by (apply Rmult_le_compat_l; lra).
  assert (H99 : b2 (-99) <= b2 (-48)) by (apply bpow_le; lia).
  assert (Hu3 : u * b2 (-99) <= u * b2 (-48)) by (apply Rmult_le_compat_l; lra).
  assert (Hub : 0 <= u * b2 (-48)) by (apply Rmult_le_pos; lra).
  assert (Herr : Rabs (IZR (un * g) * b2 (-48 - k) - sin (2 * PI * u))
                 <= IZR (un * (525 + Rm)) * b2 (-48 - k)).
  { rewrite EV, EF. apply Rabs_le. split; lra. }
  split; [exact Hchk|]. split; [exact Herr|].
  rewrite EF.
  assert (H95 : b2 (-95) <= b2 (-48)) by (apply bpow_le; lia).
  apply Rle_trans with (u * b2 (-48)); [apply Rmult_le_compat_l; lra|].
  apply Rmult_le_compat_l; [lra|].
  apply Rle_trans with (1 * b2 (-48)); [lra | apply Rmult_le_compat_r; lra].
Qed.

Lemma ncos_err : forall (n : nat) (j un k : Z), n <> O -> (24 <= k <= 149)%Z -> (0 < un)%Z ->
  ncos n j un k = true ->
  e_chk (hornerE 48 (firstn n B48) (w48 un k)) (-48) (2 * (525 + rem48 B48 n j)) = true /\
  Rabs (IZR (hornerE 48 (firstn n B48) (w48 un k)) * b2 (-48) - cos (2 * PI * (IZR un * b2 (- k))))
    <= IZR (525 + rem48 B48 n j) * b2 (-48) /\
  b2 (-106) <= IZR (525 + rem48 B48 n j) * b2 (-48).
Proof.
  intros n j un k Hn Hk Hun H. unfold ncos in H.
  apply andb_prop in H. destruct H as [H Hchk]. apply andb_prop in H. destruct H as [H Hle].
  apply andb_prop in H. destruct H as [Hj Hkj].
  apply Z.leb_le in Hj. apply Z.leb_le in Hkj. apply Z.leb_le in Hle. rewrite Z.shiftl_1_l in Hle.
  destruct (small_u j un k Hj Hkj Hun Hle) as (Hu0 & Hu8 & Hwj).
  destruct (w48_spec un k ltac:(lia) ltac:(lia)) as (HW0 & HW1 & HW2).
  pose proof (narrow_horner CRQ_B cosR n j (w48 un k) _ close_B alt_B Hn ltac:(unfold CRQ_B; discriminate)
                Hj HW0 HW1 HW2 Hwj) as Hh.
  rewrite <- B48_eq in Hh.
  set (u := IZR un * b2 (- k)) in *.
  set (h := hornerE 48 (firstn n B48) (w48 un k)) in *.
  set (Rm := rem48 B48 n j) in *.
  set (Cw := hornerR cosR (u * u)) in *.
  assert (Hpi : 0 < PI) by apply PI_RGT_0.
  assert (Ha0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Ha1 : 2 * PI * u <= PI / 2).
  { apply Rle_trans with (2 * PI * / 8); [apply Rmult_le_compat_l; lra | lra]. }
  pose proof (cos_bracket (2 * PI * u) Ha0 Ha1) as [Hb1 Hb2].
  pose proof (cos_rem u ltac:(lra) Hu8) as Hrem.
  rewrite <- (cos_series u) in Hb1, Hb2. fold Cw in Hb1, Hb2.
  assert (HR0 : 0 <= IZR (524 + Rm)) by (apply Rle_trans with (2 := Hh); apply Rabs_pos).
  rewrite plus_IZR in Hh, HR0. apply Rabs_le_inv in Hh.
  assert (Hb48 : 0 < b2 (-48)) by apply bpow_gt_0.
  assert (E48 : b2 48 * b2 (-48) = 1) by (rewrite <- bpow_plus; reflexivity).
  assert (Hy : - ((524 + IZR Rm) * b2 (-48)) <= IZR h * b2 (-48) - Cw <= (524 + IZR Rm) * b2 (-48)).
  { replace (IZR h * b2 (-48) - Cw) with ((IZR h - b2 48 * Cw) * b2 (-48)).
    2:{ transitivity (IZR h * b2 (-48) - (b2 48 * b2 (-48)) * Cw); [ring | rewrite E48; ring]. }
    split.
    - replace (- ((524 + IZR Rm) * b2 (-48))) with (- (524 + IZR Rm) * b2 (-48)) by ring.
      apply Rmult_le_compat_r; lra.
    - apply Rmult_le_compat_r; lra. }
  assert (H107 : b2 (-107) <= b2 (-48)) by (apply bpow_le; lia).
  assert (Herr : Rabs (IZR h * b2 (-48) - cos (2 * PI * u)) <= IZR (525 + Rm) * b2 (-48)).
  { rewrite plus_IZR. apply Rabs_le.
    replace ((525 + IZR Rm) * b2 (-48)) with ((524 + IZR Rm) * b2 (-48) + b2 (-48)) by ring.
    split; lra. }
  split; [exact Hchk|]. split; [exact Herr|].
  rewrite plus_IZR.
  assert (H106 : b2 (-106) <= b2 (-48)) by (apply bpow_le; lia).
  apply Rle_trans with (1 * b2 (-48)); [lra | apply Rmult_le_compat_r; lra].
Qed.

(* ---- a yes of the check, and crq's number near the same true value, round to the same pattern ---- *)

Lemma first_yes_round : forall (P Q F Ps Qs : Z) (V err : R),
  (0 < Ps)%Z -> (Qs <= Q)%Z -> e_chk P Q (2 * F) = true ->
  Rabs (IZR P * b2 Q - V) <= IZR F * b2 Q ->
  Rabs (IZR Ps * b2 Qs - V) <= err -> err <= IZR F * b2 Q ->
  cpat (e_cand P Q) = round32 Ps Qs.
Proof.
  intros P Q F Ps Qs V err HPs HQ H Herr Herr2 Herrb.
  revert H. rewrite e_chk_core_eq. destruct (e_cand P Q) as [N e]. cbn [fst snd]. intro H.
  unfold e_chk_core in H.
  apply andb_prop in H. destruct H as [H H4]. apply andb_prop in H. destruct H as [H H3].
  apply andb_prop in H. destruct H as [Hn H2].
  apply Z.leb_le in H2. apply Z.ltb_lt in H3. apply Z.ltb_lt in H4.
  symmetry. apply round32_ties; [exact HPs | exact Hn | lia |].
  pose proof (tlo_real N e Q ltac:(lia)) as TL. pose proof (thi_real N e Q ltac:(lia)) as TH.
  pose proof (tlo_real N e Qs ltac:(lia)) as TLs. pose proof (thi_real N e Qs ltac:(lia)) as THs.
  change (tlo N e Q) with (e_tlo N e Q) in TL. change (thi N e Q) with (e_thi N e Q) in TH.
  change (tlo N e Qs) with (e_tlo N e Qs) in TLs. change (thi N e Qs) with (e_thi N e Qs) in THs.
  assert (Hb : 0 < b2 Q) by apply bpow_gt_0.
  assert (Hbs : 0 < b2 Qs) by apply bpow_gt_0.
  apply IZR_lt in H3. apply IZR_lt in H4. rewrite !plus_IZR, !mult_IZR in H3, H4.
  apply (Rmult_lt_compat_r (b2 Q) _ _ Hb) in H3. apply (Rmult_lt_compat_r (b2 Q) _ _ Hb) in H4.
  apply Rabs_le_inv in Herr. apply Rabs_le_inv in Herr2.
  assert (L1 : IZR (e_tlo N e Qs) * b2 Qs < IZR Ps * b2 Qs) by (rewrite <- TLs; nra).
  assert (L2 : IZR Ps * b2 Qs < IZR (e_thi N e Qs) * b2 Qs) by (rewrite <- THs; nra).
  apply Rmult_lt_reg_r in L1; [|exact Hbs]. apply Rmult_lt_reg_r in L2; [|exact Hbs].
  apply lt_IZR in L1. apply lt_IZR in L2. lia.
Qed.

(* ---- the two magnitudes ---- *)

Theorem sin_first_yes : forall (n : nat) (j un k mm kk : Z),
  n <> O -> (24 <= kk <= 149)%Z -> crq_class un k -> (k <= kk <= k + 48)%Z -> mm = (un * 2 ^ (kk - k))%Z ->
  nsin n j mm kk = true ->
  cpat (e_cand (mm * hornerE 48 (firstn n A48) (w48 mm kk)) (-48 - kk)) =
  round32 (un * Z.shiftr (horner CRQ_A (kernW un k)) 24) (-96 - k).
Proof.
  intros n j un k mm kk Hn Hk Hc Hkk Emm H.
  destruct (class_small un k Hc) as (Hk1 & Hun & Hcase & Hu0 & Hu8).
  assert (Hmm : (0 < mm)%Z) by (rewrite Emm; apply Z.mul_pos_pos; [lia | apply Z.pow_pos_nonneg; lia]).
  destruct (nsin_err n j mm kk Hn Hk Hmm H) as (Hchk & Herr & Hmar).
  assert (Eu : IZR mm * b2 (- kk) = IZR un * b2 (- k)).
  { rewrite Emm, mult_IZR, IZR_pow2 by lia. rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia. }
  pose proof (kernel_sin_err un k Hk1 Hun Hcase Hu8) as Hks.
  rewrite <- Eu in Hks.
  destruct (sin_mag_range un k Hc) as [HPs _].
  eapply first_yes_round; [exact HPs | lia | exact Hchk | exact Herr | exact Hks | exact Hmar].
Qed.

Theorem cos_first_yes : forall (n : nat) (j un k mm kk : Z),
  n <> O -> (24 <= kk <= 149)%Z -> crq_class un k -> (k <= kk)%Z -> mm = (un * 2 ^ (kk - k))%Z ->
  ncos n j mm kk = true ->
  cpat (e_cand (hornerE 48 (firstn n B48) (w48 mm kk)) (-48)) = round32 (horner CRQ_B (kernW un k)) (-120).
Proof.
  intros n j un k mm kk Hn Hk Hc Hkk Emm H.
  destruct (class_small un k Hc) as (Hk1 & Hun & Hcase & Hu0 & Hu8).
  assert (Hmm : (0 < mm)%Z) by (rewrite Emm; apply Z.mul_pos_pos; [lia | apply Z.pow_pos_nonneg; lia]).
  destruct (ncos_err n j mm kk Hn Hk Hmm H) as (Hchk & Herr & Hmar).
  assert (Eu : IZR mm * b2 (- kk) = IZR un * b2 (- k)).
  { rewrite Emm, mult_IZR, IZR_pow2 by lia. rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia. }
  pose proof (kernel_cos_err un k Hk1 Hun Hcase Hu8) as Hkc.
  rewrite <- Eu in Hkc.
  destruct (cos_mag_range un k Hc) as [HPc _].
  eapply first_yes_round; [exact HPc | lia | exact Hchk | exact Herr | exact Hkc | exact Hmar].
Qed.

Print Assumptions first_yes_round.
Print Assumptions sin_first_yes.
Print Assumptions cos_first_yes.
