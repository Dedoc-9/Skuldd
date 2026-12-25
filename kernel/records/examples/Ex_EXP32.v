(* Ex_EXP32.v: plain examples of what the statement EXP32 says (kernel/coq/exp32/EXP32_Statement.v).

   Each fact of EX_EXP32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_exp32 x is the computed e^x, for every binary32 number x up to 88.72283172607421875. An exact
   value that is not a binary32 number lies between two of them; the answer is one of these two, and the statement does
   not say which.

   How to read the facts. exp x is e^x. bpow radix2 n is 2^n. A \/ B means "A or B". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.exp32 Require Import Graph EXP32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition e_down : R := 11401300 / 4194304.     (* 2.71828174591064453125, bits 402DF854 *)
Definition e_up : R := 11401301 / 4194304.       (* 2.7182819843292236328125, bits 402DF855 *)
Definition smallest : R := bpow radix2 (-149).   (* about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition highest : R := 11629079 / 131072.     (* 88.72283172607421875, bits 42B17217: the highest input *)
Definition lowest : R := -340282346638528859811704183484516925440.      (* the lowest binary32 number, bits FF7FFFFF *)

(* 2. The facts, part by part of the statement. *)
Definition EX_EXP32 : Prop := EXP32 ->
  (* The computed e^0 is 1. *)
  g_exp32 0 = 1 /\
  (* e = 2.71828182... The computed e^1 is one of the two binary32 numbers around it. *)
  (g_exp32 1 = e_down \/ g_exp32 1 = e_up) /\
  (* There is no lowest input. e^(-1000) lies between 0 and the smallest binary32 number above 0; the computed value
     is one of these two. The same holds at the lowest binary32 number. *)
  (g_exp32 (-1000) = 0 \/ g_exp32 (-1000) = smallest) /\
  (g_exp32 lowest = 0 \/ g_exp32 lowest = smallest) /\
  (* At the highest input, 88.72283172607421875, the computed value lies between 2^127 and 2^128, as
     e^88.72283172607421875 does. *)
  bpow radix2 127 <= g_exp32 highest <= bpow radix2 128.

(* 3. What the derivation needs. *)
Lemma smallest32 : format32 smallest.
Proof. apply (is32 _ 1 (-149)); [unfold smallest; ring | lia | lia]. Qed.
Lemma highest32 : format32 highest.
Proof. apply (is32 _ 11629079 (-17)); [unfold highest; simpl; lra | lia | lia]. Qed.
Lemma lowest32 : format32 lowest.
Proof. apply (is32 _ (-16777215) 104); [unfold lowest; simpl; lra | lia | lia]. Qed.
Lemma exp_low (x : R) : x <= -1000 -> 0 <= exp x <= smallest.
Proof.
  intro X. split; [left; apply exp_pos |].
  apply Rle_trans with (exp (-1000)); [apply exp_le; exact X | apply e_m1000_is].
Qed.
(* 2^k is e^(k * ln 2), and ln 2 = 0.69314718055... *)
Lemma two_pow (k : Z) : (0 <= k)%Z -> bpow radix2 k = exp (IZR k * ln 2).
Proof. intro K. rewrite <- (ln_two_pow k K), exp_ln; [reflexivity | apply bpow_gt_0]. Qed.
Lemma exp_highest : bpow radix2 127 <= exp highest <= bpow radix2 128.
Proof.
  pose proof ln2_low. pose proof ln2_high. rewrite !two_pow by lia. unfold highest. split; apply exp_le; lra.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_EXP32 : EX_EXP32.
Proof.
  intro H.
  assert (Z0 : forall x : R, format32 x -> x <= -1000 -> g_exp32 x = 0 \/ g_exp32 x = smallest).
  { intros x F X. assert (V : faithful32 (exp x) (g_exp32 x)) by (apply H; [exact F | unfold XMAX; lra]).
    apply (zero_or_smallest _ (of_format _ _ V)).
    exact (between _ _ _ _ (generic_format_0 _ _) smallest32 (exp_low x X) V). }
  refine (conj _ (conj _ (conj _ (conj _ _)))).
  - apply own; [apply (int32 1); lia |]. rewrite <- exp_0 at 1. apply H; [apply generic_format_0 | unfold XMAX; lra].
  - apply (one_of_two _ _ 11401300 (-22) (exp 1));
      [unfold e_down; simpl; lra | unfold e_up; simpl; lra | lia | lia | exact e_is |].
    apply H; [apply (int32 1); lia | unfold XMAX; lra].
  - apply Z0; [apply (int32 (-1000)); lia | lra].
  - apply Z0; [exact lowest32 | unfold lowest; lra].
  - apply (between _ _ (exp highest)); [| | exact exp_highest | apply H; [exact highest32 | apply Rle_refl]].
    + apply (is32 _ 1 127); [ring | lia | lia].
    + apply (is32 _ 1 128); [ring | lia | lia].
Qed.
Print Assumptions ex_EXP32.
