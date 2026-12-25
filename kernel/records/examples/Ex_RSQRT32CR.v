(* Ex_RSQRT32CR.v: plain examples of what the statement RSQRT32_CR says (kernel/coq/rsqrt32cr/RSQRT32CR_Statement.v).

   Each fact of EX_RSQRT32CR is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_rsqrt32 x is the computed 1 / sqrt x, for every binary32 number x above 0. The statement says
   that the answer is the binary32 number nearest to the exact 1 / sqrt x (a tie would go to the even one). *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. The inputs 1, 2, 3, 4 and
   6 have the bits 3F800000, 40000000, 40400000, 40800000 and 40C00000. *)
Definition smallest : R := / 2 ^ 149.                  (* 2^-149, about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition largest : R := 16777215 * 2 ^ 104.          (* about 3.4028235E+38, bits 7F7FFFFF: the largest one *)
Definition inv_root2 : R := 11863283 / 16777216.       (* 0.707106769084930419921875, bits 3F3504F3 *)
Definition inv_root3 : R := 9686330 / 16777216.        (* 0.57735025882720947265625, bits 3F13CD3A *)
Definition inv_root6 : R := 13698540 / 33554432.       (* 0.40824830532073974609375, bits 3ED105EC *)
Definition inv_root_smallest : R := 11863283 * 2 ^ 51. (* 26713738449095369949184, bits 64B504F3 *)
Definition inv_root_largest : R := / 2 ^ 64.           (* 2^-64, about 5.4210109E-20, bits 1F800000 *)

(* 2. The facts, part by part of the statement. *)
Definition EX_RSQRT32CR : Prop := RSQRT32_CR ->
  (* The computed 1 / sqrt 4 is 1/2. *)
  g_rsqrt32 4 = 1 / 2 /\
  (* 1 / sqrt 2 = 0.70710678118... lies between two binary32 numbers, 0.70710676908... and 0.70710682868... The answer
     is the nearer one, here the lower. *)
  g_rsqrt32 2 = inv_root2 /\
  (* 1 / sqrt 6 = 0.40824829046386... lies a hair above the middle of 0.40824827551... and 0.40824830532... The answer
     is the upper one. *)
  g_rsqrt32 6 = inv_root6 /\
  (* The smallest binary32 number above 0, and the largest one. *)
  g_rsqrt32 smallest = inv_root_smallest /\
  g_rsqrt32 largest = inv_root_largest.

(* The statement file holds two more statements. RSQRT32_BASE says the same for the numbers from 1 up to 4 only.
   RSQRT32_SPLIT says that RSQRT32_CR follows from it. So with both of them the answer is known far outside that range
   too, here at the smallest number above 0. *)
Definition EX_RSQRT32CR_BASE : Prop := RSQRT32_BASE -> g_rsqrt32 1 = 1 /\ g_rsqrt32 3 = inv_root3.
Definition EX_RSQRT32CR_SPLIT : Prop := RSQRT32_SPLIT -> RSQRT32_BASE -> g_rsqrt32 smallest = inv_root_smallest.

(* 3. What the derivation needs: the nearest binary32 number to each of these values. *)
Lemma below_128 (x : R) : x <= 16777216 -> x < bpow radix2 128.
Proof. intro X. apply Rle_lt_trans with (1 := X). simpl. lra. Qed.
Lemma smallest_in : format32 smallest /\ 0 < smallest < bpow radix2 128.
Proof.
  unfold smallest. rewrite pow_down. change (- Z.of_nat 149)%Z with (-149)%Z.
  split; [apply (is32 _ 1 (-149)); [ring | lia | lia] | split; [apply bpow_gt_0 | apply bpow_lt; lia]].
Qed.
Lemma largest_in : format32 largest /\ 0 < largest < bpow radix2 128.
Proof.
  unfold largest. split; [apply (is32 _ 16777215 104); [simpl; lra | lia | lia] | simpl; lra].
Qed.
Lemma nearest_root2 : RN32 (/ sqrt 2) = inv_root2.
Proof.
  assert (Q : 11863282.5 < / sqrt 2 * 16777216 < 11863283.5) by (apply root_between; lra).
  rewrite (near 11863283 (-24)); [unfold inv_root2; simpl; lra | lia | lia | |];
    change (bpow radix2 (- (-24))) with 16777216; [apply Rabs_def1 |]; lra.
Qed.
Lemma nearest_root3 : RN32 (/ sqrt 3) = inv_root3.
Proof.
  assert (Q : 9686329.5 < / sqrt 3 * 16777216 < 9686330.5) by (apply root_between; lra).
  rewrite (near 9686330 (-24)); [unfold inv_root3; simpl; lra | lia | lia | |];
    change (bpow radix2 (- (-24))) with 16777216; [apply Rabs_def1 |]; lra.
Qed.
Lemma nearest_root6 : RN32 (/ sqrt 6) = inv_root6.
Proof.
  assert (Q : 13698539.5 < / sqrt 6 * 33554432 < 13698540.5) by (apply root_between; lra).
  rewrite (near 13698540 (-25)); [unfold inv_root6; simpl; lra | lia | lia | |];
    change (bpow radix2 (- (-25))) with 33554432; [apply Rabs_def1 |]; lra.
Qed.
Lemma nearest_smallest : RN32 (/ sqrt smallest) = inv_root_smallest.
Proof.
  assert (S : / sqrt smallest * bpow radix2 (- (51)) = / sqrt 2 * 16777216).
  { unfold smallest. rewrite pow_down. change (- Z.of_nat 149)%Z with (-149)%Z.
    replace (bpow radix2 (-149)) with (2 * (bpow radix2 (-75) * bpow radix2 (-75))).
    - pose proof (bpow_gt_0 radix2 (-75)) as P. rewrite sqrt_mult, sqrt_square by nra.
      rewrite Rinv_mult, <- bpow_opp, Rmult_assoc, <- bpow_plus. reflexivity.
    - rewrite <- bpow_plus. change 2 with (bpow radix2 1) at 1. rewrite <- bpow_plus. reflexivity. }
  assert (Q : 11863282.5 < / sqrt 2 * 16777216 < 11863283.5) by (apply root_between; lra).
  rewrite (near 11863283 51); [unfold inv_root_smallest; rewrite pow_up; reflexivity | lia | lia | |]; rewrite S;
    [apply Rabs_def1 |]; lra.
Qed.
Lemma nearest_largest : RN32 (/ sqrt largest) = inv_root_largest.
Proof.
  assert (S : / sqrt largest * bpow radix2 (- (-87)) = / sqrt 16777215 * 34359738368).
  { unfold largest. rewrite pow_up. change (Z.of_nat 104) with (52 + 52)%Z. rewrite bpow_plus.
    pose proof (bpow_gt_0 radix2 52) as P. rewrite sqrt_mult, sqrt_square by nra.
    rewrite Rinv_mult, <- bpow_opp, Rmult_assoc, <- bpow_plus. reflexivity. }
  assert (Q : 8388608 < / sqrt 16777215 * 34359738368 < 8388608.5) by (apply root_between; lra).
  rewrite (near 8388608 (-87)); [| lia | lia | |]; [| rewrite S; apply Rabs_def1; lra | rewrite S; lra].
  unfold inv_root_largest. rewrite pow_down. change (IZR 8388608) with (bpow radix2 23). rewrite <- bpow_plus.
  reflexivity.
Qed.

(* 4. All of them, from the statement. What the proof knows of the function is what the statement says: Opaque keeps
   the tactics from unfolding it, and with nonsense in the place of the function this file still compiles. *)
Local Opaque g_rsqrt32.
Theorem ex_RSQRT32CR : EX_RSQRT32CR.
Proof.
  intro H. destruct smallest_in as [S0 S1]. destruct largest_in as [L0 L1].
  refine (conj _ (conj _ (conj _ (conj _ _)))).
  - rewrite H; [| apply (int32 4); lia | split; [lra | apply below_128; lra]]. rewrite sqrt4.
    replace (1 / 2) with (/ 2) by lra. apply round_generic; [auto with typeclass_instances | exact half32].
  - rewrite H; [exact nearest_root2 | apply (int32 2); lia | split; [lra | apply below_128; lra]].
  - rewrite H; [exact nearest_root6 | apply (int32 6); lia | split; [lra | apply below_128; lra]].
  - rewrite H; [exact nearest_smallest | exact S0 | exact S1].
  - rewrite H; [exact nearest_largest | exact L0 | exact L1].
Qed.
Theorem ex_RSQRT32CR_BASE : EX_RSQRT32CR_BASE.
Proof.
  intro H. split.
  - rewrite H; [| apply (int32 1); lia | lra]. rewrite sqrt_1, Rinv_1.
    apply round_generic; [auto with typeclass_instances | apply (int32 1); lia].
  - rewrite H; [exact nearest_root3 | apply (int32 3); lia | lra].
Qed.
Theorem ex_RSQRT32CR_SPLIT : EX_RSQRT32CR_SPLIT.
Proof.
  intros P B. destruct smallest_in as [S0 S1]. rewrite (P B); [exact nearest_smallest | exact S0 | exact S1].
Qed.
Print Assumptions ex_RSQRT32CR.
Print Assumptions ex_RSQRT32CR_BASE.
Print Assumptions ex_RSQRT32CR_SPLIT.
