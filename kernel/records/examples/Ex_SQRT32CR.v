(* Ex_SQRT32CR.v: plain examples of what the statement SQRT32_CR says (kernel/coq/sqrt32cr/SQRT32CR_Statement.v).

   Each fact of EX_SQRT32CR is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_sqrt32 x is the computed square root of x, for every binary32 number x from 0 up. The statement
   says that the answer is the binary32 number nearest to the exact square root (a tie would go to the even one). *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.sqrt32cr Require Import SQRT32CR_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. The inputs 4, 2, 5 and 0
   have the bits 40800000, 40000000, 40A00000 and 00000000. *)
Definition smallest : R := / 2 ^ 149.                  (* 2^-149, about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition largest : R := 16777215 * 2 ^ 104.          (* about 3.4028235E+38, bits 7F7FFFFF: the largest one *)
Definition root2 : R := 11863283 / 8388608.            (* 1.41421353816986083984375, bits 3FB504F3 *)
Definition root5 : R := 9378749 / 4194304.             (* 2.2360680103302001953125, bits 400F1BBD *)
Definition root_smallest : R := 11863283 / 2 ^ 98.     (* about 3.7433921E-23, bits 1A3504F3 *)
Definition root_largest : R := 16777215 * 2 ^ 40.      (* 18446742974197923840, bits 5F7FFFFF *)

(* 2. The facts, part by part of the statement. *)
Definition EX_SQRT32CR : Prop := SQRT32_CR ->
  (* The computed square root of 4 is 2, and that of 0 is 0. *)
  g_sqrt32 4 = 2 /\
  g_sqrt32 0 = 0 /\
  (* sqrt 2 = 1.41421356237... lies between two binary32 numbers, 1.41421353816... and 1.41421365737... The answer is
     the nearer one, here the lower. *)
  g_sqrt32 2 = root2 /\
  (* sqrt 5 = 2.23606797749... lies between 2.23606777191... and 2.23606801033... Here the nearer one is the upper. *)
  g_sqrt32 5 = root5 /\
  (* The smallest binary32 number above 0: the answer is the binary32 number nearest to its square root. *)
  g_sqrt32 smallest = root_smallest /\
  (* The largest binary32 number: its square root lies just below the middle of two binary32 numbers, 2^64 - 2^40 and
     2^64, and the answer is the lower one. *)
  g_sqrt32 largest = root_largest.

(* 3. All of them, from the statement. What the proof knows of the function is what the statement says: Opaque keeps
   the tactics from unfolding it, and check_examples.py (row f) compiles this file with nothing but the type of its
   last step, narrow. *)
Local Opaque g_sqrt32.
Theorem ex_SQRT32CR : EX_SQRT32CR.
Proof.
  unfold EX_SQRT32CR, smallest, largest, root2, root5, root_smallest, root_largest. intro H.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ _))))).
  - rewrite H; [| apply (int32 4); lia | lra].
    replace 4 with (2 * 2) by ring. rewrite sqrt_square by lra.
    apply round_generic; [auto with typeclass_instances | apply (int32 2); lia].
  - rewrite H; [| apply generic_format_0 | apply Rle_refl]. rewrite sqrt_0.
    apply round_0. auto with typeclass_instances.
  - rewrite H; [| apply (int32 2); lia | lra].
    replace 2 with (IZR (2 ^ 47) * bpow radix2 (2 * -23)) by (simpl; lra).
    rewrite (nearest_root (2 ^ 47) 11863283 (-23)); [simpl; lra | lia | lia | lia | lia].
  - rewrite H; [| apply (int32 5); lia | lra].
    replace 5 with (IZR (5 * 2 ^ 44) * bpow radix2 (2 * -22)) by (simpl; lra).
    rewrite (nearest_root (5 * 2 ^ 44) 9378749 (-22)); [simpl; lra | lia | lia | lia | lia].
  - rewrite pow_down. rewrite H; [| | apply bpow_ge_0].
    + replace (bpow radix2 (- Z.of_nat 149)) with (IZR (1 * 2 ^ 47) * bpow radix2 (2 * -98)).
      * rewrite (nearest_root (1 * 2 ^ 47) 11863283 (-98)); [| lia | lia | lia | lia].
        unfold Rdiv. rewrite pow_down. reflexivity.
      * rewrite <- (shift 1 47 (-149)); [apply Rmult_1_l | lia | reflexivity].
    + replace (bpow radix2 (- Z.of_nat 149)) with (IZR 1 * bpow radix2 (-149)) by (apply Rmult_1_l). apply dy32; lia.
  - rewrite !pow_up. rewrite H; [| | apply Rmult_le_pos; [lra | apply bpow_ge_0]].
    + rewrite (shift 16777215 24 (Z.of_nat 104) (2 * 40)); [| lia | reflexivity].
      apply (nearest_root (16777215 * 2 ^ 24) 16777215 40); lia.
    + apply (dy32 16777215 104); lia.
Qed.
Print Assumptions ex_SQRT32CR.
