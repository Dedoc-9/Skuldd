(* Ex_P32R.v: plain examples of what the statement P32R says (kernel/coq/p32r/P32R_Statement.v).

   Each fact of EX_P32R is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the functions. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. The upper limit of binary32. The functions of p32 (narrow, g_sqrt32, g_rsqrt32, g_hypot32; see
   Ex_P32.v) are modelled on real numbers without an upper limit. The statement says where their answers stay finite
   binary32 numbers, that is, at most 340282346638528859811704183484516925440 in size, and gives two places where they
   do not.

   How to read the facts. RD32 v is the largest binary32 number not above v, and RU32 v the smallest one not below v. ~
   means "not". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.p32r Require Import P32R_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits in base 16 if it is a binary32 number. *)
Definition largest : R := 340282346638528859811704183484516925440.      (* the largest one, bits 7F7FFFFF *)
Definition smallest : R := bpow radix2 (-149).           (* about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition limit : R := 340282356779733661637539395458142568448.
  (* 2^128 - 2^103, halfway between the largest binary32 number and 2^128 *)
Definition top64 : R := 340282356779733623858607532500980858880.   (* the last binary64 number below limit *)
Definition two128 : R := 340282366920938463463374607431768211456.  (* 2^128, too large for binary32 *)

(* 2. The facts, part by part of the statement. *)
(* fits32 v: v is a binary32 number (without the upper limit), and at most the largest finite one in size. *)
Definition fits32 (v : R) : Prop := format32 v /\ Rabs v <= largest.
Definition EX_P32R : Prop := P32R ->
  (* FAITHFUL_FINITE: the two binary32 numbers around 1/3 (rounded down and rounded up) are finite; so is the largest
     number, rounded up. *)
  fits32 (RD32 (1 / 3)) /\
  fits32 (RU32 (1 / 3)) /\
  fits32 (RU32 largest) /\
  (* NARROW_FINITE: the step from binary64 to binary32 gives a finite number at 1, at the last binary64 number below
     2^128 - 2^103, and at its opposite. *)
  fits32 (narrow 1) /\
  fits32 (narrow top64) /\
  fits32 (narrow (- top64)) /\
  (* NARROW_SHARP: at 2^128 - 2^103 itself it gives 2^128, which is too large. So the limit cannot be raised. *)
  narrow limit = two128 /\
  (* SQRT32_FINITE: the computed square roots of 0, of 4 and of the largest number are finite. *)
  fits32 (g_sqrt32 0) /\
  fits32 (g_sqrt32 4) /\
  fits32 (g_sqrt32 largest) /\
  (* RSQRT32_FINITE: the same for 1 / sqrt x at the smallest number above 0, at 4 and at the largest number. *)
  fits32 (g_rsqrt32 smallest) /\
  fits32 (g_rsqrt32 4) /\
  fits32 (g_rsqrt32 largest) /\
  (* HYPOT32_FINITE: the same for the length of 3 and 4, and for that of the largest number and 0. *)
  fits32 (g_hypot32 3 4) /\
  fits32 (g_hypot32 largest 0) /\
  (* HYPOT32_SHARP: the length of the largest number and the largest number is not a finite binary32 number. *)
  ~ fits32 (g_hypot32 largest largest).

(* 3. What the derivation needs. *)
Lemma FMAX32_is : FMAX32 = largest.
Proof. unfold FMAX32, largest. simpl. lra. Qed.
Lemma OVF32_is : OVF32 = limit.
Proof. unfold OVF32, limit. simpl. lra. Qed.
Lemma fits (v : R) : finite32 v -> fits32 v.
Proof. intros [F B]. rewrite FMAX32_is in B. exact (conj F B). Qed.
Lemma largest32 : format32 largest.
Proof. apply (is32 _ 16777215 104); [unfold largest; simpl; lra | lia | lia]. Qed.
Lemma smallest32 : format32 smallest.
Proof. apply (is32 _ 1 (-149)); [unfold smallest; ring | lia | lia]. Qed.
Lemma top64_is : format64 top64.
Proof. replace top64 with (IZR 9007198986305535 * bpow radix2 75) by (unfold top64; simpl; lra). apply dy64; lia. Qed.
Lemma one64 : format64 1.
Proof. replace 1 with (IZR 1 * bpow radix2 0) by (simpl; ring). apply dy64; lia. Qed.

(* 4. All of them, from the statement. *)
Theorem ex_P32R : EX_P32R.
Proof.
  intros [H1 [H2 [H3 [H4 [H5 [H6 H7]]]]]].
  assert (L : 0 < largest) by (unfold largest; lra).
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ _))))))))))))))); try apply fits.
  - apply (H1 (1 / 3)); [rewrite Rabs_pos_eq, FMAX32_is by lra; unfold largest; lra | left; reflexivity].
  - apply (H1 (1 / 3)); [rewrite Rabs_pos_eq, FMAX32_is by lra; unfold largest; lra | right; reflexivity].
  - apply (H1 largest); [rewrite Rabs_pos_eq, FMAX32_is by lra; apply Rle_refl | right; reflexivity].
  - apply H2; [exact one64 | rewrite Rabs_R1, OVF32_is; unfold limit; lra].
  - apply H2; [exact top64_is | rewrite OVF32_is, Rabs_pos_eq; unfold top64, limit; lra].
  - apply H2; [apply generic_format_opp; exact top64_is |].
    rewrite OVF32_is, Rabs_Ropp, Rabs_pos_eq; unfold top64, limit; lra.
  - rewrite <- OVF32_is. transitivity (bpow radix2 128); [exact H3 | unfold two128; simpl; lra].
  - apply H4; [apply generic_format_0 | lra | rewrite FMAX32_is; lra].
  - apply H4; [apply (int32 4); lia | lra | apply (small 4); lia].
  - apply H4; [exact largest32 | lra | rewrite FMAX32_is; lra].
  - apply H5; [exact smallest32 | apply bpow_gt_0 |].
    rewrite FMAX32_is. pose proof below_one. unfold smallest, largest. lra.
  - apply H5; [apply (int32 4); lia | lra | apply (small 4); lia].
  - apply H5; [exact largest32 | lra | rewrite FMAX32_is; lra].
  - apply H6; [apply (int32 3); lia | apply (int32 4); lia | rewrite hypot_345; apply (small 5); lia].
  - apply H6; [exact largest32 | apply generic_format_0 | rewrite hypot_zero, FMAX32_is; lra].
  - rewrite <- FMAX32_is. intros [F B]. rewrite <- FMAX32_is in B. exact (H7 (conj F B)).
Qed.
Print Assumptions ex_P32R.
