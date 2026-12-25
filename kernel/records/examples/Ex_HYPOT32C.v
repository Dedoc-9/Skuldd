(* Ex_HYPOT32C.v: plain examples of what the statement HYPOT32C_CR says (kernel/coq/hypot32c/HYPOT32C_Statement.v).

   Each fact of EX_HYPOT32C is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. hypot32c below stands for G_hypot32c b64 ieee_ops, the length sqrt (x^2 + y^2) for two binary32
   numbers x and y, computed with IEEE binary64 operations. The statement says that the answer is the binary32 number
   nearest to the exact length (a tie would go to the even one); that it is at least 2^128 where the length is too large
   for a binary32 number; and what it is beside an infinity or a NaN. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.hypot32c Require Import HYPOT32C_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition zero : b64 := B754_zero false.                                                  (* +0, bits 00000000 *)
Definition minus_zero : b64 := B754_zero true.                                             (* -0, bits 80000000 *)
Definition one : b64 := @B754_finite 53 1024 false 4503599627370496 (-52) eq_refl.         (* 1, bits 3F800000 *)
Definition three : b64 := @B754_finite 53 1024 false 6755399441055744 (-51) eq_refl.       (* 3, bits 40400000 *)
Definition minus_four : b64 := @B754_finite 53 1024 true 4503599627370496 (-50) eq_refl.   (* -4, bits C0800000 *)
Definition hard_x : b64 := @B754_finite 53 1024 false 4503660830654464 (-29) eq_refl.
  (* 8388722, bits 4B000072 *)
Definition hard_y : b64 := @B754_finite 53 1024 false 6369095050067968 (-41) eq_refl.
  (* 2896.3291015625, bits 45350544 *)
Definition smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest binary32 number above 0 *)
Definition largest : b64 := @B754_finite 53 1024 false 9007198717870080 75 eq_refl.
  (* 340282346638528859811704183484516925440, bits 7F7FFFFF, the largest finite binary32 number *)
Definition plus_inf : b64 := B754_infinity false.                                          (* bits 7F800000 *)
Definition minus_inf : b64 := B754_infinity true.                                          (* bits FF800000 *)
Definition a_nan : b64 := B754_nan.                                                        (* not a number *)
Definition root2 : R := 11863283 / 8388608.             (* 1.41421353816986083984375, bits 3FB504F3 *)
Definition the_largest : R := 340282346638528859811704183484516925440.   (* largest, as a real number *)

(* 2. The facts, part by part of the statement. *)
Definition EX_HYPOT32C : Prop := HYPOT32C_CR ->
  let hypot32c := G_hypot32c b64 ieee_ops in
  (* HYPOT32C_FINITE, for finite numbers. The length for 3 and -4 is a finite number without a minus sign: 5. *)
  (is_finite (hypot32c three minus_four) = true /\ Bsign (hypot32c three minus_four) = false /\
   B2R (hypot32c three minus_four) = 5) /\
  (* For 1 and 1 the exact length is the square root of 2, 1.41421356237..., which is no binary32 number. The answer is
     the nearest one. *)
  B2R (hypot32c one one) = root2 /\
  (* A hard pair. The exact length is 8388722.500000000867..., a hair above the middle of two binary32 numbers. The
     answer is the upper one. *)
  B2R (hypot32c hard_x hard_y) = 8388723 /\
  (* Two zeros with a minus sign give the zero without one. *)
  hypot32c minus_zero minus_zero = zero /\
  (* The smallest number above 0, twice: the exact length is 1.41421... times that number, and the answer is that
     number. *)
  B2R (hypot32c smallest smallest) = bpow radix2 (-149) /\
  (* The largest number and 0: the answer is the largest number, still a finite binary32 number. *)
  (B2R (hypot32c largest zero) = the_largest /\ finite32 (B2R (hypot32c largest zero))) /\
  (* The largest number twice: the exact length is too large for a binary32 number, and the answer is at least 2^128.
     The step to 32 bits turns that into +infinity. *)
  bpow radix2 128 <= B2R (hypot32c largest largest) /\
  (* HYPOT32C_INF: an infinity of either sign, on either side, gives +infinity, even beside a NaN. *)
  (hypot32c minus_inf a_nan = plus_inf /\ hypot32c three minus_inf = plus_inf) /\
  (* HYPOT32C_NAN: without an infinity, a NaN on either side gives a NaN. *)
  (is_nan (hypot32c three a_nan) = true /\ is_nan (hypot32c a_nan minus_zero) = true).

(* The statement file holds a second statement, HYPOT32C_MODEL: the same formula on real numbers, every step rounded to
   the nearest binary64 number. It gives 5 for 3 and -4, and for the hard pair the upper number again. *)
Definition EX_HYPOT32C_MODEL : Prop := HYPOT32C_MODEL ->
  G_hypot32c_fin R model_ops 3 (-4) = 5 /\ G_hypot32c_fin R model_ops 8388722 (11863364 / 4096) = 8388723.

