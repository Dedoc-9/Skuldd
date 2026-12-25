(* Ex_COS32.v: plain examples of what the statement COS32_ALL says (kernel/coq/cos32/COS32_Statement.v).

   Each fact of EX_COS32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_cos32 x is the computed cosine of the angle x in radians, for x between about -3.1415925 and
   3.1415925, half a turn each way. An exact value that is not a binary32 number lies between two of them. The
   statement says that the answer is one of these two, not which one.

   How to read the facts. A \/ B means "A or B". finite32 v says that v is a finite binary32 number. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.cos32 Require Import Graph COS32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition half_turn : R := 13176794 / 4194304.     (* 3.141592502593994140625, bits 40490FDA: just below pi *)
Definition quarter : R := 13176795 / 8388608.       (* 1.57079637050628662109375, bits 3FC90FDB: about pi/2 *)
Definition below1 : R := 16777215 / 16777216.       (* 0.999999940395355224609375, bits 3F7FFFFF: just below 1 *)
Definition cos1_down : R := 9064768 / 16777216.     (* 0.540302276611328125, bits 3F0A5140 *)
Definition cos1_up : R := 9064769 / 16777216.       (* 0.540302336215972900390625, bits 3F0A5141 *)
Definition cosq_down : R := -12303663 / 281474976710656.   (* -0.0000000437113918394..., bits B33BBD2F *)
Definition cosq_up : R := -12303662 / 281474976710656.     (* -0.0000000437113882867..., bits B33BBD2E *)

(* 2. The facts, part by part of the statement. *)
Definition EX_COS32 : Prop := COS32_ALL ->
  (* COS32: the computed cosine of 0 is 1. *)
  g_cos32 0 = 1 /\
  (* COS32: cos 1 = 0.54030230... The computed cosine of 1 is one of the two binary32 numbers around it. *)
  (g_cos32 1 = cos1_down \/ g_cos32 1 = cos1_up) /\
  (* COS32: the binary32 number nearest to a quarter turn lies 0.00000004... above it. The cosine there is not 0 but
     about -0.0000000437114, and the computed cosine is one of the two binary32 numbers around it. *)
  (g_cos32 quarter = cosq_down \/ g_cos32 quarter = cosq_up) /\
  (* COS32: at the highest input, half a turn, and at the lowest, half a turn backwards, the computed cosine is -1 or
     the number just above -1. *)
  (g_cos32 half_turn = -1 \/ g_cos32 half_turn = - below1) /\
  (g_cos32 (- half_turn) = -1 \/ g_cos32 (- half_turn) = - below1) /\
  (* COS32_FINITE: at both ends the answer is a finite binary32 number. *)
  finite32 (g_cos32 half_turn) /\ finite32 (g_cos32 (- half_turn)).

(* 3. What the derivation needs. *)
Lemma half_turn32 : format32 half_turn.
Proof.
  replace half_turn with (IZR 13176794 * bpow radix2 (-22)) by (unfold half_turn; simpl; lra). apply dy32; lia.
Qed.
Lemma quarter32 : format32 quarter.
Proof.
  replace quarter with (IZR 13176795 * bpow radix2 (-23)) by (unfold quarter; simpl; lra). apply dy32; lia.
Qed.
Lemma minus_below1_num : - below1 = IZR (-16777216 + 1) * bpow radix2 (-24).
Proof. unfold below1. simpl. lra. Qed.
Lemma minus_one_num : -1 = IZR (-16777216) * bpow radix2 (-24).
Proof. simpl. lra. Qed.
Lemma in_range (x : R) : - half_turn <= x <= half_turn -> Rabs x <= CMAX.
Proof. intro H. apply Rabs_le. exact H. Qed.
(* The cosines of 1, of quarter and of half_turn, by the alternating series of Coq's library. *)
Lemma facts : (INR (fact 0) = 1 /\ INR (fact 2) = 2 /\ INR (fact 4) = 24 /\ INR (fact 6) = 720 /\
    INR (fact 8) = 40320 /\ INR (fact 10) = 3628800 /\ INR (fact 12) = 479001600) /\
  INR (fact 14) = 87178291200 /\ INR (fact 16) = 20922789888000 /\ INR (fact 18) = 6402373705728000 /\
  INR (fact 20) = 2432902008176640000 /\ INR (fact 22) = 1124000727777607680000 /\
  INR (fact 24) = 620448401733239439360000.
Proof.
  pose proof (eq_refl : INR (fact 0) = IZR 1) as H0. pose proof (fS _ _ (fS _ _ H0)) as H2.
  pose proof (fS _ _ (fS _ _ H2)) as H4. pose proof (fS _ _ (fS _ _ H4)) as H6.
  pose proof (fS _ _ (fS _ _ H6)) as H8. pose proof (fS _ _ (fS _ _ H8)) as H10.
  pose proof (fS _ _ (fS _ _ H10)) as H12. pose proof (fS _ _ (fS _ _ H12)) as H14.
  pose proof (fS _ _ (fS _ _ H14)) as H16. pose proof (fS _ _ (fS _ _ H16)) as H18.
  pose proof (fS _ _ (fS _ _ H18)) as H20. pose proof (fS _ _ (fS _ _ H20)) as H22.
  pose proof (fS _ _ (fS _ _ H22)) as H24.
  exact (conj (conj H0 (conj H2 (conj H4 (conj H6 (conj H8 (conj H10 H12))))))
    (conj H14 (conj H16 (conj H18 (conj H20 (conj H22 H24)))))).
Qed.
Lemma cos1_is : cos1_down <= cos 1 <= cos1_up.
Proof.
  destruct (pre_cos_bound 1 2) as [L U]; [lra | lra |].
  cbv beta iota zeta delta [cos_approx sum_f_R0 cos_term Nat.mul Nat.add] in L, U.
  destruct facts as [[F0 [F2 [F4 [F6 [F8 [F10 F12]]]]]] _]. rewrite F0, F2, F4, F6, F8, F10 in L.
  rewrite F0, F2, F4, F6, F8, F10, F12 in U. unfold cos1_down, cos1_up. lra.
Qed.
Lemma cos_quarter_is : cosq_down <= cos quarter <= cosq_up.
Proof.
  destruct (pre_cos_bound quarter 5) as [L U]; [unfold quarter; lra | unfold quarter; lra |].
  cbv beta iota zeta delta [cos_approx sum_f_R0 cos_term Nat.mul Nat.add] in L, U.
  destruct facts as [[F0 [F2 [F4 [F6 [F8 [F10 F12]]]]]] [F14 [F16 [F18 [F20 [F22 F24]]]]]].
  rewrite F0, F2, F4, F6, F8, F10, F12, F14, F16, F18, F20, F22 in L.
  rewrite F0, F2, F4, F6, F8, F10, F12, F14, F16, F18, F20, F22, F24 in U.
  split; [apply Rle_trans with (2 := L) | apply Rle_trans with (1 := U)]; unfold cosq_down, cosq_up, quarter; lra.
Qed.
Lemma cos_half_is : -1 <= cos half_turn <= - below1.
Proof.
  replace half_turn with (2 * (13176794 / 8388608)) by (unfold half_turn; lra). rewrite cos_2a_cos.
  destruct (pre_cos_bound (13176794 / 8388608) 2) as [L U]; [lra | lra |].
  cbv beta iota zeta delta [cos_approx sum_f_R0 cos_term Nat.mul Nat.add] in L, U.
  destruct facts as [[F0 [F2 [F4 [F6 [F8 [F10 F12]]]]]] _]. rewrite F0, F2, F4, F6, F8, F10 in L.
  rewrite F0, F2, F4, F6, F8, F10, F12 in U. set (c := cos (13176794 / 8388608)) in *.
  assert (A : - (1 / 10000) <= c) by lra. assert (B : c <= 1 / 10000) by lra. unfold below1. nra.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_COS32 : EX_COS32.
Proof.
  intros [C F].
  assert (P : 3 <= half_turn) by (unfold half_turn; lra).
  assert (Q : 0 <= quarter <= 2) by (unfold quarter; lra).
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))).
  - apply own; [apply (int32 1); lia |]. rewrite <- cos_0 at 1. apply C; [apply generic_format_0 |].
    apply in_range. lra.
  - apply (one_of_two _ _ 9064768 (-24) (cos 1)); [unfold cos1_down; simpl; lra | unfold cos1_up; simpl; lra | lia |
      lia | exact cos1_is |]. apply C; [apply (int32 1); lia | apply in_range; lra].
  - apply (one_of_two_below _ _ (-12303663) (-48) (cos quarter)); [unfold cosq_down; simpl; lra |
      unfold cosq_up; simpl; lra | lia | lia | exact cos_quarter_is |].
    apply C; [exact quarter32 | apply in_range; lra].
  - apply (one_of_two_below _ _ (-16777216) (-24) (cos half_turn) _ minus_one_num minus_below1_num);
      [lia | lia | exact cos_half_is |]. apply C; [exact half_turn32 | apply in_range; lra].
  - apply (one_of_two_below _ _ (-16777216) (-24) (cos (- half_turn)) _ minus_one_num minus_below1_num);
      [lia | lia | rewrite cos_neg; exact cos_half_is |].
    apply C; [apply opp32; exact half_turn32 | apply in_range; lra].
  - apply F; [exact half_turn32 | apply in_range; lra].
  - apply F; [apply opp32; exact half_turn32 | apply in_range; lra].
Qed.
Print Assumptions ex_COS32.
