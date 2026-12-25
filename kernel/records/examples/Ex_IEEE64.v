(* Ex_IEEE64.v: plain examples of what the statement IEEE64 says (kernel/coq/ieee64/IEEE64_Statement.v).

   Each fact of EX_IEEE64 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the IEEE operations. If no input met a condition of
   the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The same five functions twice: as a model on real numbers in which every step is rounded (narrow,
   g_sqrt32, g_rsqrt32, g_hypot32, g_exp32), and with IEEE binary64 operations (G_narrow b64 ieee_ops, G_sqrt32 b64
   ieee_ops and so on). The statement says that inside the range of each function the IEEE operations give a finite
   number, and that its value is that of the model.

   How the facts are derived. Where every step of the model is exact, its value is worked out in section 3 and stands
   here as a number; at the edges of the range the value of the model stands as it is. How close the model is to the
   exact square root or to e^x is said by other statements (Ex_P32.v, Ex_EXP32.v). *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement.
From MKF.exp32 Require Import Graph EXP32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16; its 64 bits if it is not a binary32
   number. *)
Definition zero : b64 := B754_zero false.                                                  (* +0, bits 00000000 *)
Definition minus_zero : b64 := B754_zero true.                                             (* -0, bits 80000000 *)
Definition minus_two_and_a_half : b64 := @B754_finite 53 1024 true 5629499534213120 (-51) eq_refl.
  (* -2.5, bits C0200000 *)
Definition minus_three : b64 := @B754_finite 53 1024 true 6755399441055744 (-51) eq_refl.  (* -3, bits C0400000 *)
Definition three : b64 := @B754_finite 53 1024 false 6755399441055744 (-51) eq_refl.       (* 3, bits 40400000 *)
Definition four : b64 := @B754_finite 53 1024 false 4503599627370496 (-50) eq_refl.        (* 4, bits 40800000 *)
Definition m1000 : b64 := @B754_finite 53 1024 true 8796093022208000 (-43) eq_refl.        (* -1000, bits C47A0000 *)
Definition highest : b64 := @B754_finite 53 1024 false 6243314248450048 (-46) eq_refl.
  (* 88.72283172607421875, bits 42B17217, the highest input of exp32 *)
Definition smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest binary32 number above 0 *)
Definition half_smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-202) eq_refl.
  (* 2^-150, about 7.0E-46, 64 bits 3690000000000000, half of it *)
Definition largest : b64 := @B754_finite 53 1024 false 9007198717870080 75 eq_refl.
  (* 340282346638528859811704183484516925440, bits 7F7FFFFF, the largest finite binary32 number *)
Definition top64 : b64 := @B754_finite 53 1024 false 9007198986305535 75 eq_refl.
  (* 340282356779733623858607532500980858880, 64 bits 47EFFFFFEFFFFFFF, the last binary64 number below 2^128 - 2^103 *)
Definition the_largest : R := 340282346638528859811704183484516925440.   (* largest, as a real number *)
Definition the_top : R := 340282356779733623858607532500980858880.       (* top64, as a real number *)

