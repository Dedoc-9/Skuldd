(* CRQF_Words.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   THE WORD LAYER of crqf.c's first tier, as CRQF_Fast_Statement.v transcribes it: each 64-bit or
   two-word step of the C text passes its guards on the inputs named, and returns the value it stands for.
     crqf_mul_ok    the product of two 64-bit words, as (a b / 2^64, a b mod 2^64);
     crqf_shr_ok    the low 64 bits of a two-word number shifted right, where the result fits 64 bits;
     crqf_shl_ok    a 64-bit word times 2^s as two words, where the result fits 128 bits;
     crqf_add_ok    a two-word number plus a 64-bit word, where the sum fits 128 bits;
     crqf_lt_ok     the comparison of two two-word numbers is the comparison of their values;
     crqf_log2_ok   crqf_log2 of a 64-bit word is Z.log2;
     crqf_cut_ok    crqf_cut is crq's cut, where the shifted number fits 64 bits.
   Integers only; nothing assumed. The helpers word_some, count_some, shr_some, shl_some, sub_some and
   lor_high_low are CRQ_NoWrap.v's (proved, in sincos32c). *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_FoldInt CRQ_NoWrap_Statement CRQ_NoWrap.
From MKF.sincos32c Require Import CRQL_Limb_Statement.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
Import ListNotations.
Local Open Scope Z_scope.

Local Notation T32 := 4294967296.
Local Notation T64 := 18446744073709551616.
Local Notation T128 := 340282366920938463463374607431768211456.

(* ---- one-step facts ---- *)

Lemma bind_some : forall (A B : Type) (a : A) (f : A -> option B), bind (Some a) f = f a.
Proof. intros A B a f. reflexivity. Qed.

Lemma bind_none : forall (A B : Type) (f : A -> option B), bind None f = None.
Proof. intros A B f. reflexivity. Qed.

Lemma word64_some : forall x : Z, 0 <= x < T64 -> word 64 x = Some x.
Proof. intros x H. apply word_some. exact H. Qed.

Lemma crqf_int_ok : forall x : Z, -2147483648 <= x < 2147483648 -> crqf_int x = Some x.
Proof.
  intros x H. unfold crqf_int.
  destruct (Z.leb_spec (-2147483648) x) as [H0|H0]; [|lia].
  destruct (Z.ltb_spec x 2147483648) as [H1|H1]; [reflexivity|lia].
Qed.

Lemma shr_div : forall w x s : Z, 0 <= s < w -> shr w x s = Some (x / 2 ^ s).
Proof. intros w x s H. rewrite shr_some by exact H. rewrite Z.shiftr_div_pow2 by lia. reflexivity. Qed.

Lemma shl_mul : forall w x s : Z, 0 <= s < w -> 0 <= x * 2 ^ s < Z.shiftl 1 w -> shl w x s = Some (x * 2 ^ s).
Proof.
  intros w x s H1 H2. rewrite <- Z.shiftl_mul_pow2 in * by lia. apply shl_some; assumption.
Qed.

Lemma crqf_shlw_ok : forall w x s : Z, 0 <= s < w -> crqf_shlw w x s = Some ((x * 2 ^ s) mod 2 ^ w).
Proof.
  intros w x s H. unfold crqf_shlw. rewrite count_some by exact H. cbn [bind]. unfold crqf_low.
  rewrite Z.land_ones by lia. rewrite Z.shiftl_mul_pow2 by lia. reflexivity.
Qed.

Lemma land32 : forall x : Z, Z.land x 4294967295 = x mod T32.
Proof. intro x. change 4294967295 with (Z.ones 32). rewrite Z.land_ones by lia. reflexivity. Qed.

Lemma pow2_pos : forall s : Z, 0 <= s -> 0 < 2 ^ s.
Proof. intros s H. apply Z.pow_pos_nonneg; lia. Qed.

Lemma mul32_lt : forall x y : Z, 0 <= x < T32 -> 0 <= y < T32 -> 0 <= x * y < T64.
Proof.
  intros x y Hx Hy. split; [apply Z.mul_nonneg_nonneg; lia|].
  apply Z.le_lt_trans with (x * T32); [apply Z.mul_le_mono_nonneg_l; lia | lia].
Qed.

Lemma split32 : forall x : Z, 0 <= x < T64 ->
  x = T32 * (x / T32) + x mod T32 /\ 0 <= x mod T32 < T32 /\ 0 <= x / T32 < T32.
Proof.
  intros x H.
  pose proof (Z.div_mod x T32 ltac:(lia)) as Hd.
  pose proof (Z.mod_pos_bound x T32 ltac:(lia)) as Hb.
  assert (H0 : 0 <= x / T32) by (apply Z.div_pos; lia).
  assert (H1 : x / T32 < T32) by (apply Z.div_lt_upper_bound; lia).
  lia.
Qed.

(* ---- crqf_mul: the product of two 64-bit words ---- *)

Theorem crqf_mul_ok : forall a b : Z, 0 <= a < T64 -> 0 <= b < T64 ->
  crqf_mul a b = Some (a * b / T64, a * b mod T64).
Proof.
  intros a b Ha Hb. unfold crqf_mul. cbv zeta. rewrite !land32.
  rewrite (shr_div 64 a 32) by lia. cbn [bind]. rewrite (shr_div 64 b 32) by lia. cbn [bind].
  change (2 ^ 32) with T32.
  destruct (split32 a Ha) as (Ea & Ha0 & Ha1). destruct (split32 b Hb) as (Eb & Hb0 & Hb1).
  set (a0 := a mod T32) in *. set (a1 := a / T32) in *. set (b0 := b mod T32) in *. set (b1 := b / T32) in *.
  clearbody a0 a1 b0 b1.
  pose proof (mul32_lt a0 b0 Ha0 Hb0) as H00. pose proof (mul32_lt a0 b1 Ha0 Hb1) as H01.
  pose proof (mul32_lt a1 b0 Ha1 Hb0) as H10. pose proof (mul32_lt a1 b1 Ha1 Hb1) as H11.
  rewrite (word64_some _ H00). cbn [bind]. rewrite (word64_some _ H01). cbn [bind].
  rewrite (word64_some _ H10). cbn [bind]. rewrite (word64_some _ H11). cbn [bind].
  rewrite (shr_div 64 (a0 * b0) 32), (shr_div 64 (a0 * b1) 32), (shr_div 64 (a1 * b0) 32) by lia.
  cbn [bind]. change (2 ^ 32) with T32.
  rewrite !land32.
  destruct (split32 _ H00) as (E00 & L00 & U00). destruct (split32 _ H01) as (E01 & L01 & U01).
  destruct (split32 _ H10) as (E10 & L10 & U10).
  set (c0 := a0 * b0 / T32) in *. set (d0 := (a0 * b0) mod T32) in *.
  set (c1 := a0 * b1 / T32) in *. set (d1 := (a0 * b1) mod T32) in *.
  set (c2 := a1 * b0 / T32) in *. set (d2 := (a1 * b0) mod T32) in *.
  clearbody c0 d0 c1 d1 c2 d2.
  assert (Hm1 : 0 <= c0 + d1 < T64) by lia.
  rewrite (word64_some _ Hm1). cbn [bind].
  assert (Hmid : 0 <= c0 + d1 + d2 < T64) by lia.
  rewrite (word64_some _ Hmid). cbn [bind].
  rewrite (crqf_shlw_ok 64 (c0 + d1 + d2) 32) by lia. cbn [bind].
  rewrite (shr_div 64 (c0 + d1 + d2) 32) by lia. cbn [bind].
  change (2 ^ 32) with T32. change (2 ^ 64) with T64.
  assert (Emid : c0 + d1 + d2 = T32 * ((c0 + d1 + d2) / T32) + (c0 + d1 + d2) mod T32).
  { apply Z.div_mod. lia. }
  pose proof (Z.mod_pos_bound (c0 + d1 + d2) T32 ltac:(lia)) as Lm.
  assert (Um : 0 <= (c0 + d1 + d2) / T32 < 3) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  set (c3 := (c0 + d1 + d2) / T32) in *. set (d3 := (c0 + d1 + d2) mod T32) in *.
  assert (Elo : (c0 + d1 + d2) * T32 mod T64 = d3 * T32).
  { rewrite Emid. change T64 with (T32 * T32).
    replace ((T32 * c3 + d3) * T32) with (c3 * (T32 * T32) + d3 * T32) by ring.
    rewrite Z.add_comm, Z.mod_add by lia. apply Z.mod_small. nia. }
  rewrite Elo. clearbody c3 d3.
  assert (Elor : Z.lor (d3 * T32) d0 = d3 * T32 + d0).
  { change T32 with (2 ^ 32). apply lor_high_low; [lia | change (2 ^ 32) with T32; lia]. }
  rewrite Elor.
  assert (Hid : a * b = T64 * (a1 * b1 + c1 + c2 + c3) + (d3 * T32 + d0)).
  { rewrite Ea, Eb. lia. }
  assert (Hr : 0 <= d3 * T32 + d0 < T64) by lia.
  assert (Hq : a1 * b1 + c1 + c2 + c3 = a * b / T64).
  { apply Z.div_unique with (d3 * T32 + d0); [left; exact Hr | exact Hid]. }
  assert (Hm : d3 * T32 + d0 = a * b mod T64).
  { apply Z.mod_unique with (a1 * b1 + c1 + c2 + c3); [left; exact Hr | exact Hid]. }
  assert (Hab : a * b < T64 * T64) by (apply Z.mul_lt_mono_nonneg; lia).
  assert (Hqb : a * b / T64 < T64) by (apply Z.div_lt_upper_bound; lia).
  assert (Hqp : 0 <= a * b / T64) by (apply Z.div_pos; nia).
  rewrite (word64_some (a1 * b1 + c1)) by lia. cbn [bind].
  rewrite (word64_some (a1 * b1 + c1 + c2)) by lia. cbn [bind].
  rewrite (word64_some (a1 * b1 + c1 + c2 + c3)) by lia. cbn [bind].
  rewrite Hq, Hm. reflexivity.
Qed.

(* the high word of a product of two 64-bit words is at most 2^64 - 2 *)
Lemma mul_hi_lt : forall a b : Z, 0 <= a < T64 -> 0 <= b < T64 -> 0 <= a * b / T64 < T64 - 1.
Proof.
  intros a b Ha Hb. split; [apply Z.div_pos; nia|].
  apply Z.div_lt_upper_bound; [lia|].
  assert (a * b <= (T64 - 1) * (T64 - 1)) by (apply Z.mul_le_mono_nonneg; lia). lia.
Qed.

(* ---- crqf_shr: the low 64 bits of a two-word number shifted right ---- *)

Theorem crqf_shr_ok : forall hi lo s : Z, 0 <= hi < T64 -> 0 <= lo < T64 -> 0 <= s < 128 ->
  (T64 * hi + lo) / 2 ^ s < T64 -> crqf_shr (hi, lo) s = Some ((T64 * hi + lo) / 2 ^ s).
Proof.
  intros hi lo s Hh Hl Hs Hv. unfold crqf_shr. cbn [fst snd].
  destruct (Z.eqb_spec s 0) as [E0|E0].
  - subst s. cbn [bind]. change (2 ^ 0) with 1 in *. rewrite Z.div_1_r in *. f_equal; lia.
  - destruct (Z.ltb_spec s 64) as [H64|H64].
    + rewrite (shr_div 64 lo s) by lia. cbn [bind].
      unfold sub. rewrite (word_some 32 (64 - s)) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
      assert (Ep : T64 = 2 ^ s * 2 ^ (64 - s)).
      { rewrite <- Z.pow_add_r by lia. replace (s + (64 - s)) with 64 by lia. reflexivity. }
      pose proof (pow2_pos s ltac:(lia)) as Ps. pose proof (pow2_pos (64 - s) ltac:(lia)) as Pt.
      assert (Ev : (T64 * hi + lo) / 2 ^ s = hi * 2 ^ (64 - s) + lo / 2 ^ s).
      { rewrite Ep. replace (2 ^ s * 2 ^ (64 - s) * hi + lo) with (hi * 2 ^ (64 - s) * 2 ^ s + lo) by ring.
        rewrite Z.div_add_l by lia. reflexivity. }
      assert (Hb : 0 <= lo / 2 ^ s < 2 ^ (64 - s)).
      { split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]. }
      assert (Hhb : 0 <= hi * 2 ^ (64 - s) < T64).
      { pose proof (Z.div_pos lo (2 ^ s) ltac:(lia) ltac:(lia)). nia. }
      rewrite (shl_mul 64 hi (64 - s)) by (try lia; change (Z.shiftl 1 64) with T64; lia). cbn [bind].
      rewrite Z.lor_comm. rewrite lor_high_low by lia. rewrite Ev. reflexivity.
    + unfold sub. rewrite (word_some 32 (s - 64)) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
      rewrite (shr_div 64 hi (s - 64)) by lia. f_equal.
      assert (Ep : 2 ^ s = T64 * 2 ^ (s - 64)).
      { change T64 with (2 ^ 64). rewrite <- Z.pow_add_r by lia. f_equal. lia. }
      rewrite Ep. rewrite <- Z.div_div by (try lia; apply pow2_pos; lia).
      f_equal. replace (T64 * hi + lo) with (hi * T64 + lo) by ring.
      rewrite Z.div_add_l by lia. rewrite (Z.div_small lo T64) by lia. ring.
