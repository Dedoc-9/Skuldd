(* DXSQRT32_Decide.v: K2b's integer decision k2b_decide as integer arithmetic. A proof file of layer I (integers
   only), written by the assistant, 2026-11-29 (UTC).
   Exports: dxc_ok_bit (DX_DECIDE_OK_BIT), dxc_disclosed (DX_K2B_CLAMP_DISCLOSED), dxc_accepts, dxc_result.
   The way: Q = dx_clampQ h; the words of the decision are the 64-bit difference R + 3 Q - 3 (R = P 2^22 - Q^2) in
   two halves; it is accepted exactly when -3 Q + 3 <= R <= 3 Q + 2, and then its result is Q - 1, Q or Q + 1,
   whichever is the integer nearest to the square root of P 2^22. *)
From Coq Require Import ZArith Lia.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel DXSQRT32_Statement DXSQRT32_Words.
Open Scope Z_scope.

(* ---- small word facts ---- *)

Lemma dxc_ltu01 (a b : Z) : 0 <= ltu a b <= 1.
Proof. unfold ltu. destruct (a <? b); lia. Qed.

Lemma dxc_band_vals : band 1 1 = 1 /\ band 1 0 = 0 /\ band 0 1 = 0 /\ band 0 0 = 0.
Proof. split; [reflexivity | split; [reflexivity | split; reflexivity]]. Qed.

Lemma dxc_band_bit (a b c : Z) : band (eqw a 0) (ltu b c) = 0 \/ band (eqw a 0) (ltu b c) = 1.
Proof.
  destruct dxc_band_vals as [V11 [V10 [V01 V00]]].
  destruct (Z.eq_dec a 0) as [Ha | Ha]; destruct (Z.lt_ge_cases b c) as [Hb | Hb].
  - rewrite (dxw_eqw_t a 0 Ha). rewrite (dxw_ltu_t b c) by lia. rewrite V11. right; reflexivity.
  - rewrite (dxw_eqw_t a 0 Ha). rewrite (dxw_ltu_f b c) by lia. rewrite V10. left; reflexivity.
  - rewrite (dxw_eqw_f a 0 Ha). rewrite (dxw_ltu_t b c) by lia. rewrite V01. left; reflexivity.
  - rewrite (dxw_eqw_f a 0 Ha). rewrite (dxw_ltu_f b c) by lia. rewrite V00. left; reflexivity.
Qed.

Lemma dxc_band_ok (a b c : Z) : band (eqw a 0) (ltu b c) = 1 <-> a = 0 /\ b < c.
Proof.
  destruct dxc_band_vals as [V11 [V10 [V01 V00]]].
  destruct (Z.eq_dec a 0) as [Ha | Ha]; destruct (Z.lt_ge_cases b c) as [Hb | Hb].
  - rewrite (dxw_eqw_t a 0 Ha). rewrite (dxw_ltu_t b c) by lia. rewrite V11. split; intro; lia.
  - rewrite (dxw_eqw_t a 0 Ha). rewrite (dxw_ltu_f b c) by lia. rewrite V10. split; intro; lia.
  - rewrite (dxw_eqw_f a 0 Ha). rewrite (dxw_ltu_t b c) by lia. rewrite V01. split; intro; lia.
  - rewrite (dxw_eqw_f a 0 Ha). rewrite (dxw_ltu_f b c) by lia. rewrite V00. split; intro; lia.
Qed.

(* the sum of two words and its carry *)
Lemma dxc_carry (a b : Z) : 0 <= a < W -> 0 <= b < W -> add a b + W * ltu (add a b) a = a + b.
Proof.
  intros Ha Hb. destruct (Z.lt_ge_cases (a + b) W) as [H | H].
  - rewrite (dxw_add a b) by lia. rewrite (dxw_ltu_f (a + b) a) by lia. lia.
  - assert (E : add a b = a + b - W).
    { unfold add, u32.
      assert (E1 : (a + b - W + 1 * W) mod W = (a + b - W) mod W) by (apply Z.mod_add; unfold W; lia).
      replace (a + b - W + 1 * W) with (a + b) in E1 by ring.
      rewrite E1. apply Z.mod_small. lia. }
    rewrite E. rewrite (dxw_ltu_t (a + b - W) a) by lia. lia.
Qed.

