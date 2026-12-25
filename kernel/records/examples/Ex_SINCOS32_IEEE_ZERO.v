(* Ex_SINCOS32_IEEE_ZERO.v: plain examples of what the statement SINCOS32_IEEE_ZERO says
   (kernel/coq/sincos32z/SINCOS32_IEEE_Zero_Statement.v).

   Each fact of EX_SINCOS32_IEEE_ZERO is about numbers that are written out, and no condition is left in it. Coq
   derives each one from the statement alone: not from its proof, and not by running the operations. If no input met a
   condition of the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The sine and the cosine of an angle in turns (1 is a full turn), computed with IEEE binary64
   operations, with two more operations at the end that settle the sign of a zero.

   How to read the facts. The numbers below are binary64 numbers, so an equation such as sinZ half = plus_zero settles
   the sign of the zero too. B2R x is the number that x holds, and is_finite x = true says that x is neither an
   infinity nor a NaN. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.sincos32 Require Import Graph.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.sincos32z Require Import SINCOS32_IEEE_Zero_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition plus_zero : b64 := @B754_zero 53 1024 false.                                   (* +0, bits 00000000 *)
Definition minus_zero : b64 := @B754_zero 53 1024 true.                                   (* -0, bits 80000000 *)
Definition quarter : b64 := @B754_finite 53 1024 false 4503599627370496 (-54) eq_refl.    (* 0.25, bits 3E800000 *)
Definition minus_quarter : b64 := @B754_finite 53 1024 true 4503599627370496 (-54) eq_refl.  (* -0.25, bits BE800000 *)
Definition half : b64 := @B754_finite 53 1024 false 4503599627370496 (-53) eq_refl.       (* 0.5, bits 3F000000 *)
Definition minus_half : b64 := @B754_finite 53 1024 true 4503599627370496 (-53) eq_refl.  (* -0.5, bits BF000000 *)
Definition three_quarters : b64 := @B754_finite 53 1024 false 6755399441055744 (-53) eq_refl.  (* 0.75, bits 3F400000 *)
Definition minus_one : b64 := @B754_finite 53 1024 true 4503599627370496 (-52) eq_refl.   (* -1, bits BF800000 *)
Definition smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest above 0 *)
Definition largest : b64 := @B754_finite 53 1024 false 9007198717870080 75 eq_refl.
  (* (2^24 - 1) * 2^104, about 3.4028235E+38, bits 7F7FFFFF, the largest one *)
Definition minus_largest : b64 := @B754_finite 53 1024 true 9007198717870080 75 eq_refl.
  (* about -3.4028235E+38, bits FF7FFFFF *)
Definition far : b64 := @B754_finite 53 1024 false 4503600164241408 (-32) eq_refl.
  (* 1048576.125, bits 49800001, 1048576 full turns and an eighth *)
Definition far_and_three_quarters : b64 := @B754_finite 53 1024 false 9007198717870080 (-31) eq_refl.
  (* 4194303.75, bits 4A7FFFFF *)
Definition its_opposite : b64 := @B754_finite 53 1024 true 9007198717870080 (-31) eq_refl.
  (* -4194303.75, bits CA7FFFFF *)
Definition plus_infinity : b64 := @B754_infinity 53 1024 false.                           (* +infinity, bits 7F800000 *)
Definition minus_infinity : b64 := @B754_infinity 53 1024 true.                           (* -infinity, bits FF800000 *)
Definition not_a_number : b64 := @B754_nan 53 1024.  (* NaN (not a number), bits 7FC00000 and others *)

