(* Ex_EXP32_RANGE.v: plain examples of what the statements EXP32_RANGE and EXP32_SHARP say
   (kernel/coq/exp32r/RANGE_Statement.v).

   Each fact of EX_EXP32_RANGE is about numbers that are written out, and no condition is left in it. Coq derives each
   one from the statements alone: not from their proofs, and not by running the function. If no input met a condition
   of a statement, or if a part of one said nothing, this file would not compile.

   What they are about. How far the exponential function g_exp32 can go. Its highest input is 88.72283172607421875. The
   first statement says that up to there neither e^x nor the computed answer is above the largest finite binary32
   number; the second says that at the next binary32 number e^x is above 2^128.

   How to read the facts. exp x is e^x, and g_exp32 x the computed answer. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.exp32 Require Import Graph EXP32_Statement.
From MKF.exp32r Require Import RANGE_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition xmax : R := 11629079 / 131072.     (* 88.72283172607421875, bits 42B17217: the highest input of exp32 *)
Definition xnext : R := 11629080 / 131072.    (* 88.72283935546875, bits 42B17218: the binary32 number after it *)
Definition largest : R := 340282346638528859811704183484516925440.   (* the largest one, bits 7F7FFFFF *)
Definition two128 : R := 340282366920938463463374607431768211456.    (* 2^128, too large for binary32 *)

(* 2. The facts, part by part of the statements. *)
Definition EX_EXP32_RANGE : Prop := EXP32_RANGE -> EXP32_SHARP ->
  (* EXP32_RANGE, first part: e^88.72283172607421875 is below the largest finite binary32 number. *)
  exp xmax < largest /\
  (* EXP32_RANGE, second part: at the highest input the computed answer lies between 0 and the largest finite binary32
     number, *)
  0 <= g_exp32 xmax <= largest /\
  (* and so it does at the lowest binary32 number. *)
  0 <= g_exp32 (- largest) <= largest /\
  (* EXP32_SHARP: one step above, e^88.72283935546875 is already above 2^128. *)
  two128 < exp xnext.

(* 3. What the derivation needs. *)
Lemma xmax32 : format32 xmax.
Proof.
  replace xmax with (IZR 11629079 * bpow radix2 (-17)) by (unfold xmax; simpl; lra). apply dy32; lia.
Qed.
Lemma largest32 : format32 largest.
Proof.
  replace largest with (IZR 16777215 * bpow radix2 104) by (unfold largest; simpl; lra). apply dy32; lia.
Qed.
Lemma largest_is : FMAX32 = largest.
Proof. unfold FMAX32, largest. simpl. lra. Qed.
Lemma two128_is : bpow radix2 128 = two128.
Proof. unfold two128. simpl. lra. Qed.

(* 4. All of them, from the statements. *)
Theorem ex_EXP32_RANGE : EX_EXP32_RANGE.
Proof.
  intros R S.
  assert (A : xmax <= XMAX) by (unfold xmax, XMAX; lra).
  assert (B : - largest <= XMAX) by (unfold largest, XMAX; lra).
  destruct (R xmax xmax32 A) as [E G].
  destruct (R (- largest) (opp32 _ largest32) B) as [_ H].
  rewrite largest_is in E, G, H. refine (conj E (conj G (conj H _))). rewrite <- two128_is. exact S.
Qed.
Print Assumptions ex_EXP32_RANGE.
