(* DXSQRT32_Main.v: the six theorems of S2 (a) and beyond it that need the value of a pattern: K1b's word is the
   pattern of RN32 of the square root, so is K2b's on an accepted proposal and on any proposal, canon P has the
   value P 2^22, and the decision accepts exactly the proposals within 1 of the answer. A proof file over the reals,
   written by the assistant, 2026-11-29 (UTC). *)
From Coq Require Import ZArith Reals Lia Lra.
From Flocq Require Import Core.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel DXSQRT32_Statement DXSQRT32_Words DXSQRT32_Norm DXSQRT32_Root
  DXSQRT32_Decide DXSQRT32_Val DXSQRT32_Round DXSQRT32_Indep.
Open Scope Z_scope.

(* 2^n as an integer and as a power of the radix *)
Lemma dxm_izr_pow (n : Z) : 0 <= n -> IZR (2 ^ n) = bpow radix2 n.
Proof.
  intro Hn.
  destruct n as [| p | p].
  - reflexivity.
  - reflexivity.
  - first [lia | (exfalso; apply Hn; reflexivity)].
Qed.

(* m 2^(e - 150) = (P 2^22) 2^(2 (E - 149)) when m 2^(e + 126) = P 2^(2 E) *)
Lemma dxm_val_shift (m e P E : Z) : 0 <= e + 126 -> 0 <= E ->
  m * 2 ^ (e + 126) = P * 2 ^ (2 * E) ->
  (IZR m * bpow radix2 (e - 150) = IZR (P * 2 ^ 22) * bpow radix2 (2 * (E - 149)))%R.
Proof.
  intros He HE Hid.
  assert (H : (IZR m * bpow radix2 (e + 126) = IZR P * bpow radix2 (2 * E))%R).
  { rewrite <- (dxm_izr_pow (e + 126) He).
    rewrite <- (dxm_izr_pow (2 * E)) by lia.
    rewrite <- !mult_IZR.
    exact (f_equal IZR Hid). }
  replace (e - 150) with (e + 126 + (-276)) by lia.
  replace (2 * (E - 149)) with (2 * E + (-298)) by lia.
  rewrite (bpow_plus radix2 (e + 126) (-276)).
  rewrite (bpow_plus radix2 (2 * E) (-298)).
  rewrite mult_IZR.
  rewrite (dxm_izr_pow 22) by lia.
  assert (Hb : (bpow radix2 22 * bpow radix2 (-298) = bpow radix2 (-276))%R).
  { rewrite <- bpow_plus. reflexivity. }
  rewrite <- Hb.
  transitivity ((IZR m * bpow radix2 (e + 126)) * (bpow radix2 22 * bpow radix2 (-298)))%R.
  - ring.
  - rewrite H. ring.
Qed.

(* the value of a core input b is (P 2^22) 2^(2 (E - 149)) *)
Lemma dxm_val_core (b : Z) : dx_core b ->
  dx_val b = (IZR (fst (norm3 b) * 2 ^ 22) * bpow radix2 (2 * (snd (norm3 b) - 149)))%R.
Proof.
  intro Hb.
  destruct (dxn_core b Hb) as (_ & HE & _ & _ & Hid).
  rewrite (dxv_core_val b Hb).
  assert (He : 0 <= Z.max (b / 2 ^ 23) 1 + 126).
  { pose proof (Z.le_max_r (b / 2 ^ 23) 1). lia. }
  assert (HE0 : 0 <= snd (norm3 b)) by lia.
  exact (dxm_val_shift _ (Z.max (b / 2 ^ 23) 1) (fst (norm3 b)) (snd (norm3 b)) He HE0 Hid).
Qed.

(* E 2^23 + q is the answer when q is the integer nearest the root of P 2^22 *)
Lemma dxm_answer_q (b q : Z) : dx_core b -> dxw_nearest (fst (norm3 b) * 2 ^ 22) q -> 2 ^ 23 <= q < 2 ^ 24 ->
  dx_answer b (snd (norm3 b) * 2 ^ 23 + q).
Proof.
  intros Hb Hn Hq.
  destruct (dxn_core b Hb) as (HP & HE & _ & _ & _).
  assert (P22 : 2 ^ 22 = 4194304) by reflexivity.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  assert (P24 : 2 ^ 24 = 16777216) by reflexivity.
  assert (P26 : 2 ^ 26 = 67108864) by reflexivity.
  assert (P46 : 2 ^ 46 = 70368744177664) by reflexivity.
  assert (P48 : 2 ^ 48 = 281474976710656) by reflexivity.
  assert (HX : 2 ^ 46 <= fst (norm3 b) * 2 ^ 22 < 2 ^ 48) by (rewrite P22, P46, P48; lia).
  assert (Hk : -149 <= snd (norm3 b) - 149) by lia.
  unfold dx_answer. split.
  - rewrite P23. lia.
  - rewrite (dxv_result_val (snd (norm3 b)) q) by lia.
    rewrite (dxm_val_core b Hb).
    symmetry.
    exact (dxo_round (fst (norm3 b) * 2 ^ 22) q (snd (norm3 b) - 149) HX Hn Hq Hk).
Qed.

(* the word E 2^23 + q as add and shl *)
Lemma dxm_word (E q : Z) : 51 <= E <= 189 -> 2 ^ 23 <= q < 2 ^ 24 -> add (shl E 23) q = E * 2 ^ 23 + q.
Proof.
  intros HE Hq.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  assert (P24 : 2 ^ 24 = 16777216) by reflexivity.
  assert (HW : W = 4294967296) by reflexivity.
  rewrite (dxw_shl_id E 23) by (rewrite ?P23; lia).
  apply dxw_add.
  rewrite P23. lia.
