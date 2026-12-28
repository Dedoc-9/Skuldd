(* TrigCore.v: what sin32c and cos32c share, part 2: the two numbers that the core keeps for sin (h + l), and how far
   their sum is from it. *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core Relative.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.raise32 Require Import Steps Round64.
From MKF.raise32 Require Sums LogSums TrigSums.
From MKF.raise32 Require Import LogGoals OneRound LogParts TrigPoly.
Import ListNotations.
Open Scope R_scope.

(* ---- the shape ---- *)

Definition sec (i : nat) (r l : R) : R :=
  let t := RN64 (r + l) in let z := RN64 (t * t) in let c := RN64 (look sc_ch i + look sc_cl i) in
  RN64 (RN64 (RN64 (c * RN64 (RN64 (t * z) * horner model_steps sc_a z)) +
              RN64 (look sc_sh i * RN64 (z * horner model_steps sc_b z))) +
        RN64 (RN64 (RN64 (c * l) + RN64 (look sc_cl i * r)) + look sc_sl i)).
Lemma core_shape (h l : R) : sc_core model_steps h l =
  let n := whole (RN64 (h * (IZR 8 * b2 0))) in let r := RN64 (h - RN64 (n * (IZR 1 * b2 (-3)))) in
  (RN64 (look sc_sh (idx n) + RN64 (look sc_ch (idx n) * r)), sec (idx n) r l).
Proof. reflexivity. Qed.

(* what is asked of h and l: h is a coarse multiple, l is small and comes with h *)
Definition arg (h l : R) : Prop := mu (-35) h /\ (1 / 16 <= h -> mu (-27) h) /\ b2 (-26) <= h <= 1571 / 1000 /\
  mu (-82) l /\ Rabs l <= b2 (-29) /\ Rabs l <= h / 32.

Lemma core_ok (h l : R) : arg h l -> exists (i : nat) (r : R),
  sc_core model_steps h l = (look sc_sh i + look sc_ch i * r, sec i r l) /\ (i <= 13)%nat /\ Rabs r <= 1 / 16 /\
  h = IZR (Z.of_nat i) / 8 + r /\ mu (-35) r /\ format64 (look sc_sh i + look sc_ch i * r).
Proof.
  intros (M1 & M2 & [H1 H2] & _). assert (H0 : 0 < h) by (pose proof (bpow_gt_0 radix2 (-26)); lra).
  assert (M8 : mu (-35) (h * 8)) by (change (-35)%Z with (-35 + 0)%Z; apply mu_mult; [exact M1 | exists 8%Z;
    cbn [bpow]; ring]).
  rewrite core_shape. cbv zeta. rewrite times_one.
  rewrite (same (h * 8)) by (apply (mu_64 (-35)); [lia | exact M8 | apply Rabs_le; change (-35 + 53)%Z with 18%Z; pw;
    lra]).
  destruct (whole_ok (h * 8) ltac:(apply Rabs_le; lra)) as (N & EN & DN). unfold whole. rewrite EN.
  apply Rabs_le_inv in DN. assert (HN : (0 <= N <= 13)%Z).
  { split; [assert (-1 < N)%Z; [| lia] | assert (N < 14)%Z; [| lia]]; apply lt_IZR; lra. }
  assert (E8 : IZR N * (IZR 1 * b2 (-3)) = IZR N / 8) by (change (b2 (-3)) with (/ 8); field). rewrite E8.
  assert (N8 : mu (-3) (IZR N / 8)) by (exists N; change (b2 (-3)) with (/ 8); field).
  assert (B8 : 0 <= IZR N <= 13) by (split; apply IZR_le; lia).
  rewrite (same (IZR N / 8)) by (apply (mu_64 (-3)); [lia | exact N8 | apply Rabs_le; change (-3 + 53)%Z with 50%Z;
    pw; lra]).
  set (r := h - IZR N / 8). assert (R1 : mu (-35) r) by (apply mu_minus; [exact M1 | apply (mu_down (-3));
    [lia | exact N8]]).
  assert (R2 : Rabs r <= 1 / 16) by (apply Rabs_le; unfold r; lra).
  rewrite (same r) by (apply (mu_64 (-35)); [lia | exact R1 | apply Rle_trans with (1 := R2);
    change (-35 + 53)%Z with 18%Z; pw; lra]).
  set (i := idx (IZR N)). assert (Ei : Z.of_nat i = N) by (apply idx_ok; lia).
  assert (Hi : (i <= 13)%nat) by lia.
  assert (Q : format64 (look sc_ch i * r) /\ format64 (look sc_sh i + look sc_ch i * r)).
  { destruct (Z.eq_dec N 0) as [Z | NZ].
    - assert (i = 0%nat) as -> by lia. destruct list_0 as (-> & -> & _). rewrite Rplus_0_l, Rmult_1_l.
      assert (format64 r); [| split; assumption].
      apply (mu_64 (-35)); [lia | exact R1 | apply Rle_trans with (1 := R2); change (-35 + 53)%Z with 18%Z; pw; lra].
    - destruct (sc_lists i ltac:(lia)) as (L1 & L2 & _ & _ & L5 & L6 & _).
      assert (R3 : mu (-27) r).
      { assert (1 <= IZR N) by (apply IZR_le; lia). apply mu_minus; [apply M2; lra | apply (mu_down (-3));
          [lia | exact N8]]. }
      assert (C1 : mu (-52) (look sc_ch i * r)) by exact (mu_mult (-25) (-27) _ _ L2 R3).
      pose proof (pb _ _ _ _ L6 R2) as C2.
      split; [apply (mu_64 (-52)) | apply (mu_64 (-52))];
        [lia | exact C1 | change (-52 + 53)%Z with 1%Z; ab | lia | apply mu_plus; assumption |
         change (-52 + 53)%Z with 1%Z; ab]. }
  destruct Q as [Q1 Q2]. exists i, r. rewrite (same _ Q1), (same _ Q2), Ei.
  split; [reflexivity | split; [exact Hi | split; [exact R2 | split; [unfold r; ring | split; [exact R1 | exact Q2]]]]].
Qed.

(* ---- the second number is 0 or not very small ---- *)

Lemma mu_low (g : Z) (e : Z) (v : R) : (-1000 <= e)%Z -> g = (e - 52)%Z -> format64 v -> b2 e <= Rabs v -> mu g v.
Proof.
  intros He -> F B. apply (mu_down (cexp radix2 fexp64 v)); [| apply mu_format; exact F].
  assert (Q : (e + 1 <= mag radix2 v)%Z) by (apply mag_ge_bpow; replace (e + 1 - 1)%Z with e by lia; exact B).
  unfold cexp, FLT_exp. lia.
Qed.
Lemma mu_0 (g : Z) : mu g 0. Proof. exists 0%Z. ring. Qed.
Lemma t_size (r l : R) : Rabs r <= 1 / 16 -> Rabs l <= b2 (-29) -> Rabs (r + l) <= 62501 / 1000000 /\
  Rabs (RN64 (r + l) - (r + l)) <= 512 * W /\ Rabs (RN64 (r + l)) <= 62502 / 1000000.
Proof.
  intros R L. assert (T : Rabs (r + l) <= 62501 / 1000000) by ab.
  pose proof (rnd (r + l) (-3) (-57) ltac:(lia) eq_refl ltac:(ab)) as E. split; [exact T | split; ab].
Qed.
Lemma z_size (t : R) : Rabs t <= 62502 / 1000000 -> 0 <= RN64 (t * t) <= 4 / 1000 /\ 0 <= t * t <= 4 / 1000 /\
  Rabs (RN64 (t * t) - t * t) <= 32 * W.
Proof.
  intro T. pose proof (pb _ _ _ _ T T) as B. assert (P : 0 <= t * t) by (apply Rle_0_sqr).
  pose proof (rnd (t * t) (-7) (-61) ltac:(lia) eq_refl ltac:(ab)) as E.
  assert (Q : 0 <= RN64 (t * t)).
  { apply round_ge_generic; [exact v64 | apply valid_rnd_N | apply generic_format_0 | exact P]. }
  split; [split; [exact Q |] | split; [split; [exact P |] |]]; ab.
Qed.
Lemma sec_mu (i : nat) (r l : R) : (i <= 13)%nat -> Rabs r <= 1 / 16 -> Rabs l <= b2 (-29) -> mu (-35) r ->
  mu (-82) l -> mu (-385) (sec i r l) /\
  mu (-302) (RN64 (RN64 (RN64 (r + l) * RN64 (RN64 (r + l) * RN64 (r + l))) *
    horner model_steps sc_a (RN64 (RN64 (r + l) * RN64 (r + l))))).
Proof.
  intros Hi R L Mr Ml. destruct (t_size r l R L) as (_ & _ & T). unfold sec. cbv zeta.
  assert (M1 : mu (-82) (RN64 (r + l))) by (apply mu_round; [lia |]; apply mu_plus; [apply (mu_down (-35));
    [lia | exact Mr] | exact Ml]).
  set (t := RN64 (r + l)) in *. destruct (z_size t T) as (Hz & _).
  assert (M2 : mu (-164) (RN64 (t * t))) by (apply mu_round; [lia |]; exact (mu_mult (-82) (-82) t t M1 M1)).
  set (z := RN64 (t * t)) in *. destruct (a_ok z Hz) as (_ & [A1 _] & A2). destruct (b_ok z Hz) as (_ & [B1 _] & B2).
  assert (A3 : mu (-55) (horner model_steps sc_a z)) by (apply (mu_low _ (-3)); [lia | reflexivity | exact A2 |
    change (b2 (-3)) with (/ 8); lra]).
  assert (B3 : mu (-54) (horner model_steps sc_b z)) by (apply (mu_low _ (-2)); [lia | reflexivity | exact B2 |
    change (b2 (-2)) with (/ 4); lra]).
  assert (S : mu (-52) (look sc_sh i) /\ mu (-25) (look sc_ch i) /\ mu (-83) (look sc_cl i) /\ mu (-110)
    (look sc_sl i)).
  { destruct i as [| i].
    - destruct list_0 as (-> & -> & -> & ->). repeat split; try apply mu_0. exists 33554432%Z. pw. lra.
    - destruct (sc_lists (S i) ltac:(lia)) as (S1 & S2 & S3 & S4 & _). repeat split; assumption. }
  destruct S as (S1 & S2 & S3 & S4).
  assert (V : mu (-302) (RN64 (RN64 (t * z) * horner model_steps sc_a z))).
  { apply mu_round; [lia |]. change (-302)%Z with (-247 + -55)%Z. apply mu_mult; [| exact A3].
    apply mu_round; [lia |]. apply (mu_down (-82 + -164)); [lia | apply mu_mult; assumption]. }
  split; [| exact V].
  assert (C : mu (-83) (RN64 (look sc_ch i + look sc_cl i))) by (apply mu_round; [lia |]; apply mu_plus;
    [apply (mu_down (-25)); [lia | exact S2] | exact S3]).
  apply mu_round; [lia |]. apply mu_plus; apply mu_round; try lia; apply mu_plus.
  - apply mu_round; [lia |]. exact (mu_mult (-83) (-302) _ _ C V).
  - apply (mu_down (-52 + (-164 + -54))); [lia |]. apply mu_round; [lia |]. apply mu_mult; [exact S1 |].
    apply mu_round; [lia |]. apply mu_mult; assumption.
  - apply (mu_down (-83 + -82)); [lia |]. apply mu_round; [lia |]. apply mu_plus; apply mu_round; try lia.
    + apply mu_mult; assumption.
    + apply (mu_down (-83 + -35)); [lia | apply mu_mult; assumption].
  - apply (mu_down (-110)); [lia | exact S4].
Qed.

(* ---- the error of the second number, for a piece after the first ---- *)

Definition want (i : nat) (r l : R) : R := let T := r + l in let C := look sc_ch i + look sc_cl i in
  C * (T * (T * T) * PA (T * T)) + look sc_sh i * (T * T * PB (T * T)) + C * l + look sc_cl i * r + look sc_sl i.
Lemma mul_err (x y X Y a b d e : R) : Rabs (x - X) <= d -> Rabs (y - Y) <= e -> Rabs y <= b -> Rabs X <= a ->
  Rabs (x * y - X * Y) <= d * b + a * e.
Proof.
  intros H1 H2 H3 H4. replace (x * y - X * Y) with ((x - X) * y + X * (y - Y)) by ring.
  apply Rle_trans with (1 := Rabs_triang _ _). apply Rplus_le_compat; apply pb; assumption.
Qed.
Ltac mr v e f := let H := fresh "E" in
  pose proof (rnd v e f ltac:(lia) eq_refl) as H; assert (Rabs v <= b2 e) as Hv; [| specialize (H Hv); clear Hv].
Lemma sec_err (i : nat) (r l U : R) (e : Z) : (1 <= i <= 13)%nat -> Rabs r <= 1 / 16 -> Rabs l <= b2 (-29) ->
  (-3 <= e <= 0)%Z -> U = b2 e -> look sc_sh i <= U ->
  Rabs (sec i r l - want i r l) <= (122 * U + 4) * W /\ Rabs (sec i r l) <= U / 256.
Proof.
  intros Hi Rr L He HU LU. destruct (t_size r l Rr L) as (T & Dt & Bt). unfold sec, want. cbv zeta.
  set (T0 := r + l) in *. set (t := RN64 T0) in *. destruct (z_size t Bt) as (Hz & Ht & Ez).
  set (z := RN64 (t * t)) in *. destruct (a_ok z Hz) as (A1 & [_ A2] & _). destruct (b_ok z Hz) as (B1 & [_ B2] & _).
  set (A := horner model_steps sc_a z) in *. set (B := horner model_steps sc_b z) in *.
  destruct (sc_lists i Hi) as (_ & _ & _ & _ & L5 & L6 & L7 & L8 & _).
  set (sh := look sc_sh i) in *. set (ch := look sc_ch i) in *. set (cl := look sc_cl i) in *.
  set (sl := look sc_sl i) in *.
  assert (U1 : 1 / 8 <= U <= 1).
  { rewrite HU. split; [change (1 / 8) with (1 / 8); replace (1 / 8) with (b2 (-3)) by (change (b2 (-3)) with (/ 8);
      lra) | change 1 with (b2 0)]; apply bpow_le; lia. }
  assert (UR : forall v : R, Rabs v <= U / 256 -> Rabs (RN64 v - v) <= U * (16 * W)).
  { intros v H. replace (U * (16 * W)) with (b2 (e - 8 - 54)).
    - apply (rnd v (e - 8)); [lia | reflexivity |]. unfold Z.sub. rewrite bpow_plus, <- HU.
      change (b2 (- (8))) with (/ 256). lra.
    - replace (e - 8 - 54)%Z with (e + -62)%Z by lia. rewrite bpow_plus, <- HU. f_equal. pw. lra. }
  clear HU.
  assert (Q0 : 0 <= T0 * T0 <= 4 / 1000) by (pose proof (pb _ _ _ _ T T); split; [apply Rle_0_sqr | ab]).
  assert (Dz : Rabs (z - T0 * T0) <= 97 * W).
  { assert (Y : Rabs (t + T0) <= 125003 / 1000000) by (clear - T Bt; ab). pose proof (pb _ _ _ _ Dt Y) as X.
    replace ((t - T0) * (t + T0)) with (t * t - T0 * T0) in X by ring. clear - X Ez. ab. }
  assert (Az : Rabs (A - PA (T0 * T0)) <= 1057 * W).
  { pose proof (pa_diff z (T0 * T0) Hz Q0) as X. unfold A in *. clear - X A1 Dz. pw. 
    set (d := Rabs (z - T0 * T0)) in *. ab. }
  assert (Bz : Rabs (z * B - T0 * T0 * PB (T0 * T0)) <= 58 * W).
  { pose proof (pb_diff z (T0 * T0) Hz Q0) as X.
    assert (Z : Rabs z <= 4 / 1000) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Z B1) as Y.
    replace (z * (B - PB z)) with (z * B - z * PB z) in Y by ring. clear - X Y Dz.
    set (d := Rabs (z - T0 * T0)) in *. ab. }
  assert (Zz : Rabs z <= 4 / 1000) by (apply Rabs_le; lra).
  pose proof (pa_range (T0 * T0) Q0) as PAz. set (Pa := PA (T0 * T0)) in *. set (Pb := T0 * T0 * PB (T0 * T0)) in *.
  (* t z *)
  assert (Eu : Rabs (RN64 (t * z) - T0 * (T0 * T0)) <= 11 * W /\ Rabs (T0 * (T0 * T0)) <= 2501 / 10000000 /\
    Rabs (RN64 (t * z)) <= 2502 / 10000000).
  { pose proof (mul_err t z T0 (T0 * T0) _ _ _ _ Dt Dz Zz T) as X.
    assert (Y : Rabs (T0 * T0) <= 4 / 1000) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ T Y) as V.
    pose proof (pb _ _ _ _ Bt Zz) as V2. set (T3 := T0 * (T0 * T0)) in *.
    pose proof (rnd (t * z) (-11) (-65) ltac:(lia) eq_refl ltac:(clear - V2; ab)) as E.
    clear - X V E. split; [| split]; ab. }
  destruct Eu as (Eu & Bu0 & Bu). set (u := RN64 (t * z)) in *. set (T3 := T0 * (T0 * T0)) in *.
  assert (Ev : Rabs (RN64 (u * A) - T3 * Pa) <= 25 / 10 * W /\ Rabs (RN64 (u * A)) <= 44 / 1000000).
  { pose proof (mul_err u A T3 Pa _ _ _ _ Eu Az A2 Bu0) as X. pose proof (pb _ _ _ _ Bu A2) as V.
    pose proof (rnd (u * A) (-14) (-68) ltac:(lia) eq_refl ltac:(clear - V; ab)) as E. clear - X V E. split; ab. }
  destruct Ev as (Ev & Bv). set (v := RN64 (u * A)) in *. set (V0 := T3 * Pa) in *.
  assert (Ec : Rabs (RN64 (ch + cl) - (ch + cl)) <= 4096 * W /\ Rabs (ch + cl) <= 9991 / 10000 /\
    Rabs (RN64 (ch + cl)) <= 9992 / 10000).
  { assert (X : Rabs (ch + cl) <= 9991 / 10000) by (clear - L6 L7; ab).
    pose proof (rnd (ch + cl) 0 (-54) ltac:(lia) eq_refl ltac:(clear - X; ab)) as E. clear - X E.
    split; [| split]; ab. }
  destruct Ec as (Ec & BC & Bc). set (c := RN64 (ch + cl)) in *. set (C := ch + cl) in *.
  assert (E1 : Rabs (RN64 (c * v) - C * V0) <= 3 * W /\ Rabs (RN64 (c * v)) <= 45 / 1000000).
  { pose proof (mul_err c v C V0 _ _ _ _ Ec Ev Bv BC) as X. pose proof (pb _ _ _ _ Bc Bv) as V.
    pose proof (rnd (c * v) (-14) (-68) ltac:(lia) eq_refl ltac:(clear - V; ab)) as E. clear - X V E. split; ab. }
  destruct E1 as (E1 & P1). set (p1 := RN64 (c * v)) in *.
  assert (Ew : Rabs (RN64 (z * B) - Pb) <= 74 * W /\ Rabs (RN64 (z * B)) <= 201 / 100000).
  { pose proof (pb _ _ _ _ Zz B2) as V.
    pose proof (rnd (z * B) (-8) (-62) ltac:(lia) eq_refl ltac:(clear - V; ab)) as E.
    clear - V E Bz. split; ab. }
  destruct Ew as (Ew & Bw). set (w := RN64 (z * B)) in *.
  assert (Hs : Rabs sh <= U) by (rewrite Rabs_pos_eq; lra).
  assert (E2 : Rabs (RN64 (sh * w) - sh * Pb) <= U * (90 * W) /\ Rabs (RN64 (sh * w)) <= U * (202 / 100000)).
  { pose proof (pb _ _ _ _ Hs Ew) as X. replace (sh * (w - Pb)) with (sh * w - sh * Pb) in X by ring.
    pose proof (pb _ _ _ _ Hs Bw) as V. pose proof (UR (sh * w) ltac:(clear - V U1; ab)) as E.
    clear - X V E U1. split; ab. }
  destruct E2 as (E2 & P2). set (p2 := RN64 (sh * w)) in *.
  pose proof (UR (p1 + p2) ltac:(clear - P1 P2 U1; ab)) as E3. set (q1 := RN64 (p1 + p2)) in *.
  (* the small terms *)
  assert (E4 : Rabs (RN64 (RN64 (RN64 (c * l) + RN64 (cl * r)) + sl) - (C * l + cl * r + sl)) <= / 1000 * W /\
    Rabs (RN64 (RN64 (RN64 (c * l) + RN64 (cl * r)) + sl)) <= b2 (-27)).
  { pose proof (pb _ _ _ _ Ec L) as X. replace ((c - C) * l) with (c * l - C * l) in X by ring.
    pose proof (pb _ _ _ _ Bc L) as V.
    pose proof (rnd (c * l) (-29) (-83) ltac:(lia) eq_refl ltac:(clear - V; ab)) as F1.
    pose proof (pb _ _ _ _ L7 Rr) as V2.
    pose proof (rnd (cl * r) (-29) (-83) ltac:(lia) eq_refl ltac:(clear - V2; ab)) as F2.
    set (p3 := RN64 (c * l)) in *. set (p4 := RN64 (cl * r)) in *.
    pose proof (rnd (p3 + p4) (-28) (-82) ltac:(lia) eq_refl ltac:(clear - F1 F2 V V2; ab)) as F3.
    set (q2 := RN64 (p3 + p4)) in *.
    pose proof (rnd (q2 + sl) (-28) (-82) ltac:(lia) eq_refl ltac:(clear - F1 F2 F3 V V2 L8; ab)) as F4.
    clear - X V V2 F1 F2 F3 F4 L8. split; ab. }
  destruct E4 as (E4 & Q3). set (q3 := RN64 (RN64 (RN64 (c * l) + RN64 (cl * r)) + sl)) in *.
  assert (Bq : Rabs (q1 + q3) <= U * (21 / 10000) + 46 / 1000000) by (clear - P1 P2 E3 Q3 U1; ab).
  pose proof (UR (q1 + q3) ltac:(clear - Bq U1; ab)) as E5. fold C.
  split; [clear - E1 E2 E3 E4 E5 U1; ab | clear - Bq E5 U1; ab].
