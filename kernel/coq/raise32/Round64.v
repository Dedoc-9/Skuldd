(* Round64.v: one rounding to binary64: its error as a power of two, sums that are exact, the step to the nearest
   whole number, and scaling by a power of two. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
Open Scope R_scope.

#[export] Instance p53 : Prec_gt_0 53 := eq_refl.
#[export] Instance p24 : Prec_gt_0 24 := eq_refl.
#[export] Instance v64 : Valid_exp fexp64 := FLT_exp_valid (-1074) 53.
#[export] Instance v32 : Valid_exp fexp32 := FLT_exp_valid (-149) 24.
Notation b2 := (bpow radix2).

(* powers of two with a written exponent become numbers *)
Ltac pw := repeat match goal with
  | |- context [bpow radix2 Z0] => change (bpow radix2 Z0) with 1
  | |- context [bpow radix2 (Zneg ?p)] =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zneg p)) with (/ IZR v)
  | |- context [bpow radix2 (Zpos ?p)] =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zpos p)) with (IZR v)
  | H : context [bpow radix2 Z0] |- _ => change (bpow radix2 Z0) with 1 in H
  | H : context [bpow radix2 (Zneg ?p)] |- _ =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zneg p)) with (/ IZR v) in H
  | H : context [bpow radix2 (Zpos ?p)] |- _ =>
      let v := eval vm_compute in (Z.pow_pos 2 p) in change (bpow radix2 (Zpos p)) with (IZR v) in H
  end.
(* bounds on absolute values from bounds on absolute values *)
Ltac ab := repeat match goal with H : Rabs _ <= _ |- _ => apply Rabs_le_inv in H end; try apply Rabs_le; pw; lra.

Lemma pb (x y a b : R) : Rabs x <= a -> Rabs y <= b -> Rabs (x * y) <= a * b.
Proof. intros. rewrite Rabs_mult. apply Rmult_le_compat; try apply Rabs_pos; assumption. Qed.

(* the error of one rounding, for a value of at most 2^e *)
Lemma rnd (v : R) (e f : Z) : (-1021 <= e)%Z -> f = (e - 54)%Z -> Rabs v <= b2 e -> Rabs (RN64 v - v) <= b2 f.
Proof.
  intros He -> [H | H].
  - destruct (Req_dec v 0) as [-> | N].
    + rewrite round_0 by apply valid_rnd_N. rewrite Rminus_0_r, Rabs_R0. apply bpow_ge_0.
    + eapply Rle_trans; [apply error_le_half_ulp; exact v64 |].
      rewrite ulp_neq_0 by exact N. replace (e - 54)%Z with (-1 + (e - 53))%Z by lia. rewrite bpow_plus.
      change (b2 (-1)) with (/ 2). apply Rmult_le_compat_l; [lra |]. apply bpow_le. unfold cexp, FLT_exp.
      assert (mag radix2 v <= e)%Z by (apply mag_le_bpow; assumption). lia.
  - rewrite round_generic; [| apply valid_rnd_N |].
    + unfold Rminus. rewrite Rplus_opp_r, Rabs_R0. apply bpow_ge_0.
    + apply generic_format_abs_inv. rewrite H. apply generic_format_bpow. unfold FLT_exp. lia.
Qed.

Lemma same (v : R) : format64 v -> RN64 v = v.
Proof. intro H. apply round_generic; [apply valid_rnd_N | exact H]. Qed.
Lemma fmt (m e : Z) : (Z.abs m < 2 ^ 53)%Z -> (-1074 <= e)%Z -> format64 (IZR m * b2 e).
Proof.
  intros H1 H2. apply generic_format_FLT.
  exact (FLT_spec radix2 (-1074) 53 _ (Float radix2 m e) eq_refl H1 H2).
Qed.
Lemma whole_fmt (m : Z) : (Z.abs m < 2 ^ 53)%Z -> format64 (IZR m).
Proof. intro H. rewrite <- (Rmult_1_r (IZR m)). exact (fmt m 0 H ltac:(lia)). Qed.
Lemma f32_64 (x : R) : format32 x -> format64 x.
Proof.
  intro F. apply FLT_format_generic in F; [| reflexivity]. destruct F as [f Fx Fm Fe].
  apply generic_format_FLT. refine (FLT_spec radix2 (-1074) 53 _ f Fx _ _); [| lia].
  apply Z.lt_trans with (1 := Fm). reflexivity.