(* the difference of two words and its borrow *)
Lemma dxc_borrow (a b : Z) : 0 <= a < W -> 0 <= b < W -> sub a b = a - b + W * ltu a b.
Proof.
  intros Ha Hb. destruct (Z.lt_ge_cases a b) as [H | H].
  - rewrite (dxw_ltu_t a b) by lia. rewrite (dxw_sub_wrap a b) by lia. lia.
  - rewrite (dxw_ltu_f a b) by lia. rewrite (dxw_sub a b) by lia. lia.
Qed.

(* the high word of a difference, a borrow taken off *)
Lemma dxc_sub2 (a b c : Z) : 0 <= a < W -> 0 <= b < W -> 0 <= c <= 1 ->
  (0 <= a - b - c -> sub (sub a b) c = a - b - c) /\ (a - b - c < 0 -> sub (sub a b) c = a - b - c + W).
Proof.
  intros Ha Hb Hc. destruct (Z.lt_ge_cases a b) as [H | H].
  - rewrite (dxw_sub_wrap a b) by lia. rewrite (dxw_sub (a - b + W) c) by lia.
    split; intro H2; lia.
  - rewrite (dxw_sub a b) by lia. split; intro H2.
    + rewrite (dxw_sub (a - b) c) by lia. lia.
    + rewrite (dxw_sub_wrap (a - b) c) by lia. lia.
Qed.

(* the high word plus a carry is 0 exactly when the signed high part plus the carry is 0 *)
Lemma dxc_hi0 (r c D : Z) : 0 <= c <= 1 -> -65536 <= D <= 65535 ->
  (0 <= D -> r = D) -> (D < 0 -> r = D + W) -> (add r c = 0 <-> D + c = 0).
Proof.
  intros Hc HD H1 H2. destruct (Z.lt_ge_cases D 0) as [H | H].
  - rewrite (H2 H). destruct (Z.eq_dec (D + c) 0) as [E | E].
    + assert (E2 : D + W + c = 0 + 1 * W) by lia.
      unfold add, u32. rewrite E2. split; intro HH; [exact E | reflexivity].
    + rewrite (dxw_add (D + W) c) by (unfold W; lia). unfold W. split; intro HH; lia.
  - rewrite (H1 H). rewrite (dxw_add D c) by (unfold W; lia). split; intro HH; lia.
Qed.

(* ---- the clamp ---- *)

Lemma dxc_clamp_range (h : Z) : 8388608 <= dx_clampQ h <= 16777215.
Proof. unfold dx_clampQ. generalize ((h - 1249902592) mod W). intro t. lia. Qed.

Lemma dxc_Q_eq (h : Z) :
  sel (ltu (sub h 1249902592) 8388608) 8388608
    (sel (ltu 16777215 (sub h 1249902592)) 16777215 (sub h 1249902592)) = dx_clampQ h.
Proof.
  assert (Ec : dx_clampQ h = Z.min (Z.max (sub h 1249902592) 8388608) 16777215).
  { unfold dx_clampQ, sub, u32. reflexivity. }
  rewrite Ec. generalize (sub h 1249902592). intro t.
  destruct (Z.lt_ge_cases t 8388608) as [H1 | H1].
  - rewrite (dxw_ltu_t t 8388608) by lia.
    rewrite (dxw_sel_t 1 8388608 (sel (ltu 16777215 t) 16777215 t)) by lia. lia.
  - rewrite (dxw_ltu_f t 8388608) by lia. rewrite dxw_sel_f.
    destruct (Z.lt_ge_cases 16777215 t) as [H2 | H2].
    + rewrite (dxw_ltu_t 16777215 t) by lia. rewrite (dxw_sel_t 1 16777215 t) by lia. lia.
    + rewrite (dxw_ltu_f 16777215 t) by lia. rewrite dxw_sel_f. lia.
Qed.

(* ---- splits by powers of two ---- *)

Lemma dxc_shl17 (p : Z) : 0 <= p -> (p * 2 ^ 17) mod W = (p mod 32768) * 131072.
Proof.
  intro Hp. unfold W. replace (2 ^ 17) with 131072 by reflexivity.
  Z.div_mod_to_equations. lia.
Qed.

Lemma dxc_xsplit (P : Z) : 0 <= P ->
  P * 4194304 = W * (P / 2 ^ 10) + (P * 2 ^ 22) mod W /\ 0 <= (P * 2 ^ 22) mod W < W.
Proof.
  intro HP. unfold W.
  replace (2 ^ 10) with 1024 by reflexivity. replace (2 ^ 22) with 4194304 by reflexivity.
  Z.div_mod_to_equations. lia.
