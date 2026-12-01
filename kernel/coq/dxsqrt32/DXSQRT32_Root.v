(* DXSQRT32_Root.v: K1b's restoring square root. For P in [2^24, 2^26 - 4], k1b_q P is the integer nearest to the
   square root of P * 2^22 and lies in [2^23, 2^24). A proof file of layer I (integers only), written by the
   assistant, 2026-11-29 (UTC).
   An earlier plan of this export had the bound P < 2^26; it is false at P = 2^26 - 3, 2^26 - 2 and
   2^26 - 1, where k1b_q P = 2^24 (computed in an earlier run; under ruling SR-1 (a) that computation is not kept
   in this file). The bound here is P <= 2^26 - 4, the largest P that norm3 gives (dxr_k1b_n3 takes the hypotheses
   in the form dxn_core gives them). *)
From Coq Require Import ZArith Lia List.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel DXSQRT32_Words.
Import ListNotations.
Open Scope Z_scope.

(* ---- words ---- *)
Lemma dxr_shl_lit (a s c : Z) : 0 <= s < 32 -> c = 2 ^ s -> 0 <= a -> c * a < W -> shl a s = c * a.
Proof.
  intros Hs Hc Ha Hb. subst c.
  rewrite (dxw_shl_id a s Hs).
  - apply Z.mul_comm.
  - split.
    + apply Z.mul_nonneg_nonneg; [exact Ha | apply Z.pow_nonneg; lia].
    + rewrite Z.mul_comm. exact Hb.
Qed.

Lemma dxr_bor_lo (a g k c : Z) : 0 <= k -> c = 2 ^ k -> 0 <= g < c -> bor (c * a) g = c * a + g.
Proof.
  intros Hk Hc Hg. subst c.
  pose proof (dxw_bor_disj g a k Hk Hg) as H.
  unfold bor in *.
  rewrite Z.lor_comm, (Z.mul_comm (2 ^ k) a), H.
  apply Z.add_comm.
Qed.

Lemma dxr_band0 (a : Z) : band a 0 = 0.
Proof. unfold band. apply Z.land_0_r. Qed.

Lemma dxr_bandW (a : Z) : 0 <= a < W -> band a 4294967295 = a.
Proof.
  intro H. rewrite (dxw_band_mask a 32 4294967295) by first [reflexivity | lia].
  apply Z.mod_small. rewrite <- dxw_W. exact H.
Qed.

Lemma dxr_sub00 : sub 0 0 = 0.
Proof. reflexivity. Qed.

Lemma dxr_sub01 : sub 0 1 = 4294967295.
Proof. reflexivity. Qed.

(* ---- one restoring step ---- *)
Lemma dxr_step_eq (Y rm p : Z) :
  step (Y, rm) p =
  (bor (shl Y 1) (geu (bor (shl rm 2) p) (bor (shl Y 2) 1)),
   sub (bor (shl rm 2) p) (band (bor (shl Y 2) 1) (sub 0 (geu (bor (shl rm 2) p) (bor (shl Y 2) 1))))).
Proof. reflexivity. Qed.

Lemma dxr_step (Y rm p N : Z) : 0 <= Y < 16777216 -> 0 <= p <= 3 -> rm = N - Y * Y -> 0 <= rm <= 2 * Y ->
  exists Y1 rm1, step (Y, rm) p = (Y1, rm1) /\ rm1 = 4 * N + p - Y1 * Y1 /\ 0 <= rm1 <= 2 * Y1 /\
    2 * Y <= Y1 <= 2 * Y + 1.
