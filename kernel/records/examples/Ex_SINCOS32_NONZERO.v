(* Ex_SINCOS32_NONZERO.v: plain examples of what the statement SINCOS32_NONZERO says
   (kernel/coq/sincos32n/SINCOS32_NONZERO_Statement.v).

   Each fact of EX_SINCOS32_NONZERO is about numbers that are written out, and no condition is left in it. Coq derives
   each one from the statement alone: not from its proof, and not by running the functions. If no input met a condition
   of the statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_sinturn32 x and g_costurn32 x are the computed sine and cosine of the angle x in turns: 1 is a
   full turn. The statement says that the computed value is 0 only where the exact sine or cosine is 0.

   How to read the facts. <> means "is not". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.sincos32 Require Import Graph.
From MKF.sincos32n Require Import SINCOS32_NONZERO_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. 0 has the bits
   00000000. *)
Definition quarter : R := 1 / 4.                       (* 0.25, bits 3E800000 *)
Definition smallest : R := / 2 ^ 149.                  (* 2^-149, about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition below_half : R := 16777215 / 2 ^ 25.        (* 0.4999999701976776123046875, bits 3EFFFFFF: just below 1/2 *)
Definition below_quarter : R := 16777215 / 2 ^ 26.     (* 0.24999998509883880615234375, bits 3E7FFFFF: just below 1/4 *)
Definition above_quarter : R := 8388609 / 2 ^ 25.      (* 0.2500000298023223876953125, bits 3E800001: just above 1/4 *)
Definition far : R := 8388609 / 8.                     (* 1048576.125, bits 49800001: full turns and an eighth *)
Definition largest : R := 16777215 * 2 ^ 104.          (* about 3.4028235E+38, bits 7F7FFFFF: a whole number of turns *)

(* 2. The facts, part by part of the statement. *)
Definition EX_SINCOS32_NONZERO : Prop := SINCOS32_NONZERO ->
  (* SINTURN32_NONZERO: the computed sine is not 0 at a quarter turn, nor at the smallest number above 0, nor one step
     before half a turn, where the exact sine is only about 1.9E-7, nor after 1048576 full turns and an eighth. *)
  g_sinturn32 quarter <> 0 /\
  g_sinturn32 smallest <> 0 /\
  g_sinturn32 below_half <> 0 /\
  g_sinturn32 far <> 0 /\
  (* COSTURN32_NONZERO: the computed cosine is not 0 at 0, nor one step before or after a quarter turn, where the
     exact cosine is only about 9.4E-8 and -1.9E-7, nor after 1048576 full turns and an eighth, nor at the largest
     number. *)
  g_costurn32 0 <> 0 /\
  g_costurn32 below_quarter <> 0 /\
  g_costurn32 above_quarter <> 0 /\
  g_costurn32 far <> 0 /\
  g_costurn32 largest <> 0.

(* 3. What the derivation needs: where the sine and the cosine of x turns are not 0. *)
Lemma sin_not_0 (x : R) : 0 < x < 1 / 2 -> sin (2 * PI * x) <> 0.
Proof. intros [A B]. pose proof PI_RGT_0. apply Rgt_not_eq, sin_gt_0; nra. Qed.
Lemma cos_not_0 (x : R) : -1 / 4 < x < 1 / 4 -> cos (2 * PI * x) <> 0.
Proof. intros [A B]. pose proof PI_RGT_0. apply Rgt_not_eq, cos_gt_0; nra. Qed.
Lemma cos_not_0_beyond (x : R) : 1 / 4 < x < 3 / 4 -> cos (2 * PI * x) <> 0.
Proof. intros [A B]. pose proof PI_RGT_0. apply Rlt_not_eq, cos_lt_0; nra. Qed.
Lemma cos_whole (n : Z) : cos (2 * PI * IZR n) = 1.
Proof.
  replace (2 * PI * IZR n) with (2 * (IZR n * PI)) by ring. rewrite cos_2a_sin, sin_eq_0_1; [ring |].
  exists n. reflexivity.
Qed.
Lemma far32 : format32 far.
Proof. apply (is32 _ 8388609 (-3)); [unfold far; simpl; lra | lia | lia]. Qed.
Lemma far_is : 2 * PI * far = 2 * (IZR 1048576 * PI) + PI / 4.
Proof. unfold far. field. Qed.

(* 4. All of them, from the statement. What the proof knows of the functions is what the statement says: Opaque keeps
   the tactics from unfolding them, and check_examples.py (row f) compiles this file with nothing but the type of
   their last step, narrow. *)
Local Opaque g_sinturn32 g_costurn32.
Theorem ex_SINCOS32_NONZERO : EX_SINCOS32_NONZERO.
Proof.
  intros [S C]. pose proof PI_RGT_0 as P.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))).
  - unfold quarter. apply S; [apply (is32 _ 1 (-2)); [simpl; lra | lia | lia] | apply sin_not_0; lra].
  - unfold smallest. apply S; rewrite pow_down.
    + rewrite <- (Rmult_1_l (bpow radix2 _)). apply (dy32 1); lia.
    + apply sin_not_0. split; [apply bpow_gt_0 |]. replace (1 / 2) with (bpow radix2 (-1)) by (simpl; lra).
      apply bpow_lt. lia.
  - unfold below_half. apply S; [| apply sin_not_0; simpl; lra]. unfold Rdiv. rewrite pow_down.
    apply (dy32 16777215); lia.
  - apply (S _ far32). rewrite far_is, sin_plus, sin_two, cos_two, Rmult_0_l, Rplus_0_l, Rmult_1_l.
    apply Rgt_not_eq, sin_gt_0; lra.
  - apply C; [apply generic_format_0 | apply cos_not_0; lra].
  - unfold below_quarter. apply C; [| apply cos_not_0; simpl; lra]. unfold Rdiv. rewrite pow_down.
    apply (dy32 16777215); lia.
  - unfold above_quarter. apply C; [| apply cos_not_0_beyond; simpl; lra]. unfold Rdiv. rewrite pow_down.
    apply (dy32 8388609); lia.
  - apply (C _ far32). rewrite far_is, cos_plus, sin_two, cos_two, Rmult_0_l, Rminus_0_r, Rmult_1_l.
    apply Rgt_not_eq, cos_gt_0; lra.
  - unfold largest. apply C; rewrite pow_up; [apply (dy32 16777215); lia |].
    replace (16777215 * bpow radix2 (Z.of_nat 104)) with (IZR (16777215 * 2 ^ 104)).
    + rewrite cos_whole. exact R1_neq_R0.
    + rewrite mult_IZR. apply f_equal. apply (IZR_Zpower radix2 104). lia.
Qed.
Print Assumptions ex_SINCOS32_NONZERO.