Qed.

(* ---- crqf_shl: a 64-bit word times 2^s as two words ---- *)

Theorem crqf_shl_ok : forall x s : Z, 0 <= x < T64 -> 0 <= s < 128 -> x * 2 ^ s < T128 ->
  crqf_shl x s = Some (x * 2 ^ s / T64, x * 2 ^ s mod T64).
Proof.
  intros x s Hx Hs Hv. unfold crqf_shl.
  pose proof (pow2_pos s ltac:(lia)) as Ps.
  destruct (Z.eqb_spec s 0) as [E0|E0].
  - subst s. change (2 ^ 0) with 1. rewrite Z.mul_1_r. rewrite Z.div_small by lia. rewrite Z.mod_small by lia.
    reflexivity.
  - destruct (Z.ltb_spec s 64) as [H64|H64].
    + unfold sub. rewrite (word_some 32 (64 - s)) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
      rewrite (shr_div 64 x (64 - s)) by lia. cbn [bind].
      rewrite (crqf_shlw_ok 64 x s) by lia. cbn [bind]. change (2 ^ 64) with T64.
      assert (Ep : T64 = 2 ^ s * 2 ^ (64 - s)).
      { rewrite <- Z.pow_add_r by lia. replace (s + (64 - s)) with 64 by lia. reflexivity. }
      pose proof (pow2_pos (64 - s) ltac:(lia)) as Pt.
      assert (Eq : x * 2 ^ s / T64 = x / 2 ^ (64 - s)).
      { rewrite Ep. rewrite (Z.mul_comm x (2 ^ s)). rewrite Z.div_mul_cancel_l by lia. reflexivity. }
      rewrite Eq. reflexivity.
    + unfold sub. rewrite (word_some 32 (s - 64)) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
      assert (Ep : 2 ^ s = T64 * 2 ^ (s - 64)).
      { change T64 with (2 ^ 64). rewrite <- Z.pow_add_r by lia. f_equal. lia. }
      pose proof (pow2_pos (s - 64) ltac:(lia)) as Pt.
      assert (Hb : 0 <= x * 2 ^ (s - 64) < T64).
      { split; [nia|]. rewrite Ep in Hv. change T128 with (T64 * T64) in Hv. nia. }
      rewrite (shl_mul 64 x (s - 64)) by (try lia; change (Z.shiftl 1 64) with T64; lia). cbn [bind].
      rewrite Ep. replace (x * (T64 * 2 ^ (s - 64))) with (x * 2 ^ (s - 64) * T64) by ring.
      rewrite Z.div_mul by lia. rewrite Z.mod_mul by lia. reflexivity.