Proof.
  intros HY Hp Hr Hb.
  rewrite dxr_step_eq.
  rewrite (dxr_shl_lit rm 2 4) by first [reflexivity | lia | (unfold W; lia)].
  rewrite (dxr_bor_lo rm p 2 4) by first [reflexivity | lia].
  rewrite (dxr_shl_lit Y 2 4) by first [reflexivity | lia | (unfold W; lia)].
  rewrite (dxr_bor_lo Y 1 2 4) by first [reflexivity | lia].
  rewrite (dxr_shl_lit Y 1 2) by first [reflexivity | lia | (unfold W; lia)].
  destruct (Z.lt_ge_cases (4 * rm + p) (4 * Y + 1)) as [Hlt | Hge].
  - rewrite (dxw_geu_f (4 * rm + p) (4 * Y + 1) Hlt).
    rewrite (dxr_bor_lo Y 0 1 2) by first [reflexivity | lia].
    rewrite dxr_sub00, dxr_band0.
    rewrite (dxw_sub (4 * rm + p) 0) by (unfold W; lia).
    do 2 eexists. split; [reflexivity | ].
    split; [rewrite Hr; ring | lia].
  - rewrite (dxw_geu_t (4 * rm + p) (4 * Y + 1)) by lia.
    rewrite (dxr_bor_lo Y 1 1 2) by first [reflexivity | lia].
    rewrite dxr_sub01.
    rewrite (dxr_bandW (4 * Y + 1)) by (unfold W; lia).
    rewrite (dxw_sub (4 * rm + p) (4 * Y + 1)) by (unfold W; lia).
    do 2 eexists. split; [reflexivity | ].
    split; [rewrite Hr; ring | lia].
Qed.

(* ---- the fold over any list of pairs ---- *)
Definition dxr_ext (N : Z) (l : list Z) : Z := fold_left (fun n p => 4 * n + p) l N.

Lemma dxr_bnd1 (Y Q : Z) : 0 <= Y -> 0 < Q -> (Y + 1) * (2 * Q) <= 33554432 -> Y < 16777216.
Proof.
  intros H1 H2 H3.
  assert (H4 : (Y + 1) * 2 <= (Y + 1) * (2 * Q)) by (apply Z.mul_le_mono_nonneg_l; lia).
  lia.
Qed.

Lemma dxr_bnd2 (Y Y1 Q : Z) : 0 < Q -> (Y + 1) * (2 * Q) <= 33554432 -> 0 <= Y1 <= 2 * Y + 1 ->
  (Y1 + 1) * Q <= 33554432.
Proof.
  intros H1 H2 H3.
  assert (H4 : (Y1 + 1) * Q <= (2 * Y + 2) * Q) by (apply Z.mul_le_mono_nonneg_r; lia).
  assert (H5 : (2 * Y + 2) * Q = (Y + 1) * (2 * Q)) by ring.
  lia.
Qed.

Lemma dxr_fold (l : list Z) : forall Y rm N : Z,
  Forall (fun p => 0 <= p <= 3) l -> 0 <= Y -> (Y + 1) * 2 ^ Z.of_nat (length l) <= 33554432 ->
  rm = N - Y * Y -> 0 <= rm <= 2 * Y ->
  exists Y1 rm1, fold_left step l (Y, rm) = (Y1, rm1) /\ rm1 = dxr_ext N l - Y1 * Y1 /\
    0 <= rm1 <= 2 * Y1 /\ 0 <= Y1.
Proof.
  induction l as [| a l IH]; intros Y rm N HF HY HB Hr Hb.
  - exists Y, rm. split; [reflexivity | ].
    split; [unfold dxr_ext; cbn [fold_left]; exact Hr | lia].
  - pose proof (Forall_inv HF) as Ha. pose proof (Forall_inv_tail HF) as HFl. cbv beta in Ha.
    cbn [length] in HB. rewrite Nat2Z.inj_succ, Z.pow_succ_r in HB by lia.
    pose proof (Z.pow_pos_nonneg 2 (Z.of_nat (length l)) ltac:(lia) ltac:(lia)) as HQ.
    pose proof (dxr_bnd1 Y _ HY HQ HB) as HY2.
    destruct (dxr_step Y rm a N (conj HY HY2) Ha Hr Hb) as [Y1 [rm1 [Hs [Hr1 [Hb1 HY1]]]]].
    pose proof (dxr_bnd2 Y Y1 _ HQ HB ltac:(lia)) as HB1.
    destruct (IH Y1 rm1 (4 * N + a) HFl ltac:(lia) HB1 Hr1 Hb1) as [Y2 [rm2 [H1 [H2 [H3 H4]]]]].
    exists Y2, rm2. split.
    + change (fold_left step (a :: l) (Y, rm)) with (fold_left step l (step (Y, rm) a)).
      rewrite Hs. exact H1.
    + split; [ | exact (conj H3 H4)].
      change (dxr_ext N (a :: l)) with (dxr_ext (4 * N + a) l). exact H2.