Qed.

(* ---- the decision, word by word ---- *)

Lemma dxc_main (P h Q R : Z) : 16777216 <= P < 67108864 -> Q = dx_clampQ h ->
  R = P * 4194304 - Q * Q ->
  (snd (k2b_decide P h) = 1 <-> -3 * Q + 3 <= R <= 3 * Q + 2) /\
  (-3 * Q + 3 <= R <= 3 * Q + 2 ->
     (R <= - Q -> fst (k2b_decide P h) = Q - 1) /\
     (- Q < R <= Q -> fst (k2b_decide P h) = Q) /\
     (Q < R -> fst (k2b_decide P h) = Q + 1)).
Proof.
  intros HP HQ HR.
  assert (HQr : 8388608 <= Q <= 16777215) by (rewrite HQ; apply dxc_clamp_range).
  cbv beta iota zeta delta [k2b_decide fst snd].
  rewrite dxc_Q_eq. rewrite <- HQ.
  remember (band Q 65535) as q0 eqn:E0.
  remember (shr Q 16) as q1 eqn:E1.
  remember (mul q0 q0) as p00 eqn:E00.
  remember (mul q0 q1) as p01 eqn:E01.
  remember (mul q1 q1) as p11 eqn:E11.
  remember (shl p01 17) as s17 eqn:E17.
  remember (add p00 s17) as slo eqn:Eslo.
  remember (ltu slo p00) as c1 eqn:Ec1.
  remember (shr p01 15) as s15 eqn:E15.
  remember (add (add p11 s15) c1) as shi eqn:Eshi.
  remember (shl P 22) as xlo eqn:Exlo.
  remember (shr P 10) as xhi eqn:Exhi.
  remember (ltu xlo slo) as bw eqn:Ebw.
  remember (sub xlo slo) as rlo eqn:Erlo.
  remember (sub (sub xhi shi) bw) as rhi eqn:Erhi.
  remember (sub (mul 3 Q) 3) as t3 eqn:Et3.
  remember (add rlo t3) as ulo eqn:Eulo.
  remember (ltu ulo rlo) as c2 eqn:Ec2.
  remember (add rhi c2) as uhi eqn:Euhi.
  (* Q = q1 2^16 + q0 *)
  assert (Hq0 : q0 = Q mod 65536).
  { rewrite E0. rewrite (dxw_band_mask Q 16 65535) by (first [lia | reflexivity]). reflexivity. }
  assert (Hq1 : q1 = Q / 65536).
  { rewrite E1. rewrite (dxw_shr Q 16) by lia. reflexivity. }
  assert (HQe : Q = 65536 * q1 + q0) by (rewrite Hq0, Hq1; apply Z.div_mod; lia).
  assert (Hq0r : 0 <= q0 < 65536) by (rewrite Hq0; apply Z.mod_pos_bound; lia).
  assert (Hq1r : 128 <= q1 <= 255) by lia.
  (* the three partial products, none wrapping *)
  assert (B00 : 0 <= q0 * q0 <= 65535 * 65535)
    by (split; [apply Z.mul_nonneg_nonneg | apply Z.mul_le_mono_nonneg]; lia).
  assert (B01 : 0 <= q0 * q1 <= 65535 * 255)
    by (split; [apply Z.mul_nonneg_nonneg | apply Z.mul_le_mono_nonneg]; lia).
  assert (B11 : 0 <= q1 * q1 <= 255 * 255)
    by (split; [apply Z.mul_nonneg_nonneg | apply Z.mul_le_mono_nonneg]; lia).
  assert (H00 : p00 = q0 * q0) by (rewrite E00; apply dxw_mul; unfold W; lia).
  assert (H01 : p01 = q0 * q1) by (rewrite E01; apply dxw_mul; unfold W; lia).
  assert (H11 : p11 = q1 * q1) by (rewrite E11; apply dxw_mul; unfold W; lia).
  assert (HQQ0 : Q * Q = 4294967296 * p11 + 131072 * p01 + p00).
  { rewrite H11, H01, H00, HQe. ring. }
  (* Q^2 = shi 2^32 + slo *)
  assert (H17 : s17 = (p01 mod 32768) * 131072).
  { rewrite E17. rewrite (dxw_shl p01 17) by lia. apply dxc_shl17. lia. }
  assert (H17r : 0 <= s17 <= 4294836224).
  { rewrite H17. assert (0 <= p01 mod 32768 < 32768) by (apply Z.mod_pos_bound; lia). lia. }
  assert (H15 : s15 = p01 / 32768).
  { rewrite E15. rewrite (dxw_shr p01 15) by lia. reflexivity. }
  assert (H15r : 0 <= s15 <= 510).
  { rewrite H15. split.
    - apply Z.div_pos; lia.
    - apply Z.div_le_upper_bound; lia. }
  assert (Hp01d : p01 = 32768 * s15 + p01 mod 32768) by (rewrite H15; apply Z.div_mod; lia).
  assert (Hc1 : 0 <= c1 <= 1) by (rewrite Ec1; apply dxc_ltu01).
  assert (Hslor : 0 <= slo < W) by (rewrite Eslo; apply dxw_add_range).
  assert (Hslo : slo + W * c1 = p00 + s17).
  { rewrite Ec1, Eslo. apply dxc_carry; unfold W; lia. }
  assert (Hshi : shi = p11 + s15 + c1).
  { rewrite Eshi. rewrite (dxw_add p11 s15) by (unfold W; lia). apply dxw_add. unfold W; lia. }
  assert (Hshir : 0 <= shi < W) by (rewrite Eshi; apply dxw_add_range).
  assert (HQQ : Q * Q = W * shi + slo).
  { rewrite HQQ0, Hshi. unfold W in *. lia. }
  (* X = P 2^22 = xhi 2^32 + xlo *)
  assert (Hxlo : xlo = (P * 2 ^ 22) mod W) by (rewrite Exlo; apply dxw_shl; lia).
  assert (Hxhi : xhi = P / 2 ^ 10) by (rewrite Exhi; apply dxw_shr; lia).
  destruct (dxc_xsplit P ltac:(lia)) as [HX Hxlor].
  rewrite <- Hxlo, <- Hxhi in HX. rewrite <- Hxlo in Hxlor.
  assert (Hxhir : 0 <= xhi < W) by (unfold W in *; lia).
  (* (rhi, rlo) = X - Q^2 *)
  assert (Hbw : 0 <= bw <= 1) by (rewrite Ebw; apply dxc_ltu01).
  assert (Hrlo : rlo = xlo - slo + W * bw).
  { rewrite Erlo, Ebw. apply dxc_borrow; assumption. }
  assert (Hrlor : 0 <= rlo < W) by (rewrite Erlo; apply dxw_sub_range).
  assert (Hrhi : (0 <= xhi - shi - bw -> rhi = xhi - shi - bw) /\
                 (xhi - shi - bw < 0 -> rhi = xhi - shi - bw + W)).
  { rewrite Erhi. apply dxc_sub2; assumption. }
  destruct Hrhi as [Hrhi1 Hrhi2].
  (* (uhi, ulo) = X - Q^2 + 3 Q - 3 *)
  assert (Ht3 : t3 = 3 * Q - 3).
  { rewrite Et3. rewrite (dxw_mul 3 Q) by (unfold W; lia). apply dxw_sub. unfold W; lia. }
  assert (Hc2 : 0 <= c2 <= 1) by (rewrite Ec2; apply dxc_ltu01).
  assert (Hulor : 0 <= ulo < W) by (rewrite Eulo; apply dxw_add_range).
  assert (Hulo : ulo + W * c2 = rlo + t3).
  { rewrite Ec2, Eulo. apply dxc_carry; [assumption | rewrite Ht3; unfold W; lia]. }
  assert (Huhi : uhi = 0 <-> xhi - shi - bw + c2 = 0).
  { rewrite Euhi. apply (dxc_hi0 rhi c2 (xhi - shi - bw)).
    - exact Hc2.
    - unfold W in *. lia.
    - exact Hrhi1.
    - exact Hrhi2. }
  assert (HV : R + 3 * Q - 3 = (xhi - shi - bw + c2) * 4294967296 + ulo).
  { rewrite HR, HX, HQQ. unfold W in *. lia. }
  set (K := xhi - shi - bw + c2) in *. clearbody K.
  assert (Hulr : 0 <= ulo < 4294967296) by exact Hulor.
  clear - HQr HV Hulr Huhi.
  (* the test and the result *)
  rewrite (dxw_mul 6 Q) by (unfold W; lia).
  rewrite (dxw_mul 4 Q) by (unfold W; lia).
  rewrite (dxw_mul 2 Q) by (unfold W; lia).
  rewrite (dxw_sub (4 * Q) 2) by (unfold W; lia).
  rewrite (dxw_sub (2 * Q) 2) by (unfold W; lia).
  split.
  - pose proof (dxc_band_ok uhi ulo (6 * Q)) as Hb.
    split; intro H.
    + destruct (proj1 Hb H) as [H1 H2]. pose proof (proj1 Huhi H1) as HK. lia.
    + assert (HK : K = 0) by lia.
      apply (proj2 Hb). split; [apply (proj2 Huhi); exact HK | lia].
  - intro Hw.
    assert (HK : K = 0) by lia.
    assert (Hu : ulo = R + 3 * Q - 3) by lia.
    split; [ | split ].
    + intro C. rewrite (dxw_geu_f ulo (4 * Q - 2)) by lia. rewrite (dxw_ltu_t ulo (2 * Q - 2)) by lia.
      rewrite (dxw_add Q 0) by (unfold W; lia). rewrite (dxw_sub (Q + 0) 1) by (unfold W; lia). lia.
    + intro C. rewrite (dxw_geu_f ulo (4 * Q - 2)) by lia. rewrite (dxw_ltu_f ulo (2 * Q - 2)) by lia.
      rewrite (dxw_add Q 0) by (unfold W; lia). rewrite (dxw_sub (Q + 0) 0) by (unfold W; lia). lia.
    + intro C. rewrite (dxw_geu_t ulo (4 * Q - 2)) by lia. rewrite (dxw_ltu_f ulo (2 * Q - 2)) by lia.
      rewrite (dxw_add Q 1) by (unfold W; lia). rewrite (dxw_sub (Q + 1) 0) by (unfold W; lia). lia.