(* 2. The facts, part by part of the statement. *)
(* gives r v: the binary64 result r is a finite number (no infinity and no NaN), and its value is v. *)
Definition gives (r : b64) (v : R) : Prop := is_finite r = true /\ B2R r = v.
Definition EX_IEEE64 : Prop := IEEE64 ->
  (* IEEE_NARROW, the step from binary64 to binary32: 4 stays 4, -2.5 stays -2.5, the smallest number above 0 stays
     itself, half of it goes to 0; at the last binary64 number below 2^128 - 2^103 the result is still finite, and is
     the value of the model. *)
  gives (G_narrow b64 ieee_ops four) 4 /\
  gives (G_narrow b64 ieee_ops minus_two_and_a_half) (-5 / 2) /\
  gives (G_narrow b64 ieee_ops smallest) (bpow radix2 (-149)) /\
  gives (G_narrow b64 ieee_ops half_smallest) 0 /\
  gives (G_narrow b64 ieee_ops top64) (narrow the_top) /\
  (* IEEE_SQRT32: the square root of 4 comes out as 2 and that of -0 with the value 0; at the largest number the
     result is finite, and is the value of the model. *)
  gives (G_sqrt32 b64 ieee_ops four) 2 /\
  gives (G_sqrt32 b64 ieee_ops minus_zero) 0 /\
  gives (G_sqrt32 b64 ieee_ops largest) (g_sqrt32 the_largest) /\
  (* IEEE_RSQRT32: 1 / sqrt 4 comes out as 1/2; at the smallest and at the largest number above 0 the result is
     finite, and is the value of the model. *)
  gives (G_rsqrt32 b64 ieee_ops four) (1 / 2) /\
  gives (G_rsqrt32 b64 ieee_ops smallest) (g_rsqrt32 (bpow radix2 (-149))) /\
  gives (G_rsqrt32 b64 ieee_ops largest) (g_rsqrt32 the_largest) /\
  (* IEEE_HYPOT32, the length sqrt (x^2 + y^2): 3 and 4 give 5, and so do -3 and 4; the largest number and -0 give the
     largest number. *)
  gives (G_hypot32 b64 ieee_ops three four) 5 /\
  gives (G_hypot32 b64 ieee_ops minus_three four) 5 /\
  gives (G_hypot32 b64 ieee_ops largest minus_zero) the_largest /\
  (* IEEE_EXP32: e^0 comes out as 1; at -1000 and at the highest input, 88.72283172607421875, the result is finite,
     and is the value of the model. *)
  gives (G_exp32 b64 ieee_ops zero) 1 /\
  gives (G_exp32 b64 ieee_ops m1000) (g_exp32 (-1000)) /\
  gives (G_exp32 b64 ieee_ops highest) (g_exp32 (11629079 / 131072)) /\
  (* IEEE_CST: the constants of the computations have the values of the model; four of the fourteen. *)
  gives (o_cst ieee_ops C_KK) 536870913 /\
  gives (o_cst ieee_ops C_HH) (bpow radix2 (-150)) /\
  gives (o_cst ieee_ops C_m160) (-160) /\
  gives (o_cst ieee_ops C_5040) 5040.

(* 3. What the derivation needs. First: the real numbers of the inputs. *)
Lemma minus_two_and_a_half_is : B2R minus_two_and_a_half = -5 / 2.
Proof. unfold minus_two_and_a_half, B2R, F2R. simpl. lra. Qed.
Lemma three_is : B2R three = 3.
Proof. unfold three, B2R, F2R. simpl. lra. Qed.
Lemma minus_three_is : B2R minus_three = -3.
Proof. unfold minus_three, B2R, F2R. simpl. lra. Qed.
Lemma four_is : B2R four = 4.
Proof. unfold four, B2R, F2R. simpl. lra. Qed.
Lemma m1000_is : B2R m1000 = -1000.
Proof. unfold m1000, B2R, F2R. simpl. lra. Qed.
Lemma highest_is : B2R highest = XMAX.
Proof. unfold highest, XMAX, B2R, F2R. simpl. lra. Qed.
Lemma smallest_is : B2R smallest = bpow radix2 (-149).
Proof. unfold smallest, B2R, F2R. simpl. lra. Qed.
Lemma half_smallest_is : B2R half_smallest = bpow radix2 (-150).
Proof. unfold half_smallest, B2R, F2R. simpl. lra. Qed.
Lemma largest_is : B2R largest = the_largest.
Proof. unfold largest, the_largest, B2R, F2R. simpl. lra. Qed.
Lemma top64_is : B2R top64 = the_top.
Proof. unfold top64, the_top, B2R, F2R. simpl. lra. Qed.
Lemma FMAX32_is : FMAX32 = the_largest.
Proof. unfold FMAX32, the_largest. simpl. lra. Qed.
Lemma largest32 : format32 the_largest.
Proof. apply (is32 _ 16777215 104); [unfold the_largest; simpl; lra | lia | lia]. Qed.
Lemma smallest32 : format32 (bpow radix2 (-149)).
Proof. apply (is32 _ 1 (-149)); [ring | lia | lia]. Qed.
Lemma highest32 : format32 XMAX.
Proof. apply (is32 _ 11629079 (-17)); [unfold XMAX; simpl; lra | lia | lia]. Qed.

(* The values of the model at the inputs above. Every step of the model is a rounding to binary64; where the exact
   result of a step is a binary64 number n * 2^e with n below 2^53, the step changes nothing. *)