Qed.

(* ---- the first piece ---- *)

Lemma rel (v : R) (g : Z) : (-1022 <= g)%Z -> mu g v -> Rabs (RN64 v - v) <= b2 (-53) * Rabs v.
Proof.
  intros Hg M. destruct (Req_dec v 0) as [-> | N].
  - rewrite same by apply generic_format_0. rewrite Rminus_0_r, Rabs_R0. lra.
  - assert (H : b2 (-1022) <= Rabs v) by (apply Rle_trans with (b2 g); [apply bpow_le; exact Hg | apply mu_big;
      assumption]).
    pose proof (relative_error_N_FLT radix2 (-1074) 53 eq_refl (fun x => negb (Z.even x)) v H) as Q.
    change (Rabs (RN64 v - v) <= / 2 * b2 (1 + -53) * Rabs v) in Q. rewrite bpow_plus in Q. change (b2 1) with 2 in Q.
    lra.
Qed.
Lemma sec_0 (r l : R) : format64 l -> sec 0 r l =
  RN64 (RN64 (RN64 (RN64 (r + l) * RN64 (RN64 (r + l) * RN64 (r + l))) *
    horner model_steps sc_a (RN64 (RN64 (r + l) * RN64 (r + l)))) + l).
Proof.
  intro Fl. unfold sec. cbv zeta. destruct list_0 as (-> & -> & -> & ->).
  assert (F1 : format64 1) by (apply (whole_fmt 1); lia).
  rewrite !Rmult_0_l, !Rplus_0_r, (same 0) by apply generic_format_0. rewrite (same 1 F1), !Rmult_1_l, !Rplus_0_r.
  rewrite !(same l Fl).
  rewrite !(same (RN64 _)) by (apply generic_format_round; [exact v64 | apply valid_rnd_N]). reflexivity.
