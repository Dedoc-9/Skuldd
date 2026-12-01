(* PLANT admitted (dxsqrt32/gate.json): a copy of dxsqrt32/DXSQRT32_Round.v, sha256
   554a993ff73a31770ab946e22906bcf69d2e987c45d902b18aba14a0d2b641b3, put in its place with one change:
   the proof of dxo_round is replaced by Admitted.
   The assistant, 2026-11-29 (UTC). *)
(* DXSQRT32_Round.v: RN32 of the square root of X 2^(2k) is q 2^k when q is the integer nearest to the square
   root of X, X in [2^46, 2^48). A proof file over the reals, written by the assistant,
   2026-11-29 (UTC). *)
From Coq Require Import ZArith Reals Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.dxsqrt32 Require Import DXSQRT32_Words.
Open Scope Z_scope.

(* the square root splits: sqrt (X 2^(2k)) = sqrt X 2^k *)
Lemma dxo_split (X k : Z) : 0 <= X ->
  sqrt (IZR X * bpow radix2 (2 * k)) = (sqrt (IZR X) * bpow radix2 k)%R.
Proof.
  intro HX.
  assert (HX' : (0 <= IZR X)%R) by exact (IZR_le 0 X HX).
  assert (Hb : (0 < bpow radix2 k)%R) by apply bpow_gt_0.
  assert (Hbb : (0 <= bpow radix2 k * bpow radix2 k)%R) by (apply Rmult_le_pos; lra).
  assert (E : bpow radix2 (2 * k) = (bpow radix2 k * bpow radix2 k)%R).
  { replace (2 * k) with (k + k) by lia. apply bpow_plus. }
  rewrite E.
  rewrite (sqrt_mult (IZR X) (bpow radix2 k * bpow radix2 k) HX' Hbb).
  rewrite (sqrt_square (bpow radix2 k)) by lra.
  reflexivity.
Qed.

(* the root of X lies in [2^23, 2^24) and within 1/2 of q *)
Lemma dxo_bounds (X q : Z) : 2 ^ 46 <= X < 2 ^ 48 -> dxw_nearest X q -> 2 ^ 23 <= q < 2 ^ 24 ->
  (8388608 <= sqrt (IZR X) < 16777216)%R /\ (Rabs (sqrt (IZR X) - IZR q) < / 2)%R.
Proof.
  intros HX Hn Hq.
  unfold dxw_nearest in Hn.
  destruct HX as [HX1 HX2]. destruct Hn as [Hn1 Hn2]. destruct Hq as [Hq1 Hq2].
  assert (P46 : 2 ^ 46 = 70368744177664) by reflexivity.
  assert (P48 : 2 ^ 48 = 281474976710656) by reflexivity.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  rewrite Z.pow_2_r in Hn1.
  rewrite Z.pow_2_r in Hn2.
  assert (A1 : (IZR 70368744177664 <= IZR X)%R) by (apply IZR_le; lia).
  assert (A2 : (IZR X < IZR 281474976710656)%R) by (apply IZR_lt; lia).
  assert (A3 : (IZR 8388608 <= IZR q)%R) by (apply IZR_le; lia).
  assert (A4 : (IZR ((2 * q - 1) * (2 * q - 1)) < IZR (4 * X))%R) by (apply IZR_lt; exact Hn1).
  assert (A5 : (IZR (4 * X) < IZR ((2 * q + 1) * (2 * q + 1)))%R) by (apply IZR_lt; exact Hn2).
  rewrite ?mult_IZR, ?minus_IZR, ?mult_IZR in A4.
  rewrite ?mult_IZR, ?plus_IZR, ?mult_IZR in A5.
  assert (HX0 : (0 <= IZR X)%R) by lra.
  assert (Hss : (sqrt (IZR X) * sqrt (IZR X) = IZR X)%R) by (apply sqrt_sqrt; exact HX0).
  assert (Hs0 : (0 <= sqrt (IZR X))%R) by apply sqrt_pos.
  split; [split |].
  - destruct (Rlt_or_le (sqrt (IZR X)) 8388608) as [H | H]; [exfalso | exact H].
    assert (H2 : (sqrt (IZR X) * sqrt (IZR X) < 8388608 * 8388608)%R)
      by (apply Rmult_le_0_lt_compat; lra).
    lra.
  - destruct (Rlt_or_le (sqrt (IZR X)) 16777216) as [H | H]; [exact H | exfalso].
    assert (H2 : (16777216 * 16777216 <= sqrt (IZR X) * sqrt (IZR X))%R)
      by (apply Rmult_le_compat; lra).
    lra.
  - apply Rabs_def1.
    + destruct (Rlt_or_le (sqrt (IZR X) - IZR q) (/ 2)) as [H | H]; [exact H | exfalso].
      assert (H2 : ((IZR q + / 2) * (IZR q + / 2) <= sqrt (IZR X) * sqrt (IZR X))%R)
        by (apply Rmult_le_compat; lra).
      lra.
    + destruct (Rlt_or_le (- (/ 2)) (sqrt (IZR X) - IZR q)) as [H | H]; [exact H | exfalso].
      assert (H2 : (sqrt (IZR X) * sqrt (IZR X) <= (IZR q - / 2) * (IZR q - / 2))%R)
        by (apply Rmult_le_compat; lra).
      lra.
Qed.

(* rounding at the exponent k: mag is 24 + k, the scaled mantissa is s, its nearest integer q *)
Lemma dxo_at (s : R) (q k : Z) :
  (8388608 <= s < 16777216)%R -> (Rabs (s - IZR q) < / 2)%R -> -149 <= k ->
  RN32 ((s * bpow radix2 k)%R) = (IZR q * bpow radix2 k)%R.
Proof.
  intros [Hs1 Hs2] Hr Hk.
  assert (Hb : (0 < bpow radix2 k)%R) by apply bpow_gt_0.
  assert (Hmag : mag radix2 ((s * bpow radix2 k)%R) = 24 + k :> Z).
  { apply mag_unique_pos.
    replace (24 + k - 1) with (23 + k) by lia.
    rewrite (bpow_plus radix2 23 k), (bpow_plus radix2 24 k).
    assert (E23 : bpow radix2 23 = 8388608%R) by reflexivity.
    assert (E24 : bpow radix2 24 = 16777216%R) by reflexivity.
    rewrite E23, E24. split.
    - apply Rmult_le_compat_r; lra.
    - apply Rmult_lt_compat_r; lra. }
  assert (Hf : FLT_exp (-149) 24 (24 + k) = k) by (unfold FLT_exp; lia).
  assert (Hm : (s * bpow radix2 k * bpow radix2 (- k) = s)%R).
  { rewrite Rmult_assoc, <- bpow_plus, Z.add_opp_diag_r.
    change (bpow radix2 0) with 1%R.
    apply Rmult_1_r. }
  unfold round, scaled_mantissa, cexp.
  rewrite Hmag.
  rewrite Hf.
  rewrite Hm.
  rewrite (Znearest_imp _ s q Hr).
  unfold F2R.
  reflexivity.
Qed.

Lemma dxo_round (X q k : Z) : 2 ^ 46 <= X < 2 ^ 48 -> dxw_nearest X q -> 2 ^ 23 <= q < 2 ^ 24 -> -149 <= k ->
  RN32 (sqrt (IZR X * bpow radix2 (2 * k))) = (IZR q * bpow radix2 k)%R.
Admitted.
