(* Trunc.v: the step that finds a place in a list, on 32-bit whole numbers (EV_Model.v, wtrunc), gives the whole part of
   the number that a pattern stands for. About the model of the step and not about a C text. The assistant
   (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import ZArith List Bool Lia Reals Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Proof.
From MKF.raise32 Require Import Steps.
From MKF.every32 Require Import EV_Model.
Open Scope Z_scope.

(* two places more to the right lose the mark that the shift leaves in the last place *)
Lemma quarter (x n : Z) : 0 <= n -> jam x n / 4 = x / 2 ^ (n + 2).
Proof.
  intros Hn. pose proof (pow_pos n Hn) as P. rewrite Z.pow_add_r by lia. change (2 ^ 2) with 4.
  rewrite <- Z.div_div by lia. unfold jam. set (y := x / 2 ^ n). rewrite mark_eq.
  destruct (negb (x mod 2 ^ n =? 0)); [| reflexivity].
  assert (Q : forall a : Z, a / 4 = a / 2 / 2) by (intro a; change 4 with (2 * 2); rewrite Z.div_div by lia;
    reflexivity).
  rewrite !Q. f_equal. symmetry. apply (Z.div_unique _ 2 _ 1); lia.
Qed.

(* the two words put together: the pair's number without its last two bits *)
Lemma put_words (th tl : Z) : word 32 th -> word 32 tl -> val 32 (th, tl) / 4 < 2 ^ 32 ->
  Z.lor (Z.shiftr tl 2) (Z.shiftl th (32 - 2) mod 2 ^ 32) = val 32 (th, tl) / 4.
Proof.
  intros H1 H2 S. rewrite (left_in 32 th (32 - 2) H1 ltac:(lia)). rewrite Z.shiftr_div_pow2 by lia.
  change (2 ^ (32 - (32 - 2))) with 4. change (2 ^ (32 - 2)) with 1073741824. change (2 ^ 2) with 4.
  unfold val, word in *. cbn [fst snd] in *. change (2 ^ 32) with 4294967296 in *.
  assert (E : (th * 4294967296 + tl) / 4 = th * 1073741824 + tl / 4).
  { replace (th * 4294967296 + tl) with (tl + (th * 1073741824) * 4) by ring. rewrite Z.div_add by lia. ring. }
  rewrite E in *. pose proof (Z.div_pos tl 4 ltac:(lia) ltac:(lia)) as T0.
  assert (T1 : tl / 4 < 1073741824) by (apply Z.div_lt_upper_bound; lia).
  rewrite (Z.mod_small th 4) by lia. rewrite Z.lor_comm. change 1073741824 with (2 ^ 30). apply lor_disj; [lia |].
  change (2 ^ 30) with 1073741824. lia.
Qed.

(* two facts about powers of two, for any exponents (with 1074 and 15373 in place each step would compute the powers) *)
Lemma whole_shift (a b e V m : Z) : 0 <= a -> 0 <= b -> 0 <= e -> V * 2 ^ e = m * 2 ^ b ->
  m / 2 ^ a = V * 2 ^ e / 2 ^ (a + b).
Proof.
  intros Ha Hb He E. rewrite E, Z.pow_add_r by assumption. symmetry. apply Z.div_mul_cancel_r; apply Z.pow_nonzero; lia.
Qed.
Lemma shift_out (e n V : Z) : 0 <= e <= n -> V * 2 ^ e / 2 ^ n = V / 2 ^ (n - e).
Proof. intros H. rewrite (pow_split e n) by exact H. apply Z.div_mul_cancel_r; apply Z.pow_nonzero; lia. Qed.
Lemma small_exp (a b e V m : Z) : 0 <= a -> 0 <= b -> 0 <= e -> V * 2 ^ e = m * 2 ^ b -> 2 ^ 63 <= V ->
  m / 2 ^ a < 2 ^ 32 ->
  63 + e < 32 + a + b.
Proof.
  intros Ha Hb He E H S. assert (Pa : 0 < 2 ^ a) by (apply pow_pos; exact Ha).
    assert (Pb : 0 < 2 ^ b) by (apply pow_pos; exact Hb).
  assert (Pe : 0 < 2 ^ e) by (apply pow_pos; exact He).
  assert (M1 : m < 2 ^ 32 * 2 ^ a).
  { pose proof (Z.mul_succ_div_gt m (2 ^ a) Pa) as D. rewrite (Z.mul_comm (2 ^ 32)). apply Z.lt_le_trans with (1 := D).
    apply Z.mul_le_mono_nonneg_l; lia. }
  apply (Z.pow_lt_mono_r_iff 2); [lia | lia |]. rewrite !Z.pow_add_r by lia.
  apply Z.le_lt_trans with (m * 2 ^ b).
  - rewrite <- E. apply Z.mul_le_mono_nonneg_r; [apply Z.lt_le_incl; exact Pe | exact H].
  - apply Z.mul_lt_mono_pos_r; [exact Pb | exact M1].
Qed.

Lemma fair_32 : fair 32 honest32. Proof. exact fair_model32. Qed.

(* m units of the smallest number, unpacked, give the whole part of m / 2^1074 *)
Lemma mag_whole (u : unp) (m : Z) : u_k u = KFin -> finite_as 32 11 52 u m -> u_xe u <= 16415 ->
  fst (trunc_mag honest32 32 u) = (false, m / 2 ^ 1074).
Proof.
  intros K (H1 & H2 & H3 & H4 & H5 & _) HX. set (V := val 32 (u_hi u, u_lo u)) in *. set (xe := u_xe u) in *.
  assert (V1 : V < 2 ^ 64) by (apply (pair_val 32 ltac:(lia) (u_hi u, u_lo u)); split; assumption).
  assert (V0 : 0 < V) by (apply Z.lt_le_trans with (2 := H3); apply pow_pos; lia).
  change (SFA_Fin.SC 32 11 52) with 15373 in H5.
  assert (X0 : 0 < 2 ^ xe) by (apply pow_pos; lia).
  assert (E : m / 2 ^ 1074 = V * 2 ^ xe / 2 ^ 16447) by (apply (whole_shift 1074 15373 xe V m); [lia | lia | lia |
    exact H5]).
  clear H5. generalize dependent (m / 2 ^ 1074). intros q E.
  unfold trunc_mag. rewrite K. change (xoff honest32) with 16384. run. fold xe.
  rewrite (proj2 (Z.leb_gt (16384 + 32) xe)) by lia. run.
  set (sh := if 16384 <=? xe + 2 then 16384 + (2 * 32 - 3) - xe else 2 * 32 - 1).
  assert (Q : 0 <= sh /\ V / 2 ^ (sh + 2) = q /\ V / 2 ^ (sh + 2) < 2 ^ 32).
  { unfold sh. destruct (Z.leb_spec 16384 (xe + 2)) as [C | C].
    - replace (16384 + (2 * 32 - 3) - xe + 2) with (16447 - xe) by lia. split; [lia |].
      assert (W : V / 2 ^ (16447 - xe) = q) by (rewrite E; symmetry; apply shift_out; lia). clear E.
      split; [exact W |]. apply Z.div_lt_upper_bound; [apply pow_pos; lia |].
      rewrite <- Z.pow_add_r by lia. apply Z.lt_le_trans with (1 := V1). apply Z.pow_le_mono_r; lia.
    - change (2 * 32 - 1 + 2) with 65. split; [lia |].
      assert (W : V / 2 ^ 65 = 0) by (apply Z.div_small; split; [lia |]; apply Z.lt_trans with (1 := V1); reflexivity).
      rewrite W. split; [| reflexivity]. rewrite E, shift_out by lia. symmetry. apply Z.div_small. split; [lia |].
      apply Z.lt_le_trans with (1 := V1). apply Z.pow_le_mono_r; lia. }
  destruct Q as (Q0 & Q1 & Q2).
  assert (R : fst (if 16384 <=? xe + 2
                   then bind (ex 948 (16384 + (2 * 32 - 3))) (fun b => ex 948 (b - xe)) else ex 947 (2 * 32 - 1)) = sh)
    by (unfold sh; destruct (16384 <=? xe + 2); reflexivity).
  match goal with |- context [shr64_jam _ _ _ _ ?t] => replace t with sh by (symmetry; exact R) end.
  destruct (jam_val 32 ltac:(lia) honest32 (u_hi u) (u_lo u) sh eq_refl H1 H2 Q0) as [[P1 P2] P3].
  destruct (fst (shr64_jam honest32 32 (u_hi u) (u_lo u) sh)) as [th tl]. cbn [fst snd] in P1, P2. run.
  fold V in P3. f_equal. rewrite put_words; [| exact P1 | exact P2 |]; rewrite P3, quarter by exact Q0; assumption.
Qed.

(* ---- the step ---- *)

Lemma whole_part (f : b64) : BinarySingleNaN.Btrunc f = Ztrunc (BinarySingleNaN.B2R f).
Proof.
  apply eq_IZR. rewrite BinarySingleNaN.Btrunc_correct by exact prec64_lt_emax.
  unfold round, scaled_mantissa, cexp, FIX_exp, F2R. cbn [Fnum Fexp Z.opp bpow]. rewrite !Rmult_1_r. reflexivity.
Qed.

Lemma whole_mag (m : Z) : Zfloor (IZR m * bpow radix2 (-1074)) = m / 2 ^ 1074.
Proof.
  change (-1074) with (- (1074)). rewrite bpow_opp, bp by lia. apply Zfloor_div. apply Z.pow_nonzero; lia.
Qed.

Theorem place_same (p : Z) (f : b64) : stands p f -> BinarySingleNaN.is_finite f = true ->
  BinarySingleNaN.Btrunc f < 2 ^ 32 -> s_idx whole_steps p = s_idx ieee_steps f.
Proof.
  intros [Pp Ep] F H. subst f. change (Z.to_nat (wtrunc p) = Z.to_nat (BinarySingleNaN.Btrunc (num64 p))).
  rewrite whole_part in *. unfold num64 in *.
  pose proof (read 32 11 52 lim64 P64 E64 X64 honest32 p fair_32 Pp) as R.
  unfold wtrunc, trunc_words. run.
  set (u := fst (unpack honest32 32 11 52 (p / 2 ^ 32) (p mod 2 ^ 32))) in *.
  destruct R as [Ku Du | s Ku Du Su Eu | s Ku Du Su Eu | s m e Bd Ku Du Su Eu Pu Fu Vu].
  - exfalso. rewrite Du in F. discriminate F.
  - exfalso. rewrite Du in F. discriminate F.
  - rewrite Du. cbn [BinarySingleNaN.B2R]. rewrite Ztrunc_IZR.
    unfold trunc_mag. rewrite Ku. run. destruct (u_sg u =? 0); reflexivity.
  - change (SFA_Flocq.EMN 11 52) with (-1074) in Vu. set (M := mag 11 52 p) in *. rewrite Su in Vu. unfold signed in Vu.
    pose proof (bpow_gt_0 radix2 (-1074)) as B0.
    match type of H with Ztrunc ?b < _ => assert (V : b = (IZR (if (if s then 1 else 0) =? 0 then M else - M) *
      bpow radix2 (-1074))%R) by exact Vu end.
    rewrite V in *. clear V Vu. rewrite Su. destruct s; cbn [Z.eqb] in *.
    + assert (T : Ztrunc (IZR (- M) * bpow radix2 (-1074)) <= 0).
      { rewrite <- (Ztrunc_IZR 0). apply Ztrunc_le. rewrite opp_IZR. apply (IZR_lt 0) in Pu. nra. }
      destruct (fst (trunc_mag honest32 32 u)) as [ov mg]. rewrite Ku. run. lia.
    + assert (N0 : (0 <= IZR M * bpow radix2 (-1074))%R) by (apply (IZR_lt 0) in Pu; nra).
      rewrite Ztrunc_floor, whole_mag in * by exact N0.
      assert (X : u_xe u <= 16415).
      { destruct Fu as (_ & _ & F3 & F4 & F5 & _). change (SFA_Fin.SC 32 11 52) with 15373 in F5.
        pose proof (small_exp 1074 15373 _ _ M ltac:(lia) ltac:(lia) F4 F5 F3 H). lia. }
      pose proof (mag_whole u M Ku Fu X) as W. rewrite W. rewrite Ku. run. reflexivity.
Qed.