Qed.
Lemma first_err (h l : R) : arg h l -> h <= 1 / 16 -> Rabs (h + sec 0 h l - sin (h + l)) <= / 20 * b2 (-53) * (h + l) /\
  Rabs (sec 0 h l) <= h / 4 /\ 0 < h + l <= 62501 / 1000000.
Proof.
  intros (Mh & _ & [H1 _] & Ml & L1 & L2) H2. assert (H0 : 0 < h) by (pose proof (bpow_gt_0 radix2 (-26)); lra).
  assert (Rh : Rabs h <= 1 / 16) by (apply Rabs_le; lra). destruct (t_size h l Rh L1) as (T & _ & Bt).
  assert (Fl : format64 l) by (apply (mu_64 (-82)); [lia | exact Ml | exact L1]).
  destruct (sec_mu 0 h l ltac:(lia) Rh L1 Mh Ml) as [_ Mv]. rewrite (sec_0 h l Fl).
  assert (M0 : mu (-82) (h + l)) by (apply mu_plus; [apply (mu_down (-35)); [lia | exact Mh] | exact Ml]).
  pose proof (rel _ (-82) ltac:(lia) M0) as Et. pose proof (mu_round (-82) _ ltac:(lia) M0) as M1.
  assert (P0 : 0 < h + l) by (apply Rabs_le_inv in L2; lra). set (T0 := h + l) in *. set (t := RN64 T0) in *.
  destruct (z_size t Bt) as (Hz & Ht & _). pose proof (rel _ (-164) ltac:(lia) (mu_mult (-82) (-82) t t M1 M1)) as Ez.
  pose proof (mu_round (-164) _ ltac:(lia) (mu_mult (-82) (-82) t t M1 M1)) as M2. set (z := RN64 (t * t)) in *.
  destruct (a_ok z Hz) as (A1 & [_ A2] & _). set (A := horner model_steps sc_a z) in *.
  pose proof (rel _ (-246) ltac:(lia) (mu_mult (-82) (-164) t z M1 M2)) as Eu. set (u := RN64 (t * z)) in *.
  assert (Q0 : 0 <= T0 * T0 <= 4 / 1000) by (pose proof (pb _ _ _ _ T T); split; [apply Rle_0_sqr | ab]).
  pose proof (pa_range _ Q0) as PAz. pose proof (pa_diff z (T0 * T0) Hz Q0) as Dp. set (Pa := PA (T0 * T0)) in *.
  rewrite (Rabs_pos_eq T0) in Et by lra.
  (* t, z and u against the powers of T0 *)
  assert (Bt2 : 0 <= t <= 10001 / 10000 * T0) by (apply Rabs_le_inv in Et; pw; split; lra).
  assert (Dz : Rabs (z - T0 * T0) <= 4 * b2 (-53) * (T0 * T0)).
  { assert (Y : Rabs (t + T0) <= 20001 / 10000 * T0) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Et Y) as X.
    replace ((t - T0) * (t + T0)) with (t * t - T0 * T0) in X by ring.
    replace (b2 (-53) * T0 * (20001 / 10000 * T0)) with (20001 / 10000 * b2 (-53) * (T0 * T0)) in X by ring.
    rewrite (Rabs_pos_eq (t * t)) in Ez by lra. set (q := T0 * T0) in *. clear - X Ez Q0. ab. }
  assert (Bz : Rabs z <= 10001 / 10000 * (T0 * T0)) by (set (q := T0 * T0) in *; clear - Dz Q0; ab).
  assert (Q1 : 0 <= T0 * (T0 * T0) <= 4 / 1000 * T0).
  { split; [apply Rmult_le_pos; lra |]. rewrite (Rmult_comm (4 / 1000)). apply Rmult_le_compat_l; lra. }
  assert (Du : Rabs (u - T0 * (T0 * T0)) <= 7 * b2 (-53) * (T0 * (T0 * T0)) /\
    Rabs u <= 10002 / 10000 * (T0 * (T0 * T0))).
  { pose proof (mul_err t z T0 (T0 * T0) _ _ _ _ Et Dz Bz (Req_le _ _ (Rabs_pos_eq T0 (Rlt_le _ _ P0)))) as X.
    replace (b2 (-53) * T0 * (10001 / 10000 * (T0 * T0)) + T0 * (4 * b2 (-53) * (T0 * T0)))
      with (50001 / 10000 * b2 (-53) * (T0 * (T0 * T0))) in X by field.
    assert (Bt3 : Rabs t <= 10001 / 10000 * T0) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Bt3 Bz) as V.
    replace (10001 / 10000 * T0 * (10001 / 10000 * (T0 * T0)))
      with (100020001 / 100000000 * (T0 * (T0 * T0))) in V by field.
    set (q := T0 * (T0 * T0)) in *. clear - X V Eu Q1. set (m := Rabs (t * z)) in *.
    assert (Rabs (u - q) <= 7 * b2 (-53) * q) by ab. split; [assumption | ab]. }
  destruct Du as (Du & Bu). set (T3 := T0 * (T0 * T0)) in *.
  assert (Da : Rabs (A - Pa) <= 1058 * W).
  { set (q := T0 * T0) in *. unfold A in *. clear - A1 Dp Dz Q0. set (d := Rabs (z - q)) in *. ab. }
  assert (B3 : Rabs T3 <= T3) by (rewrite Rabs_pos_eq; lra).
  assert (Dv : Rabs (RN64 (u * A) - T3 * Pa) <= 2 * b2 (-53) * T3 /\ Rabs (RN64 (u * A)) <= 18 / 100 * T3).
  { pose proof (mul_err u A T3 Pa _ _ _ _ Du Da A2 B3) as X. pose proof (pb _ _ _ _ Bu A2) as V.
    destruct (a_ok z Hz) as (_ & [A3 _] & A4). fold A in A3, A4.
    assert (MA : mu (-55) A) by (apply (mu_low _ (-3)); [lia | reflexivity | exact A4 |
      change (b2 (-3)) with (/ 8); lra]).
    pose proof (rel _ (-301) ltac:(lia) (mu_mult (-246) (-55) u A (mu_round (-246) _ ltac:(lia)
      (mu_mult (-82) (-164) t z M1 M2)) MA)) as E. pose proof (Rabs_triang (RN64 (u * A) - u * A) (u * A)) as Y.
    replace (RN64 (u * A) - u * A + u * A) with (RN64 (u * A)) in Y by ring.
    clear - X V E Q1 P0 Y. set (m := Rabs (u * A)) in *.
    split; [clear Y; ab | clear X; set (k := Rabs (RN64 (u * A) - u * A)) in *; pw; lra]. }
  destruct Dv as (Dv & Bv). fold t z u A in Mv. set (v := RN64 (u * A)) in *.
  assert (Eb : Rabs (RN64 (v + l) - (v + l)) <= b2 (-53) * Rabs (v + l)).
  { apply (rel _ (-302)); [lia |]. apply mu_plus; [exact Mv | apply (mu_down (-82)); [lia | exact Ml]]. }
  assert (G : Rabs (sin T0 - (T0 + T3 * Pa)) <= 32 * W * T0).
  { pose proof (gs_small T0 ltac:(clear - T; ab)) as G. unfold gs in G. rewrite (Rabs_pos_eq T0) in G by lra. exact G. }
  assert (S : Rabs (v + l) <= 18 / 100 * T3 + h / 32) by (clear - Bv L2 Q1; ab).
  assert (Hh : T0 <= 33 / 32 * h /\ 31 / 32 * h <= T0) by (unfold T0; clear - L2; ab || (apply Rabs_le_inv in L2; lra)).
  fold t z u A v. unfold T0 in G at 2. clear - Eb G S Dv Q1 Hh H0 P0 T Bv L2. set (m := Rabs (v + l)) in *.
  split; [| split; [| split; [exact P0 |]]]; ab.
