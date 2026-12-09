(* CRQL_Ops.v: the second part of lemma L11 (statement CRQL_Limb_Statement.v). What a passed guard of the 128-bit
   kernel crqc says (inversion); then the remaining limb routines: the placed shift, the shift by 24, the bit
   length, the 32-bit window, the cut, the rounding and the two Horner loops. Each limb routine returns what the
   128-bit one returns, whenever the 128-bit one passes its guards. Integers and lists only.
   Written by the assistant, 2026-11-28 (UTC). A proof file in scratch. *)
(* ADAPTED TO VERSION 2 of the statements by the assistant, 2026-11-29 (UTC), by port/port_v1.py. Against version 1
   (sha256 dcb8f1012cc0e7be24119a5f30e8da33098be28b786d0b3dc6a4f4fe3e364ba0): the imports (the guards are
   CRQ_Guard.v's); zs is a nat_rect term with its unfolding equation zs_S, used in zs_in; the two lemmas
   horner_c_cons and horner_l_cons, which version 1 proved here by reflexivity, are CRQ_Unfold.v's and
   CRQL_Unfold.v's now, with the statements they had. Every other line is version 1's. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_NoWrap_Statement CRQ_NoWrap CRQL_Limb_Statement.
From MKF.sincos32c Require Import CRQL_Words CRQ_Unfold CRQL_Unfold.
Import ListNotations.
Local Open Scope Z_scope.

Local Notation T32 := 4294967296.

(* ---- what a passed guard says ---- *)

Lemma bind_inv : forall (A B : Type) (o : option A) (f : A -> option B) (y : B),
  bind o f = Some y -> exists a, o = Some a /\ f a = Some y.
Proof.
  intros A B o f y H. destruct o as [a|]; [|discriminate H].
  exists a. split; [reflexivity|exact H].
Qed.

Lemma word_inv : forall w x y : Z, word w x = Some y -> y = x /\ 0 <= x < Z.shiftl 1 w.
Proof.
  intros w x y. unfold word.
  destruct (Z.leb_spec 0 x) as [H0|H0]; destruct (Z.ltb_spec x (Z.shiftl 1 w)) as [H1|H1];
    cbn [andb]; intro H; try discriminate H.
  injection H as E. subst y. split; [reflexivity|]. split; assumption.
Qed.

Lemma count_inv : forall w s c : Z, count w s = Some c -> c = s /\ 0 <= s < w.
Proof.
  intros w s c. unfold count.
  destruct (Z.leb_spec 0 s) as [H0|H0]; destruct (Z.ltb_spec s w) as [H1|H1];
    cbn [andb]; intro H; try discriminate H.
  injection H as E. subst c. split; [reflexivity|]. split; assumption.
Qed.

Lemma shl_inv : forall w x s y : Z, shl w x s = Some y ->
  y = Z.shiftl x s /\ 0 <= s < w /\ 0 <= Z.shiftl x s < Z.shiftl 1 w.
Proof.
  intros w x s y H. unfold shl in H. apply bind_inv in H. destruct H as (c & Hc & H).
  apply count_inv in Hc. destruct Hc as (-> & Hs). apply word_inv in H. destruct H as (-> & Hx).
  split; [reflexivity|]. split; assumption.
Qed.

Lemma shr_inv : forall w x s y : Z, shr w x s = Some y -> y = Z.shiftr x s /\ 0 <= s < w.
Proof.
  intros w x s y H. unfold shr in H. apply bind_inv in H. destruct H as (c & Hc & H).
  apply count_inv in Hc. destruct Hc as (-> & Hs). injection H as E.
  split; [symmetry; exact E | exact Hs].
Qed.

Lemma sub_inv : forall w a b y : Z, sub w a b = Some y -> y = a - b /\ 0 <= a - b < Z.shiftl 1 w.
Proof. intros w a b y H. unfold sub in H. apply word_inv in H. exact H. Qed.

(* ---- a 32-bit step inside its word passes its guard ---- *)

Lemma add32_ok : forall a b : Z, 0 <= a + b < T32 -> add32 a b = Some (a + b).
Proof. intros a b H. unfold add32. apply word32_some. exact H. Qed.

Lemma mul32_ok : forall a b : Z, 0 <= a * b < T32 -> mul32 a b = Some (a * b).
Proof. intros a b H. unfold mul32. apply word32_some. exact H. Qed.

Lemma sub32_ok : forall a b : Z, 0 <= a - b < T32 -> sub32 a b = Some (a - b).
Proof. intros a b H. unfold sub32. apply sub_some. exact H. Qed.

Lemma shl32_ok : forall x s : Z, 0 <= s < 32 -> 0 <= x * 2 ^ s < T32 -> shl32 x s = Some (x * 2 ^ s).
Proof.
  intros x s Hs Hx. unfold shl32. rewrite <- (Z.shiftl_mul_pow2 x s) in * by lia.
  apply shl_some; [exact Hs | exact Hx].
Qed.

Lemma shr32_ok : forall x s : Z, 0 <= s < 32 -> shr32 x s = Some (x / 2 ^ s).
Proof.
  intros x s Hs. unfold shr32. rewrite shr_some by exact Hs. rewrite Z.shiftr_div_pow2 by lia. reflexivity.
Qed.

Lemma land15 : forall s : Z, Z.land s 15 = s mod 16.
Proof. intro s. change 15 with (Z.ones 4). rewrite Z.land_ones by lia. reflexivity. Qed.

Lemma shr4 : forall s : Z, Z.shiftr s 4 = s / 16.
Proof. intro s. rewrite Z.shiftr_div_pow2 by lia. reflexivity. Qed.

(* OR of a multiple of K = 2^n and a number below K is their sum *)
Lemma lor_disj : forall x y K n : Z, 0 <= n -> K = 2 ^ n -> 0 <= y < K -> x mod K = 0 -> Z.lor x y = x + y.
Proof.
  intros x y K n Hn EK Hy Hx. subst K.
  pose proof (Z.div_mod x (2 ^ n) ltac:(apply Z.pow_nonzero; lia)) as D. rewrite Hx, Z.add_0_r in D.
  rewrite D. rewrite (Z.mul_comm (2 ^ n)). apply lor_high_low; assumption.
Qed.

Ltac pows := repeat match goal with |- context [2 ^ ?k] =>
  let v := eval vm_compute in (2 ^ k) in change (2 ^ k) with v end.

(* ---- crql_shl24 ---- *)

Ltac place_case :=
  match goal with
  | Es : ?s = 16 * ?Q + ?r, Hlt : ?un * 2 ^ ?s < 2 ^ 128 |- ?L = limbsn 8 (?un * 2 ^ ?s) =>
      let K := eval vm_compute in (2 ^ (16 * Q)) in
      let L' := eval cbn in L in
      assert (HK : 2 ^ s = K * 2 ^ r) by (rewrite Es, Z.pow_add_r by lia; reflexivity);
      rewrite HK in Hlt |- *;
      change L with L';
      replace (un * (K * 2 ^ r)) with (val L') by (unfold val; cbn [fold_right]; lia);
      symmetry; apply (limbsn_val L');
      repeat (constructor; [unfold lim; lia|]); constructor
  end.

Theorem shl24_l_ok : forall un s : Z, 0 <= un < T32 -> 0 <= s < 128 -> un * 2 ^ s < 2 ^ 128 ->
  shl24_l un s = Some (limbs8 (un * 2 ^ s)).
Proof.
  intros un s Hun Hs Hlt. unfold shl24_l. cbv zeta. rewrite !shr4, !land15, !land16, !shr16.
  remember (s mod 16) as r eqn:Er. remember (s / 16) as q eqn:Eq.
  assert (Hr : 0 <= r <= 15) by dlia. assert (Hq : 0 <= q <= 7) by dlia.
  assert (Es : s = 16 * q + r) by dlia.
  assert (HR : 1 <= 2 ^ r <= 32768).
  { split; [pose proof (Z.pow_pos_nonneg 2 r); lia | change 32768 with (2 ^ 15); apply Z.pow_le_mono_r; lia]. }
  remember (un mod 65536) as u0 eqn:E0. remember (un / 65536) as u1 eqn:E1.
  assert (H0 : 0 <= u0 <= 65535) by dlia. assert (H1 : 0 <= u1 <= 65535) by dlia.
  assert (Eun : un = u0 + 65536 * u1) by dlia.
  assert (B0 : 0 <= u0 * 2 ^ r <= 2147450880).
  { split; [apply Z.mul_nonneg_nonneg; lia|].
    change 2147450880 with (65535 * 32768). apply Z.mul_le_mono_nonneg; lia. }
  assert (B1 : 0 <= u1 * 2 ^ r <= 2147450880).
  { split; [apply Z.mul_nonneg_nonneg; lia|].
    change 2147450880 with (65535 * 32768). apply Z.mul_le_mono_nonneg; lia. }
  rewrite (shl32_ok u0 r) by lia. cbn [bind]. rewrite (shl32_ok u1 r) by lia. cbn [bind].
  rewrite shr16. rewrite add32_ok by dlia. cbn [bind]. rewrite !land16, !shr16.
  remember ((u0 * 2 ^ r) mod 65536) as w0 eqn:Ew0.
  remember ((u1 * 2 ^ r + u0 * 2 ^ r / 65536) mod 65536) as w1 eqn:Ew1.
  remember ((u1 * 2 ^ r + u0 * 2 ^ r / 65536) / 65536) as w2 eqn:Ew2.
  assert (W0 : 0 <= w0 < 65536) by dlia. assert (W1 : 0 <= w1 < 65536) by dlia.
  assert (W2 : 0 <= w2 < 65536) by dlia.
  assert (HT : un * 2 ^ r = w0 + 65536 * w1 + 4294967296 * w2).
  { rewrite Eun. replace ((u0 + 65536 * u1) * 2 ^ r) with (u0 * 2 ^ r + 65536 * (u1 * 2 ^ r)) by ring. dlia. }
  f_equal. rewrite limbs8_n.
  assert (C : q = 0 \/ q = 1 \/ q = 2 \/ q = 3 \/ q = 4 \/ q = 5 \/ q = 6 \/ q = 7) by lia.
  clear Eq Er Ew0 Ew1 Ew2 E0 E1 Eun B0 B1 H0 H1 Hq Hs Hun.
  destruct C as [C|[C|[C|[C|[C|[C|[C|C]]]]]]]; subst q; place_case.
Qed.

(* ---- crql_shr24 ---- *)

Lemma shr24_at_ok : forall (g : list Z) (j a b : Z), limb g (j + 1) = a -> limb g (j + 2) = b ->
  lim a -> lim b -> shr24_at g j = Some (a / 256 + (b mod 256) * 256).
Proof.
  intros g j a b Ea Eb Ha Hb. unfold lim in *. unfold shr24_at. rewrite Ea, Eb.
  rewrite (shl32_ok b 8) by (change (2 ^ 8) with 256; lia). cbn [bind].
  change (2 ^ 8) with 256. rewrite (Z.shiftr_div_pow2 a 8) by lia. change (2 ^ 8) with 256.
  rewrite Z.lor_comm.
  rewrite (lor_disj (b * 256) (a / 256) 256 8 ltac:(lia) eq_refl ltac:(dlia) ltac:(dlia)).
  rewrite land16. f_equal. dlia.
Qed.

Lemma shr24_l_list : forall g : list Z, Forall lim g -> length g = 8%nat ->
  shr24_l g = Some (limbsn 8 (val g / 16777216)).
Proof.
  intros g HF L.
  destruct g as [|g0 [|g1 [|g2 [|g3 [|g4 [|g5 [|g6 [|g7 [|g8 g9]]]]]]]]]; try (cbn in L; discriminate L).
  rewrite Forall_forall in HF.
  assert (L0 : lim g0) by (apply HF; cbn; tauto). assert (L1 : lim g1) by (apply HF; cbn; tauto).
  assert (L2 : lim g2) by (apply HF; cbn; tauto). assert (L3 : lim g3) by (apply HF; cbn; tauto).
  assert (L4 : lim g4) by (apply HF; cbn; tauto). assert (L5 : lim g5) by (apply HF; cbn; tauto).
  assert (L6 : lim g6) by (apply HF; cbn; tauto). assert (L7 : lim g7) by (apply HF; cbn; tauto).
  clear HF L. set (g := [g0; g1; g2; g3; g4; g5; g6; g7]). unfold shr24_l.
  rewrite (shr24_at_ok g 0 g1 g2 eq_refl eq_refl L1 L2). cbn [bind].
  rewrite (shr24_at_ok g 1 g2 g3 eq_refl eq_refl L2 L3). cbn [bind].
  rewrite (shr24_at_ok g 2 g3 g4 eq_refl eq_refl L3 L4). cbn [bind].
  rewrite (shr24_at_ok g 3 g4 g5 eq_refl eq_refl L4 L5). cbn [bind].
  rewrite (shr24_at_ok g 4 g5 g6 eq_refl eq_refl L5 L6). cbn [bind].
  rewrite (shr24_at_ok g 5 g6 g7 eq_refl eq_refl L6 L7). cbn [bind].
  change (limb g 7) with g7. rewrite (Z.shiftr_div_pow2 g7 8) by lia. change (2 ^ 8) with 256.
  subst g. unfold lim in *. f_equal. symmetry.
  match goal with |- limbsn 8 ?X = ?l =>
    replace X with (val l); [apply (limbsn_val l); repeat (constructor; [unfold lim; dlia|]); constructor|]
  end.
  apply Z.div_unique with (r := g0 + 65536 * (g1 mod 256)); [left; dlia|].
  unfold val. cbn [fold_right]. dlia.
Qed.

Theorem shr24_l_ok : forall G : Z, 0 <= G < 2 ^ 128 -> shr24_l (limbs8 G) = Some (limbs8 (G / 2 ^ 24)).
Proof.
  intros G HG. rewrite (shr24_l_list (limbs8 G) (limbs8_lim G) eq_refl).
  rewrite val_limbs8 by exact HG. rewrite limbs8_n. reflexivity.
Qed.

(* ---- crql_bitlen16 by one computed check, crql_bitlen by the top limb ---- *)

(* zs, by nat_rect (version 1 wrote it as a recursive definition of its own): no number for no fuel; at S f,
   go x stands for zs f x *)
Definition zs (fuel : nat) (v : Z) : list Z :=
  @nat_rect (fun _ : nat => Z -> list Z) (fun _ : Z => @nil Z)
    (fun (_ : nat) (go : Z -> list Z) (x : Z) => x :: go (x + 1)) fuel v.

Lemma zs_S : forall (f : nat) (v : Z), zs (S f) v = v :: zs f (v + 1).
Proof. intros f v. reflexivity. Qed.

Lemma zs_in : forall (fuel : nat) (v x : Z), v <= x < v + Z.of_nat fuel -> In x (zs fuel v).
Proof.
  induction fuel as [|f IH]; intros v x H; [lia|].
  rewrite zs_S. destruct (Z.eq_dec x v) as [E|E]; [left; symmetry; exact E|].
  right. apply IH. lia.
Qed.

Definition bl16_chk : bool :=
  forallb (fun v => match bitlen16_l v with Some b => b =? bitlen v | None => false end)
          (zs (Z.to_nat 65536) 0).

Lemma bl16_chk_true : bl16_chk = true.
Proof. vm_compute. reflexivity. Qed.

Lemma bitlen16_l_ok : forall v : Z, lim v -> bitlen16_l v = Some (bitlen v).
Proof.
  intros v Hv. unfold lim in Hv. pose proof bl16_chk_true as H. unfold bl16_chk in H.
  rewrite forallb_forall in H.
  assert (I : In v (zs (Z.to_nat 65536) 0)) by (apply zs_in; rewrite Z2Nat.id by lia; lia).
  specialize (H v I). revert H. destruct (bitlen16_l v) as [b|]; intro H; [|discriminate H].
  apply Z.eqb_eq in H. rewrite H. reflexivity.
Qed.

Lemma bitlen16_range : forall v : Z, lim v -> 0 <= bitlen v <= 16.
Proof.
  intros v Hv. unfold lim in Hv. unfold bitlen. destruct (Z.eqb_spec v 0) as [E|E]; cbv iota; [lia|].
  pose proof (Z.log2_nonneg v). assert (Z.log2 v < 16) by (apply Z.log2_lt_pow2; lia). lia.
Qed.

Lemma bitlen_lt : forall P : Z, 0 <= P -> P < 2 ^ bitlen P.
Proof.
  intros P HP. unfold bitlen. destruct (Z.eqb_spec P 0) as [E|E]; cbv iota; [subst; reflexivity|].
  pose proof (Z.log2_spec P ltac:(lia)) as S.
  replace (Z.log2 P + 1) with (Z.succ (Z.log2 P)) by lia. lia.
Qed.

Lemma bitlen_range : forall P : Z, 0 <= P < 2 ^ 128 -> 0 <= bitlen P <= 128.
Proof.
  intros P HP. unfold bitlen. destruct (Z.eqb_spec P 0) as [E|E]; cbv iota; [lia|].
  pose proof (Z.log2_nonneg P). assert (Z.log2 P < 128) by (apply Z.log2_lt_pow2; lia). lia.
Qed.

Lemma bitlen_top : forall K t lo x : Z, 0 <= t -> K = 2 ^ (16 * t) -> 0 <= lo < K -> 1 <= x ->
  bitlen (lo + K * x) = 16 * t + bitlen x.
Proof.
  intros K t lo x Ht EK Hlo Hx.
  assert (HK : 0 < K) by (subst K; apply Z.pow_pos_nonneg; lia).
  assert (HKx : K <= K * x) by nia.
  unfold bitlen. destruct (Z.eqb_spec (lo + K * x) 0) as [E|E]; [lia|].
  destruct (Z.eqb_spec x 0) as [E'|E']; [lia|]. cbv iota.
  pose proof (Z.log2_spec x ltac:(lia)) as S. pose proof (Z.log2_nonneg x) as Hl.
  rewrite Z.pow_succ_r in S by exact Hl.
  rewrite (Z.log2_unique (lo + K * x) (16 * t + Z.log2 x)); [lia | lia |].
  rewrite Z.pow_succ_r by lia. rewrite Z.pow_add_r by lia. rewrite <- EK.
  remember (2 ^ Z.log2 x) as a. nia.
Qed.

Ltac bl_leaf t pt :=
  cbn [fst snd]; rewrite (mul32_ok 16 t) by lia; cbn [bind];
  rewrite (bitlen16_l_ok pt) by (unfold lim; lia); cbn [bind];
  pose proof (bitlen16_range pt ltac:(unfold lim; lia));
  rewrite add32_ok by lia; f_equal; symmetry;
  let K := eval vm_compute in (2 ^ (16 * t)) in
  match goal with |- bitlen ?V = _ =>
    replace V with ((V - K * pt) + K * pt) by ring;
    apply (bitlen_top K t (V - K * pt) pt ltac:(lia) eq_refl); [unfold val; cbn [fold_right]; lia | lia]
  end.

Lemma bitlen_l_list : forall P : list Z, Forall lim P -> length P = 8%nat ->
  bitlen_l P = Some (bitlen (val P)).
Proof.
  intros P HF L.
  destruct P as [|p0 [|p1 [|p2 [|p3 [|p4 [|p5 [|p6 [|p7 [|p8 p9]]]]]]]]]; try (cbn in L; discriminate L).
  rewrite Forall_forall in HF.
  assert (L0 : lim p0) by (apply HF; cbn; tauto). assert (L1 : lim p1) by (apply HF; cbn; tauto).
  assert (L2 : lim p2) by (apply HF; cbn; tauto). assert (L3 : lim p3) by (apply HF; cbn; tauto).
  assert (L4 : lim p4) by (apply HF; cbn; tauto). assert (L5 : lim p5) by (apply HF; cbn; tauto).
  assert (L6 : lim p6) by (apply HF; cbn; tauto). assert (L7 : lim p7) by (apply HF; cbn; tauto).
  unfold lim in *. clear HF L. unfold bitlen_l.
  match goal with |- context [fold_left ?f L8 ?s] =>
    let t := eval lazy [fold_left L8 limb nth Z.to_nat Pos.to_nat Pos.iter_op Nat.add] in (fold_left f L8 s) in
    change (fold_left f L8 s) with t end.
  destruct (Z.eqb_spec p7 0) as [E7|E7]; [subst p7|bl_leaf 7 p7].
  destruct (Z.eqb_spec p6 0) as [E6|E6]; [subst p6|bl_leaf 6 p6].
  destruct (Z.eqb_spec p5 0) as [E5|E5]; [subst p5|bl_leaf 5 p5].
  destruct (Z.eqb_spec p4 0) as [E4|E4]; [subst p4|bl_leaf 4 p4].
  destruct (Z.eqb_spec p3 0) as [E3|E3]; [subst p3|bl_leaf 3 p3].
  destruct (Z.eqb_spec p2 0) as [E2|E2]; [subst p2|bl_leaf 2 p2].
  destruct (Z.eqb_spec p1 0) as [E1|E1]; [subst p1|bl_leaf 1 p1].
  destruct (Z.eqb_spec p0 0) as [E0|E0]; [subst p0|bl_leaf 0 p0].
  vm_compute. reflexivity.
Qed.

Theorem bitlen_l_ok : forall P : Z, 0 <= P < 2 ^ 128 -> bitlen_l (limbs8 P) = Some (bitlen P).
Proof.
  intros P HP. rewrite (bitlen_l_list (limbs8 P) (limbs8_lim P) eq_refl).
  rewrite val_limbs8 by exact HP. reflexivity.
Qed.

(* ---- crql_bits32: the 32-bit window ---- *)

Lemma limb_limbs8 : forall c j : Z, 0 <= c < 2 ^ 128 -> 0 <= j ->
  limb (limbs8 c) j = (c / 2 ^ (16 * j)) mod 65536.
Proof.
  intros c j Hc Hj.
  assert (C : j = 0 \/ j = 1 \/ j = 2 \/ j = 3 \/ j = 4 \/ j = 5 \/ j = 6 \/ j = 7 \/ 8 <= j) by lia.
  destruct C as [C|[C|[C|[C|[C|[C|[C|[C|C]]]]]]]];
    try (subst j; match goal with |- limb (limbs8 ?c') ?k = _ =>
           change (limb (limbs8 c') k) with (Z.land (Z.shiftr c' (16 * k)) 65535) end; apply limb_at; lia).
  unfold limb. rewrite nth_overflow by (rewrite limbs8_length; lia).
  rewrite Z.div_small; [reflexivity|]. split; [lia|].
  apply Z.lt_le_trans with (2 ^ 128); [lia|]. apply Z.pow_le_mono_r; lia.
Qed.

Ltac win r0 :=
  let K2 := eval vm_compute in (2 ^ (32 - r0)) in
  pows;
  match goal with |- Z.lor (Z.lor ?a ?x / ?R) ?hi = _ =>
    rewrite (Z.lor_comm a x), (lor_disj x a 65536 16 ltac:(lia) eq_refl ltac:(lia) ltac:(dlia));
    rewrite (Z.lor_comm ((x + a) / R) hi);
    rewrite (lor_disj hi ((x + a) / R) K2 (32 - r0) ltac:(lia) eq_refl ltac:(dlia) ltac:(dlia))
  end; dlia.

Lemma window_arith : forall Q r : Z, 0 <= Q -> 0 <= r <= 15 ->
  Z.lor (Z.lor (Q mod 65536) ((Q / 65536) mod 65536 * 2 ^ 16) / 2 ^ r)
        (((Q / 4294967296) mod 65536 * 2 ^ (16 - r)) mod 65536 * 2 ^ 16)
  = (Q / 2 ^ r) mod 4294967296.
Proof.
  intros Q r HQ Hr.
  remember (Q mod 65536) as a eqn:Ea. remember ((Q / 65536) mod 65536) as b eqn:Eb.
  remember ((Q / 4294967296) mod 65536) as c eqn:Ec.
  assert (Ha : 0 <= a < 65536) by dlia. assert (Hb : 0 <= b < 65536) by dlia.
  assert (Hc : 0 <= c < 65536) by dlia.
  assert (C : r = 0 \/ r = 1 \/ r = 2 \/ r = 3 \/ r = 4 \/ r = 5 \/ r = 6 \/ r = 7 \/ r = 8 \/ r = 9 \/
              r = 10 \/ r = 11 \/ r = 12 \/ r = 13 \/ r = 14 \/ r = 15) by lia.
  clear Hr.
  destruct C as [C|C]; [subst r; win 0|]. destruct C as [C|C]; [subst r; win 1|].
  destruct C as [C|C]; [subst r; win 2|]. destruct C as [C|C]; [subst r; win 3|].
  destruct C as [C|C]; [subst r; win 4|]. destruct C as [C|C]; [subst r; win 5|].
  destruct C as [C|C]; [subst r; win 6|]. destruct C as [C|C]; [subst r; win 7|].
  destruct C as [C|C]; [subst r; win 8|]. destruct C as [C|C]; [subst r; win 9|].
  destruct C as [C|C]; [subst r; win 10|]. destruct C as [C|C]; [subst r; win 11|].
  destruct C as [C|C]; [subst r; win 12|]. destruct C as [C|C]; [subst r; win 13|].
  destruct C as [C|C]; [subst r; win 14|]. subst r; win 15.
Qed.

Theorem bits32_l_ok : forall P s : Z, 0 <= P < 2 ^ 128 -> 0 <= s ->
  bits32_l (limbs8 P) s = Some ((P / 2 ^ s) mod 4294967296).
Proof.
  intros P s HP Hs. unfold bits32_l. cbv zeta. rewrite !shr4, !land15.
  remember (s mod 16) as r eqn:Er. remember (s / 16) as i eqn:Ei.
  assert (Hr : 0 <= r <= 15) by dlia. assert (Hi : 0 <= i) by dlia. assert (Es : s = 16 * i + r) by dlia.
  rewrite !limb_limbs8 by lia.
  assert (K0 : 0 < 2 ^ (16 * i)) by (apply Z.pow_pos_nonneg; lia).
  assert (E1 : P / 2 ^ (16 * (i + 1)) = P / 2 ^ (16 * i) / 65536).
  { replace (16 * (i + 1)) with (16 * i + 16) by ring. rewrite Z.pow_add_r by lia.
    change (2 ^ 16) with 65536. rewrite Z.div_div by lia. reflexivity. }
  assert (E2 : P / 2 ^ (16 * (i + 2)) = P / 2 ^ (16 * i) / 4294967296).
  { replace (16 * (i + 2)) with (16 * i + 32) by ring. rewrite Z.pow_add_r by lia.
    change (2 ^ 32) with 4294967296. rewrite Z.div_div by lia. reflexivity. }
  assert (E3 : P / 2 ^ s = P / 2 ^ (16 * i) / 2 ^ r).
  { rewrite Es, Z.pow_add_r by lia. rewrite Z.div_div by (try lia; apply Z.pow_pos_nonneg; lia). reflexivity. }
  rewrite E1, E2, E3. clear E1 E2 E3 Es Er Ei.
  remember (P / 2 ^ (16 * i)) as Q eqn:EQ.
  assert (HQ : 0 <= Q) by (subst Q; apply Z.div_pos; lia).
  rewrite (shl32_ok ((Q / 65536) mod 65536) 16) by (change (2 ^ 16) with 65536; dlia). cbn [bind].
  rewrite shr32_ok by lia. cbn [bind]. rewrite sub32_ok by lia. cbn [bind].
  assert (HC : 1 <= 2 ^ (16 - r) <= 65536).
  { split; [pose proof (Z.pow_pos_nonneg 2 (16 - r)); lia|].
    change 65536 with (2 ^ 16). apply Z.pow_le_mono_r; lia. }
  assert (Hc : 0 <= (Q / 4294967296) mod 65536 <= 65535) by dlia.
  rewrite (shl32_ok ((Q / 4294967296) mod 65536) (16 - r)).
  2: lia.
  2: { split; [apply Z.mul_nonneg_nonneg; lia|].
       apply Z.le_lt_trans with (65535 * 65536); [apply Z.mul_le_mono_nonneg; lia | lia]. }
  cbn [bind]. rewrite land16.
  rewrite (shl32_ok _ 16) by (change (2 ^ 16) with 65536; dlia). cbn [bind].
  f_equal. apply window_arith; assumption.
Qed.

(* ---- crql_cut ---- *)

Theorem cut_l_ok : forall P sh m : Z, 0 <= P < 2 ^ 128 -> cut_c P sh = Some m ->
  P / 2 ^ (sh - 1) < 4294967296 -> 1 <= sh <= 127 /\ cut_l (limbs8 P) sh = Some m.
Proof.
  intros P sh m HP H Hlt. unfold cut_c in H.
  apply bind_inv in H. destruct H as (m0 & H1 & H). apply shr_inv in H1. destruct H1 as (-> & Hs1).
  apply bind_inv in H. destruct H as (t & H2 & H). apply shl_inv in H2. destruct H2 as (-> & _ & _).
  apply bind_inv in H. destruct H as (t1 & H3 & H). apply sub_inv in H3. destruct H3 as (-> & _).
  apply bind_inv in H. destruct H as (half & H4 & H). apply shl_inv in H4. destruct H4 as (-> & Hs2 & _).
  apply word_inv in H. destruct H as (Em & Hm).
  split; [lia|].
  rewrite !Z.shiftl_1_l in Em, Hm. rewrite Z.shiftr_div_pow2 in Em, Hm by lia.
  replace (2 ^ sh - 1) with (Z.ones sh) in Em, Hm by (rewrite Z.ones_equiv; lia).
  rewrite Z.land_ones in Em, Hm by lia.
  assert (HA : 0 < 2 ^ (sh - 1)) by (apply Z.pow_pos_nonneg; lia).
  assert (E2A : 2 ^ sh = 2 * 2 ^ (sh - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  rewrite E2A in Em, Hm.
  remember (2 ^ (sh - 1)) as A eqn:EA in *.
  assert (D : P = 2 * A * (P / (2 * A)) + P mod (2 * A) /\ 0 <= P mod (2 * A) < 2 * A).
  { split; [apply Z.div_mod; lia | apply Z.mod_pos_bound; lia]. }
  remember (P / (2 * A)) as M eqn:EM in *. remember (P mod (2 * A)) as R eqn:ER in *. destruct D as (DP & DR).
  assert (EV : P / A = 2 * M + (if A <=? R then 1 else 0)).
  { destruct (Z.leb_spec A R) as [C|C]; cbv iota; symmetry.
    - apply Z.div_unique with (r := R - A); [left; lia | lia].
    - apply Z.div_unique with (r := R); [left; lia | lia]. }
  unfold cut_l. rewrite sub32_ok by lia. cbn [bind]. rewrite bits32_l_ok by lia. cbn [bind].
  rewrite <- EA. rewrite (Z.mod_small (P / A)) by (split; [apply Z.div_pos; lia | exact Hlt]).
  rewrite (Z.shiftr_div_pow2 _ 1) by lia. change (2 ^ 1) with 2. rewrite EV.
  subst m. rewrite Z.geb_leb in *. revert Hm. destruct (Z.leb_spec A R) as [C|C]; cbv iota; intro Hm.
  - replace (2 * M + 1) with (1 + 2 * M) by ring. rewrite Z.odd_add_mul_2. change (Z.odd 1) with true.
    cbv iota. replace ((1 + 2 * M) / 2) with M by dlia. apply add32_ok. lia.
  - replace (2 * M + 0) with (0 + 2 * M) by ring. rewrite Z.odd_add_mul_2. change (Z.odd 0) with false.
    cbv iota. replace ((0 + 2 * M) / 2) with M by dlia. reflexivity.
Qed.

(* ---- crql_round ---- *)

Lemma div_pow_lt : forall P L e : Z, 0 <= P < 2 ^ L -> L <= e + 32 -> P / 2 ^ e < 4294967296.
Proof.
  intros P L e HP HL. destruct (Z.lt_ge_cases e 0) as [C|C].
  - rewrite Z.pow_neg_r by exact C. rewrite Zdiv_0_r. lia.
  - apply Z.div_lt_upper_bound; [apply Z.pow_pos_nonneg; lia|].
    change 4294967296 with (2 ^ 32). rewrite <- Z.pow_add_r by lia.
    apply Z.lt_le_trans with (2 ^ L); [lia|]. apply Z.pow_le_mono_r; lia.
Qed.

Theorem round_l_ok : forall P nq r : Z, 0 <= P < 2 ^ 128 -> 0 <= nq -> round32_c P (- nq) = Some r ->
  round_l (limbs8 P) nq = Some r.
Proof.
  intros P nq r HP Hnq H. unfold round32_c in H. cbv zeta in H. unfold round_l.
  rewrite bitlen_l_ok by exact HP. cbn [bind].
  pose proof (bitlen_lt P ltac:(lia)) as HL. pose proof (bitlen_range P HP) as HL0.
  remember (bitlen P) as L eqn:EL in *.
  rewrite add32_ok by lia. cbn [bind].
  rewrite Z.geb_leb. rewrite Z.geb_leb in H.
  destruct (Z.leb_spec nq (L + 125)) as [C|C]; cbv iota.
  - rewrite (proj2 (Z.leb_le (-126) (L - 1 + - nq)) ltac:(lia)) in H. cbv iota in H.
    apply bind_inv in H. destruct H as (m & Hc & H).
    assert (Hlt : P / 2 ^ (L - 24 - 1) < 4294967296) by (apply (div_pow_lt P L); lia).
    destruct (cut_l_ok P (L - 24) m HP Hc Hlt) as (Hsh & Ecut).
    rewrite sub32_ok by lia. cbn [bind]. rewrite Ecut. cbn [bind].
    rewrite add32_ok by lia. cbn [bind]. rewrite sub32_ok by lia. cbn [bind].
    revert H. destruct (m =? 16777216) eqn:Em; intro H; cbv iota in H |- *.
    + apply bind_inv in H. destruct H as (x & Hx & H). apply word_inv in Hx. destruct Hx as (-> & Hx).
      change (Z.shiftl 1 32) with T32 in Hx.
      rewrite add32_ok by lia. cbn [bind].
      replace (L + 126 - nq + 1) with (L - 1 + - nq + 1 + 127) by lia. exact H.
    + apply bind_inv in H. destruct H as (x & Hx & H). apply word_inv in Hx. destruct Hx as (-> & Hx).
      cbn [bind]. replace (L + 126 - nq) with (L - 1 + - nq + 127) by lia. exact H.
  - rewrite (proj2 (Z.leb_gt (-126) (L - 1 + - nq)) ltac:(lia)) in H. cbv iota in H.
    replace (-149 - - nq) with (nq - 149) in H by lia.
    assert (Hlt : P / 2 ^ (nq - 149 - 1) < 4294967296) by (apply (div_pow_lt P L); lia).
    destruct (cut_l_ok P (nq - 149) r HP H Hlt) as (Hsh & Ecut).
    rewrite sub32_ok by lia. cbn [bind]. exact Ecut.
Qed.

(* ---- the two Horner loops ---- *)

(* horner_c_cons and horner_l_cons are CRQ_Unfold.v's and CRQL_Unfold.v's *)

Theorem horner_l_ok : forall (cs : list Z) (W g : Z), 0 <= W < 2 ^ 128 ->
  Forall (fun c => 0 <= c < 2 ^ 128) cs -> cs <> [] -> horner_c cs W = Some g ->
  horner_l cs (limbs8 W) = Some (limbs8 g) /\ 0 <= g < 2 ^ 128.
Proof.
  induction cs as [|c rest IH]; intros W g HW HF Hne H; [contradiction|].
  inversion HF as [|? ? Hc Hrest]; subst. cbn in Hc.
  destruct rest as [|c2 rest'].
  - change (word 128 c = Some g) in H. apply word_inv in H. destruct H as (-> & _).
    split; [reflexivity | exact Hc].
  - rewrite horner_c_cons in H. apply bind_inv in H. destruct H as (g' & Hg' & H).
    apply bind_inv in H. destruct H as (t & Ht & H). apply sub_inv in H. destruct H as (-> & Hsub).
    change (Z.shiftl 1 128) with (2 ^ 128) in Hsub.
    destruct (IH W g' HW Hrest ltac:(discriminate) Hg') as (El & Hg'r).
    rewrite (mulhi_c_ok g' W Hg'r HW) in Ht. injection Ht as <-.
    assert (Hm : 0 <= mulhi g' W).
    { unfold mulhi. apply Z.shiftr_nonneg. apply Z.mul_nonneg_nonneg; lia. }
    rewrite horner_l_cons, El. cbn [bind]. rewrite mulhi_l_ok by assumption. cbn [bind].
    rewrite sub_l_ok by lia. split; [reflexivity | exact Hsub].
Qed.