Qed.

(* a binary32 number of at least 2^e is a whole number of steps of 2^(e - 23) *)
Lemma f32_steps (x : R) (e g : Z) : (-126 <= e)%Z -> g = (e - 23)%Z -> format32 x -> b2 e <= Rabs x ->
  exists k : Z, x = IZR k * b2 g.
Proof.
  intros He -> F H.
  assert (M : (e + 1 <= mag radix2 x)%Z) by (apply mag_ge_bpow; replace (e + 1 - 1)%Z with e by lia; exact H).
  assert (C : (e - 23 <= cexp radix2 fexp32 x)%Z) by (unfold cexp, FLT_exp; lia).
  exists (Ztrunc (scaled_mantissa radix2 fexp32 x) * 2 ^ (cexp radix2 fexp32 x - (e - 23)))%Z.
  refine (eq_trans F _). unfold F2R. cbn [Fnum Fexp]. rewrite mult_IZR, Rmult_assoc. f_equal.
  change (2 ^ (cexp radix2 fexp32 x - (e - 23)))%Z with (Zpower radix2 (cexp radix2 fexp32 x - (e - 23))).
  rewrite IZR_Zpower by lia. rewrite <- bpow_plus. f_equal. lia.
Qed.

(* adding 3 2^51 and taking it off again leaves the nearest whole number *)
Lemma whole_ok (v : R) : Rabs v <= 8192 -> exists N : Z,
  RN64 (RN64 (v + IZR 3 * b2 51) - IZR 3 * b2 51) = IZR N /\ Rabs (v - IZR N) <= / 2.
Proof.
  intro H. apply Rabs_le_inv in H. set (w := v + IZR 3 * b2 51).
  assert (B : b2 52 <= w < b2 53) by (unfold w; pw; lra).
  assert (C : cexp radix2 fexp64 w = 0%Z).
  { unfold cexp. rewrite (mag_unique radix2 w 53); [reflexivity |].
    rewrite Rabs_pos_eq by (pose proof (bpow_ge_0 radix2 52); lra). exact B. }
  assert (E : RN64 w = IZR (ZnearestE w)).
  { unfold round, scaled_mantissa, F2R. rewrite C. cbn [Z.opp bpow Fnum Fexp]. rewrite !Rmult_1_r. reflexivity. }
  pose proof (Znearest_half (fun x => negb (Z.even x)) w) as D.
  exists (ZnearestE w - 6755399441055744)%Z. rewrite E. set (K := ZnearestE w) in *. rewrite minus_IZR.
  assert (V : IZR 3 * b2 51 = 6755399441055744) by (pw; lra).
  assert (D' : Rabs (v - (IZR K - 6755399441055744)) <= / 2).
  { replace (v - (IZR K - 6755399441055744)) with (w - IZR K) by (unfold w; rewrite V; ring). exact D. }
  split; [| exact D']. rewrite V, <- minus_IZR. apply same, whole_fmt.
  apply lt_IZR. rewrite abs_IZR, minus_IZR. apply Rle_lt_trans with 8193; [| apply IZR_lt; reflexivity]. ab.
Qed.

(* rounding scales with a power of two as long as the lower edge of the format is not met *)
Lemma round_scale (a k : Z) (x : R) : b2 a <= x -> (-1022 <= a)%Z -> (-1022 <= a + k)%Z ->
  RN64 (x * b2 k) = RN64 x * b2 k.
Proof.
  intros Hx H1 H2. pose proof (bpow_gt_0 radix2 a) as Pa. assert (X : 0 < x) by lra.
  assert (M : (a + 1 <= mag radix2 x)%Z).
  { apply mag_ge_bpow. replace (a + 1 - 1)%Z with a by lia. rewrite Rabs_pos_eq by lra. exact Hx. }
  assert (C : cexp radix2 fexp64 (x * b2 k) = (cexp radix2 fexp64 x + k)%Z).
  { unfold cexp, FLT_exp. rewrite mag_mult_bpow by lra. lia. }
  unfold round, scaled_mantissa. rewrite C.
  replace (x * b2 k * b2 (- (cexp radix2 fexp64 x + k))) with (x * b2 (- cexp radix2 fexp64 x)).
  - unfold F2R. cbn [Fnum Fexp]. rewrite bpow_plus. ring.
  - rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal. lia.
Qed.
