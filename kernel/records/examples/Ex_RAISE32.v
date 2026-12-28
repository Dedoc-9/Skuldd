(* Ex_RAISE32.v: plain examples of what the statement RAISE32 says (kernel/coq/raise32/RAISE32_Statement.v).

   Each fact of EX_RAISE32 is about numbers that are written out. Coq derives each one from the statement alone: not
   from its proof, and not by running the functions. If no input met a condition of the statement, or if a part of it
   said nothing, this file would not compile.

   What it is about. exp32d, log32c, sin32c and cos32c below stand for G_exp32d ieee_steps, G_log32c ieee_steps,
   G_sin32c ieee_steps and G_cos32c ieee_steps: e^x, ln x, sin x and cos x for binary32 numbers, computed with IEEE
   binary64 operations. The statement says that the answer is one of the two binary32 numbers around the exact value,
   and that it is the nearest one if the exact value is not too close to the middle of two binary32 numbers. The last
   four facts have one condition, all_far: that this holds for every input. all_far is measured and not proved. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps RAISE32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The inputs. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside each:
   its value, and its 32 bits as a binary32 number, in base 16. *)
Definition zero : b64 := B754_zero false.                                                  (* +0, bits 00000000 *)
Definition one : b64 := @B754_finite 53 1024 false 4503599627370496 (-52) eq_refl.         (* 1, bits 3F800000 *)
Definition minus_one : b64 := @B754_finite 53 1024 true 4503599627370496 (-52) eq_refl.    (* -1, bits BF800000 *)
Definition two : b64 := @B754_finite 53 1024 false 4503599627370496 (-51) eq_refl.         (* 2, bits 40000000 *)
Definition four : b64 := @B754_finite 53 1024 false 4503599627370496 (-50) eq_refl.        (* 4, bits 40800000 *)
Definition small : b64 := @B754_finite 53 1024 false 4503599627370496 (-64) eq_refl.
  (* 2^-12 = 1/4096, bits 39800000 *)
Definition smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest binary32 number above 0 *)
Definition highest : b64 := @B754_finite 53 1024 false 6243314248450048 (-46) eq_refl.
  (* 88.72283172607421875, bits 42B17217, the highest input of exp32d *)
Definition quarter : b64 := @B754_finite 53 1024 false 7074237948887040 (-52) eq_refl.
  (* 1.57079637050628662109375, bits 3FC90FDB, about pi/2, the highest input of sin32c *)
Definition half_turn : b64 := @B754_finite 53 1024 false 7074237412016128 (-51) eq_refl.
  (* 3.141592502593994140625, bits 40490FDA, just below pi, the highest input of cos32c *)

(* The answers. *)
Definition e1 : R := 11401300 / 4194304.        (* 2.71828174591064453125, bits 402DF854, nearest to e *)
Definition e2 : R := 15495974 / 2097152.        (* 7.38905620574951171875, bits 40EC7326, nearest to e^2 *)
Definition ln2 : R := 11629080 / 16777216.      (* 0.693147182464599609375, bits 3F317218, nearest to ln 2 *)
Definition ln4 : R := 11629080 / 8388608.       (* 1.38629436492919921875, bits 3FB17218, nearest to ln 4 *)
Definition sin1 : R := 14117540 / 16777216.     (* 0.8414709568023681640625, bits 3F576AA4, nearest to sin 1 *)
Definition cos1 : R := 9064768 / 16777216.      (* 0.540302276611328125, bits 3F0A5140, nearest to cos 1 *)

(* 2. The facts, part by part of the statement. *)
(* gives r v: the binary64 result r is a finite number (no infinity and no NaN), and its value is v. *)
Definition gives (r : b64) (v : R) : Prop := is_finite r = true /\ B2R r = v.
(* same_side e v: everything within e times |v| of v rounds to one binary32 number. all_far: this holds for every input
   of the four functions, with e = 5 / 2^55, 73 / 2^64, 9 / 2^59 and 9 / 2^59. The statement calls it RAISE32_CLEAR. *)