Qed.

(* ---- crqf_add: a two-word number plus a 64-bit word ---- *)

Theorem crqf_add_ok : forall hi lo e : Z, 0 <= hi -> 0 <= lo < T64 -> 0 <= e < T64 ->
  T64 * hi + lo + e < T128 ->
  crqf_add (hi, lo) e = Some ((T64 * hi + lo + e) / T64, (T64 * hi + lo + e) mod T64).
Proof.
  intros hi lo e Hh Hl He Hv. unfold crqf_add. cbn [fst snd]. unfold crqf_low.
  rewrite Z.land_ones by lia. change (2 ^ 64) with T64.
  assert (Eq : T64 * hi + lo + e = (lo + e) + hi * T64) by ring.
  rewrite Eq. rewrite Z.mod_add by lia. rewrite Z.div_add by lia.
  destruct (Z.ltb_spec (lo + e) T64) as [Hc|Hc].
  - rewrite (Z.mod_small (lo + e) T64) by lia. rewrite (Z.div_small (lo + e) T64) by lia.
    destruct (Z.ltb_spec (lo + e) e) as [H1|H1]; [lia|]. cbn [bind].
    rewrite (word64_some (hi + 0)) by (change T128 with (T64 * T64) in Hv; lia). cbn [bind].
    replace (hi + 0) with (0 + hi) by ring. reflexivity.
  - assert (Em : (lo + e) mod T64 = lo + e - T64).
    { symmetry. apply Z.mod_unique with 1; [left; lia | ring]. }
    assert (Ed : (lo + e) / T64 = 1).
    { symmetry. apply Z.div_unique with (lo + e - T64); [left; lia | ring]. }
    rewrite Em, Ed.
    destruct (Z.ltb_spec (lo + e - T64) e) as [H1|H1]; [|lia]. cbn [bind].
    rewrite (word64_some (hi + 1)) by (change T128 with (T64 * T64) in Hv; lia). cbn [bind].
    replace (hi + 1) with (1 + hi) by ring. reflexivity.