Qed.

(* ---- nearness of Q - 1, Q and Q + 1 in terms of R = X - Q^2 ---- *)

Lemma dxc_near_m1 (X Q : Z) : dxw_nearest X (Q - 1) <-> -3 * Q + 3 <= X - Q * Q <= - Q.
Proof.
  unfold dxw_nearest.
  assert (E1 : (2 * (Q - 1) - 1) ^ 2 = 4 * (Q * Q) - 12 * Q + 9) by ring.
  assert (E2 : (2 * (Q - 1) + 1) ^ 2 = 4 * (Q * Q) - 4 * Q + 1) by ring.
  rewrite E1, E2. split; intro; lia.
Qed.

Lemma dxc_near_0 (X Q : Z) : dxw_nearest X Q <-> - Q + 1 <= X - Q * Q <= Q.
Proof.
  unfold dxw_nearest.
  assert (E1 : (2 * Q - 1) ^ 2 = 4 * (Q * Q) - 4 * Q + 1) by ring.
  assert (E2 : (2 * Q + 1) ^ 2 = 4 * (Q * Q) + 4 * Q + 1) by ring.
  rewrite E1, E2. split; intro; lia.
Qed.

Lemma dxc_near_p1 (X Q : Z) : dxw_nearest X (Q + 1) <-> Q + 1 <= X - Q * Q <= 3 * Q + 2.
Proof.
  unfold dxw_nearest.
  assert (E1 : (2 * (Q + 1) - 1) ^ 2 = 4 * (Q * Q) + 4 * Q + 1) by ring.
  assert (E2 : (2 * (Q + 1) + 1) ^ 2 = 4 * (Q * Q) + 12 * Q + 9) by ring.
  rewrite E1, E2. split; intro; lia.