Definition same_side (e v : R) : Prop := RN32 (v - e * Rabs v) = RN32 (v + e * Rabs v).
Definition all_far : Prop :=
  (forall x : R, format32 x -> - (13627828 / 131072) <= x <= 11629079 / 131072 ->
   same_side (5 / 36028797018963968) (exp x)) /\
  (forall x : R, format32 x -> 0 < x < 340282366920938463463374607431768211456 ->
   same_side (73 / 18446744073709551616) (ln x)) /\
  (forall x : R, format32 x -> Rabs x <= 13176795 / 8388608 -> same_side (9 / 576460752303423488) (sin x)) /\
  (forall x : R, format32 x -> Rabs x <= 13176794 / 4194304 -> same_side (9 / 576460752303423488) (cos x)).

Definition EX_RAISE32 : Prop := RAISE32 ->
  let exp32d := G_exp32d ieee_steps in
  let log32c := G_log32c ieee_steps in
  let sin32c := G_sin32c ieee_steps in
  let cos32c := G_cos32c ieee_steps in
  (* RAISE32_EXP: the computed e^0 is 1, and the computed e^1 is the binary32 number nearest to e = 2.71828182... *)
  (gives (exp32d zero) 1 /\ gives (exp32d one) e1) /\
  (* RAISE32_LOG: the computed ln 1 is 0, and the computed ln 2 is the number nearest to 0.69314718... *)
  (gives (log32c one) 0 /\ gives (log32c two) ln2) /\
  (* RAISE32_SIN and RAISE32_COS: the same at 0 and at 1. *)
  (gives (sin32c zero) 0 /\ gives (sin32c one) sin1) /\
  (gives (cos32c zero) 1 /\ gives (cos32c one) cos1) /\
  (* RAISE32_SMALL: the computed sine of 1/4096 is 1/4096, and that is the nearest number to the exact sine. *)
  (B2R (sin32c small) = / 4096 /\ RN32 (sin (/ 4096)) = / 4096) /\
  (* RAISE32_ENDS: one step above the highest input of exp32d, e^x is larger than 2^128 - 2^103, from where on the
     nearest answer is infinity; one step below the lowest input it is smaller than 2^-150, where it is 0. *)
  (bpow radix2 128 - bpow radix2 103 < exp (11629080 / 131072) /\
   exp (- (13627829 / 131072)) < bpow radix2 (-150)) /\
  (* RAISE32_LANDS: at an end of each range the answer is a finite binary32 number. *)
  (finite32 (B2R (exp32d highest)) /\ finite32 (B2R (log32c smallest)) /\ finite32 (B2R (sin32c quarter)) /\
   finite32 (B2R (cos32c half_turn))) /\
  (* RAISE32_CR_OF_CLEAR: if all_far holds, the computed e^2, ln 4, sin (-1) and cos (-1) are the nearest numbers. *)
  (all_far ->
   B2R (exp32d two) = e2 /\ B2R (log32c four) = ln4 /\ B2R (sin32c minus_one) = - sin1 /\
   B2R (cos32c minus_one) = cos1).

(* 3. What the derivation needs. First the values of the inputs, and that they lie in the ranges. *)
Lemma one_is : B2R one = 1.
Proof. unfold one, B2R, F2R. simpl. lra. Qed.
Lemma minus_one_is : B2R minus_one = -1.
Proof. unfold minus_one, B2R, F2R. simpl. lra. Qed.
Lemma two_is : B2R two = 2.
Proof. unfold two, B2R, F2R. simpl. lra. Qed.
Lemma four_is : B2R four = 4.
Proof. unfold four, B2R, F2R. simpl. lra. Qed.
Lemma small_is : B2R small = / 4096.
Proof. unfold small, B2R, F2R. simpl. lra. Qed.
Lemma smallest_is : B2R smallest = bpow radix2 (-149).
Proof.
  unfold smallest, B2R, F2R. simpl (Fnum _). simpl (Fexp _). simpl (cond_Zopp _ _).
  change (IZR 4503599627370496) with (bpow radix2 52). rewrite <- bpow_plus. reflexivity.