Qed.

(* ---- crqf_lt: the comparison of two two-word numbers ---- *)

Theorem crqf_lt_ok : forall h1 l1 h2 l2 : Z, 0 <= l1 < T64 -> 0 <= l2 < T64 ->
  crqf_lt (h1, l1) (h2, l2) = (T64 * h1 + l1 <? T64 * h2 + l2).
Proof.
  intros h1 l1 h2 l2 H1 H2. unfold crqf_lt. cbn [fst snd].
  destruct (Z.ltb_spec h1 h2); destruct (Z.eqb_spec h1 h2); destruct (Z.ltb_spec l1 l2);
    destruct (Z.ltb_spec (T64 * h1 + l1) (T64 * h2 + l2)); cbn [orb andb]; try reflexivity; nia.
Qed.

(* ---- crqf_log2: six halving tests give Z.log2 of a 64-bit word ---- *)

Lemma lstep_ok : forall x b xi ri : Z, 1 <= b <= 32 -> 0 <= x -> 0 <= ri <= 62 - b ->
  xi = x / 2 ^ ri -> xi < 2 ^ (2 * b) -> (ri = 0 \/ 2 ^ ri <= x) ->
  exists xi' ri' : Z, crqf_lstep b (xi, ri) = Some (xi', ri') /\ xi' = x / 2 ^ ri' /\ xi' < 2 ^ b /\
    (ri' = 0 \/ 2 ^ ri' <= x) /\ ri <= ri' <= ri + b.
