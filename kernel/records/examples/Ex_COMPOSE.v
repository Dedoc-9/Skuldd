(* Ex_COMPOSE.v: plain examples of what the statement COMPOSE says (kernel/coq/compose/COMPOSE_Statement.v).

   Each fact of EX_COMPOSE is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the functions. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. Five functions computed with IEEE binary64 operations, from end to end: narrow (the step from
   binary64 to binary32), sqrt32, rsqrt32 (1 / sqrt x), hypot32 (the length sqrt (x^2 + y^2)) and exp32 (e^x). For each
   input in its range the result is finite and is a finite binary32 number: the nearest one for narrow, and one of the
   two around the exact value for the other four.

   How to read the facts. G_narrow b64 ieee_ops, G_sqrt32 b64 ieee_ops and so on are the computations with IEEE
   binary64 operations. B2R x is the number that x holds. A \/ B means "A or B". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.exp32 Require Import EXP32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.compose Require Import COMPOSE_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16; its 64 bits if it is not a binary32
   number. *)
Definition tie64 : b64 := @B754_finite 53 1024 false 4503599895805952 (-28) eq_refl.
  (* 16777217, 64 bits 4170000010000000, halfway between two binary32 numbers *)
Definition tie2_64 : b64 := @B754_finite 53 1024 false 4503600432676864 (-28) eq_refl.
  (* 16777219, 64 bits 4170000030000000, halfway between two binary32 numbers *)
Definition tenth64 : b64 := @B754_finite 53 1024 false 7205759403792794 (-56) eq_refl.
  (* about 0.1, 64 bits 3FB999999999999A, the binary64 number nearest to 0.1 *)
Definition top64 : b64 := @B754_finite 53 1024 false 9007198986305535 75 eq_refl.
  (* 340282356779733623858607532500980858880, 64 bits 47EFFFFFEFFFFFFF, the last binary64 number below 2^128 - 2^103 *)
Definition halftiny64 : b64 := @B754_finite 53 1024 false 4503599627370496 (-202) eq_refl.
  (* 2^-150, about 7.0E-46, 64 bits 3690000000000000 *)
Definition tiny64 : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest binary32 number above 0 *)
Definition minus_zero64 : b64 := B754_zero true.                                        (* -0, bits 80000000 *)
Definition one64 : b64 := @B754_finite 53 1024 false 4503599627370496 (-52) eq_refl.    (* 1, bits 3F800000 *)
Definition two64 : b64 := @B754_finite 53 1024 false 4503599627370496 (-51) eq_refl.    (* 2, bits 40000000 *)
Definition three64 : b64 := @B754_finite 53 1024 false 6755399441055744 (-51) eq_refl.  (* 3, bits 40400000 *)
Definition four64 : b64 := @B754_finite 53 1024 false 4503599627370496 (-50) eq_refl.   (* 4, bits 40800000 *)
Definition largest64 : b64 := @B754_finite 53 1024 false 9007198717870080 75 eq_refl.
  (* 340282346638528859811704183484516925440, bits 7F7FFFFF, the largest finite binary32 number *)
Definition m1000_64 : b64 := @B754_finite 53 1024 true 8796093022208000 (-43) eq_refl.  (* -1000, bits C47A0000 *)
Definition xmax64 : b64 := @B754_finite 53 1024 false 6243314248450048 (-46) eq_refl.
  (* 88.72283172607421875, bits 42B17217, the highest input of exp32 *)