Lemma exact64 (x : R) (n e : Z) : x = IZR n * bpow radix2 e -> (Z.abs n < 2 ^ 53)%Z -> (-1074 <= e)%Z -> RN64 x = x.
Proof.
  intros X N E. apply round_generic; [auto with typeclass_instances |]. rewrite X. apply dy64; assumption.
Qed.
Lemma narrow_same (v : R) (n e : Z) : v = IZR n * bpow radix2 e -> (Z.abs n < 2 ^ 24)%Z -> (-1074 <= e)%Z ->
  bpow radix2 (-126) <= Rabs v -> narrow v = v.
Proof.
  intros V N E B. change (TT <= Rabs v) in B. assert (H : HH < TT) by (apply bpow_lt; lia). unfold narrow.
  destruct (Rle_dec (Rabs v) HH) as [L | _]; [lra |]. destruct (Rlt_dec (Rabs v) TT) as [L | _]; [lra |].
  rewrite (exact64 (KK * v) (536870913 * n) e); [| rewrite V, mult_IZR; unfold KK; ring | lia | exact E].
  rewrite (exact64 (KK * v - v) (536870912 * n) e); [| rewrite V, mult_IZR; unfold KK; ring | lia | exact E].
  replace (KK * v - (KK * v - v)) with v by ring. apply (exact64 v n e V); [lia | exact E].
Qed.
Lemma narrow_smallest : narrow (bpow radix2 (-149)) = bpow radix2 (-149).
Proof.
  set (u := bpow radix2 (-149)). assert (P : 0 < u) by apply bpow_gt_0.
  assert (H : HH < u < TT) by (split; apply bpow_lt; lia).
  assert (M : MM = IZR (3 * 2 ^ 51) * u).
  { unfold MM, u. change (-98)%Z with (51 + -149)%Z. rewrite bpow_plus, mult_IZR.
    change (bpow radix2 51) with (IZR (2 ^ 51)). ring. }
  unfold narrow. rewrite Rabs_pos_eq by lra.
  destruct (Rle_dec u HH) as [L | _]; [lra |]. destruct (Rlt_dec u TT) as [_ | L]; [| lra].
  rewrite (exact64 (u + MM) (1 + 3 * 2 ^ 51) (-149)); [| rewrite M, plus_IZR; unfold u; ring | lia | lia].
  replace (u + MM - MM) with u by ring. apply (exact64 u 1 (-149)); [unfold u; ring | lia | lia].
Qed.
Lemma narrow_zero (v : R) : Rabs v <= HH -> narrow v = 0.
Proof.
  intro L. unfold narrow. destruct (Rle_dec (Rabs v) HH) as [_ | N]; [| exfalso; exact (N L)].
  rewrite Rmult_0_r. apply round_0. auto with typeclass_instances.
Qed.
Lemma zero_HH : Rabs 0 <= HH.
Proof. rewrite Rabs_R0. apply bpow_ge_0. Qed.
Lemma round64_0 : RN64 0 = 0.
Proof. apply round_0. auto with typeclass_instances. Qed.
Ltac whole x n := rewrite (exact64 x n 0); [| simpl; ring | lia | lia].
Ltac large := rewrite Rabs_pos_eq by lra; simpl; lra.
Lemma model_sqrt_4 : g_sqrt32 4 = 2.
Proof. unfold g_sqrt32. rewrite sqrt4. whole 2 2%Z. apply (narrow_same 2 2 0); [simpl; ring | lia | lia | large]. Qed.
Lemma model_sqrt_0 : g_sqrt32 0 = 0.
Proof. unfold g_sqrt32. rewrite sqrt_0, round64_0. exact (narrow_zero 0 zero_HH). Qed.
Lemma model_rsqrt_4 : g_rsqrt32 4 = 1 / 2.
Proof.
  unfold g_rsqrt32. rewrite sqrt4. whole 2 2%Z. rewrite (exact64 (1 / 2) 1 (-1)); [| simpl; lra | lia | lia].
  apply (narrow_same (1 / 2) 1 (-1)); [simpl; lra | lia | lia | large].
