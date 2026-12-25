(* Ex_SIN32.v: plain examples of what the statement SIN32_ALL says (kernel/coq/sin32/SIN32_Statement.v).

   Each fact of EX_SIN32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_sin32 x is the computed sine of the angle x in radians, for x between about -1.5707964 and
   1.5707964, a quarter turn each way. An exact value that is not a binary32 number lies between two of them. The
   statement says that the answer is one of these two, not which one.

   How to read the facts. A \/ B means "A or B". finite32 v says that v is a finite binary32 number. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.sin32 Require Import Graph SIN32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition quarter : R := 13176795 / 8388608.       (* 1.57079637050628662109375, bits 3FC90FDB: about pi/2 *)
Definition tiny : R := bpow radix2 (-149).          (* about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition below1 : R := 16777215 / 16777216.       (* 0.999999940395355224609375, bits 3F7FFFFF: just below 1 *)
Definition sin1_down : R := 14117540 / 16777216.    (* 0.8414709568023681640625, bits 3F576AA4 *)
Definition sin1_up : R := 14117541 / 16777216.      (* 0.841471016407012939453125, bits 3F576AA5 *)

(* 2. The facts, part by part of the statement. *)
Definition EX_SIN32 : Prop := SIN32_ALL ->
  (* SIN32: the computed sine of 0 is 0. *)
  g_sin32 0 = 0 /\
  (* SIN32: sin 1 = 0.84147098... The computed sine of 1 is one of the two binary32 numbers around it. *)
  (g_sin32 1 = sin1_down \/ g_sin32 1 = sin1_up) /\
  (* SIN32: at the highest input, the binary32 number nearest to a quarter turn, the computed sine is 1 or the number
     just below 1; at the lowest input, its opposite, the same with a minus sign. *)
  (g_sin32 quarter = below1 \/ g_sin32 quarter = 1) /\
  (g_sin32 (- quarter) = -1 \/ g_sin32 (- quarter) = - below1) /\
  (* SIN32: the sine of the smallest number above 0 lies just below that number; the computed sine is 0 or that
     number. *)
  (g_sin32 tiny = 0 \/ g_sin32 tiny = tiny) /\
  (* SIN32_FINITE: at both ends the answer is a finite binary32 number. *)
  finite32 (g_sin32 quarter) /\ finite32 (g_sin32 (- quarter)).

(* 3. What the derivation needs. *)
Lemma quarter32 : format32 quarter.
Proof.
  replace quarter with (IZR 13176795 * bpow radix2 (-23)) by (unfold quarter; simpl; lra). apply dy32; lia.
Qed.
Lemma below1_num : below1 = IZR 16777215 * bpow radix2 (-24).
Proof. unfold below1. simpl. lra. Qed.
Lemma one_num : 1 = IZR (16777215 + 1) * bpow radix2 (-24).
Proof. simpl. lra. Qed.
Lemma tiny32 : format32 tiny.
Proof. replace tiny with (IZR 1 * bpow radix2 (-149)) by (unfold tiny; ring). apply dy32; lia. Qed.
Lemma tiny_small : 0 < tiny <= 1.
Proof. split; [apply bpow_gt_0 | apply (bpow_le radix2 (-149) 0); lia]. Qed.
Lemma in_range (x : R) : - quarter <= x <= quarter -> Rabs x <= SMAX.
Proof. intro H. apply Rabs_le. exact H. Qed.
(* The sines of 1 and of quarter, by the alternating series of Coq's library. *)
Lemma facts : INR (fact 1) = 1 /\ INR (fact 3) = 6 /\ INR (fact 5) = 120 /\ INR (fact 7) = 5040 /\
  INR (fact 9) = 362880 /\ INR (fact 11) = 39916800 /\ INR (fact 13) = 6227020800 /\ INR (fact 15) = 1307674368000.
Proof.
  pose proof (eq_refl : INR (fact 1) = IZR 1) as H1. pose proof (fS _ _ (fS _ _ H1)) as H3.
  pose proof (fS _ _ (fS _ _ H3)) as H5. pose proof (fS _ _ (fS _ _ H5)) as H7.
  pose proof (fS _ _ (fS _ _ H7)) as H9. pose proof (fS _ _ (fS _ _ H9)) as H11.
  pose proof (fS _ _ (fS _ _ H11)) as H13. pose proof (fS _ _ (fS _ _ H13)) as H15.
  exact (conj H1 (conj H3 (conj H5 (conj H7 (conj H9 (conj H11 (conj H13 H15))))))).
Qed.
Lemma sin1_is : sin1_down <= sin 1 <= sin1_up.
Proof.
  destruct (pre_sin_bound 1 2) as [L U]; [lra | lra |].
  cbv beta iota zeta delta [sin_approx sum_f_R0 sin_term Nat.mul Nat.add] in L, U.
  destruct facts as [F1 [F3 [F5 [F7 [F9 [F11 [F13 F15]]]]]]]. rewrite F1, F3, F5, F7, F9, F11 in L.
  rewrite F1, F3, F5, F7, F9, F11, F13 in U. unfold sin1_down, sin1_up. lra.
Qed.
Lemma sin_quarter_is : below1 <= sin quarter <= 1.
Proof.
  split; [| apply SIN_bound].
  destruct (pre_sin_bound quarter 3) as [L _]; [unfold quarter; lra | unfold quarter; lra |].
  cbv beta iota zeta delta [sin_approx sum_f_R0 sin_term Nat.mul Nat.add] in L.
  destruct facts as [F1 [F3 [F5 [F7 [F9 [F11 [F13 F15]]]]]]]. rewrite F1, F3, F5, F7, F9, F11, F13, F15 in L.
  apply Rle_trans with (2 := L). unfold below1, quarter. lra.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_SIN32 : EX_SIN32.
Proof.
  intros [S F].
  assert (Q : 1 <= quarter) by (unfold quarter; lra).
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))).
  - apply own; [apply generic_format_0 |]. rewrite <- sin_0 at 1. apply S; [apply generic_format_0 |].
    apply in_range. lra.
  - apply (one_of_two _ _ 14117540 (-24) (sin 1)); [unfold sin1_down; simpl; lra | unfold sin1_up; simpl; lra | lia |
      lia | exact sin1_is |]. apply S; [apply (int32 1); lia | apply in_range; lra].
  - apply (one_of_two _ _ 16777215 (-24) (sin quarter) _ below1_num one_num); [lia | lia | exact sin_quarter_is |].
    apply S; [exact quarter32 | apply in_range; lra].
  - apply (one_of_two_below _ _ (-16777216) (-24) (sin (- quarter))); [simpl; lra | rewrite below1_num; simpl; lra |
      lia | lia | rewrite sin_neg; destruct sin_quarter_is; lra |].
    apply S; [apply opp32; exact quarter32 | apply in_range; lra].
  - destruct tiny_small as [T0 T1].
    assert (V : faithful32 (sin tiny) (g_sin32 tiny)) by (apply S; [exact tiny32 | apply in_range; lra]).
    apply (zero_or_smallest _ (of_format _ _ V)).
    apply (between _ _ (sin tiny)); [apply generic_format_0 | exact tiny32 | | exact V].
    split; [apply sin_ge_0; pose proof PI2_3_2; lra | left; apply sin_lt_x; exact T0].
  - apply F; [exact quarter32 | apply in_range; lra].
  - apply F; [apply opp32; exact quarter32 | apply in_range; lra].
Qed.
Print Assumptions ex_SIN32.
