(* ExpSide.v: the sides of exp32d (SD_EXP). Past the two ends the table gives them; the answer 1 has the side that the
   sign of the input gives; every other answer has the side of its last sum (ExpTight.v). The assistant (Claude Opus
   5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement.
From MKF.hypot32c Require Import IEEE.
From MKF.raise32 Require Import Steps RAISE32_Statement Round64 ExpGoals ExpReduce ExpBound Walk Link.
From MKF.raise32 Require Lands Final ExpProof Sums.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert Three Same Plain Raised.
From MKF.side32 Require Import SD_Model SIDE32_Statement Near Exact Pair Roots Waves ExpTight.
Import ListNotations.
Open Scope R_scope.

(* the two numbers of the last sum are the same on whole numbers and on real numbers *)
Lemma exp_pair (u : Z) : fin32 u -> exp_range (real32 u) ->
  num (fst (ex_pair whole_steps (widen32 u))) (fst (ex_pair model_steps (real32 u))) 328 /\
  num (snd (ex_pair whole_steps (widen32 u))) (snd (ex_pair model_steps (real32 u))) 328.
Proof.
  intros Fu D. change (ex_dom (real32 u)) in D.
  assert (X : tri (widen32 u) (up32 u) (real32 u) 7).
  { apply (tri_in u 7 Fu). destruct D as [_ [D1 D2]]. unfold ex_low in D1. unfold ex_top in D2.
    change (bpow radix2 (-17)) with (/ IZR 131072) in D1, D2. change (bpow radix2 7) with (IZR 128). apply Rabs_le. lra. }
  set (p := widen32 u) in *. set (f := up32 u) in *. set (x := real32 u) in *. clearbody p f x. clear Fu u.
  destruct (n_ok x D) as (N & EN & HN & _). pose proof (at_ok x N EN HN) as EA.
  assert (I : ex_at Is f = ex_at Ms x) by (unfold ex_at, ex_n; pose proof (proj2 X) as X'; eapply idx_same; walk).
  assert (J : ex_at Ws p = ex_at Ms x) by (unfold ex_at, ex_n; eapply t_idx2; [tw | sid]).
  assert (Q : tri (ex_r Ws p) (ex_r Is f) (ex_r Ms x) 20) by (unfold ex_r, ex_n; cbv zeta; tws).
  assert (P : tri (s_dy Ws (1, Z.of_nat (Nat.div (ex_at Ms x) 32) - 151)%Z) (s_dy Is (1, Z.of_nat (Nat.div (ex_at Ms x) 32) - 151)%Z)
                  (s_dy Ms (1, Z.of_nat (Nat.div (ex_at Ms x) 32) - 151)%Z) 128).
  { assert (T : (0 <= Z.of_nat (Nat.div (ex_at Ms x) 32) <= 279)%Z).
    { rewrite EA, Nat2Z.inj_div, Z2Nat.id by lia. split; [apply Z.div_pos; lia |].
      apply Z.lt_succ_r. apply Z.div_lt_upper_bound; lia. }
    apply t_dy. apply at_dy; [lia | lia | lia |]. rewrite Rmult_1_l, Rabs_pos_eq by apply bpow_ge_0. apply bpow_le. lia. }
  enough (C : tri2 (ex_pair Ws p) (ex_pair Is f) (ex_pair Ms x) 328).
  { destruct C as [A B]. split; [exists (fst (ex_pair Is f)); exact A | exists (snd (ex_pair Is f)); exact B]. }
  unfold ex_pair. cbv zeta. rewrite I, J.
  split; cbn [fst snd]; (eapply t_mul with (e := 200%Z) (f := 128%Z); [tws | exact P | reflexivity]).
Qed.

(* e^x stays above 2^-150 by more than the text can lose, so the answer inside the range is never 0 *)
Lemma exp_floor (x : R) : exp_range x -> b2 (-150) * (1 + b2 (-30)) <= exp x.
Proof.
  intros [_ [H _]]. replace x with (IZR (-150) * ln 2 + (x + 150 * ln 2)) by ring. rewrite exp_plus.
  assert (E : exp (IZR (-150) * ln 2) = b2 (-150)) by (rewrite (bpow_exp radix2 (-150)); reflexivity). rewrite E.
  apply Rmult_le_compat_l; [apply bpow_ge_0 |].
  assert (K : b2 (-30) <= x + 150 * ln 2).
  { pose proof Sums.ln2_box as [B _]. revert H. pw. intro H. lra. }
  pose proof (bpow_gt_0 radix2 (-30)). left. apply Rle_lt_trans with (1 + (x + 150 * ln 2)); [lra |]. apply exp_ineq1. lra.
Qed.
Lemma core_away (x : R) : exp_range x -> RN32 (ex_core model_steps x) <> 0.
Proof.
  intros D Q. pose proof (EXP32D_BOUND_proved x D) as B. pose proof (exp_floor x D) as F. apply rn_zero in Q.
  apply Rabs_le_inv in Q. apply Rabs_le_inv in B. pose proof (bpow_gt_0 radix2 (-150)) as P.
  set (v := exp x) in *. set (c := ex_core model_steps x) in *. set (t := b2 (-150)) in *. clearbody v c t.
  revert B F. unfold ex_err. pw. intros B F. lra.
Qed.

Lemma one_real : real32 ONE32 = 1.
Proof.
  destruct (key_form ONE32 (fin_at ONE32 ltac:(unfold ONE32, PINF32; lia))) as (a & Ha & [(E & _ & V & _) | (E & _)]).
  - rewrite V, <- E. exact one_is.
  - exfalso. unfold ONE32, PINF32 in *. lia.
Qed.

Theorem SD_EXP_proved : SD_EXP.
Proof.
  intros u F _ H. destruct EV_EXP_proved as [_ C]. destruct (C u F I) as [B _]. clear C.
  destruct Final.RAISE32_proved as (_ & _ & _ & _ & _ & (E1 & E2) & (Ld & _) & _).
  pose proof (exp_pos (real32 u)) as P0. pose proof fmax_pos as Fp.
  assert (Low : - FMAX32 <= exp (real32 u)) by lra.
  destruct (key_form u F) as (a & Ha & K0). unfold PINF32 in Ha.
  assert (K : (0 <= u <= 1118925335 \/ 2147483648 <= u <= 3268407732)%Z \/
              (1118925336 <= u < 2139095040)%Z \/ (3268407733 <= u < 4286578688)%Z)
    by (destruct K0 as [(-> & _) | (-> & _)]; lia).
  destruct K as [K | [K | K]].
  - pose proof (exp_in u F K) as D. specialize (B D). specialize (H D).
    destruct (Req_dec (real32 u) 0) as [Z0 | N].
    + assert (E : S_exp32d u = (ONE32, EXACT)) by (destruct (zeros u F Z0) as [-> | ->]; vm_compute; reflexivity).
      rewrite E, Z0, exp_0. apply sided_one; [| exact one_real]. apply fin_at. unfold ONE32, PINF32. lia.
    + assert (N0 : u <> 0%Z) by (intros ->; apply N; vm_compute; reflexivity).
      assert (N1 : u <> 2147483648%Z) by (intros ->; apply N; vm_compute; reflexivity).
      assert (A : ask exp_sides u = None) by (clear - K N0 N1; table).
      assert (E : S_exp32d u = (W_exp32d u, exp_side u (W_exp32d u)))
        by (unfold S_exp32d, with_side; rewrite A; reflexivity).
      rewrite E. clear E A. unfold exp_side.
      assert (V : real32 (W_exp32d u) = RN32 (ex_core model_steps (real32 u))).
      { assert (E : W_exp32d u = path1 (G_exp32d whole_steps) u) by (apply by_core; clear - K; asked). rewrite E.
        rewrite (core_value exp_range (@G_exp32d) g_exp32d u same_exp32d EXP32D_LINK_proved Ld F D).
        exact (ExpProof.answer _ T32_proof). }
      destruct (Z.eqb_spec (W_exp32d u) ONE32) as [Q | Q].
      * rewrite Q in *. destruct B as (G & Fr & _). unfold by_sign.
        apply sided_from; [exact G | exact Fr | | exact Low | rewrite one_real; intro Z0; exfalso; lra].
        rewrite one_real. destruct (sign_of u F N) as [[S ->] | [S ->]].
        -- left. split; [reflexivity |]. rewrite <- exp_0. apply exp_increasing. exact S.
        -- right. left. split; [reflexivity |]. rewrite <- exp_0. apply exp_increasing. exact S.
      * specialize (H Q). pose proof (exp_pair u F D) as [N2 N3]. pose proof (pair_tight _ D N) as T.
        destruct (ex_pair model_steps (real32 u)) as [m n]. cbn [fst snd] in N2, N3.
        destruct T as (Fm & Fn & Hmn & Ec & Er). rewrite <- Ec in V.
        apply (pair_sided _ m n _ (exp_apart (real32 u))); [exact (n_up _ _ _ 400 N2 ltac:(discriminate)) |
          exact (n_up _ _ _ 400 N3 ltac:(discriminate)) | exact Fm | exact Fn | exact Hmn | | exact B | exact Er | exact H |
          exact Low |].
        -- rewrite V. apply rest_one. apply generic_format_round; [exact v64 | apply valid_rnd_N].
        -- intro Z0. exfalso. apply (core_away _ D). rewrite <- Ec, <- V. exact Z0.
  - assert (E : W_exp32d u = PINF32) by (apply by_row; clear - K; asked).
    assert (A : ask exp_sides u = Some ABOVE) by (clear - K; table).
    assert (S : S_exp32d u = (PINF32, ABOVE)) by (unfold S_exp32d, with_side; rewrite A, E; reflexivity). rewrite S.
    destruct K0 as [(E0 & _ & V & _) | (E0 & _)]; [| exfalso; lia].
    apply sided_over. left. apply (E1 _ (proj1 (real_in u))). rewrite V, <- exp_top. apply worth_lt; lia.
  - assert (E : W_exp32d u = 0%Z) by (apply by_row; clear - K; asked).
    assert (A : ask exp_sides u = Some BELOW) by (clear - K; table).
    assert (S : S_exp32d u = (0%Z, BELOW)) by (unfold S_exp32d, with_side; rewrite A, E; reflexivity). rewrite S.
    destruct K0 as [(E0 & _) | (E0 & _ & V & _)]; [exfalso; lia |].
    assert (X : exp (real32 u) < b2 (-150)).
    { apply (E2 _ (proj1 (real_in u))). rewrite V, <- exp_bottom. apply Ropp_lt_contravar, worth_lt; lia. }
    assert (Z0 : real32 0 = 0) by (vm_compute; reflexivity).
    apply sided_from; [apply fin_at; unfold PINF32; lia | | left; split; [reflexivity | rewrite Z0; exact P0] | exact Low |
      intros _ _; split; [reflexivity | left; exact P0]].
    rewrite Z0, <- (rn_tiny _ (conj P0 X)). apply rn_faithful.
Qed.