Qed.

(* ---- a piece after the first ---- *)

Lemma later_gap (i : nat) (r l : R) : (1 <= i <= 13)%nat -> Rabs r <= 1 / 16 -> Rabs l <= b2 (-29) ->
  Rabs (look sc_sh i + look sc_ch i * r + want i r l - sin (IZR (Z.of_nat i) / 8 + (r + l))) <=
    (18 + 20 * look sc_sh i) * W.
Proof.
  intros Hi Rr L. destruct (t_size r l Rr L) as (T & _ & _). rewrite sin_plus. unfold want. cbv zeta.
  destruct (sc_lists i Hi) as (_ & _ & _ & _ & L5 & _ & _ & L8 & L9 & L10).
  assert (Q0 : 0 <= (r + l) * (r + l) <= 4 / 1000) by (pose proof (pb _ _ _ _ T T); split; [apply Rle_0_sqr | ab]).
  pose proof (gs_small (r + l) ltac:(clear - T; ab)) as Gs. pose proof (gc_small (r + l) ltac:(clear - T; ab)) as Gc.
  pose proof (pa_range _ Q0) as Pa. pose proof (pb_range _ Q0) as Pb.
  pose proof (COS_bound (IZR (Z.of_nat i) / 8)) as Cb.
  set (x := IZR (Z.of_nat i) / 8) in *. set (T0 := r + l) in *.
  set (sh := look sc_sh i) in *. set (ch := look sc_ch i) in *. set (cl := look sc_cl i) in *.
  set (sl := look sc_sl i) in *.
  assert (Q : Rabs (T0 * T0) <= 4 / 1000) by (apply Rabs_le; lra).
  assert (X1 : Rabs ((sin x - sh) * (T0 * T0 * PB (T0 * T0))) <= 15 * W).
  { assert (Y : Rabs (sin x - sh) <= 7130 * W) by (clear - L8 L9; ab). pose proof (pb _ _ _ _ Q Pb) as V.
    pose proof (pb _ _ _ _ Y V) as Z. clear - Z. apply Rle_trans with (1 := Z). pw. lra. }
  assert (X2 : Rabs ((cos x - (ch + cl)) * (T0 + T0 * (T0 * T0) * PA (T0 * T0))) <= / 100 * W).
  { assert (Y : Rabs (cos x - (ch + cl)) <= b2 (-76)) by (rewrite Rabs_minus_sym; exact L10).
    pose proof (pb _ _ _ _ (pb _ _ _ _ T Q) Pa) as V.
    assert (V2 : Rabs (T0 + T0 * (T0 * T0) * PA (T0 * T0)) <= 1) by (set (q := T0 * (T0 * T0) * _) in *; clear - T V;
      ab).
    pose proof (pb _ _ _ _ Y V2) as Z. clear - Z. apply Rle_trans with (1 := Z). pw. lra. }
  assert (X3 : Rabs (cos x * gs T0) <= 19 / 10 * W + / 10 * W + / 100 * W).
  { assert (Y : Rabs (cos x) <= 1) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ Y Gs) as Z. clear - Z T.
    apply Rle_trans with (1 := Z). pw. lra. }
  assert (X4 : Rabs (sin x * gc T0) <= (20 * sh + / 100) * W).
  { assert (Y : Rabs (sin x) <= sh + / 100000) by (clear - L5 L8 L9; ab). pose proof (pb _ _ _ _ Y Gc) as Z. clear - Z.
    apply Rle_trans with (1 := Z). pw. lra. }
  apply (Rabs_le_inv _ _) in L9.
  replace (sh + ch * r + ((ch + cl) * (T0 * (T0 * T0) * PA (T0 * T0)) + sh * (T0 * T0 * PB (T0 * T0)) + (ch + cl) * l +
    cl * r + sl) - (sin x * cos T0 + cos x * sin T0)) with
    ((sh + sl - sin x) - (sin x - sh) * (T0 * T0 * PB (T0 * T0)) -
     (cos x - (ch + cl)) * (T0 + T0 * (T0 * T0) * PA (T0 * T0)) - cos x * gs T0 - sin x * gc T0)
    by (unfold gs, gc, T0; ring).
  set (y1 := (sin x - sh) * _) in *. set (y2 := (cos x - (ch + cl)) * _) in *. set (y3 := cos x * _) in *.
  set (y4 := sin x * _) in *. clear - L9 X1 X2 X3 X4. ab.