(* 2. The facts, part by part of the statement. *)
(* sinZ x and cosZ x: the sine and the cosine of x turns, computed by the statement's two functions. *)
Definition sinZ (x : b64) : b64 := Z_sinturn32 b64 tieee_ops x.
Definition cosZ (x : b64) : b64 := Z_costurn32 b64 tieee_ops x.

Definition EX_SINCOS32_IEEE_ZERO : Prop := SINCOS32_IEEE_ZERO ->
  (* Z_SIN_ZERO: where the exact sine is 0, at every whole or half turn, the result is a zero with the sign of the
     input. *)
  sinZ plus_zero = plus_zero /\
  sinZ minus_zero = minus_zero /\
  sinZ half = plus_zero /\
  sinZ minus_half = minus_zero /\
  sinZ minus_one = minus_zero /\
  sinZ largest = plus_zero /\
  sinZ minus_largest = minus_zero /\
  (* Z_COS_ZERO: where the exact cosine is 0, a quarter turn from a whole or half turn, the result is +0, for an angle
     and for its opposite. *)
  cosZ quarter = plus_zero /\
  cosZ minus_quarter = plus_zero /\
  cosZ three_quarters = plus_zero /\
  cosZ far_and_three_quarters = plus_zero /\
  cosZ its_opposite = plus_zero /\
  (* Z_SIN_NONFINITE and Z_COS_NONFINITE: an infinity or a NaN gives a NaN. *)
  sinZ plus_infinity = not_a_number /\
  sinZ minus_infinity = not_a_number /\
  sinZ not_a_number = not_a_number /\
  cosZ plus_infinity = not_a_number /\
  cosZ minus_infinity = not_a_number /\
  cosZ not_a_number = not_a_number /\
  (* Z_SIN_VALUE: the result is finite and is the number that sincos32's model on real numbers, g_sinturn32, gives at
     the same input. (What that number is, the statement about sincos32 says: Ex_SINCOS32.v.) *)
  (is_finite (sinZ quarter) = true /\ B2R (sinZ quarter) = g_sinturn32 (1 / 4)) /\
  (is_finite (sinZ smallest) = true /\ B2R (sinZ smallest) = g_sinturn32 (/ 2 ^ 149)) /\
  (is_finite (sinZ far) = true /\ B2R (sinZ far) = g_sinturn32 (8388609 / 8)) /\
  (* Z_COS_VALUE: the same for the cosine. *)
  (is_finite (cosZ plus_zero) = true /\ B2R (cosZ plus_zero) = g_costurn32 0) /\
  (is_finite (cosZ far) = true /\ B2R (cosZ far) = g_costurn32 (8388609 / 8)) /\
  (is_finite (cosZ largest) = true /\ B2R (cosZ largest) = g_costurn32 (16777215 * 2 ^ 104)).

(* 3. What the derivation needs. First: the numbers of the inputs. *)
Lemma quarter_is : B2R quarter = 1 / 4.
Proof. unfold quarter, B2R, F2R. simpl. lra. Qed.
Lemma minus_quarter_is : B2R minus_quarter = -1 / 4.
Proof. unfold minus_quarter, B2R, F2R. simpl. lra. Qed.
Lemma half_is : B2R half = 1 / 2.
Proof. unfold half, B2R, F2R. simpl. lra. Qed.
Lemma minus_half_is : B2R minus_half = -1 / 2.
Proof. unfold minus_half, B2R, F2R. simpl. lra. Qed.
Lemma three_quarters_is : B2R three_quarters = 3 / 4.
Proof. unfold three_quarters, B2R, F2R. simpl. lra. Qed.
Lemma minus_one_is : B2R minus_one = -1.
Proof. unfold minus_one, B2R, F2R. simpl. lra. Qed.
Lemma smallest_is : B2R smallest = / 2 ^ 149.
Proof.
  rewrite pow_down. change (IZR (Zpower radix2 52) * bpow radix2 (-201) = bpow radix2 (-149)).
  rewrite IZR_Zpower by lia. rewrite <- bpow_plus. reflexivity.
Qed.
Lemma largest_is : B2R largest = 16777215 * 2 ^ 104.
Proof.
  rewrite pow_up. change (IZR (16777215 * Zpower radix2 29) * bpow radix2 75 = 16777215 * bpow radix2 104).
  rewrite mult_IZR, IZR_Zpower, Rmult_assoc, <- bpow_plus by lia. reflexivity.
Qed.
Lemma minus_largest_is : B2R minus_largest = - (16777215 * 2 ^ 104).
Proof.
  rewrite <- largest_is.
  change (-9007198717870080 * bpow radix2 75 = - (9007198717870080 * bpow radix2 75)). ring.
Qed.
Lemma largest_whole : 16777215 * 2 ^ 104 = IZR (16777215 * 2 ^ 104).
Proof. rewrite mult_IZR, pow_up. apply f_equal. symmetry. apply (IZR_Zpower radix2 104). lia. Qed.
Lemma far_is : B2R far = 8388609 / 8.
Proof. unfold far, B2R, F2R. simpl. lra. Qed.
Lemma far32 : format32 (8388609 / 8).
Proof. apply (is32 _ 8388609 (-3)); [simpl; lra | lia | lia]. Qed.
Lemma far_and_is : B2R far_and_three_quarters = 16777215 / 4.
Proof. unfold far_and_three_quarters, B2R, F2R. simpl. lra. Qed.
Lemma its_opposite_is : B2R its_opposite = - (16777215 / 4).
Proof. unfold its_opposite, B2R, F2R. simpl. lra. Qed.
Lemma far_and32 : format32 (16777215 / 4).
Proof. apply (is32 _ 16777215 (-2)); [simpl; lra | lia | lia]. Qed.

(* Where the sine and the cosine of x turns are 0. *)
Lemma sin_0_at (x : R) (n : Z) : 2 * x = IZR n -> sin (2 * PI * x) = 0.
Proof. intro E. apply sin_eq_0_1. exists n. rewrite <- E. ring. Qed.
Lemma cos_0_at (x : R) (n : Z) : 2 * x = IZR n + 1 / 2 -> cos (2 * PI * x) = 0.
Proof. intro E. apply cos_eq_0_1. exists n. replace (2 * PI * x) with (2 * x * PI) by ring. rewrite E. field. Qed.
Lemma the_nan (x : b64) : is_nan x = true -> x = not_a_number.
Proof. destruct x; try discriminate. reflexivity. Qed.

(* 4. All of them, from the statement. What the proof knows of the functions is what the statement says: Opaque keeps
   the tactics from unfolding them, and check_examples.py (row f) compiles this file with nothing but the type of the
   IEEE operations. *)
Local Opaque Z_sinturn32 Z_costurn32 g_sinturn32 g_costurn32.
Theorem ex_SINCOS32_IEEE_ZERO : EX_SINCOS32_IEEE_ZERO.
Proof.
  intros [SV [CV [SZ [CZ [SN CN]]]]]. unfold EX_SINCOS32_IEEE_ZERO, sinZ, cosZ.
  assert (Q : format32 (1 / 4)) by (apply (is32 _ 1 (-2)); [simpl; lra | lia | lia]).
  assert (H : format32 (1 / 2)) by (apply (is32 _ 1 (-1)); [simpl; lra | lia | lia]).
  assert (L : format32 (16777215 * 2 ^ 104)).
  { apply (is32 _ 16777215 104); [rewrite pow_up; reflexivity | lia | lia]. }
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _))))))))))))))))))))))).
  - (* Z_SIN_ZERO *) rewrite (SZ plus_zero eq_refl (generic_format_0 _ _)); [reflexivity |].
    apply (sin_0_at _ 0). simpl. ring.
  - rewrite (SZ minus_zero eq_refl (generic_format_0 _ _)); [reflexivity |]. apply (sin_0_at _ 0). simpl. ring.
  - rewrite (SZ half eq_refl); [reflexivity | rewrite half_is; exact H |].
    apply (sin_0_at _ 1). rewrite half_is. field.
  - rewrite (SZ minus_half eq_refl); [reflexivity | rewrite minus_half_is |].
    + apply (is32 _ (-1) (-1)); [simpl; lra | lia | lia].
    + apply (sin_0_at _ (-1)). rewrite minus_half_is. field.
  - rewrite (SZ minus_one eq_refl); [reflexivity | rewrite minus_one_is |].
    + apply (is32 _ (-1) 0); [simpl; lra | lia | lia].
    + apply (sin_0_at _ (-2)). rewrite minus_one_is. ring.
  - rewrite (SZ largest eq_refl); [reflexivity | rewrite largest_is; exact L |].
    apply (sin_0_at _ (2 * (16777215 * 2 ^ 104))). rewrite largest_is, largest_whole, <- mult_IZR. reflexivity.
  - rewrite (SZ minus_largest eq_refl); [reflexivity | rewrite minus_largest_is; apply generic_format_opp; exact L |].
    apply (sin_0_at _ (- (2 * (16777215 * 2 ^ 104)))). rewrite minus_largest_is, largest_whole, opp_IZR, (mult_IZR 2).
    ring.
  - (* Z_COS_ZERO *) rewrite (CZ quarter eq_refl); [reflexivity | rewrite quarter_is; exact Q |].
    apply (cos_0_at _ 0). rewrite quarter_is. field.
  - rewrite (CZ minus_quarter eq_refl); [reflexivity | rewrite minus_quarter_is |].
    + apply (is32 _ (-1) (-2)); [simpl; lra | lia | lia].
    + apply (cos_0_at _ (-1)). rewrite minus_quarter_is. field.
  - rewrite (CZ three_quarters eq_refl); [reflexivity | rewrite three_quarters_is |].
    + apply (is32 _ 3 (-2)); [simpl; lra | lia | lia].
    + apply (cos_0_at _ 1). rewrite three_quarters_is. field.
  - rewrite (CZ far_and_three_quarters eq_refl); [reflexivity | rewrite far_and_is; exact far_and32 |].
    apply (cos_0_at _ 8388607). rewrite far_and_is. field.
  - rewrite (CZ its_opposite eq_refl); [reflexivity | rewrite its_opposite_is; apply opp32; exact far_and32 |].
    apply (cos_0_at _ (-8388608)). rewrite its_opposite_is. field.
  - (* Z_SIN_NONFINITE *) apply the_nan, SN. reflexivity.
  - apply the_nan, SN. reflexivity.
  - apply the_nan, SN. reflexivity.
  - (* Z_COS_NONFINITE *) apply the_nan, CN. reflexivity.
  - apply the_nan, CN. reflexivity.
  - apply the_nan, CN. reflexivity.
  - (* Z_SIN_VALUE *) rewrite <- quarter_is. apply SV; [reflexivity | rewrite quarter_is; exact Q].
  - rewrite <- smallest_is. apply SV; [reflexivity |]. rewrite smallest_is, pow_down.
    apply (is32 _ 1 (-149)); [symmetry; apply Rmult_1_l | lia | lia].
  - rewrite <- far_is. apply SV; [reflexivity | rewrite far_is; exact far32].
  - (* Z_COS_VALUE *) apply (CV plus_zero); [reflexivity | apply generic_format_0].
  - rewrite <- far_is. apply CV; [reflexivity | rewrite far_is; exact far32].
  - rewrite <- largest_is. apply CV; [reflexivity | rewrite largest_is; exact L].
Qed.
Print Assumptions ex_SINCOS32_IEEE_ZERO.