Proof.
  intros x b xi ri Hb Hx Hr Exi Hxi Hg.
  pose proof (pow2_pos b ltac:(lia)) as Pb. pose proof (pow2_pos ri ltac:(lia)) as Pr.
  assert (Hxi0 : 0 <= xi) by (rewrite Exi; apply Z.div_pos; lia).
  unfold crqf_lstep. cbn [fst snd]. rewrite (shr_div 64 xi b) by lia. cbn [bind].
  destruct (Z.eqb_spec (xi / 2 ^ b) 0) as [H0|H0].
  - exists xi, ri. split; [reflexivity|]. split; [exact Exi|]. split; [|split; [exact Hg | lia]].
    destruct (Z.lt_ge_cases xi (2 ^ b)) as [H|H]; [exact H|].
    exfalso. assert (1 <= xi / 2 ^ b) by (apply Z.div_le_lower_bound; lia). lia.
  - rewrite (crqf_int_ok (ri + b)) by lia. cbn [bind].
    exists (xi / 2 ^ b), (ri + b). split; [reflexivity|].
    assert (Ed : xi / 2 ^ b = x / 2 ^ (ri + b)).
    { rewrite Exi. rewrite Z.div_div by lia. rewrite <- Z.pow_add_r by lia. reflexivity. }
    split; [exact Ed|]. split.
    + apply Z.div_lt_upper_bound; [lia|]. rewrite <- Z.pow_add_r by lia. replace (b + b) with (2 * b) by ring.
      exact Hxi.
    + split; [|lia]. right.
      pose proof (pow2_pos (ri + b) ltac:(lia)) as Prb.
      destruct (Z.lt_ge_cases x (2 ^ (ri + b))) as [H|H]; [|exact H].
      exfalso. rewrite (Z.div_small x (2 ^ (ri + b))) in Ed by lia. lia.