Qed.

(* the sine from the i-th piece on is not small *)
Lemma sine_low (i : nat) (T : R) : (1 <= i <= 13)%nat -> Rabs T <= 62501 / 1000000 ->
  623 / 10000 <= sin (IZR (Z.of_nat i) / 8 + T) /\ ((2 <= i)%nat -> 185 / 1000 <= sin (IZR (Z.of_nat i) / 8 + T)) /\
  ((3 <= i)%nat -> 305 / 1000 <= sin (IZR (Z.of_nat i) / 8 + T)).
Proof.
  intros Hi H. apply Rabs_le_inv in H. set (n := IZR (Z.of_nat i)).
  assert (N : forall k : nat, (k <= i)%nat -> IZR (Z.of_nat k) <= n <= 13)
    by (intros k Hk; split; apply IZR_le; lia).
  split; [| split; intro K].
  - pose proof (N 1%nat ltac:(lia)) as Q. cbn in Q. destruct (TrigSums.sin_floor (624 / 10000) (n / 8 + T) ltac:(lra)
    ltac:(lra)); lra.
  - pose proof (N 2%nat K) as Q. cbn in Q. destruct (TrigSums.sin_floor (1874 / 10000) (n / 8 + T) ltac:(lra)
    ltac:(lra)); lra.
  - pose proof (N 3%nat K) as Q. cbn in Q. destruct (TrigSums.sin_floor (3124 / 10000) (n / 8 + T) ltac:(lra)
    ltac:(lra)); lra.
