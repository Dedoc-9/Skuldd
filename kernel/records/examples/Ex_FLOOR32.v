(* Ex_FLOOR32.v: plain examples of what the statement FLOOR32 says (kernel/coq/floor32/FLOOR32_Statement.v).

   Each fact of EX_FLOOR32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. floor32 takes a binary32 number down to a whole number: 2.5 to 2, and -2.5 to -3.

   How to read the facts. floor32 stands for T_floor32 b64 tieee_ops, the computation with IEEE binary64 operations,
   and g_floor32 for its model on real numbers. B2R x is the number that x holds, Bsign x = true says that x has a
   minus sign, and is_finite x = true that x is neither an infinity nor a NaN. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition plus_zero : b64 := @B754_zero 53 1024 false.                                   (* +0, bits 00000000 *)
Definition minus_zero : b64 := @B754_zero 53 1024 true.                                   (* -0, bits 80000000 *)
Definition plus_half : b64 := @B754_finite 53 1024 false 4503599627370496 (-53) eq_refl.  (* 0.5, bits 3F000000 *)
Definition minus_half : b64 := @B754_finite 53 1024 true 4503599627370496 (-53) eq_refl.  (* -0.5, bits BF000000 *)
Definition minus_one : b64 := @B754_finite 53 1024 true 4503599627370496 (-52) eq_refl.   (* -1, bits BF800000 *)
Definition two : b64 := @B754_finite 53 1024 false 4503599627370496 (-51) eq_refl.        (* 2, bits 40000000 *)
Definition two_and_half : b64 := @B754_finite 53 1024 false 5629499534213120 (-51) eq_refl.  (* 2.5, bits 40200000 *)
Definition minus_two_and_half : b64 := @B754_finite 53 1024 true 5629499534213120 (-51) eq_refl.
  (* -2.5, bits C0200000 *)
Definition minus_three : b64 := @B754_finite 53 1024 true 6755399441055744 (-51) eq_refl.  (* -3, bits C0400000 *)
Definition smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest binary32 number above 0 *)
Definition minus_smallest : b64 := @B754_finite 53 1024 true 4503599627370496 (-201) eq_refl.
  (* -2^-149, bits 80000001 *)
Definition largest : b64 := @B754_finite 53 1024 false 9007198717870080 75 eq_refl.
  (* (2^24 - 1) * 2^104 = 340282346638528859811704183484516925440, bits 7F7FFFFF, the largest finite binary32 number *)
Definition last_fraction : b64 := @B754_finite 53 1024 false 9007198717870080 (-30) eq_refl.
  (* 8388607.5, bits 4AFFFFFF, the largest binary32 number that is not whole *)
Definition its_floor : b64 := @B754_finite 53 1024 false 9007198180999168 (-30) eq_refl.  (* 8388607, bits 4AFFFFFE *)
Definition plus_inf : b64 := @B754_infinity 53 1024 false.                                (* +infinity, bits 7F800000 *)
Definition minus_inf : b64 := @B754_infinity 53 1024 true.                                (* -infinity, bits FF800000 *)
Definition a_nan : b64 := @B754_nan 53 1024.  (* NaN (not a number), bits 7FC00000 and others *)

(* 2. The facts, part by part of the statement. *)
Definition EX_FLOOR32 : Prop := FLOOR32 ->
  let floor32 := T_floor32 b64 tieee_ops in
  (* FL_EXACT, the model on real numbers: the floor of 2.5 is 2, of -2.5 is -3, and 2 is a binary32 number. *)
  (g_floor32 (5 / 2) = 2 /\ g_floor32 (- (5 / 2)) = -3 /\ format32 (g_floor32 (5 / 2))) /\
  (* FL_VALUE, the computation: its answer for 2.5 is a finite number, and that number is 2. *)
  (is_finite (floor32 two_and_half) = true /\ B2R (floor32 two_and_half) = 2) /\
  (* FL_SIGN: the zero that is the floor of 0.5 has no minus sign; the zero that is the floor of -0 has one. *)
  (Bsign (floor32 plus_half) = false /\ Bsign (floor32 minus_zero) = true) /\
  (* The three parts above together give the whole answer, the sign of a zero included. *)
  (floor32 two_and_half = two /\ floor32 plus_half = plus_zero /\ floor32 minus_half = minus_one /\
   floor32 plus_zero = plus_zero /\ floor32 minus_zero = minus_zero /\
   floor32 smallest = plus_zero /\ floor32 minus_smallest = minus_one /\
   floor32 last_fraction = its_floor /\ floor32 largest = largest) /\
  (* FL_NONFINITE: an infinity and a NaN come back as they are. *)
  (floor32 plus_inf = plus_inf /\ floor32 minus_inf = minus_inf /\ floor32 a_nan = a_nan) /\
  (* FL_IEEE: rounding toward minus infinity, as Flocq defines it, gives 2 for 2.5 and -3 for -2.5; floor32 gives the
     same. *)
  (floor32 two_and_half = two /\ floor32 minus_two_and_half = minus_three).