Qed.
Lemma model_hypot_5 (x : R) : x * x = 9 -> g_hypot32 x 4 = 5.
Proof.
  intro X. unfold g_hypot32. rewrite X. replace (4 * 4) with 16 by ring. whole 9 9%Z. whole 16 16%Z.
  replace (9 + 16) with (5 * 5) by ring. whole (5 * 5) 25%Z. rewrite sqrt_square by lra. whole 5 5%Z.
  apply (narrow_same 5 5 0); [simpl; ring | lia | lia | large].
Qed.
Lemma model_hypot_largest : g_hypot32 the_largest 0 = the_largest.
Proof.
  assert (L : the_largest = IZR 16777215 * bpow radix2 104) by (unfold the_largest; simpl; lra).
  assert (P : 0 < the_largest) by (unfold the_largest; lra).
  assert (S : RN64 (the_largest * the_largest) = the_largest * the_largest).
  { apply (exact64 _ (16777215 * 16777215) 208); [| lia | lia]. rewrite L, mult_IZR.
    change 208%Z with (104 + 104)%Z. rewrite bpow_plus. ring. }
  unfold g_hypot32. rewrite S, Rmult_0_l, round64_0, Rplus_0_r, S, sqrt_square by lra.
  rewrite (exact64 the_largest 16777215 104 L) by lia. apply (narrow_same _ 16777215 104 L); [lia | lia |].
  rewrite Rabs_pos_eq by lra. unfold the_largest. simpl. lra.
Qed.
Lemma model_exp_0 : g_exp32 0 = 1.
Proof.
  assert (R0 : exp32_red 0 = 0).
  { unfold exp32_red. destruct (Rlt_dec 0 (-160)) as [L | _]; [lra |].
    replace (0 / 4096) with 0 by lra. exact round64_0. }
  assert (P0 : exp32_poly 0 = 1).
  { unfold exp32_poly. rewrite (Rmult_0_l (RN64 (5040 + _))), round64_0, Rplus_0_r. whole 5040 5040%Z.
    replace (5040 / 5040) with 1 by lra. whole 1 1%Z. reflexivity. }
  assert (S1 : exp32_sq 1 = 1) by (unfold exp32_sq; rewrite Rmult_1_l; whole 1 1%Z; reflexivity).
  unfold g_exp32. rewrite R0, P0, !S1. apply (narrow_same 1 1 0); [simpl; ring | lia | lia | large].
Qed.

(* 4. Each part of the statement, at an input b whose number is x and where the model gives v. *)
Lemma from_narrow (b : b64) (x v : R) : IEEE_NARROW -> is_finite b = true -> B2R b = x -> Rabs x < OVF32 ->
  narrow x = v -> gives (G_narrow b64 ieee_ops b) v.
Proof. intros H F E. rewrite <- E. intros A V. rewrite <- V. exact (H b F A). Qed.
Lemma from_sqrt (b : b64) (x v : R) : IEEE_SQRT32 -> is_finite b = true -> B2R b = x -> format32 x ->
  0 <= x <= FMAX32 -> g_sqrt32 x = v -> gives (G_sqrt32 b64 ieee_ops b) v.
Proof. intros H F E. rewrite <- E. intros A [B C] V. rewrite <- V. exact (H b F A B C). Qed.
Lemma from_rsqrt (b : b64) (x v : R) : IEEE_RSQRT32 -> is_finite b = true -> B2R b = x -> format32 x ->
  0 < x <= FMAX32 -> g_rsqrt32 x = v -> gives (G_rsqrt32 b64 ieee_ops b) v.
Proof. intros H F E. rewrite <- E. intros A [B C] V. rewrite <- V. exact (H b F A B C). Qed.
Lemma from_hypot (b c : b64) (x y v : R) : IEEE_HYPOT32 -> is_finite b = true -> is_finite c = true -> B2R b = x ->
  B2R c = y -> format32 x -> format32 y -> sqrt (x * x + y * y) <= FMAX32 -> g_hypot32 x y = v ->
  gives (G_hypot32 b64 ieee_ops b c) v.
Proof. intros H F G E D. rewrite <- E, <- D. intros A B C V. rewrite <- V. exact (H b c F G A B C). Qed.
Lemma from_exp (b : b64) (x v : R) : IEEE_EXP32 -> is_finite b = true -> B2R b = x -> format32 x -> x <= XMAX ->
  g_exp32 x = v -> gives (G_exp32 b64 ieee_ops b) v.
Proof. intros H F E. rewrite <- E. intros A B V. rewrite <- V. exact (H b F A B). Qed.

