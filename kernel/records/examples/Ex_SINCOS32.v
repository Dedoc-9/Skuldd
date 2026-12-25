(* Ex_SINCOS32.v: plain examples of what the statement SINCOS32_ALL says (kernel/coq/sincos32/SINCOS32_Statement.v).

   Each fact of EX_SINCOS32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the functions. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_sinturn32 x and g_costurn32 x are the computed sine and cosine of the angle x in turns: 1 is a
   full turn, 1/4 a quarter turn. x may be any finite binary32 number. An exact value that is not a binary32 number
   lies between two of them. The statement says that the answer is one of these two, not which one.

   How to read the facts. A \/ B means "A or B", and Rabs v is the size of v without its sign. finite32 v says that v
   is a finite binary32 number. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.sincos32 Require Import Graph SINCOS32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. In the facts below also
   stand 1/8, 1/4, 3/8, 1/2, 3/4 and 8388608, whose bits are 3E000000, 3E800000, 3EC00000, 3F000000, 3F400000 and
   4B000000. *)
Definition tiny : R := bpow radix2 (-149).          (* about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition largest : R := 340282346638528859811704183484516925440.   (* the largest one, bits 7F7FFFFF *)
Definition almost_quarter : R := 16777215 / 67108864.   (* 0.24999998509883880615234375, bits 3E7FFFFF *)
Definition root_down : R := 11863283 / 16777216.    (* 0.707106769084930419921875, bits 3F3504F3 *)
Definition root_up : R := 11863284 / 16777216.      (* 0.7071068286895751953125, bits 3F3504F4 *)
Definition far : R := 8388609 / 8.                  (* 1048576.125, bits 49800001 *)
Definition quarter_far : R := 16777213 / 4.         (* 4194303.25, bits 4A7FFFFD *)
Definition three_quarters_far : R := 16777215 / 4.  (* 4194303.75, bits 4A7FFFFF *)
Definition half_far : R := 16777215 / 2.            (* 8388607.5, bits 4AFFFFFF *)

(* 2. The facts, part by part of the statement. *)
Definition EX_SINCOS32 : Prop := SINCOS32_ALL ->
  (* SINTURN32: the sine of an eighth of a turn is the square root of 1/2, 0.70710678... The computed sine is one of
     the two binary32 numbers around it. *)
  (g_sinturn32 (1 / 8) = root_down \/ g_sinturn32 (1 / 8) = root_up) /\
  (* SINTURN32: the sine of the smallest angle, 2^-149 of a turn, is 6.28... times 2^-149. The computed sine is 6 or 7
     times 2^-149; so it is not 0. *)
  (g_sinturn32 tiny = 6 * tiny \/ g_sinturn32 tiny = 7 * tiny) /\
  (* COSTURN32: the cosine of an eighth of a turn is the same root, and that of three eighths its opposite. *)
  (g_costurn32 (1 / 8) = root_down \/ g_costurn32 (1 / 8) = root_up) /\
  (g_costurn32 (3 / 8) = - root_up \/ g_costurn32 (3 / 8) = - root_down) /\
  (* SINTURN32 and COSTURN32: after 1048576 full turns and an eighth, the computed sine and cosine are again next to
     that root. *)
  (g_sinturn32 far = root_down \/ g_sinturn32 far = root_up) /\
  (g_costurn32 far = root_down \/ g_costurn32 far = root_up) /\
  (* SINTURN32_EXACT, first line: the computed sine is 0 at 0, at half a turn, at 8388608 turns and at 8388607.5
     turns; *)
  (g_sinturn32 0 = 0 /\ g_sinturn32 (1 / 2) = 0 /\ g_sinturn32 8388608 = 0 /\ g_sinturn32 half_far = 0) /\
  (* second line: it is 1 at a quarter turn, at three quarters backwards, and at 4194303.25 turns; *)
  (g_sinturn32 (1 / 4) = 1 /\ g_sinturn32 (- (3 / 4)) = 1 /\ g_sinturn32 quarter_far = 1) /\
  (* third line: it is -1 at three quarters, at a quarter backwards, and at 4194303.75 turns. *)
  (g_sinturn32 (3 / 4) = -1 /\ g_sinturn32 (- (1 / 4)) = -1 /\ g_sinturn32 three_quarters_far = -1) /\
  (* COSTURN32_EXACT, first line: the computed cosine is 1 at 0, at a full turn and at 8388608 turns; *)
  (g_costurn32 0 = 1 /\ g_costurn32 1 = 1 /\ g_costurn32 8388608 = 1) /\
  (* second line: it is -1 at half a turn and at 8388607.5 turns; *)
  (g_costurn32 (1 / 2) = -1 /\ g_costurn32 half_far = -1) /\
  (* third line: it is 0 at a quarter turn, at three quarters, and at 4194303.25 and 4194303.75 turns. *)
  (g_costurn32 (1 / 4) = 0 /\ g_costurn32 (3 / 4) = 0 /\ g_costurn32 quarter_far = 0 /\
   g_costurn32 three_quarters_far = 0) /\
  (* SINCOS32_UNIT: just below a quarter turn the computed sine is at most 1 in size, and at the smallest angle the
     computed cosine is. *)
  (Rabs (g_sinturn32 almost_quarter) <= 1 /\ Rabs (g_costurn32 tiny) <= 1) /\
  (* SINCOS32_FINITE: at the largest binary32 number of turns both answers are finite binary32 numbers. *)
  (finite32 (g_sinturn32 largest) /\ finite32 (g_costurn32 largest)).

(* 3. What the derivation needs. First: the inputs are binary32 numbers. *)
Lemma eighths32 (n : Z) : (Z.abs n < 2 ^ 24)%Z -> format32 (IZR n / 8).
Proof. intro N. replace (IZR n / 8) with (IZR n * bpow radix2 (-3)) by (simpl; lra). apply dy32; [exact N | lia]. Qed.
Lemma tiny_times (n : Z) : (Z.abs n < 2 ^ 24)%Z -> format32 (IZR n * tiny).
Proof. intro N. apply dy32; [exact N | lia]. Qed.
Lemma tiny32 : format32 tiny.
Proof. replace tiny with (1 * tiny) by ring. apply (tiny_times 1). lia. Qed.
Lemma largest32 : format32 largest.
Proof.
  replace largest with (IZR 16777215 * bpow radix2 104) by (unfold largest; simpl; lra). apply dy32; lia.
Qed.
Lemma almost32 : format32 almost_quarter.
Proof.
  replace almost_quarter with (IZR 16777215 * bpow radix2 (-26)) by (unfold almost_quarter; simpl; lra).
  apply dy32; lia.
Qed.
Lemma far32 : format32 far.
Proof. apply (is32 _ 8388609 (-3)); [unfold far; simpl; lra | lia | lia]. Qed.
Lemma quarter_far32 : format32 quarter_far.
Proof. apply (is32 _ 16777213 (-2)); [unfold quarter_far; simpl; lra | lia | lia]. Qed.
Lemma three_quarters_far32 : format32 three_quarters_far.
Proof. apply (is32 _ 16777215 (-2)); [unfold three_quarters_far; simpl; lra | lia | lia]. Qed.
Lemma half_far32 : format32 half_far.
Proof. apply (is32 _ 16777215 (-1)); [unfold half_far; simpl; lra | lia | lia]. Qed.
Lemma root_down_num : root_down = IZR 11863283 * bpow radix2 (-24).
Proof. unfold root_down. simpl. lra. Qed.
Lemma root_up_num : root_up = IZR (11863283 + 1) * bpow radix2 (-24).
Proof. unfold root_up. simpl. lra. Qed.

(* The sine and the cosine of an eighth of a turn: 1 over the square root of 2. Whole turns change nothing. *)
Lemma root_is : root_down <= 1 / sqrt 2 <= root_up.
Proof.
  assert (H : sqrt 2 * sqrt 2 = 2) by (apply sqrt_sqrt; lra). assert (P : 0 < sqrt 2) by (apply sqrt_lt_R0; lra).
  assert (E : 1 / sqrt 2 = sqrt 2 / 2).
  { apply Rmult_eq_reg_r with (sqrt 2); [| lra]. replace (sqrt 2 / 2 * sqrt 2) with (sqrt 2 * sqrt 2 / 2) by lra.
    rewrite H. field. lra. }
  rewrite E. clear E. revert H P. generalize (sqrt 2). intros s H P. unfold root_down, root_up.
  split; apply Rnot_lt_le; intro C; nra.
Qed.
Lemma sin_eighth : sin (2 * PI * (1 / 8)) = 1 / sqrt 2.
Proof. replace (2 * PI * (1 / 8)) with (PI / 4) by field. exact sin_PI4. Qed.
Lemma cos_eighth : cos (2 * PI * (1 / 8)) = 1 / sqrt 2.
Proof. replace (2 * PI * (1 / 8)) with (PI / 4) by field. exact cos_PI4. Qed.
Lemma cos_three : cos (2 * PI * (3 / 8)) = - (1 / sqrt 2).
Proof.
  replace (2 * PI * (3 / 8)) with (- (PI / 4) + PI) by field. rewrite neg_cos, cos_neg, cos_PI4. reflexivity.
Qed.
Lemma far_is : 2 * PI * far = 2 * (IZR 1048576 * PI) + PI / 4.
Proof. unfold far. field. Qed.
Lemma sin_far : sin (2 * PI * far) = 1 / sqrt 2.
Proof. rewrite far_is, sin_plus, sin_two, cos_two, sin_PI4. ring. Qed.
Lemma cos_far : cos (2 * PI * far) = 1 / sqrt 2.
Proof. rewrite far_is, cos_plus, sin_two, cos_two, cos_PI4. ring. Qed.

(* The sine of the smallest angle: pi lies between 3.01 and 3.5, and sin t between t - t^3/6 and t. *)
Lemma pi_low : 301 / 100 <= PI.
Proof.
  destruct (PI_ineq 3) as [L _]. cbv beta iota zeta delta [sum_f_R0 tg_alt PI_tg Nat.mul Nat.add] in L.
  simpl INR in L. lra.
Qed.
Lemma pi_high : PI <= 7 / 2.
Proof.
  destruct (PI_ineq 2) as [_ U]. cbv beta iota zeta delta [sum_f_R0 tg_alt PI_tg Nat.mul Nat.add] in U.
  simpl INR in U. lra.
Qed.
Lemma tiny_small : 0 < tiny <= 1 / 1000.
Proof.
  split; [apply bpow_gt_0 |]. apply Rle_trans with (bpow radix2 (-10)); [apply bpow_le; lia | simpl; lra].
Qed.
Lemma sin_tiny_is : 6 * tiny <= sin (2 * PI * tiny) <= 7 * tiny.
Proof.
  pose proof pi_low as A. pose proof pi_high as B. destruct tiny_small as [E0 E1]. revert E0 E1.
  generalize tiny. intros e E0 E1. set (t := 2 * PI * e).
  assert (T0 : 602 / 100 * e <= t) by (unfold t; nra). assert (T1 : t <= 7 * e) by (unfold t; nra).
  split; [| left; apply Rlt_le_trans with (2 := T1); apply sin_lt_x; lra].
  destruct (pre_sin_bound t 0) as [L _]; [lra | lra |].
  cbv beta iota zeta delta [sin_approx sum_f_R0 sin_term Nat.mul Nat.add] in L.
  change (INR (fact 1)) with 1 in L. replace (INR (fact 3)) with 6 in L by (simpl; lra).
  assert (C : t ^ 3 <= (7 * e) ^ 3) by (apply pow_incr; lra).
  assert (D : (7 * e) ^ 3 <= 343 / 1000000 * e).
  { replace ((7 * e) ^ 3) with (343 * (e * e) * e) by ring. apply Rmult_le_compat_r; [lra |]. nra. }
  apply Rle_trans with (2 := L). lra.
Qed.

(* 4. All of them, from the statement. *)
Lemma next_to_root (f v : R) : f = 1 / sqrt 2 -> faithful32 f v -> v = root_down \/ v = root_up.
Proof.
  intros E V. apply (one_of_two _ _ 11863283 (-24) f v root_down_num root_up_num); [lia | lia | | exact V].
  rewrite E. exact root_is.
Qed.
Theorem ex_SINCOS32 : EX_SINCOS32.
Proof.
  intros [S [C [SE [CE [U F]]]]].
  assert (F0 : format32 0) by apply generic_format_0.
  assert (F1 : format32 1) by (apply (int32 1); lia).
  assert (F8 : format32 (1 / 8)) by (apply (eighths32 1); lia).
  assert (F38 : format32 (3 / 8)) by (apply (eighths32 3); lia).
  assert (F4 : format32 (1 / 4)) by (replace (1 / 4) with (2 / 8) by lra; apply (eighths32 2); lia).
  assert (F2 : format32 (1 / 2)) by (replace (1 / 2) with (4 / 8) by lra; apply (eighths32 4); lia).
  assert (F34 : format32 (3 / 4)) by (replace (3 / 4) with (6 / 8) by lra; apply (eighths32 6); lia).
  assert (FB : format32 8388608) by (apply (int32 8388608); lia).
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj (conj _ (conj _ (conj _ _))) (conj (conj _ (conj _ _))
    (conj (conj _ (conj _ _)) (conj (conj _ (conj _ _)) (conj (conj _ _) (conj (conj _ (conj _ (conj _ _)))
    (conj (conj _ _) (conj _ _)))))))))))))).
  - exact (next_to_root _ _ sin_eighth (S _ F8)).
  - apply (one_of_small 6 _ (of_format _ _ (S _ tiny32))).
    apply (between _ _ (sin (2 * PI * tiny))); [apply (tiny_times 6); lia | apply (tiny_times 7); lia |
      exact sin_tiny_is | apply S; exact tiny32].
  - exact (next_to_root _ _ cos_eighth (C _ F8)).
  - apply (one_of_two_below _ _ (-11863284) (-24) (cos (2 * PI * (3 / 8)))); [rewrite root_up_num; simpl; lra |
      rewrite root_down_num; simpl; lra | lia | lia | rewrite cos_three; destruct root_is; lra | apply C; exact F38].
  - exact (next_to_root _ _ sin_far (S _ far32)).
  - exact (next_to_root _ _ cos_far (C _ far32)).
  - destruct (SE 0 0%Z F0) as [A _]. apply A. lra.
  - destruct (SE (1 / 2) 1%Z F2) as [A _]. apply A. lra.
  - destruct (SE 8388608 16777216%Z FB) as [A _]. apply A. lra.
  - destruct (SE _ 16777215%Z half_far32) as [A _]. apply A. unfold half_far. lra.
  - destruct (SE (1 / 4) 0%Z F4) as [_ [A _]]. apply A. lra.
  - destruct (SE (- (3 / 4)) (-1)%Z (opp32 _ F34)) as [_ [A _]]. apply A. lra.
  - destruct (SE _ 4194303%Z quarter_far32) as [_ [A _]]. apply A. unfold quarter_far. lra.
  - destruct (SE (3 / 4) 0%Z F34) as [_ [_ A]]. apply A. lra.
  - destruct (SE (- (1 / 4)) (-1)%Z (opp32 _ F4)) as [_ [_ A]]. apply A. lra.
  - destruct (SE _ 4194303%Z three_quarters_far32) as [_ [_ A]]. apply A. unfold three_quarters_far. lra.
  - destruct (CE 0 0%Z F0) as [A _]. apply A. reflexivity.
  - destruct (CE 1 1%Z F1) as [A _]. apply A. reflexivity.
  - destruct (CE 8388608 8388608%Z FB) as [A _]. apply A. reflexivity.
  - destruct (CE (1 / 2) 0%Z F2) as [_ [A _]]. apply A. lra.
  - destruct (CE _ 8388607%Z half_far32) as [_ [A _]]. apply A. unfold half_far. lra.
  - destruct (CE (1 / 4) 0%Z F4) as [_ [_ A]]. apply A. lra.
  - destruct (CE (3 / 4) 1%Z F34) as [_ [_ A]]. apply A. lra.
  - destruct (CE _ 8388606%Z quarter_far32) as [_ [_ A]]. apply A. unfold quarter_far. lra.
  - destruct (CE _ 8388607%Z three_quarters_far32) as [_ [_ A]]. apply A. unfold three_quarters_far. lra.
  - destruct (U almost_quarter almost32) as [A _]. exact A.
  - destruct (U tiny tiny32) as [_ A]. exact A.
  - destruct (F largest largest32) as [A _]. exact A.
  - destruct (F largest largest32) as [_ A]. exact A.
Qed.
Print Assumptions ex_SINCOS32.