(* 3. What the derivation needs. *)

Lemma plus_half_is : B2R plus_half = IZR 1 * bpow radix2 (-1).
Proof. unfold plus_half, B2R, F2R. simpl. lra. Qed.
Lemma minus_half_is : B2R minus_half = IZR (-1) * bpow radix2 (-1).
Proof. unfold minus_half, B2R, F2R. simpl. lra. Qed.
Lemma minus_one_is : B2R minus_one = -1.
Proof. unfold minus_one, B2R, F2R. simpl. lra. Qed.
Lemma two_is : B2R two = 2.
Proof. unfold two, B2R, F2R. simpl. lra. Qed.
Lemma two_and_half_is : B2R two_and_half = IZR 5 * bpow radix2 (-1).
Proof. unfold two_and_half, B2R, F2R. simpl. lra. Qed.
Lemma minus_two_and_half_is : B2R minus_two_and_half = IZR (-5) * bpow radix2 (-1).
Proof. unfold minus_two_and_half, B2R, F2R. simpl. lra. Qed.
Lemma smallest_is : B2R smallest = IZR 1 * bpow radix2 (-149).
Proof.
  unfold smallest, B2R, F2R. simpl (Fnum _). simpl (Fexp _). simpl (cond_Zopp _ _).
  change (IZR 4503599627370496) with (bpow radix2 52). rewrite <- bpow_plus, Rmult_1_l. reflexivity.
Qed.
Lemma minus_smallest_is : B2R minus_smallest = IZR (-1) * bpow radix2 (-149).
Proof.
  replace (B2R minus_smallest) with (- B2R smallest).
  - rewrite smallest_is. ring.
  - unfold minus_smallest, smallest, B2R, F2R. simpl (Fnum _). simpl (Fexp _). simpl (cond_Zopp _ _).
    rewrite (opp_IZR 4503599627370496 : IZR (Zneg 4503599627370496) = _). ring.
Qed.
Lemma largest_is : B2R largest = IZR ((2 ^ 24 - 1) * 2 ^ 104).
Proof. unfold largest, B2R, F2R. simpl. lra. Qed.
Lemma last_fraction_is : B2R last_fraction = IZR 16777215 * bpow radix2 (-1).
Proof. unfold last_fraction, B2R, F2R. simpl. lra. Qed.
Lemma its_floor_is : B2R its_floor = 8388607.
Proof. unfold its_floor, B2R, F2R. simpl. lra. Qed.

Lemma floor_is (x : R) (n : Z) : IZR n <= x < IZR n + 1 -> Zfloor x = n.
Proof. intro H. apply Zfloor_imp. rewrite plus_IZR. exact H. Qed.