(* 3. What the derivation needs: the values of the numbers, and that they are finite binary32 numbers. *)
Lemma one_is : B2R one = 1.
Proof. unfold one, B2R, F2R. simpl. lra. Qed.
Lemma three_is : B2R three = 3.
Proof. unfold three, B2R, F2R. simpl. lra. Qed.
Lemma minus_four_is : B2R minus_four = -4.
Proof. unfold minus_four, B2R, F2R. simpl. lra. Qed.
Lemma hard_x_is : B2R hard_x = 8388722.
Proof. unfold hard_x, B2R, F2R. simpl. lra. Qed.
Lemma hard_y_is : B2R hard_y = 11863364 / 4096.
Proof. unfold hard_y, B2R, F2R. simpl. lra. Qed.
Lemma smallest_is : B2R smallest = bpow radix2 (-149).
Proof.
  unfold smallest, B2R, F2R. simpl (Fnum _). simpl (Fexp _). simpl (cond_Zopp _ _).
  change (IZR 4503599627370496) with (bpow radix2 52). rewrite <- bpow_plus. reflexivity.
Qed.
Lemma largest_is : B2R largest = the_largest.
Proof. unfold largest, B2R, F2R, the_largest. simpl. lra. Qed.
Lemma fmax_is : FMAX32 = the_largest.
Proof. unfold FMAX32, the_largest. simpl. lra. Qed.
Lemma ovf_is : OVF32 = 340282356779733661637539395458142568448.
Proof. unfold OVF32. simpl. lra. Qed.

Lemma fin (n e : Z) : (Z.abs n < 2 ^ 24)%Z -> (-149 <= e <= 0)%Z -> finite32 (IZR n * bpow radix2 e).
Proof.
  intros N [E0 E1]. split; [apply dy32; assumption |].
  apply Rle_trans with (IZR (2 ^ 24)); [| rewrite fmax_is; unfold the_largest; simpl; lra].
  rewrite Rabs_mult, (Rabs_pos_eq (bpow _ _)) by apply bpow_ge_0. rewrite <- (Rmult_1_r (IZR (2 ^ 24))).
  apply Rmult_le_compat; [apply Rabs_pos | apply bpow_ge_0 | |].
  - rewrite <- abs_IZR. apply IZR_le. lia.
  - change 1 with (bpow radix2 0). apply bpow_le. exact E1.
Qed.
Lemma fin_int (n : Z) : (Z.abs n < 2 ^ 24)%Z -> finite32 (IZR n).
Proof. intro N. replace (IZR n) with (IZR n * bpow radix2 0) by (simpl; ring). apply fin; lia. Qed.
Lemma fin_hard_y : finite32 (11863364 / 4096).
Proof. replace (11863364 / 4096) with (IZR 11863364 * bpow radix2 (-12)) by (simpl; lra). apply fin; lia. Qed.
Lemma one_fin : finite32 (B2R one).
Proof. rewrite one_is. apply (fin_int 1). lia. Qed.
Lemma three_fin : finite32 (B2R three).
Proof. rewrite three_is. apply (fin_int 3). lia. Qed.
Lemma minus_four_fin : finite32 (B2R minus_four).
Proof. rewrite minus_four_is. apply (fin_int (-4)). lia. Qed.
Lemma hard_x_fin : finite32 (B2R hard_x).
Proof. rewrite hard_x_is. apply (fin_int 8388722). lia. Qed.
Lemma hard_y_fin : finite32 (B2R hard_y).
Proof. rewrite hard_y_is. exact fin_hard_y. Qed.
Lemma smallest_fin : finite32 (B2R smallest).
Proof.
  rewrite smallest_is. replace (bpow radix2 (-149)) with (IZR 1 * bpow radix2 (-149)) by ring. apply fin; lia.
Qed.
Lemma largest_fin : finite32 (B2R largest).
Proof.
  rewrite largest_is. split; [apply (is32 _ 16777215 104); [unfold the_largest; simpl; lra | lia | lia] |].
  rewrite fmax_is, Rabs_pos_eq; [apply Rle_refl | unfold the_largest; lra].
Qed.
Lemma zeros : (B2R zero = 0 /\ B2R minus_zero = 0) /\ finite32 0.
Proof. exact (conj (conj eq_refl eq_refl) (fin_int 0 ltac:(lia))). Qed.
Lemma rounds (v : R) : format32 v -> RN32 v = v.
Proof. intro F. apply round_generic; [auto with typeclass_instances | exact F]. Qed.

(* The hard pair: its exact length lies between 8388722.5, the middle of two binary32 numbers, and the upper one. *)
Lemma hard_length : 8388722.5 < sqrt (8388722 * 8388722 + 11863364 / 4096 * (11863364 / 4096)) < 8388723.
Proof.
  split; [rewrite <- (sqrt_square 8388722.5) by lra | rewrite <- (sqrt_square 8388723) by lra];
    apply sqrt_lt_1_alt; lra.
