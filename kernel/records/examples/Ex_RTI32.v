(* Ex_RTI32.v: plain examples of what the statement RTI32 says (kernel/coq/rti32/RTI32_Statement.v).

   Each fact of EX_RTI32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the two functions. If no input met a condition of
   the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The statement holds floor32 and ceil32 to four clauses about an operand x and a result r (NaN,
   infinity, finite, sign). The clauses are written after a paraphrase of IEEE 754's rounding to a whole number, down
   (RTI_DN x r) and up (RTI_UP x r); nobody has set them beside the standard's own text yet. The facts below use neither
   of the statements FLOOR32 and CEIL32.

   How to read the facts. floor32 and ceil32 stand for T_floor32 b64 tieee_ops and T_ceil32 b64 tieee_ops, the
   computations with IEEE binary64 operations. B2R x is the number that x holds, is_finite x = true says that x is
   neither an infinity nor a NaN, and format32 v that v is a binary32 number. The sign ~ means "not". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.rti32 Require Import RTI32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition plus_zero : b64 := @B754_zero 53 1024 false.                                   (* +0, bits 00000000 *)
Definition minus_zero : b64 := @B754_zero 53 1024 true.                                   (* -0, bits 80000000 *)
Definition plus_half : b64 := @B754_finite 53 1024 false 4503599627370496 (-53) eq_refl.  (* 0.5, bits 3F000000 *)
Definition minus_half : b64 := @B754_finite 53 1024 true 4503599627370496 (-53) eq_refl.  (* -0.5, bits BF000000 *)
Definition one : b64 := @B754_finite 53 1024 false 4503599627370496 (-52) eq_refl.        (* 1, bits 3F800000 *)
Definition minus_one : b64 := @B754_finite 53 1024 true 4503599627370496 (-52) eq_refl.   (* -1, bits BF800000 *)
Definition two : b64 := @B754_finite 53 1024 false 4503599627370496 (-51) eq_refl.        (* 2, bits 40000000 *)
Definition two_and_half : b64 := @B754_finite 53 1024 false 5629499534213120 (-51) eq_refl.  (* 2.5, bits 40200000 *)
Definition three : b64 := @B754_finite 53 1024 false 6755399441055744 (-51) eq_refl.      (* 3, bits 40400000 *)
Definition minus_two : b64 := @B754_finite 53 1024 true 4503599627370496 (-51) eq_refl.   (* -2, bits C0000000 *)
Definition minus_two_and_half : b64 := @B754_finite 53 1024 true 5629499534213120 (-51) eq_refl.
  (* -2.5, bits C0200000 *)
Definition minus_three : b64 := @B754_finite 53 1024 true 6755399441055744 (-51) eq_refl.  (* -3, bits C0400000 *)
Definition big : b64 := @B754_finite 53 1024 false 4503599627370496 (-29) eq_refl.        (* 8388608, bits 4B000000 *)
Definition big_and_half : b64 := @B754_finite 53 1024 false 4503599895805952 (-29) eq_refl.
  (* 8388608.5, 64 bits 4160000010000000, a binary64 number that is not a binary32 number *)
Definition big_plus_one : b64 := @B754_finite 53 1024 false 4503600164241408 (-29) eq_refl.
  (* 8388609, bits 4B000001 *)
Definition plus_inf : b64 := @B754_infinity 53 1024 false.                                (* +infinity, bits 7F800000 *)
Definition minus_inf : b64 := @B754_infinity 53 1024 true.                                (* -infinity, bits FF800000 *)
Definition a_nan : b64 := @B754_nan 53 1024.  (* NaN (not a number), bits 7FC00000 and others *)

(* 2. The facts, part by part of the statement. *)
Definition EX_RTI32 : Prop := RTI32 ->
  let floor32 := T_floor32 b64 tieee_ops in
  let ceil32 := T_ceil32 b64 tieee_ops in
  (* RTI_FL: the clauses for rounding down leave floor32 one answer at each of these inputs. Finite clause: *)
  ((floor32 two_and_half = two /\ floor32 minus_half = minus_one) /\
   (* finite and sign clauses: the zero for 0.5 is +0, the zero for -0 is -0; *)
   (floor32 plus_half = plus_zero /\ floor32 minus_zero = minus_zero) /\
   (* infinity and sign clauses; NaN clause. *)
   (floor32 plus_inf = plus_inf /\ floor32 minus_inf = minus_inf) /\ floor32 a_nan = a_nan) /\
  (* RTI_CL: the same for rounding up and ceil32. The ceiling of -0.5 is -0. *)
  ((ceil32 two_and_half = three /\ ceil32 plus_half = one) /\
   (ceil32 minus_half = minus_zero /\ ceil32 plus_zero = plus_zero) /\
   (ceil32 plus_inf = plus_inf /\ ceil32 minus_inf = minus_inf) /\ ceil32 a_nan = a_nan) /\
  (* RTI_FL32: the floor of 2.5 is finite, is a binary32 number, and is 2: the greatest whole number not above 2.5. *)
  (is_finite (floor32 two_and_half) = true /\ format32 (B2R (floor32 two_and_half)) /\
   B2R (floor32 two_and_half) = 2) /\
  (* RTI_CL32: the ceiling of 2.5 is finite, is a binary32 number, and is 3. *)
  (is_finite (ceil32 two_and_half) = true /\ format32 (B2R (ceil32 two_and_half)) /\
   B2R (ceil32 two_and_half) = 3) /\
  (* RTI_BN: the clauses themselves, at any binary64 number. Rounded down, 2.5 gives 2 and not 3, and -2.5 gives -3
     and not -2; rounded up, 2.5 gives 3 and not 2, and -2.5 gives -2 and not -3. The same at 8388608.5, which is no
     binary32 number: 8388608 down, 8388609 up, and never 8388608.5. *)
  ((RTI_DN two_and_half two /\ ~ RTI_DN two_and_half three) /\
   (RTI_DN minus_two_and_half minus_three /\ ~ RTI_DN minus_two_and_half minus_two) /\
   (RTI_UP two_and_half three /\ ~ RTI_UP two_and_half two) /\
   (RTI_UP minus_two_and_half minus_two /\ ~ RTI_UP minus_two_and_half minus_three) /\
   (RTI_DN big_and_half big /\ ~ RTI_DN big_and_half big_and_half) /\
   (RTI_UP big_and_half big_plus_one /\ ~ RTI_UP big_and_half big_and_half)).

(* 3. What the derivation needs. *)

Lemma plus_half_is : B2R plus_half = / 2.
Proof. unfold plus_half, B2R, F2R. simpl. lra. Qed.
Lemma minus_half_is : B2R minus_half = - / 2.
Proof. unfold minus_half, B2R, F2R. simpl. lra. Qed.
Lemma one_is : B2R one = 1.
Proof. unfold one, B2R, F2R. simpl. lra. Qed.
Lemma minus_one_is : B2R minus_one = -1.
Proof. unfold minus_one, B2R, F2R. simpl. lra. Qed.
Lemma two_is : B2R two = 2.
Proof. unfold two, B2R, F2R. simpl. lra. Qed.
Lemma two_and_half_is : B2R two_and_half = 5 / 2.
Proof. unfold two_and_half, B2R, F2R. simpl. lra. Qed.
Lemma three_is : B2R three = 3.
Proof. unfold three, B2R, F2R. simpl. lra. Qed.
Lemma plus_half_format : format32 (B2R plus_half).
Proof.
  rewrite plus_half_is. replace (/ 2) with (IZR 1 * bpow radix2 (-1)) by (simpl; lra). apply dy32; lia.
Qed.
Lemma minus_half_format : format32 (B2R minus_half).
Proof.
  rewrite minus_half_is. replace (- / 2) with (IZR (-1) * bpow radix2 (-1)) by (simpl; lra).
  apply dy32; lia.
Qed.
Lemma two_and_half_format : format32 (B2R two_and_half).
Proof.
  rewrite two_and_half_is. replace (5 / 2) with (IZR 5 * bpow radix2 (-1)) by (simpl; lra).
  apply dy32; lia.
Qed.
Lemma zero_format (s : bool) : format32 (B2R (@B754_zero 53 1024 s)).
Proof. apply generic_format_0. Qed.
Lemma finite_not_nan (x : b64) : is_finite x = true -> is_nan x = false.
Proof. destruct x as [s | s | | s m e h]; intro H; try reflexivity. discriminate H. Qed.

(* The clauses decide the answer. Rounding down: if z is a whole number k with k <= x < k + 1, of x's sign, the clauses
   leave no other result than z. Rounding up: the same with k - 1 < x <= k. At an infinity or a NaN: x itself. *)
Lemma down (x r z : b64) (k : Z) : RTI_DN x r -> is_finite x = true -> is_finite z = true -> B2R z = IZR k ->
  Bsign z = Bsign x -> IZR k <= B2R x < IZR k + 1 -> r = z.
Proof.
  intros [_ [_ [F S]]] X Z V G [L U]. destruct (F X) as [Fr [[n En] [Le Gr]]].
  assert (A : B2R z <= B2R r) by (apply Gr; [exact Z | exists k; exact V | rewrite V; exact L]).
  assert (N : n = k).
  { rewrite En, V in A. apply le_IZR in A. rewrite En in Le.
    assert (B : (n < k + 1)%Z) by (apply lt_IZR; rewrite plus_IZR; lra). lia. }
  apply B2R_Bsign_inj; [exact Fr | exact Z | rewrite En, V, N; reflexivity |].
  rewrite G. exact (S (finite_not_nan x X)).
Qed.
Lemma up (x r z : b64) (k : Z) : RTI_UP x r -> is_finite x = true -> is_finite z = true -> B2R z = IZR k ->
  Bsign z = Bsign x -> IZR k - 1 < B2R x <= IZR k -> r = z.
Proof.
  intros [_ [_ [F S]]] X Z V G [L U]. destruct (F X) as [Fr [[n En] [Le Gr]]].
  assert (A : B2R r <= B2R z) by (apply Gr; [exact Z | exists k; exact V | rewrite V; exact U]).
  assert (N : n = k).
  { rewrite En, V in A. apply le_IZR in A. rewrite En in Le.
    assert (B : (k - 1 < n)%Z) by (apply lt_IZR; rewrite minus_IZR; lra). lia. }
  apply B2R_Bsign_inj; [exact Fr | exact Z | rewrite En, V, N; reflexivity |].
  rewrite G. exact (S (finite_not_nan x X)).
Qed.
Lemma an_infinity (r : b64) (s : bool) : is_finite r = false -> is_nan r = false -> Bsign r = s ->
  r = @B754_infinity 53 1024 s.
Proof.
  destruct r as [t | t | | t m e h]; intros A B S; try discriminate A; try discriminate B. simpl in S. rewrite S.
  reflexivity.
Qed.
Lemma down_infinity (r : b64) (s : bool) : RTI_DN (@B754_infinity 53 1024 s) r -> r = @B754_infinity 53 1024 s.
Proof. intros [_ [I [_ S]]]. destruct (I eq_refl eq_refl) as [A B]. exact (an_infinity r s A B (S eq_refl)). Qed.
Lemma up_infinity (r : b64) (s : bool) : RTI_UP (@B754_infinity 53 1024 s) r -> r = @B754_infinity 53 1024 s.
Proof. intros [_ [I [_ S]]]. destruct (I eq_refl eq_refl) as [A B]. exact (an_infinity r s A B (S eq_refl)). Qed.
Lemma the_nan (r : b64) : is_nan r = true -> r = a_nan.
Proof. destruct r as [t | t | | t m e h]; intro H; try discriminate H. reflexivity. Qed.

(* 4. Each part of the statement, at its numbers. *)
Lemma fl_says : RTI_FL ->
  let floor32 := T_floor32 b64 tieee_ops in
  (floor32 two_and_half = two /\ floor32 minus_half = minus_one) /\
  (floor32 plus_half = plus_zero /\ floor32 minus_zero = minus_zero) /\
  (floor32 plus_inf = plus_inf /\ floor32 minus_inf = minus_inf) /\ floor32 a_nan = a_nan.
Proof.
  intro H. cbv zeta.
  refine (conj (conj _ _) (conj (conj _ _) (conj (conj _ _) _))).
  - refine (down _ _ two 2 (H two_and_half (or_intror two_and_half_format)) eq_refl eq_refl two_is eq_refl _).
    rewrite two_and_half_is. lra.
  - refine (down _ _ minus_one (-1) (H minus_half (or_intror minus_half_format)) eq_refl eq_refl minus_one_is
      eq_refl _). rewrite minus_half_is. lra.
  - refine (down _ _ plus_zero 0 (H plus_half (or_intror plus_half_format)) eq_refl eq_refl eq_refl eq_refl _).
    rewrite plus_half_is. lra.
  - refine (down _ _ minus_zero 0 (H minus_zero (or_intror (zero_format true))) eq_refl eq_refl eq_refl eq_refl _).
    simpl. lra.
  - exact (down_infinity _ false (H plus_inf (or_introl eq_refl))).
  - exact (down_infinity _ true (H minus_inf (or_introl eq_refl))).
  - exact (the_nan _ (proj1 (H a_nan (or_introl eq_refl)) eq_refl)).
Qed.

Lemma cl_says : RTI_CL ->
  let ceil32 := T_ceil32 b64 tieee_ops in
  (ceil32 two_and_half = three /\ ceil32 plus_half = one) /\
  (ceil32 minus_half = minus_zero /\ ceil32 plus_zero = plus_zero) /\
  (ceil32 plus_inf = plus_inf /\ ceil32 minus_inf = minus_inf) /\ ceil32 a_nan = a_nan.
Proof.
  intro H. cbv zeta.
  refine (conj (conj _ _) (conj (conj _ _) (conj (conj _ _) _))).
  - refine (up _ _ three 3 (H two_and_half (or_intror two_and_half_format)) eq_refl eq_refl three_is eq_refl _).
    rewrite two_and_half_is. lra.
  - refine (up _ _ one 1 (H plus_half (or_intror plus_half_format)) eq_refl eq_refl one_is eq_refl _).
    rewrite plus_half_is. lra.
  - refine (up _ _ minus_zero 0 (H minus_half (or_intror minus_half_format)) eq_refl eq_refl eq_refl eq_refl _).
    rewrite minus_half_is. lra.
  - refine (up _ _ plus_zero 0 (H plus_zero (or_intror (zero_format false))) eq_refl eq_refl eq_refl eq_refl _).
    simpl. lra.
  - exact (up_infinity _ false (H plus_inf (or_introl eq_refl))).
  - exact (up_infinity _ true (H minus_inf (or_introl eq_refl))).
  - exact (the_nan _ (proj1 (H a_nan (or_introl eq_refl)) eq_refl)).
Qed.

Lemma fl32_says : RTI_FL32 ->
  is_finite (T_floor32 b64 tieee_ops two_and_half) = true /\ format32 (B2R (T_floor32 b64 tieee_ops two_and_half)) /\
  B2R (T_floor32 b64 tieee_ops two_and_half) = 2.
Proof.
  intro H. destruct (H two_and_half eq_refl two_and_half_format) as [Fi [Fo [[n En] [Le Gr]]]].
  refine (conj Fi (conj Fo _)). rewrite two_and_half_is in Le, Gr.
  assert (A : 2 <= B2R (T_floor32 b64 tieee_ops two_and_half)) by
    (apply Gr; [apply (int32 2); lia | exists 2%Z; reflexivity | lra]).
  rewrite En in *. f_equal. apply le_IZR in A. assert (B : (n < 3)%Z) by (apply lt_IZR; lra). lia.
Qed.

Lemma cl32_says : RTI_CL32 ->
  is_finite (T_ceil32 b64 tieee_ops two_and_half) = true /\ format32 (B2R (T_ceil32 b64 tieee_ops two_and_half)) /\
  B2R (T_ceil32 b64 tieee_ops two_and_half) = 3.
Proof.
  intro H. destruct (H two_and_half eq_refl two_and_half_format) as [Fi [Fo [[n En] [Le Gr]]]].
  refine (conj Fi (conj Fo _)). rewrite two_and_half_is in Le, Gr.
  assert (A : B2R (T_ceil32 b64 tieee_ops two_and_half) <= 3) by
    (apply Gr; [apply (int32 3); lia | exists 3%Z; reflexivity | lra]).
  rewrite En in *. f_equal. apply le_IZR in A. assert (B : (2 < n)%Z) by (apply lt_IZR; lra). lia.
Qed.

(* The right sides of RTI_BN are Flocq's own function; that is what is run here, not floor32 or ceil32. *)
Lemma bn_says : RTI_BN ->
  (RTI_DN two_and_half two /\ ~ RTI_DN two_and_half three) /\
  (RTI_DN minus_two_and_half minus_three /\ ~ RTI_DN minus_two_and_half minus_two) /\
  (RTI_UP two_and_half three /\ ~ RTI_UP two_and_half two) /\
  (RTI_UP minus_two_and_half minus_two /\ ~ RTI_UP minus_two_and_half minus_three) /\
  (RTI_DN big_and_half big /\ ~ RTI_DN big_and_half big_and_half) /\
  (RTI_UP big_and_half big_plus_one /\ ~ RTI_UP big_and_half big_and_half).
Proof.
  intro H.
  refine (conj (conj _ _) (conj (conj _ _) (conj (conj _ _) (conj (conj _ _) (conj (conj _ _) (conj _ _)))))).
  - apply (H two_and_half two). apply B2SF_inj. vm_compute. reflexivity.
  - intro K. apply (H two_and_half three) in K. apply (f_equal (@B2SF 53 1024)) in K. vm_compute in K. discriminate K.
  - apply (H minus_two_and_half minus_three). apply B2SF_inj. vm_compute. reflexivity.
  - intro K. apply (H minus_two_and_half minus_two) in K. apply (f_equal (@B2SF 53 1024)) in K. vm_compute in K.
    discriminate K.
  - apply (H two_and_half three). apply B2SF_inj. vm_compute. reflexivity.
  - intro K. apply (H two_and_half two) in K. apply (f_equal (@B2SF 53 1024)) in K. vm_compute in K. discriminate K.
  - apply (H minus_two_and_half minus_two). apply B2SF_inj. vm_compute. reflexivity.
  - intro K. apply (H minus_two_and_half minus_three) in K. apply (f_equal (@B2SF 53 1024)) in K. vm_compute in K.
    discriminate K.
  - apply (H big_and_half big). apply B2SF_inj. vm_compute. reflexivity.
  - intro K. apply (H big_and_half big_and_half) in K. apply (f_equal (@B2SF 53 1024)) in K. vm_compute in K.
    discriminate K.
  - apply (H big_and_half big_plus_one). apply B2SF_inj. vm_compute. reflexivity.
  - intro K. apply (H big_and_half big_and_half) in K. apply (f_equal (@B2SF 53 1024)) in K. vm_compute in K.
    discriminate K.
Qed.

(* 5. All of them, from the statement. *)
Theorem ex_RTI32 : EX_RTI32.
Proof.
  intros [FL [CL [FL32 [CL32 BN]]]]. cbv zeta.
  exact (conj (fl_says FL) (conj (cl_says CL) (conj (fl32_says FL32) (conj (cl32_says CL32) (bn_says BN))))).
Qed.
Print Assumptions ex_RTI32.