(* FL_EXACT, FL_VALUE and FL_SIGN together: the answer for b is the number r of value n and of b's sign, if n is the
   floor of b's value. *)
Lemma answer : FL_EXACT -> FL_VALUE -> FL_SIGN -> forall (b r : b64) (n : Z),
  is_finite b = true -> format32 (B2R b) -> IZR n <= B2R b < IZR n + 1 ->
  is_finite r = true -> B2R r = IZR n -> Bsign r = Bsign b -> T_floor32 b64 tieee_ops b = r.
Proof.
  intros E V S b r n Fb Xb N Fr Vr Sr. destruct (V b Fb Xb) as [A B]. destruct (E (B2R b) Xb) as [C _].
  apply B2R_Bsign_inj; [exact A | exact Fr | | rewrite Sr; exact (S b Fb Xb)].
  rewrite B, C, Vr. f_equal. apply floor_is. exact N.
Qed.

(* 4. Each part of the statement, at its numbers. *)
Lemma exact_says : FL_EXACT ->
  g_floor32 (5 / 2) = 2 /\ g_floor32 (- (5 / 2)) = -3 /\ format32 (g_floor32 (5 / 2)).
Proof.
  intro E.
  assert (P : format32 (5 / 2)) by
    (replace (5 / 2) with (IZR 5 * bpow radix2 (-1)) by (simpl; lra); apply dy32; lia).
  assert (M : format32 (- (5 / 2))) by
    (replace (- (5 / 2)) with (IZR (-5) * bpow radix2 (-1)) by (simpl; lra); apply dy32; lia).
  destruct (E _ P) as [EP XP]. destruct (E _ M) as [EM _]. refine (conj _ (conj _ XP)).
  - rewrite EP, (floor_is _ 2) by lra. reflexivity.
  - rewrite EM, (floor_is _ (-3)) by lra. reflexivity.
Qed.

Lemma value_says : FL_EXACT -> FL_VALUE ->
  is_finite (T_floor32 b64 tieee_ops two_and_half) = true /\ B2R (T_floor32 b64 tieee_ops two_and_half) = 2.
Proof.
  intros E V. assert (X : format32 (B2R two_and_half)) by (rewrite two_and_half_is; apply dy32; lia).
  destruct (V two_and_half eq_refl X) as [A B]. refine (conj A _). rewrite B.
  replace (B2R two_and_half) with (5 / 2) by (rewrite two_and_half_is; simpl; lra).
  exact (proj1 (exact_says E)).
Qed.

Lemma sign_says : FL_SIGN ->
  Bsign (T_floor32 b64 tieee_ops plus_half) = false /\ Bsign (T_floor32 b64 tieee_ops minus_zero) = true.
Proof.
  intro S. refine (conj _ _).
  - refine (S plus_half eq_refl _). rewrite plus_half_is. apply dy32; lia.
  - refine (S minus_zero eq_refl _). apply generic_format_0.
Qed.

Lemma answers : FL_EXACT -> FL_VALUE -> FL_SIGN ->
  let floor32 := T_floor32 b64 tieee_ops in
  floor32 two_and_half = two /\ floor32 plus_half = plus_zero /\ floor32 minus_half = minus_one /\
  floor32 plus_zero = plus_zero /\ floor32 minus_zero = minus_zero /\
  floor32 smallest = plus_zero /\ floor32 minus_smallest = minus_one /\
  floor32 last_fraction = its_floor /\ floor32 largest = largest.
Proof.
  intros E V S. cbv zeta. pose proof (answer E V S) as A. pose proof below_one as T.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))).
  - refine (A two_and_half two 2%Z eq_refl _ _ eq_refl two_is eq_refl); rewrite two_and_half_is;
      [apply dy32; lia | simpl; lra].
  - refine (A plus_half plus_zero 0%Z eq_refl _ _ eq_refl eq_refl eq_refl); rewrite plus_half_is;
      [apply dy32; lia | simpl; lra].
  - refine (A minus_half minus_one (-1)%Z eq_refl _ _ eq_refl minus_one_is eq_refl); rewrite minus_half_is;
      [apply dy32; lia | simpl; lra].
  - refine (A plus_zero plus_zero 0%Z eq_refl _ _ eq_refl eq_refl eq_refl);
      [apply generic_format_0 | simpl; lra].
  - refine (A minus_zero minus_zero 0%Z eq_refl _ _ eq_refl eq_refl eq_refl);
      [apply generic_format_0 | simpl; lra].
  - refine (A smallest plus_zero 0%Z eq_refl _ _ eq_refl eq_refl eq_refl); rewrite smallest_is;
      [apply dy32; lia | lra].
  - refine (A minus_smallest minus_one (-1)%Z eq_refl _ _ eq_refl minus_one_is eq_refl); rewrite minus_smallest_is;
      [apply dy32; lia | lra].
  - refine (A last_fraction its_floor 8388607%Z eq_refl _ _ eq_refl its_floor_is eq_refl); rewrite last_fraction_is;
      [apply dy32; lia | simpl; lra].
  - refine (A largest largest ((2 ^ 24 - 1) * 2 ^ 104)%Z eq_refl _ _ eq_refl largest_is eq_refl); rewrite largest_is;
      [| lra]. rewrite mult_IZR. change (IZR (2 ^ 104)) with (bpow radix2 104). apply dy32; lia.
Qed.

Lemma nonfinite_says : FL_NONFINITE ->
  let floor32 := T_floor32 b64 tieee_ops in
  floor32 plus_inf = plus_inf /\ floor32 minus_inf = minus_inf /\ floor32 a_nan = a_nan.
Proof.
  intro N. cbv zeta. exact (conj (N plus_inf eq_refl) (conj (N minus_inf eq_refl) (N a_nan eq_refl))).
Qed.

(* The right side of FL_IEEE is Flocq's own function; that is what is run here, not floor32. *)
Lemma ieee_says : FL_IEEE ->
  T_floor32 b64 tieee_ops two_and_half = two /\ T_floor32 b64 tieee_ops minus_two_and_half = minus_three.
Proof.
  intro I. refine (conj _ _).
  - rewrite (I two_and_half).
    + apply B2SF_inj. vm_compute. reflexivity.
    + right. rewrite two_and_half_is. apply dy32; lia.
  - rewrite (I minus_two_and_half).
    + apply B2SF_inj. vm_compute. reflexivity.
    + right. rewrite minus_two_and_half_is. apply dy32; lia.
Qed.

(* 5. All of them, from the statement. *)
Theorem ex_FLOOR32 : EX_FLOOR32.
Proof.
  intros [E [V [S [N I]]]]. cbv zeta.
  refine (conj (exact_says E) (conj (value_says E V) (conj (sign_says S) (conj (answers E V S) _)))).
  exact (conj (nonfinite_says N) (ieee_says I)).
Qed.
Print Assumptions ex_FLOOR32.