Qed.

Theorem crqf_log2_ok : forall x : Z, 0 <= x < T64 -> crqf_log2 x = Some (Z.log2 x).
Proof.
  intros x Hx. unfold crqf_log2.
  destruct (lstep_ok x 32 x 0 ltac:(lia) ltac:(lia) ltac:(lia)
              ltac:(change (2 ^ 0) with 1; rewrite Z.div_1_r; reflexivity)
              ltac:(change (2 ^ (2 * 32)) with T64; lia) (or_introl eq_refl))
    as (x1 & r1 & E1 & D1 & B1 & G1 & R1).
  rewrite E1. cbn [bind].
  destruct (lstep_ok x 16 x1 r1 ltac:(lia) ltac:(lia) ltac:(lia) D1
              ltac:(change (2 ^ (2 * 16)) with (2 ^ 32); exact B1) G1)
    as (x2 & r2 & E2 & D2 & B2 & G2 & R2).
  rewrite E2. cbn [bind].
  destruct (lstep_ok x 8 x2 r2 ltac:(lia) ltac:(lia) ltac:(lia) D2
              ltac:(change (2 ^ (2 * 8)) with (2 ^ 16); exact B2) G2)
    as (x3 & r3 & E3 & D3 & B3 & G3 & R3).
  rewrite E3. cbn [bind].
  destruct (lstep_ok x 4 x3 r3 ltac:(lia) ltac:(lia) ltac:(lia) D3
              ltac:(change (2 ^ (2 * 4)) with (2 ^ 8); exact B3) G3)
    as (x4 & r4 & E4 & D4 & B4 & G4 & R4).
  rewrite E4. cbn [bind].
  destruct (lstep_ok x 2 x4 r4 ltac:(lia) ltac:(lia) ltac:(lia) D4
              ltac:(change (2 ^ (2 * 2)) with (2 ^ 4); exact B4) G4)
    as (x5 & r5 & E5 & D5 & B5 & G5 & R5).
  rewrite E5. cbn [bind fst snd].
  change (2 ^ 2) with 4 in B5.
  pose proof (pow2_pos r5 ltac:(lia)) as P5.
  assert (Hx5 : 0 <= x5) by (rewrite D5; apply Z.div_pos; lia).
  pose proof (Z.div_mod x (2 ^ r5) ltac:(lia)) as Dm. pose proof (Z.mod_pos_bound x (2 ^ r5) P5) as Mb.
  rewrite <- D5 in Dm.
  rewrite (shr_div 64 x5 1) by lia. cbn [bind]. change (2 ^ 1) with 2.
  destruct (Z.eqb_spec (x5 / 2) 0) as [H0|H0].
  - assert (Hs : x5 < 2) by (destruct (Z.lt_ge_cases x5 2) as [H|H]; [exact H|];
                              assert (1 <= x5 / 2) by (apply Z.div_le_lower_bound; lia); lia).
    cbn [bind]. f_equal. destruct (Z.eq_dec x 0) as [Ez|Ez].
    + subst x. destruct G5 as [G|G]; [rewrite G; reflexivity | lia].
    + symmetry. apply Z.log2_unique; [lia|]. rewrite Z.pow_succ_r by lia. split.
      * destruct G5 as [G|G]; [rewrite G; change (2 ^ 0) with 1; lia | exact G].
      * nia.
  - assert (Hs : 2 <= x5) by (destruct (Z.lt_ge_cases x5 2) as [H|H]; [|exact H];
                               rewrite Z.div_small in H0 by lia; lia).
    rewrite (crqf_int_ok (r5 + 1)) by lia. cbn [bind]. f_equal.
    symmetry. apply Z.log2_unique; [lia|]. rewrite Z.pow_succ_r by lia. rewrite Z.pow_add_r by lia.
    change (2 ^ 1) with 2. split; nia.