Qed.

(* ---- the decision against the nearest integer q ---- *)

Lemma dxc_core (P h q : Z) : 16777216 <= P < 67108864 -> 0 <= q -> dxw_nearest (P * 4194304) q ->
  (snd (k2b_decide P h) = 1 <-> Z.abs (dx_clampQ h - q) <= 1) /\
  (snd (k2b_decide P h) = 1 -> fst (k2b_decide P h) = q).
Proof.
  intros HP Hq Hn.
  pose proof (dxc_clamp_range h) as HQr.
  pose proof (dxc_main P h (dx_clampQ h) (P * 4194304 - dx_clampQ h * dx_clampQ h) HP eq_refl eq_refl)
    as [Hiff Hres].
  set (Q := dx_clampQ h) in *. clearbody Q.
  assert (Hwin : -3 * Q + 3 <= P * 4194304 - Q * Q <= 3 * Q + 2 <-> Z.abs (Q - q) <= 1).
  { split.
    - intro Hw.
      destruct (Z.le_gt_cases (P * 4194304 - Q * Q) (- Q)) as [C1 | C1].
      + assert (E : Q - 1 = q).
        { apply (dxw_nearest_unique (P * 4194304)); [lia | exact Hq | | exact Hn].
          apply (proj2 (dxc_near_m1 (P * 4194304) Q)). lia. }
        lia.
      + destruct (Z.le_gt_cases (P * 4194304 - Q * Q) Q) as [C2 | C2].
        * assert (E : Q = q).
          { apply (dxw_nearest_unique (P * 4194304)); [lia | exact Hq | | exact Hn].
            apply (proj2 (dxc_near_0 (P * 4194304) Q)). lia. }
          lia.
        * assert (E : Q + 1 = q).
          { apply (dxw_nearest_unique (P * 4194304)); [lia | exact Hq | | exact Hn].
            apply (proj2 (dxc_near_p1 (P * 4194304) Q)). lia. }
          lia.
    - intro Ha.
      assert (Hc : q = Q - 1 \/ q = Q \/ q = Q + 1) by lia.
      destruct Hc as [Hc | [Hc | Hc]]; rewrite Hc in Hn.
      + pose proof (proj1 (dxc_near_m1 (P * 4194304) Q) Hn). lia.
      + pose proof (proj1 (dxc_near_0 (P * 4194304) Q) Hn). lia.
      + pose proof (proj1 (dxc_near_p1 (P * 4194304) Q) Hn). lia. }
  split.
  - tauto.
  - intro Hok. pose proof (proj1 Hiff Hok) as Hw. destruct (Hres Hw) as [Hm1 [H0 Hp1]].
    destruct (Z.le_gt_cases (P * 4194304 - Q * Q) (- Q)) as [C1 | C1].
    + rewrite (Hm1 C1).
      apply (dxw_nearest_unique (P * 4194304)); [lia | exact Hq | | exact Hn].
      apply (proj2 (dxc_near_m1 (P * 4194304) Q)). lia.
    + destruct (Z.le_gt_cases (P * 4194304 - Q * Q) Q) as [C2 | C2].
      * rewrite H0 by lia.
        apply (dxw_nearest_unique (P * 4194304)); [lia | exact Hq | | exact Hn].
        apply (proj2 (dxc_near_0 (P * 4194304) Q)). lia.
      * rewrite Hp1 by lia.
        apply (dxw_nearest_unique (P * 4194304)); [lia | exact Hq | | exact Hn].
        apply (proj2 (dxc_near_p1 (P * 4194304) Q)). lia.