Qed.
Lemma sh_low : look sc_sh 1 <= / 8 /\ look sc_sh 2 <= / 4.
Proof. unfold look. cbn [nth sc_sh fst snd]. pw. split; lra. Qed.

Lemma later_err (i : nat) (r l : R) : (1 <= i <= 13)%nat -> Rabs r <= 1 / 16 -> Rabs l <= b2 (-29) ->
  let s := sin (IZR (Z.of_nat i) / 8 + (r + l)) in
  Rabs (look sc_sh i + look sc_ch i * r + sec i r l - s) <= 7 / 8 * b2 (-56) * s /\ Rabs (sec i r l) <= s / 8.
Proof.
  intros Hi Rr L s. destruct (t_size r l Rr L) as (T & _ & _). pose proof (later_gap i r l Hi Rr L) as G.
  destruct (sine_low i (r + l) Hi T) as (S1 & S2 & S3). fold s in G, S1, S2, S3.
  destruct (sc_lists i Hi) as (_ & _ & _ & _ & L5 & _). destruct sh_low as [K1 K2].
  assert (Z : exists U : R, Rabs (sec i r l - want i r l) <= (122 * U + 4) * W /\ Rabs (sec i r l) <= U / 256 /\
    (122 * U + 4) + (18 + 20 * look sc_sh i) <= 895 * s /\ U / 256 <= s / 8).
  { destruct (Nat.eq_dec i 1) as [-> | N1]; [| destruct (Nat.eq_dec i 2) as [-> | N2]].
    - exists (/ 8). destruct (sec_err 1 r l (/ 8) (-3) Hi Rr L ltac:(lia) eq_refl K1) as [E1 E2].
      split; [exact E1 | split; [exact E2 | split; lra]].
    - exists (/ 4). destruct (sec_err 2 r l (/ 4) (-2) Hi Rr L ltac:(lia) eq_refl K2) as [E1 E2].
      specialize (S2 ltac:(lia)). split; [exact E1 | split; [exact E2 | split; lra]].
    - exists 1. destruct (sec_err i r l 1 0 Hi Rr L ltac:(lia) eq_refl ltac:(lra)) as [E1 E2].
      specialize (S3 ltac:(lia)). split; [exact E1 | split; [exact E2 | split; lra]]. }
  destruct Z as (U & E1 & E2 & E3 & E4). clear - G E1 E2 E3 E4. set (sh := look sc_sh i) in *.
  set (chr := look sc_ch i * r) in *. split; [| lra].
  assert (E : ((122 * U + 4) + (18 + 20 * sh)) * W <= 895 * s * W) by (apply Rmult_le_compat_r;
    [apply bpow_ge_0 | exact E3]).
  replace (7 / 8 * b2 (-56) * s) with (896 * s * W) by (pw; field).
  assert (S : 0 <= s * W) by (assert (0 <= (122 * U + 4 + (18 + 20 * sh)) * W) by (apply Rabs_le_inv in E1;
    apply Rabs_le_inv in G; lra); lra).
  apply Rabs_le_inv in E1. apply Rabs_le_inv in G. apply Rabs_le. lra.