Qed.

Lemma dxm_k1b_core (b : Z) : dx_core b ->
  k1b_core b = snd (norm3 b) * 2 ^ 23 + k1b_q (fst (norm3 b)).
Proof.
  intro Hb.
  destruct (dxn_core b Hb) as (HP & HE & _ & H4 & _).
  destruct (dxr_k1b_n3 (fst (norm3 b)) HP H4) as [_ Hq].
  rewrite <- (dxm_word (snd (norm3 b)) (k1b_q (fst (norm3 b))) HE Hq).
  unfold k1b_core.
  destruct (norm3 b) as [P E].
  cbv beta iota delta [fst snd].
  reflexivity.
Qed.

Lemma dxm_k1b (b : Z) : dx_core b ->
  sqrt32_k1b b = snd (norm3 b) * 2 ^ 23 + k1b_q (fst (norm3 b)).
Proof.
  intro Hb.
  unfold sqrt32_k1b.
  rewrite (dxi_core_1 b Hb).
  change (1 =? 0) with false.
  cbv beta iota.
  exact (dxm_k1b_core b Hb).
Qed.

Theorem dxm_k1b_correct : DX_K1B_CORRECT.
Proof.
  unfold DX_K1B_CORRECT. intros b Hb.
  rewrite (dxm_k1b b Hb).
  destruct (dxn_core b Hb) as (HP & _ & _ & H4 & _).
  destruct (dxr_k1b_n3 (fst (norm3 b)) HP H4) as [Hn Hq].
  exact (dxm_answer_q b (k1b_q (fst (norm3 b))) Hb Hn Hq).
Qed.

Theorem dxm_k2b_decide_sound : DX_K2B_DECIDE_SOUND.
Proof.
  unfold DX_K2B_DECIDE_SOUND. intros b h Hb Hh Hok.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  destruct (dxn_core b Hb) as (HP & HE & _ & H4 & _).
  destruct (dxr_k1b_n3 (fst (norm3 b)) HP H4) as [Hn Hq].
  assert (Hq0 : 0 <= k1b_q (fst (norm3 b))) by lia.
  rewrite (dxc_result (fst (norm3 b)) h (k1b_q (fst (norm3 b))) HP Hh Hq0 Hn Hok).
  rewrite (dxm_word (snd (norm3 b)) (k1b_q (fst (norm3 b))) HE Hq).
  exact (dxm_answer_q b (k1b_q (fst (norm3 b))) Hb Hn Hq).
Qed.

Theorem dxm_k2b_any_proposal : DX_K2B_ANY_PROPOSAL.
Proof.
  unfold DX_K2B_ANY_PROPOSAL. intros b h Hb Hh.
  assert (HbW : 0 <= b < W) by (unfold dx_core in Hb; unfold W; lia).
  rewrite (dxi_independent b h HbW Hh).
  exact (dxm_k1b_correct b Hb).
Qed.

Theorem dxm_canon_exact : DX_CANON_EXACT.
Proof.
  unfold DX_CANON_EXACT. intros b Hb.
  destruct (dxn_core b Hb) as (HP & _ & H2 & H4 & _).
  exact (dxv_canon (fst (norm3 b)) HP H2 H4).
Qed.

Theorem dxm_k2b_decide_accepts : DX_K2B_DECIDE_ACCEPTS.
Proof.
  unfold DX_K2B_DECIDE_ACCEPTS. intros b h r Hb Hh Hr.
  assert (P23 : 2 ^ 23 = 8388608) by reflexivity.
  destruct (dxn_core b Hb) as (HP & HE & _ & H4 & _).
  destruct (dxr_k1b_n3 (fst (norm3 b)) HP H4) as [Hn Hq].
  assert (Hq0 : 0 <= k1b_q (fst (norm3 b))) by lia.
  assert (Hr1 : r = snd (norm3 b) * 2 ^ 23 + k1b_q (fst (norm3 b))).
  { exact (dxv_unique b r (snd (norm3 b) * 2 ^ 23 + k1b_q (fst (norm3 b))) Hb Hr
             (dxm_answer_q b (k1b_q (fst (norm3 b))) Hb Hn Hq)). }
  rewrite P23 in Hr1.
  assert (Hr2 : r - snd (norm3 b) * 8388608 = k1b_q (fst (norm3 b))) by lia.
  rewrite Hr2.
  exact (dxc_accepts (fst (norm3 b)) h (k1b_q (fst (norm3 b))) HP Hh Hq0 Hn).
Qed.

(* in the window the clamp is the identity *)
Lemma dxm_clamp_win (h : Z) : 1258291200 <= h <= 1266679807 -> dx_clampQ h = h - 1249902592.
Proof.
  intro Hh.
  assert (HW : W = 4294967296) by reflexivity.
  unfold dx_clampQ.
  rewrite (Z.mod_small (h - 1249902592) W) by lia.
  rewrite Z.max_l by lia.
  rewrite Z.min_l by lia.
  reflexivity.
Qed.

Theorem dxm_k2b_decide_accepts_in_window : DX_K2B_DECIDE_ACCEPTS_IN_WINDOW.
Proof.
  unfold DX_K2B_DECIDE_ACCEPTS_IN_WINDOW. intros b h r Hb Hh Hr.
  assert (HW : W = 4294967296) by reflexivity.
  assert (Hh' : 0 <= h < W) by lia.
  rewrite <- (dxm_clamp_win h Hh).
  exact (dxm_k2b_decide_accepts b h r Hb Hh' Hr).
Qed.