Qed.

(* ---- the exports ---- *)

Theorem dxc_ok_bit : DX_DECIDE_OK_BIT.
Proof.
  unfold DX_DECIDE_OK_BIT. intros P h.
  cbv beta iota zeta delta [k2b_decide fst snd].
  apply dxc_band_bit.
Qed.

Theorem dxc_disclosed : DX_K2B_CLAMP_DISCLOSED.
Proof. unfold DX_K2B_CLAMP_DISCLOSED. split; vm_compute; reflexivity. Qed.

Lemma dxc_accepts (P h q : Z) : 2 ^ 24 <= P < 2 ^ 26 -> 0 <= h < W -> 0 <= q -> dxw_nearest (P * 2 ^ 22) q ->
  (snd (k2b_decide P h) = 1 <-> Z.abs (dx_clampQ h - q) <= 1).
Proof.
  intros HP Hh Hq Hn.
  assert (E24 : 2 ^ 24 = 16777216) by reflexivity.
  assert (E26 : 2 ^ 26 = 67108864) by reflexivity.
  assert (E22 : 2 ^ 22 = 4194304) by reflexivity.
  rewrite E24, E26 in HP. rewrite E22 in Hn.
  exact (proj1 (dxc_core P h q HP Hq Hn)).
Qed.

Lemma dxc_result (P h q : Z) : 2 ^ 24 <= P < 2 ^ 26 -> 0 <= h < W -> 0 <= q -> dxw_nearest (P * 2 ^ 22) q ->
  snd (k2b_decide P h) = 1 -> fst (k2b_decide P h) = q.
Proof.
  intros HP Hh Hq Hn Hok.
  assert (E24 : 2 ^ 24 = 16777216) by reflexivity.
  assert (E26 : 2 ^ 26 = 67108864) by reflexivity.
  assert (E22 : 2 ^ 22 = 4194304) by reflexivity.
  rewrite E24, E26 in HP. rewrite E22 in Hn.
  exact (proj2 (dxc_core P h q HP Hq Hn) Hok).
Qed.