(* 5. All of them, from the statement. *)
Theorem ex_IEEE64 : EX_IEEE64.
Proof.
  intros [N [S [Q [Y [X C]]]]].
  assert (O : OVF32 = 340282356779733661637539395458142568448) by (unfold OVF32; simpl; lra).
  assert (I4 : 0 < 4 <= FMAX32) by (split; [lra | apply (small 4); lia]).
  assert (IL : 0 < the_largest <= FMAX32) by (rewrite FMAX32_is; unfold the_largest; lra).
  assert (IS : 0 < bpow radix2 (-149) <= FMAX32).
  { pose proof below_one. rewrite FMAX32_is. unfold the_largest. lra. }
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))))))))))))))).
  - apply (from_narrow four _ _ N eq_refl four_is); [rewrite O; apply Rabs_lt; lra |].
    apply (narrow_same _ 4 0); [simpl; ring | lia | lia | large].
  - apply (from_narrow minus_two_and_a_half _ _ N eq_refl minus_two_and_a_half_is); [rewrite O; apply Rabs_lt; lra |].
    apply (narrow_same _ (-5) (-1)); [simpl; lra | lia | lia |]. rewrite Rabs_left by lra. simpl. lra.
  - apply (from_narrow smallest _ _ N eq_refl smallest_is); [| exact narrow_smallest].
    pose proof below_one. rewrite O. apply Rabs_lt. lra.
  - apply (from_narrow half_smallest _ _ N eq_refl half_smallest_is); [apply Rlt_trans with (bpow radix2 0) |].
    + rewrite Rabs_pos_eq by apply bpow_ge_0. apply bpow_lt. lia.
    + rewrite O. simpl. lra.
    + apply narrow_zero. rewrite Rabs_pos_eq by apply bpow_ge_0. apply Rle_refl.
  - apply (from_narrow top64 _ _ N eq_refl top64_is); [| reflexivity]. rewrite O. unfold the_top. apply Rabs_lt. lra.
  - apply (from_sqrt four _ _ S eq_refl four_is); [apply (int32 4); lia | lra | exact model_sqrt_4].
  - apply (from_sqrt minus_zero 0 _ S eq_refl eq_refl); [apply generic_format_0 | lra | exact model_sqrt_0].
  - apply (from_sqrt largest _ _ S eq_refl largest_is); [exact largest32 | lra | reflexivity].
  - apply (from_rsqrt four _ _ Q eq_refl four_is); [apply (int32 4); lia | exact I4 | exact model_rsqrt_4].
  - apply (from_rsqrt smallest _ _ Q eq_refl smallest_is); [exact smallest32 | exact IS | reflexivity].
  - apply (from_rsqrt largest _ _ Q eq_refl largest_is); [exact largest32 | exact IL | reflexivity].
  - apply (from_hypot three four _ _ _ Y eq_refl eq_refl three_is four_is); [| | | apply model_hypot_5; ring].
    + apply (int32 3). lia.
    + apply (int32 4). lia.
    + rewrite hypot_345. apply (small 5). lia.
  - apply (from_hypot minus_three four _ _ _ Y eq_refl eq_refl minus_three_is four_is);
      [| | | apply model_hypot_5; ring].
    + apply (int32 (-3)). lia.
    + apply (int32 4). lia.
    + replace (-3 * -3) with (3 * 3) by ring. rewrite hypot_345. apply (small 5). lia.
  - apply (from_hypot largest minus_zero _ 0 _ Y eq_refl eq_refl largest_is eq_refl); [| | | exact model_hypot_largest].
    + exact largest32.
    + apply generic_format_0.
    + rewrite hypot_zero; lra.
  - apply (from_exp zero 0 _ X eq_refl eq_refl); [apply generic_format_0 | unfold XMAX; lra | exact model_exp_0].
  - apply (from_exp m1000 _ _ X eq_refl m1000_is); [apply (int32 (-1000)); lia | unfold XMAX; lra | reflexivity].
  - apply (from_exp highest _ _ X eq_refl highest_is); [exact highest32 | apply Rle_refl | reflexivity].
  - exact (C C_KK).
  - exact (C C_HH).
  - exact (C C_m160).
  - exact (C C_5040).
Qed.
Print Assumptions ex_IEEE64.
