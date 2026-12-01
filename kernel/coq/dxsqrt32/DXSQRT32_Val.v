(* DXSQRT32_Val.v: the value of a pattern (dx_val) through its fields, the value of a result pattern and of canon P,
   and the uniqueness of an answer. A proof file of layer R (reals), written by the assistant,
   2026-11-29 (UTC). *)
From Coq Require Import ZArith Reals Lia Lra.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel DXSQRT32_Statement DXSQRT32_Dec DXSQRT32_Words.
Open Scope Z_scope.

Lemma dxv_val_dx (u : Z) : dx_val u = dxd_val32 (dxd_dec32 u).
Proof. unfold dx_val, dxd_val32, dxd_dec32. reflexivity. Qed.

(* the fields of a pattern below 2^31: sign false, fraction u mod 2^23, exponent u / 2^23 *)
Lemma dxv_split_pos (u : Z) : 0 <= u < 2147483648 ->
  dxd_split32 u = (false, u mod 2 ^ 23, u / 2 ^ 23).
Proof.
  intro Hu.
  assert (Hd : 0 <= u / 2 ^ 23 < 2 ^ 8).
  { rewrite dxd_p23, dxd_p8. split.
    - apply Z.div_pos; lia.
    - apply Z.div_lt_upper_bound; lia. }
  unfold dxd_split32.
  change (Bits.split_bits 23 8 u) with (Z.leb 2147483648 u, u mod 2 ^ 23, (u / 2 ^ 23) mod 2 ^ 8).
  rewrite (Z.mod_small (u / 2 ^ 23) (2 ^ 8) Hd).
  rewrite (proj2 (Z.leb_gt 2147483648 u)) by lia.
  reflexivity.
Qed.

Lemma dxv_core_val (b : Z) : dx_core b ->
  dx_val b = (IZR (dxd_mant (b mod 2 ^ 23) (b / 2 ^ 23)) * bpow radix2 (Z.max (b / 2 ^ 23) 1 - 150))%R.
Proof.
  unfold dx_core. intro Hb.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  assert (Hd : 0 <= b / 2 ^ 23 < 255).
  { rewrite P23. split.
    - apply Z.div_pos; lia.
    - apply Z.div_lt_upper_bound; lia. }
  assert (Hm : 0 <= b mod 2 ^ 23 < 2 ^ 23).
  { apply Z.mod_pos_bound. rewrite P23. lia. }
  destruct (dxd_split_info b false (b mod 2 ^ 23) (b / 2 ^ 23) (dxv_split_pos b ltac:(lia))) as (_ & _ & Hf).
  rewrite dxv_val_dx, dxd_val, Hf.
  destruct (dxd_dec_fin false (b mod 2 ^ 23) (b / 2 ^ 23) Hm Hd) as (_ & _ & _ & Hv).
  rewrite Hv. reflexivity.
Qed.

Lemma dxv_result_val (E q : Z) : 0 <= E <= 253 -> 2 ^ 23 <= q < 2 ^ 24 ->
  dx_val (E * 2 ^ 23 + q) = (IZR q * bpow radix2 (E - 149))%R.
Proof.
  intros HE Hq.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  assert (P24 : 2 ^ 24 = 16777216) by reflexivity.
  assert (Hc : dx_core (E * 2 ^ 23 + q)) by (unfold dx_core; rewrite P23; lia).
  rewrite (dxv_core_val _ Hc).
  assert (Hdm : (E * 2 ^ 23 + q) / 2 ^ 23 = E + 1 /\ (E * 2 ^ 23 + q) mod 2 ^ 23 = q - 8388608).
  { rewrite P23. rewrite P23, P24 in Hq. clear Hc. Z.div_mod_to_equations. lia. }
  destruct Hdm as [Hdiv Hmod].
  rewrite Hdiv, Hmod.
  unfold dxd_mant.
  rewrite (proj2 (Z.eqb_neq (E + 1) 0)) by lia.
  rewrite Z.max_l by lia.
  replace (q - 8388608 + 2 ^ 23) with q by lia.
  replace (E + 1 - 150) with (E - 149) by lia.
  reflexivity.
Qed.

Lemma dxv_scale1 (q : Z) : (IZR q * bpow radix2 23 = IZR (2 * q) * bpow radix2 22)%R.
Proof.
  rewrite mult_IZR.
  change (bpow radix2 23) with 8388608%R.
  change (bpow radix2 22) with 4194304%R.
  ring.
Qed.

Lemma dxv_scale2 (q : Z) : (IZR q * bpow radix2 24 = IZR (4 * q) * bpow radix2 22)%R.
Proof.
  rewrite mult_IZR.
  change (bpow radix2 24) with 16777216%R.
  change (bpow radix2 22) with 4194304%R.
  ring.