Qed.

(* ---- the pairs of P ---- *)
Definition dxr_L (P : Z) : list Z :=
  [(P / 4194304) mod 4; (P / 1048576) mod 4; (P / 262144) mod 4; (P / 65536) mod 4; (P / 16384) mod 4;
   (P / 4096) mod 4; (P / 1024) mod 4; (P / 256) mod 4; (P / 64) mod 4; (P / 16) mod 4; (P / 4) mod 4;
   (P / 1) mod 4; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0].

Lemma dxr_pair (P i a : Z) : 12 <= i <= 23 -> a = 2 ^ (2 * i - 24) ->
  band (shr P (sub (mul 2 i) 24)) 3 = (P / a) mod 4.
Proof.
  intros Hi Ha. subst a.
  rewrite (dxw_mul 2 i) by (unfold W; lia).
  rewrite (dxw_sub (2 * i) 24) by (unfold W; lia).
  rewrite (dxw_shr P (2 * i - 24)) by lia.
  rewrite (dxw_band_mask (P / 2 ^ (2 * i - 24)) 2 3) by first [reflexivity | lia].
  reflexivity.
Qed.

Lemma dxr_pairs (P : Z) : pairs_of P = dxr_L P.
Proof.
  unfold pairs_of, dxr_L. cbn [map app].
  rewrite (dxr_pair P 23 4194304) by first [reflexivity | lia].
  rewrite (dxr_pair P 22 1048576) by first [reflexivity | lia].
  rewrite (dxr_pair P 21 262144) by first [reflexivity | lia].
  rewrite (dxr_pair P 20 65536) by first [reflexivity | lia].
  rewrite (dxr_pair P 19 16384) by first [reflexivity | lia].
  rewrite (dxr_pair P 18 4096) by first [reflexivity | lia].
  rewrite (dxr_pair P 17 1024) by first [reflexivity | lia].
  rewrite (dxr_pair P 16 256) by first [reflexivity | lia].
  rewrite (dxr_pair P 15 64) by first [reflexivity | lia].
  rewrite (dxr_pair P 14 16) by first [reflexivity | lia].
  rewrite (dxr_pair P 13 4) by first [reflexivity | lia].
  rewrite (dxr_pair P 12 1) by first [reflexivity | lia].
  reflexivity.
Qed.

Lemma dxr_L_len (P : Z) : length (dxr_L P) = 24%nat.
Proof. reflexivity. Qed.

Lemma dxr_m4 (x : Z) : 0 <= x mod 4 <= 3.
Proof. pose proof (Z.mod_pos_bound x 4 ltac:(lia)). lia. Qed.

Lemma dxr_L_ok (P : Z) : Forall (fun p => 0 <= p <= 3) (dxr_L P).
Proof.
  unfold dxr_L.
  repeat (apply Forall_cons; [cbv beta; first [apply dxr_m4 | lia] | ]).
  apply Forall_nil.
Qed.

Lemma dxr_dig (P a b : Z) : 0 < a -> b = 4 * a -> 4 * (P / b) + (P / a) mod 4 = P / a.
Proof.
  intros Ha Hb. subst b.
  rewrite (Z.mul_comm 4 a).
  rewrite <- (Z.div_div P a 4) by lia.
  pose proof (Z.div_mod (P / a) 4 ltac:(lia)) as H.
  symmetry. exact H.
Qed.

Lemma dxr_ext_L (P : Z) : dxr_ext (P / 16777216) (dxr_L P) = P * 16777216.
Proof.
  unfold dxr_ext, dxr_L. cbn [fold_left].
  rewrite (dxr_dig P 4194304 16777216) by lia.
  rewrite (dxr_dig P 1048576 4194304) by lia.
  rewrite (dxr_dig P 262144 1048576) by lia.
  rewrite (dxr_dig P 65536 262144) by lia.
  rewrite (dxr_dig P 16384 65536) by lia.
  rewrite (dxr_dig P 4096 16384) by lia.
  rewrite (dxr_dig P 1024 4096) by lia.
  rewrite (dxr_dig P 256 1024) by lia.
  rewrite (dxr_dig P 64 256) by lia.
  rewrite (dxr_dig P 16 64) by lia.
  rewrite (dxr_dig P 4 16) by lia.
  rewrite (dxr_dig P 1 4) by lia.
  rewrite Z.div_1_r.
  ring.