Qed.
Lemma highest_is : B2R highest = 11629079 / 131072.
Proof. unfold highest, B2R, F2R. simpl. lra. Qed.
Lemma quarter_is : B2R quarter = 13176795 / 8388608.
Proof. unfold quarter, B2R, F2R. simpl. lra. Qed.
Lemma half_turn_is : B2R half_turn = 13176794 / 4194304.
Proof. unfold half_turn, B2R, F2R. simpl. lra. Qed.

Lemma ends : bpow radix2 (-17) = / 131072 /\ bpow radix2 (-22) = / 4194304 /\ bpow radix2 (-23) = / 8388608.
Proof. repeat split. Qed.
Lemma exp_in (x : R) : format32 x -> -100 <= x <= 11629079 / 131072 -> exp_range x.
Proof. intros F I. destruct ends as [E _]. unfold exp_range. rewrite E. split; [exact F | lra]. Qed.
Lemma ln_in (x : R) : format32 x -> 0 < x <= 4 -> ln_range x.
Proof. intros F I. split; [exact F | split; [lra |]]. apply Rle_lt_trans with 4; [lra | simpl; lra]. Qed.
Lemma sine_in (x : R) : format32 x -> Rabs x <= 13176795 / 8388608 -> sine_range x.
Proof. intros F I. destruct ends as [_ [_ E]]. unfold sine_range. rewrite E. split; [exact F | lra]. Qed.
Lemma cosine_in (x : R) : format32 x -> Rabs x <= 13176794 / 4194304 -> cosine_range x.
Proof. intros F I. destruct ends as [_ [E _]]. unfold cosine_range. rewrite E. split; [exact F | lra]. Qed.
Lemma ones : (Rabs 0 = 0 /\ Rabs 1 = 1 /\ Rabs (-1) = 1) /\ format32 0 /\ format32 1 /\ format32 (-1) /\ format32 2 /\
  format32 4.
Proof.
  refine (conj (conj Rabs_R0 (conj Rabs_R1 _)) _); [rewrite Rabs_left; lra |].
  refine (conj _ (conj _ (conj _ (conj _ _)))); [apply (int32 0) | apply (int32 1) | apply (int32 (-1)) |
    apply (int32 2) | apply (int32 4)]; lia.
Qed.

(* A value that lies well inside the space of one binary32 number: everything near it rounds to that number. *)
Lemma clear_near (e v : R) (m k : Z) : (2 ^ 23 < m < 2 ^ 24)%Z -> (-149 <= k)%Z -> 0 <= e -> 0 <= v ->
  IZR m - / 2 < (v - e * v) * bpow radix2 (- k) -> (v + e * v) * bpow radix2 (- k) < IZR m + / 2 ->
  clear32 e v /\ RN32 v = IZR m * bpow radix2 k.
Proof.
  intros M K E V L U. pose proof (bpow_gt_0 radix2 (- k)) as S.
  assert (M1 : 8388609 <= IZR m) by (apply IZR_le; lia).
  assert (W : 0 <= e * v) by (apply Rmult_le_pos; assumption).
  assert (A : forall w : R, v - e * v <= w <= v + e * v -> RN32 w = IZR m * bpow radix2 k).
  { intros w [W1 W2].
    assert (L1 : (v - e * v) * bpow radix2 (- k) <= w * bpow radix2 (- k)) by (apply Rmult_le_compat_r; lra).
    assert (U1 : w * bpow radix2 (- k) <= (v + e * v) * bpow radix2 (- k)) by (apply Rmult_le_compat_r; lra).
    apply (near m k); [lia | lia | apply Rabs_def1; lra | lra]. }
  split; [| apply A; lra]. unfold clear32. rewrite (Rabs_pos_eq v) by exact V.
  rewrite (A (v - e * v)) by lra. rewrite (A (v + e * v)) by lra. reflexivity.
Qed.
Lemma units : 5 * bpow radix2 (-55) = 5 / 36028797018963968 /\ 73 * bpow radix2 (-64) = 73 / 18446744073709551616 /\
  9 * bpow radix2 (-59) = 9 / 576460752303423488.
Proof. repeat split. Qed.