(* The answers, as real numbers. *)
Definition largest : R := 340282346638528859811704183484516925440.   (* the largest one, bits 7F7FFFFF *)
Definition tenth32 : R := 13421773 / 134217728.     (* 0.100000001490116119384765625, bits 3DCCCCCD *)
Definition root2_down : R := 11863283 / 8388608.    (* 1.41421353816986083984375, bits 3FB504F3 *)
Definition root2_up : R := 11863284 / 8388608.      (* 1.414213657379150390625, bits 3FB504F4 *)
Definition root_max_down : R := 18446742974197923840.   (* 2^64 - 2^40, bits 5F7FFFFF *)
Definition root_max_up : R := 18446744073709551616.     (* 2^64, bits 5F800000 *)
Definition inv_max_down : R := / 18446744073709551616.  (* 2^-64, bits 1F800000 *)
Definition inv_max_up : R := 8388609 / 154742504910672534362390528.  (* 2^-64 + 2^-87, bits 1F800001 *)
Definition rtiny_down : R := 26713738449095369949184.   (* 11863283 * 2^51, bits 64B504F3 *)
Definition rtiny_up : R := 26713740700895183634432.     (* 11863284 * 2^51, bits 64B504F4 *)
Definition e_down : R := 11401300 / 4194304.        (* 2.71828174591064453125, bits 402DF854 *)
Definition e_up : R := 11401301 / 4194304.          (* 2.7182819843292236328125, bits 402DF855 *)