Qed.

(* ---- K1b ---- *)
Lemma dxr_k1b (P : Z) : 2 ^ 24 <= P <= 2 ^ 26 - 4 ->
  dxw_nearest (P * 2 ^ 22) (k1b_q P) /\ 2 ^ 23 <= k1b_q P < 2 ^ 24.
Proof.
  intro HP.
  change (2 ^ 24) with 16777216 in HP |- *. change (2 ^ 26) with 67108864 in HP.
  change (2 ^ 22) with 4194304. change (2 ^ 23) with 8388608.
  assert (HT : 1 <= P / 16777216 <= 3) by (Z.div_mod_to_equations; lia).
  assert (E0 : sub (shr P 24) 1 = P / 16777216 - 1).
  { rewrite (dxw_shr P 24) by lia. change (2 ^ 24) with 16777216. apply dxw_sub. unfold W. lia. }
  unfold k1b_q. cbv beta.
  rewrite E0, (dxr_pairs P).
  assert (HL : (1 + 1) * 2 ^ Z.of_nat (length (dxr_L P)) <= 33554432).
  { rewrite dxr_L_len. change ((1 + 1) * 2 ^ Z.of_nat 24) with 33554432. lia. }
  assert (Hr0 : P / 16777216 - 1 = P / 16777216 - 1 * 1) by ring.
  assert (Hb0 : 0 <= P / 16777216 - 1 <= 2 * 1) by lia.
  destruct (dxr_fold (dxr_L P) 1 (P / 16777216 - 1) (P / 16777216) (dxr_L_ok P) ltac:(lia) HL Hr0 Hb0)
    as [Y [rm [Hf [Hr [Hb HY]]]]].
  rewrite Hf. cbv beta iota.
  clear Hf HL Hr0 Hb0 E0 HT.
  rewrite (dxr_ext_L P) in Hr.
  assert (HYhi : Y <= 33554430).
  { destruct (Z.le_gt_cases Y 33554430) as [h | h]; [exact h | exfalso].
    assert (33554431 * 33554431 <= Y * Y) by (apply Z.mul_le_mono_nonneg; lia).
    lia. }
  assert (HYlo : 16777216 <= Y).
  { destruct (Z.le_gt_cases 16777216 Y) as [h | h]; [exact h | exfalso].
    assert (Y * Y <= 16777215 * 16777215) by (apply Z.mul_le_mono_nonneg; lia).
    lia. }
  rewrite (dxw_add Y 1) by (unfold W; lia).
  rewrite (dxw_shr (Y + 1) 1) by lia.
  change (2 ^ 1) with 2.
  pose proof (Z.div_mod (Y + 1) 2 ltac:(lia)) as Hd.
  pose proof (Z.mod_pos_bound (Y + 1) 2 ltac:(lia)) as Hm.
  set (q := (Y + 1) / 2) in *. set (r := (Y + 1) mod 2) in *.
  clearbody q r.
  assert (HYq : Y = 2 * q + r - 1) by lia.
  subst Y.
  unfold dxw_nearest. rewrite !Z.pow_2_r.
  assert (Hr01 : r = 0 \/ r = 1) by lia.
  destruct Hr01 as [-> | ->].
  - first [lia | nia].
  - first [lia | nia].
Qed.

(* the same, with the hypotheses in the form dxn_core gives them *)
Lemma dxr_k1b_n3 (P : Z) : 2 ^ 24 <= P < 2 ^ 26 -> (2 ^ 25 <= P -> P mod 4 = 0) ->
  dxw_nearest (P * 2 ^ 22) (k1b_q P) /\ 2 ^ 23 <= k1b_q P < 2 ^ 24.
Proof.
  intros H1 H2. apply dxr_k1b.
  change (2 ^ 24) with 16777216 in H1 |- *. change (2 ^ 26) with 67108864 in H1 |- *.
  change (2 ^ 25) with 33554432 in H2.
  destruct (Z.le_gt_cases 33554432 P) as [h | h].
  - specialize (H2 h). Z.div_mod_to_equations. lia.
  - lia.
Qed.