(* The exact values. e and sin 1 and cos 1 by the series of Coq's library, ln 2 from Numbers.v. *)
Lemma e_close : 271828182 / 100000000 <= exp 1 <= 27182818446 / 10000000000.
Proof.
  destruct (exp_neg 1 5) as [L _]; [lra |]. destruct (exp_neg 1 6) as [_ U]; [lra |].
  cbv beta iota zeta delta [sum_f_R0 tg_alt Nat.mul Nat.add] in L, U.
  destruct factorials as [[F0 [F1 [F2 [F3 [F4 F5]]]]] [F6 [F7 [F8 [F9 [F10 [F11 F12]]]]]]].
  rewrite F0, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11 in L.
  rewrite F0, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11, F12 in U.
  assert (A : 3678794390 / 10000000000 <= exp (- (1))) by lra.
  assert (B : exp (- (1)) <= 3678794414 / 10000000000) by lra. clear L U.
  rewrite exp_Ropp in A, B. pose proof (exp_pos 1) as P. revert A B P. generalize (exp 1). intros y A B P.
  assert (I : / y * y = 1) by (apply Rinv_l; lra).
  assert (A' : 3678794390 / 10000000000 * y <= 1) by (rewrite <- I; apply Rmult_le_compat_r; lra).
  assert (B' : 1 <= 3678794414 / 10000000000 * y) by (rewrite <- I at 1; apply Rmult_le_compat_r; lra).
  lra.
Qed.
Lemma facts : INR (fact 13) = 6227020800.
Proof. destruct factorials as [_ [_ [_ [_ [_ [_ [_ F]]]]]]]. exact (fS _ _ F). Qed.
Lemma sin1_close : 8414709846 / 10000000000 <= sin 1 <= 8414709849 / 10000000000.
Proof.
  destruct (pre_sin_bound 1 2) as [L U]; [lra | lra |].
  cbv beta iota zeta delta [sin_approx sum_f_R0 sin_term Nat.mul Nat.add] in L, U.
  destruct factorials as [[F0 [F1 [F2 [F3 [F4 F5]]]]] [F6 [F7 [F8 [F9 [F10 [F11 F12]]]]]]]. pose proof facts as F13.
  rewrite F1, F3, F5, F7, F9, F11 in L. rewrite F1, F3, F5, F7, F9, F11, F13 in U. lra.
Qed.
Lemma cos1_close : 5403023037 / 10000000000 <= cos 1 <= 5403023059 / 10000000000.
Proof.
  destruct (pre_cos_bound 1 2) as [L U]; [lra | lra |].
  cbv beta iota zeta delta [cos_approx sum_f_R0 cos_term Nat.mul Nat.add] in L, U.
  destruct factorials as [[F0 [F1 [F2 [F3 [F4 F5]]]]] [F6 [F7 [F8 [F9 [F10 [F11 F12]]]]]]].
  rewrite F0, F2, F4, F6, F8, F10 in L. rewrite F0, F2, F4, F6, F8, F10, F12 in U. lra.
Qed.

Lemma e1_near : clear32 (5 * bpow radix2 (-55)) (exp 1) /\ RN32 (exp 1) = e1.
Proof.
  destruct units as [E _]. rewrite E. pose proof e_close as Q.
  destruct (clear_near (5 / 36028797018963968) (exp 1) 11401300 (-22)) as [A B]; [lia | lia | lra | lra | | |].
  - change (bpow radix2 (- (-22))) with 4194304. lra.
  - change (bpow radix2 (- (-22))) with 4194304. lra.
  - refine (conj A _). rewrite B. unfold e1. simpl. lra.
Qed.
Lemma ln2_near : clear32 (73 * bpow radix2 (-64)) (ln 2) /\ RN32 (ln 2) = ln2.
Proof.
  destruct units as [_ [E _]]. rewrite E. pose proof ln2_low as L. pose proof ln2_high as U.
  destruct (clear_near (73 / 18446744073709551616) (ln 2) 11629080 (-24)) as [A B]; [lia | lia | lra | lra | | |].
  - change (bpow radix2 (- (-24))) with 16777216. lra.
  - change (bpow radix2 (- (-24))) with 16777216. lra.
  - refine (conj A _). rewrite B. unfold ln2. simpl. lra.
Qed.
Lemma sin1_near : clear32 (9 * bpow radix2 (-59)) (sin 1) /\ RN32 (sin 1) = sin1.
Proof.
  destruct units as [_ [_ E]]. rewrite E. pose proof sin1_close as Q.
  destruct (clear_near (9 / 576460752303423488) (sin 1) 14117540 (-24)) as [A B]; [lia | lia | lra | lra | | |].
  - change (bpow radix2 (- (-24))) with 16777216. lra.
  - change (bpow radix2 (- (-24))) with 16777216. lra.
  - refine (conj A _). rewrite B. unfold sin1. simpl. lra.
Qed.
Lemma cos1_near : clear32 (9 * bpow radix2 (-59)) (cos 1) /\ RN32 (cos 1) = cos1.
Proof.
  destruct units as [_ [_ E]]. rewrite E. pose proof cos1_close as Q.
  destruct (clear_near (9 / 576460752303423488) (cos 1) 9064768 (-24)) as [A B]; [lia | lia | lra | lra | | |].
  - change (bpow radix2 (- (-24))) with 16777216. lra.
  - change (bpow radix2 (- (-24))) with 16777216. lra.
  - refine (conj A _). rewrite B. unfold cos1. simpl. lra.
Qed.
Lemma e2_near : RN32 (exp 2) = e2.
Proof.
  pose proof e_close as Q. assert (E : exp 2 = exp 1 * exp 1) by (rewrite <- exp_plus; f_equal; lra).
  assert (I : 738905604 / 100000000 <= exp 2 <= 7389056187 / 1000000000) by (rewrite E; nra).
  rewrite (near 15495974 (-21)); [unfold e2; simpl; lra | lia | lia | |];
    change (bpow radix2 (- (-21))) with 2097152; [apply Rabs_def1 |]; lra.
Qed.
Lemma ln4_near : RN32 (ln 4) = ln4.
Proof.
  pose proof ln2_low as L. pose proof ln2_high as U. pose proof (ln_two_pow 2 ltac:(lia)) as E.
  change (bpow radix2 2) with 4 in E.
  rewrite (near 11629080 (-23)); [unfold ln4; simpl; lra | lia | lia | |];
    change (bpow radix2 (- (-23))) with 8388608; [apply Rabs_def1 |]; lra.
Qed.

(* all_far is what the statement calls RAISE32_CLEAR. *)
Lemma far_is_clear : all_far -> RAISE32_CLEAR.
Proof.
  intros [A [B [C D]]]. destruct units as [E [F G]]. destruct ends as [H [I J]].
  refine (conj _ (conj _ (conj _ _))); intros x [X R]; unfold clear32.
  - rewrite E. apply (A x X). rewrite H in R. lra.
  - rewrite F. apply (B x X). simpl in R. lra.
  - rewrite G. apply (C x X). rewrite J in R. lra.
  - rewrite G. apply (D x X). rewrite I in R. lra.
Qed.

(* 4. All of them, from the statement. What the proof knows of the functions is what the statement says: Opaque keeps
   the tactics from unfolding them, and with nonsense in the place of the functions this file still compiles. *)
Local Opaque G_exp32d G_log32c G_sin32c G_cos32c.
Theorem ex_RAISE32 : EX_RAISE32.
Proof.
  intros [E [L [S [C [M [[N1 N2] [[T1 [T2 [T3 T4]]] K]]]]]]]. cbv zeta.
  destruct ones as [[A0 [A1 A2]] [F0 [F1 [F3 [F4 F5]]]]].
  refine (conj (conj _ _) (conj (conj _ _) (conj (conj _ _) (conj (conj _ _) (conj _ (conj (conj _ _) (conj _ _))))))).
  - destruct (E zero eq_refl) as [P [Q _]]; [apply exp_in; [exact F0 | simpl; lra] |].
    change (B2R zero) with 0 in Q. rewrite exp_0 in Q. exact (conj P (own _ _ F1 Q)).
  - destruct (E one eq_refl) as [P [_ Q]]; [rewrite one_is; apply exp_in; [exact F1 | lra] |].
    rewrite one_is in Q. destruct e1_near as [V W]. rewrite W in Q. exact (conj P (Q V)).
  - destruct (L one eq_refl) as [P [Q _]]; [rewrite one_is; apply ln_in; [exact F1 | lra] |].
    rewrite one_is, ln_1 in Q. exact (conj P (own _ _ F0 Q)).
  - destruct (L two eq_refl) as [P [_ Q]]; [rewrite two_is; apply ln_in; [exact F4 | lra] |].
    rewrite two_is in Q. destruct ln2_near as [V W]. rewrite W in Q. exact (conj P (Q V)).
  - destruct (S zero eq_refl) as [P [Q _]]; [change (B2R zero) with 0; apply sine_in; [exact F0 | rewrite A0; lra] |].
    change (B2R zero) with 0 in Q. rewrite sin_0 in Q. exact (conj P (own _ _ F0 Q)).
  - destruct (S one eq_refl) as [P [_ Q]]; [rewrite one_is; apply sine_in; [exact F1 | rewrite A1; lra] |].
    rewrite one_is in Q. destruct sin1_near as [V W]. rewrite W in Q. exact (conj P (Q V)).
  - destruct (C zero eq_refl) as [P [Q _]]; [change (B2R zero) with 0; apply cosine_in; [exact F0 | rewrite A0; lra] |].
    change (B2R zero) with 0 in Q. rewrite cos_0 in Q. exact (conj P (own _ _ F1 Q)).
  - destruct (C one eq_refl) as [P [_ Q]]; [rewrite one_is; apply cosine_in; [exact F1 | rewrite A1; lra] |].
    rewrite one_is in Q. destruct cos1_near as [V W]. rewrite W in Q. exact (conj P (Q V)).
  - pose proof (M small eq_refl) as Q. rewrite small_is in Q. apply Q.
    + apply (is32 _ 1 (-12)); [simpl; lra | lia | lia].
    + rewrite Rabs_pos_eq by lra. simpl. lra.
  - apply N1; [apply (is32 _ 11629080 (-17)); [simpl; lra | lia | lia] | simpl; lra].
  - apply N2; [apply (is32 _ (-13627829) (-17)); [simpl; lra | lia | lia] | simpl; lra].
  - refine (conj (T1 highest eq_refl _) (conj (T2 smallest eq_refl _)
      (conj (T3 quarter eq_refl _) (T4 half_turn eq_refl _)))).
    + rewrite highest_is. apply exp_in; [apply (is32 _ 11629079 (-17)); [simpl; lra | lia | lia] | lra].
    + rewrite smallest_is. split; [apply (is32 _ 1 (-149)); [ring | lia | lia] |].
      split; [apply bpow_gt_0 | apply bpow_lt; lia].
    + rewrite quarter_is. apply sine_in; [apply (is32 _ 13176795 (-23)); [simpl; lra | lia | lia] |].
      rewrite Rabs_pos_eq; lra.
    + rewrite half_turn_is. apply cosine_in; [apply (is32 _ 13176794 (-22)); [simpl; lra | lia | lia] |].
      rewrite Rabs_pos_eq; lra.
  - intro Y. destruct (K (far_is_clear Y)) as [K1 [K2 [K3 K4]]].
    refine (conj _ (conj _ (conj _ _))).
    + rewrite (K1 two eq_refl), two_is; [exact e2_near | rewrite two_is; apply exp_in; [exact F4 | lra]].
    + rewrite (K2 four eq_refl), four_is; [exact ln4_near | rewrite four_is; apply ln_in; [exact F5 | lra]].
    + rewrite (K3 minus_one eq_refl), minus_one_is.
      * change (-1) with (- (1)). rewrite sin_neg, round_NE_opp. f_equal. apply sin1_near.
      * rewrite minus_one_is. apply sine_in; [exact F3 | rewrite A2; lra].
    + rewrite (K4 minus_one eq_refl), minus_one_is.
      * change (-1) with (- (1)). rewrite cos_neg. apply cos1_near.
      * rewrite minus_one_is. apply cosine_in; [exact F3 | rewrite A2; lra].
Qed.
Print Assumptions ex_RAISE32.
