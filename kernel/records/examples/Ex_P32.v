(* Ex_P32.v: plain examples of what the statements T32, SQRT32, RSQRT32 and HYPOT32 say
   (kernel/coq/p32/P32_Statement.v).

   Each fact of EX_P32 is about numbers that are written out, and no condition is left in it. Coq derives each one from
   the statements alone: not from their proofs, and not by running the functions. If no input met a condition of a
   statement, or if a part of one said nothing, this file would not compile.

   What they are about. Four functions, in a model on real numbers without an upper limit (Ex_P32R.v is about the
   limit). narrow is the step from a binary64 number to the nearest binary32 number. g_sqrt32 x, g_rsqrt32 x and
   g_hypot32 x y are the computed square root, the computed 1 / sqrt x and the computed length sqrt (x^2 + y^2). An
   exact value that is not a binary32 number lies between two of them; the answer is one of these two. For narrow
   it is the nearest one; for the other three the statements do not say which.

   How to read the facts. A \/ B means "A or B". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits in base 16 if it is a binary32 number. *)
Definition above_one : R := 33554433 / 33554432.         (* 1.0000000298023223876953125, that is 1 + 2^-25 *)
Definition tenth64 : R := 7205759403792794 / 72057594037927936.   (* about 0.1: the binary64 number nearest to it *)
Definition tenth32 : R := 13421773 / 134217728.          (* 0.100000001490116119384765625, bits 3DCCCCCD *)
Definition root2_down : R := 11863283 / 8388608.         (* 1.41421353816986083984375, bits 3FB504F3 *)
Definition root2_up : R := 11863284 / 8388608.           (* 1.414213657379150390625, bits 3FB504F4 *)
Definition half_root2_down : R := 11863283 / 16777216.   (* 0.707106769084930419921875, bits 3F3504F3 *)
Definition half_root2_up : R := 11863284 / 16777216.     (* 0.7071068286895751953125, bits 3F3504F4 *)
Definition smallest : R := bpow radix2 (-149).           (* about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition largest : R := 340282346638528859811704183484516925440.      (* the largest one, bits 7F7FFFFF *)
Definition root_max_down : R := 18446742974197923840.    (* 2^64 - 2^40, bits 5F7FFFFF *)
Definition root_max_up : R := 18446744073709551616.      (* 2^64, bits 5F800000 *)
Definition inv_max_down : R := / 18446744073709551616.   (* 2^-64, bits 1F800000 *)
Definition inv_max_up : R := 8388609 / 154742504910672534362390528.     (* 2^-64 + 2^-87, bits 1F800001 *)
Definition inv_min_down : R := 26713738449095369949184.  (* 11863283 * 2^51, bits 64B504F3 *)
Definition inv_min_up : R := 26713740700895183634432.    (* 11863284 * 2^51, bits 64B504F4 *)

(* 2. The facts, part by part of the statements. *)
Definition EX_P32 : Prop := T32 -> SQRT32 -> RSQRT32 -> HYPOT32 ->
  (* T32, the step from binary64 to binary32: 16777217 lies halfway between the binary32 numbers 16777216 and 16777218
     and goes to 16777216; 16777219 lies halfway between 16777218 and 16777220 and goes to 16777220 (a tie goes to the
     even one); -16777217 goes to -16777216; 1 + 2^-25 goes to 1; 0.1 goes to 0.100000001490116119384765625. *)
  narrow 16777217 = 16777216 /\
  narrow 16777219 = 16777220 /\
  narrow (-16777217) = -16777216 /\
  narrow above_one = 1 /\
  narrow tenth64 = tenth32 /\
  (* T32 near 0: 2^-150 lies halfway between 0 and the smallest number 2^-149 and goes to 0; 3 * 2^-150 lies halfway
     between 2^-149 and 2 * 2^-149 and goes to 2 * 2^-149. *)
  narrow (bpow radix2 (-150)) = 0 /\
  narrow (3 * bpow radix2 (-150)) = 2 * smallest /\
  (* SQRT32: the computed square root of 4 is 2 and that of 0 is 0; that of 2 is one of the two binary32 numbers
     around 1.41421356...; that of the largest number is 2^64 or the number just below 2^64. *)
  g_sqrt32 4 = 2 /\
  g_sqrt32 0 = 0 /\
  (g_sqrt32 2 = root2_down \/ g_sqrt32 2 = root2_up) /\
  (g_sqrt32 largest = root_max_down \/ g_sqrt32 largest = root_max_up) /\
  (* RSQRT32: the computed 1 / sqrt 4 is 1/2; 1 / sqrt 2 is one of the two binary32 numbers around 0.70710678...; at
     the smallest and at the largest number above 0 the answer is one of two neighbours too. *)
  g_rsqrt32 4 = 1 / 2 /\
  (g_rsqrt32 2 = half_root2_down \/ g_rsqrt32 2 = half_root2_up) /\
  (g_rsqrt32 smallest = inv_min_down \/ g_rsqrt32 smallest = inv_min_up) /\
  (g_rsqrt32 largest = inv_max_down \/ g_rsqrt32 largest = inv_max_up) /\
  (* HYPOT32, the length sqrt (x^2 + y^2): the sides 3 and 4 give 5, and so do -3 and 4; the sides 1 and 1 give one of
     the two binary32 numbers around sqrt 2; the largest number and 0 give the largest number; 0 and the smallest
     number give the smallest number. *)
  g_hypot32 3 4 = 5 /\
  g_hypot32 (-3) 4 = 5 /\
  (g_hypot32 1 1 = root2_down \/ g_hypot32 1 1 = root2_up) /\
  g_hypot32 largest 0 = largest /\
  g_hypot32 0 smallest = smallest.

(* 3. What the derivation needs. *)
Lemma largest32 : format32 largest.
Proof. apply (is32 _ 16777215 104); [unfold largest; simpl; lra | lia | lia]. Qed.
Lemma smallest32 : format32 smallest.
Proof. apply (is32 _ 1 (-149)); [unfold smallest; ring | lia | lia]. Qed.
Lemma below (x : R) : 0 <= x <= largest -> Rabs x < bpow radix2 128.
Proof.
  intros [A B]. rewrite Rabs_pos_eq by exact A. apply Rle_lt_trans with (1 := B). unfold largest. simpl. lra.
Qed.
Lemma smallest_in : 0 < smallest <= largest.
Proof. pose proof below_one. unfold smallest, largest. lra. Qed.
(* narrow, at the binary64 number n * 2^e. *)
Lemma from_narrow (x v : R) (n e : Z) : T32 -> x = IZR n * bpow radix2 e -> (Z.abs n < 2 ^ 53)%Z -> (-1074 <= e)%Z ->
  RN32 x = v -> narrow x = v.
Proof. intros T X N E <-. apply T. rewrite X. apply dy64; assumption. Qed.
Lemma round_above_one : RN32 above_one = 1.
Proof.
  unfold above_one. rewrite (rn32 _ 1 (-23) 8388608); [simpl; lra | rewrite Rabs_pos_eq by lra; simpl; lra |
    reflexivity |].
  apply Znearest_imp. apply Rabs_lt. simpl. lra.
Qed.
Lemma round_three_halves : RN32 (3 * bpow radix2 (-150)) = 2 * smallest.
Proof.
  assert (E : 3 * bpow radix2 (-150) = (IZR 1 + / 2) * bpow radix2 (-149)).
  { change (-149)%Z with (1 + -150)%Z. rewrite bpow_plus. simpl (bpow radix2 1). lra. }
  pose proof (bpow_gt_0 radix2 (-149)) as P. rewrite E. apply (rn32 _ (-148) (-149) 2); [| reflexivity |].
  - change (-148)%Z with (1 + -149)%Z at 2. rewrite bpow_plus. simpl (bpow radix2 1).
    change (-148 - 1)%Z with (-149)%Z. rewrite Rabs_pos_eq; lra.
  - rewrite Rmult_assoc, <- bpow_plus. change (bpow radix2 (-149 + - -149)) with 1. rewrite Rmult_1_r.
    apply (tie_up 1). reflexivity.
Qed.
Lemma half_root2_is : half_root2_down <= / sqrt 2 <= half_root2_up.
Proof.
  pose proof (sqrt_lt_R0 2 ltac:(lra)) as Q.
  apply square_between with (/ 2); [left; apply Rinv_0_lt_compat; exact Q | unfold half_root2_up; lra | |].
  - rewrite <- Rinv_mult, sqrt_sqrt by lra. reflexivity.
  - unfold half_root2_down, half_root2_up. lra.
Qed.

(* 4. All of them, from the statements. *)
Theorem ex_P32 : EX_P32.
Proof.
  intros T S Q Y.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _))))))))))))))))))).
  - apply (from_narrow _ _ 16777217 0 T); [simpl; ring | lia | lia | exact round_tie].
  - apply (from_narrow _ _ 16777219 0 T); [simpl; ring | lia | lia | exact round_tie2].
  - apply (from_narrow _ _ (-16777217) 0 T); [simpl; ring | lia | lia |].
    change (-16777217) with (- (16777217)). rewrite round_NE_opp, round_tie. reflexivity.
  - apply (from_narrow _ _ 33554433 (-25) T); [unfold above_one; simpl; lra | lia | lia | exact round_above_one].
  - apply (from_narrow _ _ 7205759403792794 (-56) T); [unfold tenth64; simpl; lra | lia | lia | exact round_tenth].
  - apply (from_narrow _ _ 1 (-150) T); [ring | lia | lia | exact round_halftiny].
  - apply (from_narrow _ _ 3 (-150) T); [ring | lia | lia | exact round_three_halves].
  - apply own; [apply (int32 2); lia |]. rewrite <- sqrt4 at 1. apply S; [apply (int32 4); lia | lra].
  - apply own; [apply generic_format_0 |]. rewrite <- sqrt_0 at 1. apply S; [apply generic_format_0 | lra].
  - apply (one_of_two _ _ 11863283 (-23) (sqrt 2));
      [unfold root2_down; simpl; lra | unfold root2_up; simpl; lra | lia | lia | exact root2_is |].
    apply S; [apply (int32 2); lia | lra].
  - apply (one_of_two _ _ 16777215 40 (sqrt largest));
      [unfold root_max_down; simpl; lra | unfold root_max_up; simpl; lra | lia | lia | exact root_max_is |].
    apply S; [exact largest32 | unfold largest; lra].
  - replace (1 / 2) with (/ 2) by lra. apply own; [exact half32 |]. rewrite <- sqrt4 at 1.
    apply Q; [apply (int32 4); lia | lra | simpl; lra].
  - apply (one_of_two _ _ 11863283 (-24) (/ sqrt 2));
      [unfold half_root2_down; simpl; lra | unfold half_root2_up; simpl; lra | lia | lia | exact half_root2_is |].
    apply Q; [apply (int32 2); lia | lra | simpl; lra].
  - apply (one_of_two _ _ 11863283 51 (/ sqrt smallest));
      [unfold inv_min_down; simpl; lra | unfold inv_min_up; simpl; lra | lia | lia | exact rtiny_is |].
    apply Q; [exact smallest32 | apply smallest_in | apply bpow_lt; lia].
  - apply (one_of_two _ _ 8388608 (-87) (/ sqrt largest));
      [unfold inv_max_down; simpl; lra | unfold inv_max_up; simpl; lra | lia | lia | exact inv_max_is |].
    apply Q; [exact largest32 | unfold largest; lra | unfold largest; simpl; lra].
  - apply own; [apply (int32 5); lia |]. rewrite <- hypot_345 at 1.
    apply Y; [apply (int32 3); lia | apply (int32 4); lia | apply below | apply below]; unfold largest; lra.
  - apply own; [apply (int32 5); lia |]. rewrite <- hypot_345 at 1. replace (3 * 3) with (-3 * -3) by ring.
    apply Y; [apply (int32 (-3)); lia | apply (int32 4); lia | | apply below; unfold largest; lra].
    change (-3) with (- (3)). rewrite Rabs_Ropp. apply below. unfold largest. lra.
  - apply (one_of_two _ _ 11863283 (-23) (sqrt (1 * 1 + 1 * 1)));
      [unfold root2_down; simpl; lra | unfold root2_up; simpl; lra | lia | lia | |].
    + replace (1 * 1 + 1 * 1) with 2 by ring. exact root2_is.
    + apply Y; [apply (int32 1); lia | apply (int32 1); lia | apply below | apply below]; unfold largest; lra.
  - apply (own _ _ largest32). rewrite <- (hypot_zero largest) at 1 by (unfold largest; lra).
    apply Y; [exact largest32 | apply generic_format_0 | apply below | apply below]; unfold largest; lra.
  - apply (own _ _ smallest32). pose proof smallest_in as [P L]. rewrite <- (hypot_zero smallest) at 1 by lra.
    rewrite Rplus_comm. apply Y; [apply generic_format_0 | exact smallest32 | apply below | apply below]; lra.
Qed.
Print Assumptions ex_P32.