Qed.

(* ---- the core ---- *)

Theorem core_good (h l : R) : arg h l -> let (a, b) := sc_core model_steps h l in
  pair64 a b /\ Rabs (a + b - sin (h + l)) <= 7 / 8 * b2 (-56) * sin (h + l) /\ 0 < sin (h + l).
Proof.
  intro H. destruct (core_ok h l H) as (i & r & -> & Hi & Rr & Eh & Mr & Fa).
  pose proof H as (Mh & _ & [H1 H2] & Ml & L1 & L2).
  assert (Fb : format64 (sec i r l)) by (apply generic_format_round; [exact v64 | apply valid_rnd_N]).
  assert (Big : sec i r l = 0 \/ b2 (-700) <= Rabs (sec i r l)).
  { destruct (Req_dec (sec i r l) 0) as [Z | N]; [left; exact Z | right].
    apply Rle_trans with (b2 (-385)); [apply bpow_le; lia |]. apply mu_big; [| exact N].
    apply (sec_mu i r l Hi Rr L1 Mr Ml). }
  destruct (Nat.eq_dec i 0) as [-> | N].
  - cbn [Z.of_nat] in Eh. assert (r = h) as -> by lra. clear Eh. destruct list_0 as (E1 & E2 & _). rewrite E1, E2 in *.
    replace (0 + 1 * h) with h in * by ring. apply Rabs_le_inv in Rr.
    destruct (first_err h l H ltac:(lra)) as (D1 & D2 & D3 & D4).
    assert (S : 9 / 10 * (h + l) <= sin (h + l)).
    { pose proof (gs_small (h + l) ltac:(apply Rabs_le; lra)) as G. unfold gs in G.
      rewrite (Rabs_pos_eq (h + l)) in G by lra.
      assert (Q0 : 0 <= (h + l) * (h + l) <= 4 / 1000).
      { assert (A : Rabs (h + l) <= 62501 / 1000000) by (apply Rabs_le; lra). pose proof (pb _ _ _ _ A A).
        split; [apply Rle_0_sqr | ab]. }
      pose proof (pa_range _ Q0) as Pa. assert (Q : Rabs ((h + l) * ((h + l) * (h + l))) <= 4 / 1000 * (h + l)).
      { rewrite (Rmult_comm (4 / 1000)). apply pb; apply Rabs_le; lra. }
      pose proof (pb _ _ _ _ Q Pa) as V. set (q := (h + l) * ((h + l) * (h + l)) * _) in *. set (T0 := h + l) in *.
      clear - G V D3. ab. }
    assert (H0 : 0 < h) by (pose proof (bpow_gt_0 radix2 (-26)); lra).
    split; [split; [exact Fa | split; [exact Fb | split; [rewrite (Rabs_pos_eq h); lra | exact Big]]] | split; [| lra]].
    apply Rle_trans with (1 := D1). set (T0 := h + l) in *. clear - S D3. pw. lra.
  - assert (Hi1 : (1 <= i <= 13)%nat) by lia. destruct (later_err i r l Hi1 Rr L1) as [D1 D2].
    replace (IZR (Z.of_nat i) / 8 + (r + l)) with (h + l) in D1, D2 by (rewrite Eh; ring).
    assert (S : 0 < sin (h + l)).
    { destruct (t_size r l Rr L1) as (T & _). pose proof (sine_low i (r + l) Hi1 T) as (S & _).
      replace (IZR (Z.of_nat i) / 8 + (r + l)) with (h + l) in S by (rewrite Eh; ring). lra. }
    split; [| split; [exact D1 | exact S]]. split; [exact Fa | split; [exact Fb | split; [| exact Big]]].
    apply Rle_trans with (1 := D2). apply Rle_trans with (2 := Rle_abs _). set (a := look sc_sh i + _) in *.
    set (b := sec i r l) in *. set (s := sin (h + l)) in *. clear - D1 D2 S. ab.
Qed.