(* 2. The facts, part by part of the statement. *)
(* fits r: r is finite (no infinity, no NaN) and its number is a finite binary32 number. gives r v: r is that and has
   the value v. gives_one r u v: r is that and has the value u or the value v. (The word lands32 of the statement is
   not used; finite32, a word of P32R's statement file, is.) *)
Definition fits (r : b64) : Prop := is_finite r = true /\ finite32 (B2R r).
Definition gives (r : b64) (v : R) : Prop := fits r /\ B2R r = v.
Definition gives_one (r : b64) (u v : R) : Prop := fits r /\ (B2R r = u \/ B2R r = v).

Definition EX_COMPOSE : Prop := COMPOSE ->
  (* E2E_NARROW, the step from binary64 to binary32: 16777217 lies halfway between the binary32 numbers 16777216 and
     16777218 and goes down to 16777216; 16777219 lies halfway between 16777218 and 16777220 and goes up to 16777220
     (a tie goes to the even one); 0.1 goes to 0.100000001490116119384765625; the highest input still goes to the
     largest binary32 number; and 2^-150, halfway between 0 and 2^-149, goes to 0. *)
  (gives (G_narrow b64 ieee_ops tie64) 16777216 /\ gives (G_narrow b64 ieee_ops tie2_64) 16777220 /\
   gives (G_narrow b64 ieee_ops tenth64) tenth32 /\
   gives (G_narrow b64 ieee_ops top64) largest /\ gives (G_narrow b64 ieee_ops halftiny64) 0) /\
  (* E2E_SQRT32: the computed square root of 4 is 2; that of 2 is one of the two binary32 numbers around
     1.41421356...; that of the largest binary32 number is 2^64 or the number just below 2^64; that of -0 has the
     value 0. *)
  (gives (G_sqrt32 b64 ieee_ops four64) 2 /\ gives_one (G_sqrt32 b64 ieee_ops two64) root2_down root2_up /\
   gives_one (G_sqrt32 b64 ieee_ops largest64) root_max_down root_max_up /\
   gives (G_sqrt32 b64 ieee_ops minus_zero64) 0) /\
  (* E2E_RSQRT32: the computed 1 / sqrt 4 is 1/2; at the smallest input, 2^-149, the answer is one of two neighbours
     near 2.67E+22; at the largest input it is 2^-64 or the number just above 2^-64. *)
  (gives (G_rsqrt32 b64 ieee_ops four64) (1 / 2) /\
   gives_one (G_rsqrt32 b64 ieee_ops tiny64) rtiny_down rtiny_up /\
   gives_one (G_rsqrt32 b64 ieee_ops largest64) inv_max_down inv_max_up) /\
  (* E2E_HYPOT32: the sides 3 and 4 give 5; the largest binary32 number and -0 give the largest number. *)
  (gives (G_hypot32 b64 ieee_ops three64 four64) 5 /\
   gives (G_hypot32 b64 ieee_ops largest64 minus_zero64) largest) /\
  (* E2E_EXP32: the computed e^(-0) is 1; that of e^1 is one of the two binary32 numbers around 2.71828182...; that of
     e^(-1000) is 0 or 2^-149, the smallest number above 0; at the highest input, 88.72283172607421875, the answer is
     still finite. *)
  (gives (G_exp32 b64 ieee_ops minus_zero64) 1 /\ gives_one (G_exp32 b64 ieee_ops one64) e_down e_up /\
   gives_one (G_exp32 b64 ieee_ops m1000_64) 0 (bpow radix2 (-149)) /\ fits (G_exp32 b64 ieee_ops xmax64)).

(* 3. What the derivation needs. First: the real numbers of the inputs. *)
Lemma tie_is : B2R tie64 = 16777217.
Proof. unfold tie64, B2R, F2R. simpl. lra. Qed.
Lemma tie2_is : B2R tie2_64 = 16777219.
Proof. unfold tie2_64, B2R, F2R. simpl. lra. Qed.
Lemma tenth_is : B2R tenth64 = 7205759403792794 / 72057594037927936.
Proof. unfold tenth64, B2R, F2R. simpl. lra. Qed.
Lemma top_is : B2R top64 = 340282356779733623858607532500980858880.
Proof. unfold top64, B2R, F2R. simpl. lra. Qed.
Lemma halftiny_is : B2R halftiny64 = bpow radix2 (-150).
Proof. unfold halftiny64, B2R, F2R. simpl. lra. Qed.
Lemma tiny_is : B2R tiny64 = bpow radix2 (-149).
Proof. unfold tiny64, B2R, F2R. simpl. lra. Qed.
Lemma one_is : B2R one64 = 1.
Proof. unfold one64, B2R, F2R. simpl. lra. Qed.
Lemma two_is : B2R two64 = 2.
Proof. unfold two64, B2R, F2R. simpl. lra. Qed.
Lemma three64_is : B2R three64 = 3.
Proof. unfold three64, B2R, F2R. simpl. lra. Qed.
Lemma four64_is : B2R four64 = 4.
Proof. unfold four64, B2R, F2R. simpl. lra. Qed.
Lemma largest_is : B2R largest64 = largest.
Proof. unfold largest64, largest, B2R, F2R. simpl. lra. Qed.
Lemma m1000_is : B2R m1000_64 = -1000.
Proof. unfold m1000_64, B2R, F2R. simpl. lra. Qed.
Lemma xmax_is : B2R xmax64 = XMAX.
Proof. unfold xmax64, XMAX, B2R, F2R. simpl. lra. Qed.
Lemma minus_zero_is : B2R minus_zero64 = 0.
Proof. reflexivity. Qed.

(* The binary32 numbers among them, and the range. *)
Lemma FMAX32_is : FMAX32 = largest.
Proof. unfold FMAX32, largest. simpl. lra. Qed.
Lemma largest32 : format32 largest.
Proof.
  replace largest with (IZR 16777215 * bpow radix2 104) by (unfold largest; simpl; lra). apply dy32; lia.
Qed.
Lemma tiny32 : format32 (bpow radix2 (-149)).
Proof. replace (bpow radix2 (-149)) with (IZR 1 * bpow radix2 (-149)) by ring. apply dy32; lia. Qed.
Lemma tiny_range : 0 < bpow radix2 (-149) <= FMAX32.
Proof.
  split; [apply bpow_gt_0 |]. apply Rle_trans with (bpow radix2 0); [apply bpow_le; lia |].
  rewrite FMAX32_is. unfold largest. simpl. lra.
Qed.
Lemma xmax32 : format32 XMAX.
Proof. replace XMAX with (IZR 11629079 * bpow radix2 (-17)) by (unfold XMAX; simpl; lra). apply dy32; lia. Qed.
Lemma in_max (n : Z) : (0 <= n < 2 ^ 24)%Z -> 0 <= IZR n <= FMAX32.
Proof. intro N. split; [apply IZR_le; lia | apply small; exact N]. Qed.

(* The rounding of the highest input of narrow, and the length of the largest number and 0. *)
Lemma round_top : RN32 340282356779733623858607532500980858880 = largest.
Proof.
  rewrite (rn32 _ 128 104 16777215); [unfold largest; simpl; lra | rewrite Rabs_pos_eq by lra; simpl; lra |
    reflexivity |].
  apply Znearest_imp. apply Rabs_lt. simpl. lra.
Qed.
Lemma hypot_max : sqrt (largest * largest + 0 * 0) = largest.
Proof. apply hypot_zero. unfold largest. lra. Qed.
(* 4. Each part of the statement, at an input b whose number is x. *)
Lemma from_narrow (b : b64) (x : R) : E2E_NARROW -> is_finite b = true -> B2R b = x -> Rabs x < OVF32 ->
  fits (G_narrow b64 ieee_ops b) /\ B2R (G_narrow b64 ieee_ops b) = RN32 x.
Proof. intros H F E. rewrite <- E. intro A. exact (H b F A). Qed.
Lemma from_sqrt (b : b64) (x : R) : E2E_SQRT32 -> is_finite b = true -> B2R b = x -> format32 x -> 0 <= x <= FMAX32 ->
  fits (G_sqrt32 b64 ieee_ops b) /\ faithful32 (sqrt x) (B2R (G_sqrt32 b64 ieee_ops b)).
Proof. intros H F E. rewrite <- E. intros A [B C]. exact (H b F A B C). Qed.
Lemma from_rsqrt (b : b64) (x : R) : E2E_RSQRT32 -> is_finite b = true -> B2R b = x -> format32 x ->
  0 < x <= FMAX32 -> fits (G_rsqrt32 b64 ieee_ops b) /\ faithful32 (/ sqrt x) (B2R (G_rsqrt32 b64 ieee_ops b)).
Proof. intros H F E. rewrite <- E. intros A [B C]. exact (H b F A B C). Qed.
Lemma from_hypot (b c : b64) (x y : R) : E2E_HYPOT32 -> is_finite b = true -> is_finite c = true -> B2R b = x ->
  B2R c = y -> format32 x -> format32 y -> sqrt (x * x + y * y) <= FMAX32 ->
  fits (G_hypot32 b64 ieee_ops b c) /\ faithful32 (sqrt (x * x + y * y)) (B2R (G_hypot32 b64 ieee_ops b c)).
Proof. intros H F G E D. rewrite <- E, <- D. intros A B C. exact (H b c F G A B C). Qed.
Lemma from_exp (b : b64) (x : R) : E2E_EXP32 -> is_finite b = true -> B2R b = x -> format32 x -> x <= XMAX ->
  fits (G_exp32 b64 ieee_ops b) /\ faithful32 (exp x) (B2R (G_exp32 b64 ieee_ops b)).
Proof. intros H F E. rewrite <- E. intros A B. exact (H b F A B). Qed.

(* 5. All of them, from the statement. *)
Theorem ex_COMPOSE : EX_COMPOSE.
Proof.
  intros [N [S [Q [Y X]]]].
  refine (conj (conj _ (conj _ (conj _ (conj _ _)))) (conj (conj _ (conj _ (conj _ _))) (conj (conj _ (conj _ _))
    (conj (conj _ _) (conj _ (conj _ (conj _ _))))))).
  - destruct (from_narrow tie64 _ N eq_refl tie_is) as [A V]; [| rewrite round_tie in V; exact (conj A V)].
    rewrite Rabs_pos_eq by lra. unfold OVF32. simpl. lra.
  - destruct (from_narrow tie2_64 _ N eq_refl tie2_is) as [A V]; [| rewrite round_tie2 in V; exact (conj A V)].
    rewrite Rabs_pos_eq by lra. unfold OVF32. simpl. lra.
  - destruct (from_narrow tenth64 _ N eq_refl tenth_is) as [A V]; [| rewrite round_tenth in V; exact (conj A V)].
    rewrite Rabs_pos_eq by lra. unfold OVF32. simpl. lra.
  - destruct (from_narrow top64 _ N eq_refl top_is) as [A V]; [| rewrite round_top in V; exact (conj A V)].
    rewrite Rabs_pos_eq by lra. unfold OVF32. simpl. lra.
  - destruct (from_narrow halftiny64 _ N eq_refl halftiny_is) as [A V];
      [| rewrite round_halftiny in V; exact (conj A V)].
    rewrite Rabs_pos_eq by apply bpow_ge_0. unfold OVF32. simpl. lra.
  - destruct (from_sqrt four64 _ S eq_refl four64_is) as [A V]; [apply (int32 4); lia | apply (in_max 4); lia |].
    rewrite sqrt4 in V. refine (conj A (own _ _ _ V)). apply (int32 2). lia.
  - destruct (from_sqrt two64 _ S eq_refl two_is) as [A V]; [apply (int32 2); lia | apply (in_max 2); lia |].
    refine (conj A (one_of_two _ _ 11863283 (-23) _ _ _ _ _ _ root2_is V));
      [unfold root2_down; simpl; lra | unfold root2_up; simpl; lra | lia | lia].
  - destruct (from_sqrt largest64 _ S eq_refl largest_is largest32) as [A V];
      [rewrite FMAX32_is; unfold largest; lra |].
    refine (conj A (one_of_two _ _ 16777215 40 _ _ _ _ _ _ root_max_is V));
      [unfold root_max_down; simpl; lra | unfold root_max_up; simpl; lra | lia | lia].
  - destruct (from_sqrt minus_zero64 _ S eq_refl minus_zero_is) as [A V];
      [apply generic_format_0 | apply (in_max 0); lia |].
    rewrite sqrt_0 in V. exact (conj A (own _ _ (generic_format_0 _ _) V)).
  - destruct (from_rsqrt four64 _ Q eq_refl four64_is) as [A V].
    + apply (int32 4). lia.
    + split; [lra | apply (in_max 4); lia].
    + rewrite sqrt4 in V. replace (/ 2) with (1 / 2) in V by lra. refine (conj A (own _ _ _ V)).
      replace (1 / 2) with (/ 2) by lra. exact half32.
  - destruct (from_rsqrt tiny64 _ Q eq_refl tiny_is tiny32 tiny_range) as [A V].
    refine (conj A (one_of_two _ _ 11863283 51 _ _ _ _ _ _ rtiny_is V));
      [unfold rtiny_down; simpl; lra | unfold rtiny_up; simpl; lra | lia | lia].
  - destruct (from_rsqrt largest64 _ Q eq_refl largest_is largest32) as [A V];
      [rewrite FMAX32_is; unfold largest; lra |].
    refine (conj A (one_of_two _ _ 8388608 (-87) _ _ _ _ _ _ inv_max_is V));
      [unfold inv_max_down; simpl; lra | unfold inv_max_up; simpl; lra | lia | lia].
  - destruct (from_hypot three64 four64 _ _ Y eq_refl eq_refl three64_is four64_is) as [A V];
      [apply (int32 3); lia | apply (int32 4); lia | rewrite hypot_345; apply (in_max 5); lia |].
    rewrite hypot_345 in V. refine (conj A (own _ _ _ V)). apply (int32 5). lia.
  - destruct (from_hypot largest64 minus_zero64 _ _ Y eq_refl eq_refl largest_is minus_zero_is) as [A V];
      [exact largest32 | apply generic_format_0 | rewrite hypot_max, FMAX32_is; apply Rle_refl |].
    rewrite hypot_max in V. exact (conj A (own _ _ largest32 V)).
  - destruct (from_exp minus_zero64 _ X eq_refl minus_zero_is) as [A V];
      [apply generic_format_0 | unfold XMAX; lra |].
    rewrite exp_0 in V. refine (conj A (own _ _ _ V)). apply (int32 1). lia.
  - destruct (from_exp one64 _ X eq_refl one_is) as [A V]; [apply (int32 1); lia | unfold XMAX; lra |].
    refine (conj A (one_of_two _ _ 11401300 (-22) _ _ _ _ _ _ e_is V));
      [unfold e_down; simpl; lra | unfold e_up; simpl; lra | lia | lia].
  - destruct (from_exp m1000_64 _ X eq_refl m1000_is) as [A V]; [apply (int32 (-1000)); lia | unfold XMAX; lra |].
    refine (conj A (zero_or_smallest _ (of_format _ _ V) _)).
    exact (between _ _ _ _ (generic_format_0 _ _) tiny32 e_m1000_is V).
  - destruct (from_exp xmax64 _ X eq_refl xmax_is xmax32 (Rle_refl _)) as [A _]. exact A.
Qed.
Print Assumptions ex_COMPOSE.
