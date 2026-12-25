(* Ex_EXP32_ADJ.v: plain examples of what the statement EXP32_ADJ says (kernel/coq/exp32a/EXP32_ADJ_Statement.v).

   Each fact of EX_EXP32_ADJ is about numbers that are written out, and no condition is left in it. Coq derives each
   one from the statement alone: not from its proof. If no input met a condition of the statement, or if a part of it
   said nothing, this file would not compile.

   What it is about. Why the exponential function stops at 88.72283172607421875: the next binary32 number is
   88.72283935546875, and there e^x no longer fits into binary32. The five parts of the statement stand in one formula;
   the comments number them. The facts below use no bound of e^x from elsewhere, only that e^x is above 0 and grows
   with x.

   How to read the facts. exp x is e^x. RD32 v is the largest binary32 number not above v and RU32 v the smallest one
   not below v (both without the upper limit of binary32), and finite32 v says that v is a finite binary32 number. ~
   means "not". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.exp32 Require Import EXP32_Statement.
From MKF.exp32a Require Import EXP32_ADJ_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition xmax : R := 11629079 / 131072.     (* 88.72283172607421875, bits 42B17217: the highest input of exp32 *)
Definition xnext : R := 11629080 / 131072.    (* 88.72283935546875, bits 42B17218 *)
Definition halfway : R := 23258159 / 262144.  (* 88.722835540771484375, the middle; no binary32 number *)
Definition largest : R := 340282346638528859811704183484516925440.   (* the largest one, bits 7F7FFFFF *)

(* 2. The facts, part by part of the statement. *)
Definition EX_EXP32_ADJ : Prop := EXP32_ADJ ->
  (* parts 1, 2 and 3: the two numbers are binary32 numbers, and the first is below the second. *)
  format32 xmax /\ format32 xnext /\ xmax < xnext /\
  (* part 4: they are neighbours, so the number halfway between them is not a binary32 number. *)
  ~ format32 halfway /\
  (* part 5: neither binary32 neighbour of e^88.72283935546875 is a finite binary32 number, *)
  ~ finite32 (RD32 (exp xnext)) /\ ~ finite32 (RU32 (exp xnext)) /\
  (* so e^88.72283935546875 is above the largest finite binary32 number, *)
  largest < exp xnext /\
  (* and so is e^89, whose two neighbours are not finite binary32 numbers either. *)
  largest < exp 89 /\ ~ finite32 (RD32 (exp 89)) /\ ~ finite32 (RU32 (exp 89)).

(* 3. What the derivation needs. *)
Lemma largest_is : FMAX32 = largest.
Proof. unfold FMAX32, largest. simpl. lra. Qed.
Lemma down_below (f : R) : RD32 f <= f.
Proof. destruct (@round_DN_pt radix2 fexp32 valid32 f) as [_ [H _]]. exact H. Qed.
Lemma up_above (f : R) : f <= RU32 f.
Proof. destruct (@round_UP_pt radix2 fexp32 valid32 f) as [_ [H _]]. exact H. Qed.

(* 4. All of them, from the statement. *)
Theorem ex_EXP32_ADJ : EX_EXP32_ADJ.
Proof.
  intros [A [B [C [D E]]]].
  assert (V : ~ finite32 (RD32 (exp xnext))) by (apply E; left; reflexivity).
  assert (W : ~ finite32 (RU32 (exp xnext))) by (apply E; right; reflexivity).
  (* the lower neighbour is a binary32 number of at least 0, so if it is not finite it is above the largest one *)
  assert (O : 0 <= RD32 (exp xnext)).
  { apply round_ge_generic; auto using valid32 with typeclass_instances; [apply generic_format_0 |].
    left. apply exp_pos. }
  assert (P : largest < RD32 (exp xnext)).
  { apply Rnot_le_lt. intro H. apply V. split; [| rewrite Rabs_pos_eq, largest_is; assumption].
    apply generic_format_round; auto using valid32 with typeclass_instances. }
  assert (Q : largest < exp xnext) by (apply Rlt_le_trans with (1 := P); apply down_below).
  assert (M : exp xnext <= exp 89) by (apply exp_le; unfold xnext; lra).
  assert (N : RD32 (exp xnext) <= RD32 (exp 89)) by (apply round_le; auto using valid32 with typeclass_instances).
  refine (conj A (conj B (conj C (conj _ (conj V (conj W (conj Q (conj _ (conj _ _))))))))).
  - intro H. assert (K : XNEXT <= halfway) by (apply D; [exact H | unfold XMAX, halfway; lra]).
    revert K. unfold XNEXT, halfway. lra.
  - lra.
  - intros [_ H]. rewrite largest_is, Rabs_pos_eq in H; lra.
  - intros [_ H]. pose proof (up_above (exp 89)). rewrite largest_is, Rabs_pos_eq in H; pose proof (exp_pos 89); lra.
Qed.
Print Assumptions ex_EXP32_ADJ.