Qed.
(* The smallest number twice: the exact length is sqrt 2 times that number. *)
Lemma small_length (s : R) : 0 <= s -> sqrt (s * s + s * s) = sqrt 2 * s.
Proof.
  intro S. replace (s * s + s * s) with (2 * (s * s)) by ring. rewrite sqrt_mult, sqrt_square by nra. reflexivity.
Qed.
Lemma nearest_hard : RN32 (sqrt (8388722 * 8388722 + 11863364 / 4096 * (11863364 / 4096))) = 8388723.
Proof.
  pose proof hard_length as Q. rewrite (near 8388723 0); [simpl; ring | lia | lia | |];
    change (bpow radix2 (- (0))) with 1; [apply Rabs_def1 |]; lra.
Qed.
Lemma nearest_five : RN32 (sqrt (3 * 3 + -4 * -4)) = 5.
Proof. replace (3 * 3 + -4 * -4) with (3 * 3 + 4 * 4) by ring. rewrite hypot_345. apply rounds, (int32 5). lia. Qed.

(* 4. All of them, from the statement. What the proof knows of the function is what the statement says: Opaque keeps
   the tactics from unfolding it, and with nonsense in the place of the function this file still compiles. *)
Local Opaque G_hypot32c G_hypot32c_fin.
Theorem ex_HYPOT32C : EX_HYPOT32C.
Proof.
  intros [F [I N]]. unfold HYPOT32C_FINITE in F. cbv zeta in F |- *. destruct zeros as [[Z0 Z1] Z].
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))).
  - destruct (F three minus_four eq_refl eq_refl three_fin minus_four_fin) as [A [B [C _]]].
    rewrite three_is, minus_four_is, nearest_five in C. exact (conj A (conj B C)).
  - destruct (F one one eq_refl eq_refl one_fin one_fin) as [_ [_ [C _]]]. rewrite one_is in C. rewrite C.
    replace (1 * 1 + 1 * 1) with (IZR (2 ^ 47) * bpow radix2 (2 * -23)) by (simpl; lra).
    rewrite (nearest_root (2 ^ 47) 11863283 (-23)); [unfold root2; simpl; lra | lia | lia | lia | lia].
  - destruct (F hard_x hard_y eq_refl eq_refl hard_x_fin hard_y_fin) as [_ [_ [C _]]].
    rewrite hard_x_is, hard_y_is, nearest_hard in C. exact C.
  - destruct (F minus_zero minus_zero eq_refl eq_refl Z Z) as [A [B [C _]]]. rewrite Z1 in C.
    apply B2R_Bsign_inj; [exact A | reflexivity | | rewrite B; reflexivity].
    rewrite C, hypot_zero by lra. apply rounds, generic_format_0.
  - destruct (F smallest smallest eq_refl eq_refl smallest_fin smallest_fin) as [_ [_ [C _]]].
    rewrite smallest_is in C. rewrite C, small_length by apply bpow_ge_0. pose proof root2_is as Q.
    pose proof (bpow_gt_0 radix2 (-149)) as B.
    rewrite (rn32 _ (-148) (-149) 1); [apply Rmult_1_l | | reflexivity |].
    + rewrite Rabs_pos_eq by (apply Rmult_le_pos; lra). change (-148 - 1)%Z with (-149)%Z.
      change (-148)%Z with (1 + -149)%Z. rewrite bpow_plus. change (bpow radix2 1) with 2. nra.
    + rewrite Rmult_assoc, <- bpow_plus. change (bpow radix2 (-149 + - -149)) with 1.
      apply Znearest_imp, Rabs_def1; lra.
  - destruct (F largest zero eq_refl eq_refl largest_fin Z) as [_ [_ [C [L _]]]]. pose proof largest_fin as M.
    rewrite largest_is in C, L, M. rewrite Z0, hypot_zero in C, L by (unfold the_largest; lra).
    rewrite (rounds _ (proj1 M)) in C. refine (conj C (L _)). rewrite ovf_is. unfold the_largest. lra.
  - destruct (F largest largest eq_refl eq_refl largest_fin largest_fin) as [_ [_ [_ [_ O]]]]. apply O.
    rewrite largest_is, small_length by (unfold the_largest; lra). rewrite ovf_is. pose proof root2_is as Q.
    unfold the_largest. lra.
  - refine (conj (I _ _ _) (I _ _ _)); [left | right]; reflexivity.
  - refine (conj (N _ _ _ _ _) (N _ _ _ _ _)); try reflexivity; [right | left]; reflexivity.
Qed.

Theorem ex_HYPOT32C_MODEL : EX_HYPOT32C_MODEL.
Proof.
  intro H. split.
  - rewrite (H 3 (-4) (fin_int 3 ltac:(lia)) (fin_int (-4) ltac:(lia))). exact nearest_five.
  - rewrite (H 8388722 (11863364 / 4096) (fin_int 8388722 ltac:(lia)) fin_hard_y). exact nearest_hard.
Qed.
Print Assumptions ex_HYPOT32C.
Print Assumptions ex_HYPOT32C_MODEL.