Qed.

(* ---- crqf_cut: crq's cut, through crqf_shr ---- *)

Lemma mod_mul2 : forall X b : Z, 0 < b -> X mod (b * 2) = X mod b + b * ((X / b) mod 2).
Proof.
  intros X b Hb.
  pose proof (Z.div_mod X b ltac:(lia)) as D1.
  pose proof (Z.div_mod (X / b) 2 ltac:(lia)) as D2.
  pose proof (Z.mod_pos_bound X b Hb) as M1.
  pose proof (Z.mod_pos_bound (X / b) 2 ltac:(lia)) as M2.
  rewrite Z.div_div in D2 by lia.
  rewrite D2 in D1.
  symmetry. apply Z.mod_unique with (X / (b * 2)); [left; nia | lia].
Qed.

Lemma cut_shift : forall X sh : Z, 0 <= X -> 1 <= sh ->
  cut X sh = X / 2 ^ (sh - 1) / 2 + (X / 2 ^ (sh - 1)) mod 2.
Proof.
  intros X sh HX Hsh. unfold cut. cbv zeta.
  pose proof (pow2_pos (sh - 1) ltac:(lia)) as P1.
  assert (Ep : 2 ^ sh = 2 ^ (sh - 1) * 2).
  { rewrite Z.mul_comm. rewrite <- (Z.pow_succ_r 2 (sh - 1)) by lia. f_equal. lia. }
  rewrite Z.shiftr_div_pow2 by lia. rewrite Z.land_ones by lia. rewrite Z.shiftl_1_l.
  rewrite Ep. rewrite <- Z.div_div by lia.
  rewrite mod_mul2 by lia.
  set (v := X / 2 ^ (sh - 1)).
  pose proof (Z.mod_pos_bound X (2 ^ (sh - 1)) P1) as Mb.
  pose proof (Z.mod_pos_bound v 2 ltac:(lia)) as Mv.
  destruct (Z.eq_dec (v mod 2) 0) as [E|E].
  - rewrite E. match goal with |- context [?a >=? ?b] => destruct (Z.geb_spec a b) end; cbn [bind]; lia.
  - assert (E1 : v mod 2 = 1) by lia. rewrite E1.
    match goal with |- context [?a >=? ?b] => destruct (Z.geb_spec a b) end; cbn [bind]; lia.
Qed.

Theorem crqf_cut_ok : forall hi lo sh : Z, 0 <= hi < T64 -> 0 <= lo < T64 -> 1 <= sh <= 128 ->
  (T64 * hi + lo) / 2 ^ (sh - 1) < T64 -> crqf_cut (hi, lo) sh = Some (cut (T64 * hi + lo) sh).
Proof.
  intros hi lo sh Hh Hl Hs Hv. unfold crqf_cut.
  rewrite (crqf_int_ok (sh - 1)) by lia. cbn [bind].
  rewrite (word_some 32 (sh - 1)) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
  rewrite (crqf_shr_ok hi lo (sh - 1)) by lia. cbn [bind].
  set (v := (T64 * hi + lo) / 2 ^ (sh - 1)) in *.
  assert (Hv0 : 0 <= v) by (apply Z.div_pos; [lia | apply pow2_pos; lia]).
  rewrite (shr_div 64 v 1) by lia. cbn [bind]. change (2 ^ 1) with 2.
  assert (El : Z.land v 1 = v mod 2) by (change 1 with (Z.ones 1); rewrite Z.land_ones by lia; reflexivity).
  rewrite El.
  pose proof (Z.mod_pos_bound v 2 ltac:(lia)) as Mv.
  assert (Hd : v / 2 < 9223372036854775808) by (apply Z.div_lt_upper_bound; lia).
  pose proof (Z.div_pos v 2 Hv0 ltac:(lia)) as Hd0.
  rewrite (word64_some (v / 2 + v mod 2)) by lia.
  f_equal. rewrite cut_shift by lia. reflexivity.
Qed.

Print Assumptions crqf_mul_ok.
Print Assumptions crqf_shr_ok.
Print Assumptions crqf_shl_ok.
Print Assumptions crqf_add_ok.
Print Assumptions crqf_lt_ok.
Print Assumptions crqf_log2_ok.
Print Assumptions crqf_cut_ok.
