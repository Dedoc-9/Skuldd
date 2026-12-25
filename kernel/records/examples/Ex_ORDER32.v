(* Ex_ORDER32.v: plain examples of what the statement ORDER32 says (kernel/coq/order32/ORDER32_Statement.v).

   Each fact of EX_ORDER32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the two functions. If no input met a condition of
   the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The statement says how the floor and the ceiling of a number are ordered and how they are related.
   It does not say outright what they are, but its parts together leave no choice: the last facts show that they force
   2 as the floor of 2.5 and 3 as its ceiling. The facts below use neither of the statements FLOOR32 and CEIL32.

   How to read the facts. floor32 and ceil32 stand for T_floor32 b64 tieee_ops and T_ceil32 b64 tieee_ops, the
   computations with IEEE binary64 operations. B2R x is the number that x holds. Bleb x y = true says that x is less
   than or equal to y as a number, and fc_total_nn x y = true that x does not come after y in the total order of IEEE
   754. Bopp changes the sign, and <> means "is not". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.order32 Require Import ORDER32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition plus_zero : b64 := @B754_zero 53 1024 false.                                  (* +0, bits 00000000 *)
Definition minus_zero : b64 := @B754_zero 53 1024 true.                                  (* -0, bits 80000000 *)
Definition two : b64 := @B754_finite 53 1024 false 4503599627370496 (-51) eq_refl.       (* 2, bits 40000000 *)
Definition minus_two : b64 := @B754_finite 53 1024 true 4503599627370496 (-51) eq_refl.  (* -2, bits C0000000 *)
Definition two_and_half : b64 := @B754_finite 53 1024 false 5629499534213120 (-51) eq_refl.  (* 2.5, bits 40200000 *)
Definition minus_two_and_half : b64 := @B754_finite 53 1024 true 5629499534213120 (-51) eq_refl.
  (* -2.5, bits C0200000 *)
Definition three : b64 := @B754_finite 53 1024 false 6755399441055744 (-51) eq_refl.     (* 3, bits 40400000 *)
Definition minus_three : b64 := @B754_finite 53 1024 true 6755399441055744 (-51) eq_refl.  (* -3, bits C0400000 *)
Definition plus_inf : b64 := @B754_infinity 53 1024 false.                               (* +infinity, bits 7F800000 *)
Definition minus_inf : b64 := @B754_infinity 53 1024 true.                               (* -infinity, bits FF800000 *)
Definition a_nan : b64 := @B754_nan 53 1024.  (* NaN (not a number), bits 7FC00000 and others *)

(* 2. The facts, part by part of the statement. *)
Definition EX_ORDER32 : Prop := ORDER32 ->
  let floor32 := T_floor32 b64 tieee_ops in
  let ceil32 := T_ceil32 b64 tieee_ops in
  (* FC_ORD_R: the floor of -2.5 is not above -2.5 (it goes down, not toward 0); the ceiling is not below it. *)
  (B2R (floor32 minus_two_and_half) <= - (5 / 2) /\ - (5 / 2) <= B2R (ceil32 minus_two_and_half)) /\
  (* FC_ORD_LEB: the floor of -infinity is -infinity, since nothing else is as low; the ceiling of +infinity is
     +infinity, since nothing else is as high; and the floor of 2.5 is not above its ceiling. *)
  (floor32 minus_inf = minus_inf /\ ceil32 plus_inf = plus_inf /\
   Bleb (floor32 two_and_half) (ceil32 two_and_half) = true) /\
  (* FC_ORD_NAN: the floor and the ceiling of a NaN cannot be compared with +0, so they are NaN. *)
  (floor32 a_nan = a_nan /\ ceil32 a_nan = a_nan) /\
  (* FC_TOTAL_ZERO: in fc_total_nn, the statement's reading of IEEE 754's total order, -0 comes before +0, and +0
     does not come before -0. *)
  (fc_total_nn minus_zero plus_zero = true /\ fc_total_nn plus_zero minus_zero = false) /\
  (* FC_TOTAL_NN: so the floor of -0 is not +0, and the ceiling of +0 is not -0. *)
  (floor32 minus_zero <> plus_zero /\ ceil32 plus_zero <> minus_zero /\
   fc_total_nn (floor32 two_and_half) (ceil32 two_and_half) = true) /\
  (* FC_DIFF: the ceiling of 2.5 is exactly 1 above its floor (0 is ruled out by FC_ORD_R and FC_FIX). *)
  B2R (ceil32 two_and_half) - B2R (floor32 two_and_half) = 1 /\
  (* FC_FIX: 2 is its own floor and its own ceiling; 2.5 is neither its own floor nor its own ceiling. *)
  (floor32 two = two /\ ceil32 two = two /\
   floor32 two_and_half <> two_and_half /\ ceil32 two_and_half <> two_and_half) /\
  (* FC_EQ_INT: 2.5 has a floor and a ceiling that differ; those of 3 are both 3 and those of -0 are both -0. *)
  (floor32 two_and_half <> ceil32 two_and_half /\
   floor32 three = ceil32 three /\ floor32 three = three /\ ceil32 three = three /\
   floor32 minus_zero = minus_zero /\ ceil32 minus_zero = minus_zero) /\
  (* FC_NEG: the ceiling of 2.5 is the floor of -2.5 with the sign changed. *)
  ceil32 two_and_half = Bopp (floor32 minus_two_and_half) /\
  (* FC_IDEM: taking the floor, or the ceiling, of 2.5 a second time changes nothing. *)
  (floor32 (floor32 two_and_half) = floor32 two_and_half /\ ceil32 (ceil32 two_and_half) = ceil32 two_and_half) /\
  (* FC_MONO: 2 <= 2.5, so the floor of 2 is not above that of 2.5; 2.5 <= 3, so the same holds of the ceilings. The two
     zeros are equal as numbers, so +0 <= -0, and the floors and the ceilings of the two are in the same order. *)
  (Bleb (floor32 two) (floor32 two_and_half) = true /\ Bleb (ceil32 two_and_half) (ceil32 three) = true /\
   Bleb (floor32 plus_zero) (floor32 minus_zero) = true /\ Bleb (ceil32 plus_zero) (ceil32 minus_zero) = true) /\
  (* All together (FC_MONO, FC_FIX, FC_EQ_INT, FC_ORD_LEB, FC_ORD_R, FC_DIFF; FC_NEG for the last two): the answers. *)
  (floor32 two_and_half = two /\ ceil32 two_and_half = three /\
   floor32 minus_two_and_half = minus_three /\ ceil32 minus_two_and_half = minus_two).

(* 3. What the derivation needs. *)

Lemma two_is : B2R two = 2.
Proof. unfold two, B2R, F2R. simpl. lra. Qed.
Lemma three_is : B2R three = 3.
Proof. unfold three, B2R, F2R. simpl. lra. Qed.
Lemma two_and_half_is : B2R two_and_half = 5 / 2.
Proof. unfold two_and_half, B2R, F2R. simpl. lra. Qed.
Lemma minus_two_and_half_is : B2R minus_two_and_half = - (5 / 2).
Proof. unfold minus_two_and_half, B2R, F2R. simpl. lra. Qed.
Lemma two_format : format32 (B2R two).
Proof. rewrite two_is. apply (int32 2). lia. Qed.
Lemma three_format : format32 (B2R three).
Proof. rewrite three_is. apply (int32 3). lia. Qed.
Lemma two_and_half_format : format32 (B2R two_and_half).
Proof.
  rewrite two_and_half_is. replace (5 / 2) with (IZR 5 * bpow radix2 (-1)) by (simpl; lra).
  apply dy32; lia.
Qed.
Lemma minus_two_and_half_format : format32 (B2R minus_two_and_half).
Proof.
  rewrite minus_two_and_half_is. replace (- (5 / 2)) with (IZR (-5) * bpow radix2 (-1)) by (simpl; lra).
  apply dy32; lia.
Qed.
Lemma zero_format (s : bool) : format32 (B2R (@B754_zero 53 1024 s)).
Proof. apply generic_format_0. Qed.
Lemma not_whole : ~ exists z : Z, B2R two_and_half = IZR z.
Proof.
  intros [z E]. rewrite two_and_half_is in E. assert (D : IZR (2 * z) = 5) by (rewrite mult_IZR; lra).
  apply eq_IZR in D. lia.
Qed.

(* Facts about the binary64 numbers and their order; none of them is about floor32 or ceil32. *)
Lemma as_low (x : b64) : Bleb x minus_inf = true -> x = minus_inf.
Proof.
  destruct x as [s | s | | s m e h]; try (intro C; discriminate C). destruct s; [reflexivity | intro C; discriminate C].
Qed.
Lemma as_high (x : b64) : Bleb plus_inf x = true -> x = plus_inf.
Proof.
  destruct x as [s | s | | s m e h]; try (intro C; discriminate C). destruct s; [intro C; discriminate C | reflexivity].
Qed.
Lemma unordered_left (x : b64) : Bcompare x plus_zero = None -> x = a_nan.
Proof. destruct x as [s | s | | s m e h]; try reflexivity; try destruct s; intro C; discriminate C. Qed.
Lemma unordered_right (x : b64) : Bcompare plus_zero x = None -> x = a_nan.
Proof. destruct x as [s | s | | s m e h]; try reflexivity; try destruct s; intro C; discriminate C. Qed.
Lemma between (lo x hi : b64) : is_finite lo = true -> is_finite hi = true -> Bleb lo x = true ->
  Bleb x hi = true -> is_finite x = true.
Proof.
  intros L H A B. destruct x as [s | s | | s m e h]; try reflexivity; exfalso.
  - destruct s; [destruct lo as [? | ? | | ? ? ? ?] | destruct hi as [? | ? | | ? ? ? ?]];
      try discriminate L; try discriminate H; try discriminate A; discriminate B.
  - destruct lo as [? | ? | | ? ? ? ?]; try discriminate L; discriminate A.
Qed.
Lemma real_order (x y : b64) : is_finite x = true -> is_finite y = true -> Bleb x y = true -> B2R x <= B2R y.
Proof.
  intros X Y H. rewrite Bleb_correct in H by assumption. revert H. case Rle_bool_spec; [trivial | discriminate].
Qed.
Lemma same_number (x y : b64) : B2R x = B2R y -> B2R y <> 0 -> x = y.
Proof.
  intros E N. apply B2R_inj; [apply is_finite_strict_B2R; rewrite E; exact N | apply is_finite_strict_B2R; exact N |].
  exact E.
Qed.

(* 4. Each part of the statement, at its numbers. *)
Lemma ord_r_says : FC_ORD_R ->
  B2R (T_floor32 b64 tieee_ops minus_two_and_half) <= - (5 / 2) /\
  - (5 / 2) <= B2R (T_ceil32 b64 tieee_ops minus_two_and_half).
Proof. intro H. rewrite <- minus_two_and_half_is. exact (H minus_two_and_half eq_refl minus_two_and_half_format). Qed.

Lemma ord_leb_says : FC_ORD_LEB ->
  T_floor32 b64 tieee_ops minus_inf = minus_inf /\ T_ceil32 b64 tieee_ops plus_inf = plus_inf /\
  Bleb (T_floor32 b64 tieee_ops two_and_half) (T_ceil32 b64 tieee_ops two_and_half) = true.
Proof.
  intro H. refine (conj _ (conj _ _)).
  - apply as_low. exact (proj1 (H minus_inf (or_introl eq_refl) eq_refl)).
  - apply as_high. exact (proj1 (proj2 (H plus_inf (or_introl eq_refl) eq_refl))).
  - exact (proj2 (proj2 (H two_and_half (or_intror two_and_half_format) eq_refl))).
Qed.

Lemma ord_nan_says : FC_ORD_NAN ->
  T_floor32 b64 tieee_ops a_nan = a_nan /\ T_ceil32 b64 tieee_ops a_nan = a_nan.
Proof.
  intro H. destruct (H a_nan plus_zero eq_refl) as [A B].
  exact (conj (unordered_left _ A) (unordered_right _ B)).
Qed.

Lemma total_nn_says : FC_TOTAL_ZERO -> FC_TOTAL_NN ->
  T_floor32 b64 tieee_ops minus_zero <> plus_zero /\ T_ceil32 b64 tieee_ops plus_zero <> minus_zero /\
  fc_total_nn (T_floor32 b64 tieee_ops two_and_half) (T_ceil32 b64 tieee_ops two_and_half) = true.
Proof.
  intros [_ Z] H. change (fc_total_nn plus_zero minus_zero = false) in Z. refine (conj _ (conj _ _)).
  - intro C. destruct (H minus_zero (or_intror (zero_format true)) eq_refl) as [A _].
    rewrite C, Z in A. discriminate A.
  - intro C. destruct (H plus_zero (or_intror (zero_format false)) eq_refl) as [_ [A _]].
    rewrite C, Z in A. discriminate A.
  - exact (proj2 (proj2 (H two_and_half (or_intror two_and_half_format) eq_refl))).
Qed.

Lemma fix_says : FC_FIX ->
  T_floor32 b64 tieee_ops two = two /\ T_ceil32 b64 tieee_ops two = two /\
  T_floor32 b64 tieee_ops two_and_half <> two_and_half /\ T_ceil32 b64 tieee_ops two_and_half <> two_and_half.
Proof.
  intro H. destruct (H two eq_refl two_format) as [[A _] [B _]].
  destruct (H two_and_half eq_refl two_and_half_format) as [[_ C] [_ D]].
  assert (W : exists z : Z, B2R two = IZR z) by (exists 2%Z; exact two_is).
  refine (conj (A W) (conj (B W) (conj _ _))); intro K; apply not_whole; [exact (C K) | exact (D K)].
Qed.

Lemma diff_says : FC_DIFF -> FC_ORD_R -> FC_FIX ->
  B2R (T_ceil32 b64 tieee_ops two_and_half) - B2R (T_floor32 b64 tieee_ops two_and_half) = 1.
Proof.
  intros H R X. destruct (H two_and_half eq_refl two_and_half_format) as [Z | O]; [exfalso | exact O].
  destruct (R two_and_half eq_refl two_and_half_format) as [A B].
  apply (proj1 (proj2 (proj2 (fix_says X)))). apply same_number; [lra | rewrite two_and_half_is; lra].
Qed.

Lemma eq_int_says : FC_EQ_INT ->
  T_floor32 b64 tieee_ops two_and_half <> T_ceil32 b64 tieee_ops two_and_half /\
  T_floor32 b64 tieee_ops three = T_ceil32 b64 tieee_ops three /\
  T_floor32 b64 tieee_ops three = three /\ T_ceil32 b64 tieee_ops three = three /\
  T_floor32 b64 tieee_ops minus_zero = minus_zero /\ T_ceil32 b64 tieee_ops minus_zero = minus_zero.
Proof.
  intro H. destruct (H two_and_half eq_refl two_and_half_format) as [[A _] _].
  destruct (H three eq_refl three_format) as [[_ B] C]. destruct (H minus_zero eq_refl (zero_format true)) as [[_ D] E].
  assert (T : exists z : Z, B2R three = IZR z) by (exists 3%Z; exact three_is).
  assert (O : exists z : Z, B2R minus_zero = IZR z) by (exists 0%Z; reflexivity).
  destruct (C (B T)) as [C1 C2]. destruct (E (D O)) as [E1 E2].
  refine (conj _ (conj (B T) (conj C1 (conj C2 (conj E1 E2))))). intro K. exact (not_whole (A K)).
Qed.

Lemma neg_says : FC_NEG ->
  T_ceil32 b64 tieee_ops two_and_half = Bopp (T_floor32 b64 tieee_ops minus_two_and_half).
Proof. intro H. exact (H two_and_half (or_intror two_and_half_format)). Qed.

Lemma idem_says : FC_IDEM ->
  T_floor32 b64 tieee_ops (T_floor32 b64 tieee_ops two_and_half) = T_floor32 b64 tieee_ops two_and_half /\
  T_ceil32 b64 tieee_ops (T_ceil32 b64 tieee_ops two_and_half) = T_ceil32 b64 tieee_ops two_and_half.
Proof. intro H. exact (H two_and_half (or_intror two_and_half_format)). Qed.

Lemma mono_says : FC_MONO ->
  Bleb (T_floor32 b64 tieee_ops two) (T_floor32 b64 tieee_ops two_and_half) = true /\
  Bleb (T_ceil32 b64 tieee_ops two_and_half) (T_ceil32 b64 tieee_ops three) = true /\
  Bleb (T_floor32 b64 tieee_ops plus_zero) (T_floor32 b64 tieee_ops minus_zero) = true /\
  Bleb (T_ceil32 b64 tieee_ops plus_zero) (T_ceil32 b64 tieee_ops minus_zero) = true.
Proof.
  intro H. refine (conj _ (conj _ _)).
  - exact (proj1 (H two two_and_half (or_intror two_format) (or_intror two_and_half_format) eq_refl)).
  - exact (proj2 (H two_and_half three (or_intror two_and_half_format) (or_intror three_format) eq_refl)).
  - exact (H plus_zero minus_zero (or_intror (zero_format false)) (or_intror (zero_format true)) eq_refl).
Qed.

(* The floor F of 2.5 lies in [2, 2.5] and its ceiling C in [2.5, 3], and C is F + 1: so F is 2 and C is 3. *)
Lemma together : FC_ORD_R -> FC_ORD_LEB -> FC_DIFF -> FC_FIX -> FC_EQ_INT -> FC_NEG -> FC_MONO ->
  T_floor32 b64 tieee_ops two_and_half = two /\ T_ceil32 b64 tieee_ops two_and_half = three /\
  T_floor32 b64 tieee_ops minus_two_and_half = minus_three /\ T_ceil32 b64 tieee_ops minus_two_and_half = minus_two.
Proof.
  intros R L D X Q G M. pose proof (diff_says D R X) as O.
  destruct (L two_and_half (or_intror two_and_half_format) eq_refl) as [L1 [L2 _]].
  destruct (mono_says M) as [M1 [M2 _]]. rewrite (proj1 (fix_says X)) in M1.
  rewrite (proj1 (proj2 (proj2 (proj2 (eq_int_says Q))))) in M2.
  pose proof (between two _ two_and_half eq_refl eq_refl M1 L1) as F1.
  pose proof (between two_and_half _ three eq_refl eq_refl L2 M2) as F2.
  pose proof (real_order two _ eq_refl F1 M1) as A1. pose proof (real_order _ three F2 eq_refl M2) as A2.
  rewrite two_is in A1. rewrite three_is in A2.
  assert (F : T_floor32 b64 tieee_ops two_and_half = two) by (apply same_number; rewrite two_is; lra).
  assert (C : T_ceil32 b64 tieee_ops two_and_half = three) by
    (apply same_number; rewrite three_is; [rewrite F, two_is in O; lra | lra]).
  refine (conj F (conj C (conj _ _))).
  - rewrite <- (@Bopp_involutive 53 1024 (T_floor32 b64 tieee_ops minus_two_and_half)), <- (neg_says G), C.
    reflexivity.
  - rewrite (G minus_two_and_half (or_intror minus_two_and_half_format)).
    change (Bopp minus_two_and_half) with two_and_half. rewrite F. reflexivity.
Qed.

(* 5. All of them, from the statement. *)
Theorem ex_ORDER32 : EX_ORDER32.
Proof.
  intros [R [L [N [Z [T [D [X [Q [G [I M]]]]]]]]]]. cbv zeta.
  refine (conj (ord_r_says R) (conj (ord_leb_says L) (conj (ord_nan_says N) (conj Z (conj (total_nn_says Z T) _))))).
  refine (conj (diff_says D R X) (conj (fix_says X) (conj (eq_int_says Q) (conj (neg_says G) _)))).
  exact (conj (idem_says I) (conj (mono_says M) (together R L D X Q G M))).
Qed.
Print Assumptions ex_ORDER32.