Qed.

Lemma dxv_canon (P : Z) : 2 ^ 24 <= P < 2 ^ 26 -> P mod 2 = 0 -> (2 ^ 25 <= P -> P mod 4 = 0) ->
  dx_val (canon P) = (IZR P * bpow radix2 22)%R.
Proof.
  intros HP H2 H4.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  assert (P24 : 2 ^ 24 = 16777216) by reflexivity.
  assert (P25 : 2 ^ 25 = 33554432) by reflexivity.
  assert (P26 : 2 ^ 26 = 67108864) by reflexivity.
  assert (PW : W = 4294967296) by reflexivity.
  unfold canon. cbv zeta.
  rewrite (dxw_shr P 25) by lia.
  rewrite P25.
  destruct (Z.lt_ge_cases P 33554432) as [HA | HB].
  - (* P below 2^25: hi = 0, the pattern 172 * 2^23 + P / 2 *)
    rewrite (Z.div_small P 33554432) by lia.
    assert (A1 : add 1 0 = 1) by reflexivity.
    assert (A2 : add 172 0 = 172) by reflexivity.
    rewrite A1, A2.
    rewrite (dxw_shr P 1) by lia.
    rewrite (dxw_shl_id 172 23) by lia.
    replace (2 ^ 1) with 2 by reflexivity.
    assert (Hq : 8388608 <= P / 2 < 16777216) by (Z.div_mod_to_equations; lia).
    assert (He : P = 2 * (P / 2)) by (Z.div_mod_to_equations; lia).
    rewrite (dxw_add (P / 2) (172 * 2 ^ 23)) by lia.
    rewrite (Z.add_comm (P / 2) (172 * 2 ^ 23)).
    rewrite (dxv_result_val 172 (P / 2)) by lia.
    replace (172 - 149) with 23 by reflexivity.
    rewrite (dxv_scale1 (P / 2)).
    rewrite <- He. reflexivity.
  - (* P at least 2^25: hi = 1, the pattern 173 * 2^23 + P / 4 *)
    assert (Hd : P / 33554432 = 1) by (Z.div_mod_to_equations; lia).
    rewrite Hd.
    assert (A1 : add 1 1 = 2) by reflexivity.
    assert (A2 : add 172 1 = 173) by reflexivity.
    rewrite A1, A2.
    rewrite (dxw_shr P 2) by lia.
    rewrite (dxw_shl_id 173 23) by lia.
    replace (2 ^ 2) with 4 by reflexivity.
    assert (H4' : P mod 4 = 0) by (apply H4; lia).
    assert (Hq : 8388608 <= P / 4 < 16777216) by (Z.div_mod_to_equations; lia).
    assert (He : P = 4 * (P / 4)) by (Z.div_mod_to_equations; lia).
    rewrite (dxw_add (P / 4) (173 * 2 ^ 23)) by lia.
    rewrite (Z.add_comm (P / 4) (173 * 2 ^ 23)).
    rewrite (dxv_result_val 173 (P / 4)) by lia.
    replace (173 - 149) with 24 by reflexivity.
    rewrite (dxv_scale2 (P / 4)).
    rewrite <- He. reflexivity.
Qed.

(* ---- uniqueness: a core pattern is fixed by its value ---- *)
Lemma dxv_bpow_nz (e : Z) : (bpow radix2 e <> 0)%R.
Proof.
  intro Hz. pose proof (bpow_gt_0 radix2 e) as G. rewrite Hz in G. exact (Rlt_irrefl 0%R G).
Qed.

(* a smaller exponent with a significand below 2^24 cannot equal a larger one with a significand of 2^23 or more *)
Lemma dxv_lt_case (m1 e1 m2 e2 : Z) : e1 < e2 -> 2 ^ 23 <= m2 -> m1 < 2 ^ 24 ->
  (IZR m1 * bpow radix2 e1 = IZR m2 * bpow radix2 e2)%R -> False.
Proof.
  intros He Hm2 Hm1 H.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  assert (P24 : 2 ^ 24 = 16777216) by reflexivity.
  assert (Hb : (bpow radix2 e2 = bpow radix2 e1 * bpow radix2 (e2 - e1))%R).
  { rewrite <- bpow_plus. replace (e1 + (e2 - e1)) with e2 by ring. reflexivity. }
  assert (Hd : (bpow radix2 1 <= bpow radix2 (e2 - e1))%R) by (apply bpow_le; lia).
  assert (B1 : bpow radix2 1 = 2%R) by reflexivity.
  rewrite B1 in Hd.
  rewrite Hb in H.
  assert (H' : IZR m1 = (IZR m2 * bpow radix2 (e2 - e1))%R).
  { apply (Rmult_eq_reg_r (bpow radix2 e1)).
    - rewrite H. ring.
    - apply dxv_bpow_nz. }
  assert (Hm2r : (8388608 <= IZR m2)%R) by (apply IZR_le; lia).
  assert (Hm1r : (IZR m1 < 16777216)%R) by (apply IZR_lt; lia).
  assert (Hprod : (8388608 * 2 <= IZR m2 * bpow radix2 (e2 - e1))%R).
  { apply Rmult_le_compat; lra. }
  rewrite H' in Hm1r.
  lra.
Qed.

Lemma dxv_fl_inj (m1 e1 m2 e2 : Z) :
  m1 < 2 ^ 24 -> m2 < 2 ^ 24 -> -149 <= e1 -> -149 <= e2 ->
  (-149 < e1 -> 2 ^ 23 <= m1) -> (-149 < e2 -> 2 ^ 23 <= m2) ->
  (IZR m1 * bpow radix2 e1 = IZR m2 * bpow radix2 e2)%R -> m1 = m2 /\ e1 = e2.
Proof.
  intros A1 A2 C1 C2 B1 B2 H.
  destruct (Z.lt_total e1 e2) as [L | [Ee | L]].
  - exfalso. exact (dxv_lt_case m1 e1 m2 e2 L (B2 ltac:(lia)) A1 H).
  - subst e2. split; [| reflexivity].
    apply eq_IZR. apply (Rmult_eq_reg_r (bpow radix2 e1)); [exact H | apply dxv_bpow_nz].
  - exfalso. exact (dxv_lt_case m2 e2 m1 e1 L (B1 ltac:(lia)) A2 (eq_sym H)).
Qed.

(* a core pattern as its fields and its value *)
Lemma dxv_fields (r : Z) : dx_core r -> exists d f m : Z,
  r = 8388608 * d + f /\ 0 <= f < 8388608 /\ 0 <= d <= 254 /\
  ((d = 0 /\ m = f) \/ (1 <= d /\ m = f + 8388608)) /\
  dx_val r = (IZR m * bpow radix2 (Z.max d 1 - 150))%R.
Proof.
  intro H.
  pose proof (dxv_core_val r H) as V.
  unfold dx_core in H.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  exists (r / 2 ^ 23), (r mod 2 ^ 23), (dxd_mant (r mod 2 ^ 23) (r / 2 ^ 23)).
  assert (Q : r = 8388608 * (r / 2 ^ 23) + r mod 2 ^ 23).
  { rewrite P23. apply Z.div_mod. lia. }
  assert (Fm : 0 <= r mod 2 ^ 23 < 8388608).
  { rewrite P23. apply Z.mod_pos_bound. lia. }
  assert (Fd : 0 <= r / 2 ^ 23 <= 254).
  { rewrite P23. split.
    - apply Z.div_pos; lia.
    - assert (L : r / 8388608 < 255) by (apply Z.div_lt_upper_bound; lia). lia. }
  split; [exact Q |]. split; [exact Fm |]. split; [exact Fd |]. split; [| exact V].
  unfold dxd_mant. destruct (Z.eqb_spec (r / 2 ^ 23) 0) as [Ez | Ez].
  - left. split; [exact Ez | reflexivity].
  - right. split; [lia | reflexivity].
Qed.

Lemma dxv_inj (r1 r2 : Z) : dx_core r1 -> dx_core r2 -> dx_val r1 = dx_val r2 -> r1 = r2.
Proof.
  intros H1 H2 V.
  destruct (dxv_fields r1 H1) as (d1 & f1 & m1 & Q1 & F1 & D1 & M1 & V1).
  destruct (dxv_fields r2 H2) as (d2 & f2 & m2 & Q2 & F2 & D2 & M2 & V2).
  rewrite V1, V2 in V.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  assert (P24 : 2 ^ 24 = 16777216) by reflexivity.
  destruct M1 as [[A1 B1] | [A1 B1]]; destruct M2 as [[A2 B2] | [A2 B2]];
    (assert (X : m1 = m2 /\ Z.max d1 1 - 150 = Z.max d2 1 - 150)
       by (apply dxv_fl_inj; try exact V; lia);
     destruct X as [Em Ee]; lia).
Qed.

Theorem dxv_unique : DX_ANSWER_UNIQUE.
Proof.
  unfold DX_ANSWER_UNIQUE, dx_answer. intros b r1 r2 _ [Hr1 V1] [Hr2 V2].
  apply dxv_inj.
  - unfold dx_core. lia.
  - unfold dx_core. lia.
  - exact (eq_trans V1 (eq_sym V2)).
Qed.
