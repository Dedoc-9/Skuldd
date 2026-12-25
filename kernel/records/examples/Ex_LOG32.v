(* Ex_LOG32.v: plain examples of what the statement LOG32_ALL says (kernel/coq/log32/LOG32_Statement.v).

   Each fact of EX_LOG32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the function. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. g_log32 x is the computed natural logarithm of x, for every binary32 number x above 0. An exact
   value that is not a binary32 number lies between two of them. The statement says that the answer is one of these
   two, not which one.

   How to read the facts. ln is the natural logarithm. A \/ B means "A or B". finite32 v says that v is a finite
   binary32 number. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.log32 Require Import Graph LOG32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition largest : R := 340282346638528859811704183484516925440.    (* the largest one, bits 7F7FFFFF *)
Definition smallest : R := bpow radix2 (-149).                      (* about 1.4E-45, bits 00000001 *)
Definition ln2_down : R := 11629079 / 16777216.                     (* 0.693147122859954833984375, bits 3F317217 *)
Definition ln2_up : R := 11629080 / 16777216.                       (* 0.693147182464599609375, bits 3F317218 *)
Definition lnmax_down : R := 11629079 / 131072.                     (* 88.72283172607421875, bits 42B17217 *)
Definition lnmax_up : R := 11629080 / 131072.                       (* 88.72283935546875, bits 42B17218 *)
Definition lnmin_down : R := -13536976 / 131072.                    (* -103.2789306640625, bits C2CE8ED0 *)
Definition lnmin_up : R := -13536975 / 131072.                      (* -103.27892303466796875, bits C2CE8ECF *)

(* 2. The facts, part by part of the statement. *)
Definition EX_LOG32 : Prop := LOG32_ALL ->
  (* LOG32: the computed logarithm of 1 is 0. *)
  g_log32 1 = 0 /\
  (* LOG32: ln 2 = 0.69314718055... The computed logarithm of 2 is one of the two binary32 numbers around it. *)
  (g_log32 2 = ln2_down \/ g_log32 2 = ln2_up) /\
  (* LOG32: the logarithm of the largest binary32 number is 88.72283905..., and the computed one is one of its two
     neighbours. *)
  (g_log32 largest = lnmax_down \/ g_log32 largest = lnmax_up) /\
  (* LOG32: the logarithm of the smallest number above 0 is -103.27892990..., and the computed one is one of its two
     neighbours. *)
  (g_log32 smallest = lnmin_down \/ g_log32 smallest = lnmin_up) /\
  (* LOG32_FINITE: at both ends the answer is a finite binary32 number. *)
  finite32 (g_log32 largest) /\ finite32 (g_log32 smallest).

(* 3. What the derivation needs. The inputs are binary32 numbers inside the range of the statement. *)
Lemma largest32 : format32 largest.
Proof.
  replace largest with (IZR 16777215 * bpow radix2 104) by (unfold largest; simpl; lra). apply dy32; lia.
Qed.
Lemma largest_in : 0 < largest < bpow radix2 128.
Proof. unfold largest. simpl. lra. Qed.
Lemma smallest32 : format32 smallest.
Proof.
  replace smallest with (IZR 1 * bpow radix2 (-149)) by (unfold smallest; ring). apply dy32; lia.
Qed.
Lemma smallest_in : 0 < smallest < bpow radix2 128.
Proof. split; [apply bpow_gt_0 | apply bpow_lt; lia]. Qed.

(* The logarithms of the largest and of the smallest input. *)
Lemma ln_largest_is : lnmax_down <= ln largest <= lnmax_up.
Proof.
  pose proof ln2_low as L. pose proof ln2_high as U. destruct largest_in as [P Q].
  pose proof (ln_two_pow 128 ltac:(lia)) as T. split.
  - assert (E : bpow radix2 128 = largest * (1 + / 16777215)) by (unfold largest; simpl; lra).
    rewrite E, ln_mult in T; [| exact P | lra].
    assert (K : ln (1 + / 16777215) <= / 16777215).
    { rewrite <- (ln_exp (/ 16777215)) at 2. apply ln_mono; [lra | apply exp_ineq1_le]. }
    unfold lnmax_down. lra.
  - apply Rle_trans with (ln (bpow radix2 128)); [apply ln_mono; [exact P | left; exact Q] |].
    rewrite T. unfold lnmax_up. lra.
Qed.
Lemma ln_smallest_is : lnmin_down <= ln smallest <= lnmin_up.
Proof.
  pose proof ln2_low as L. pose proof ln2_high as U. unfold smallest. change (-149)%Z with (- (149))%Z.
  rewrite bpow_opp, ln_Rinv by apply bpow_gt_0. rewrite (ln_two_pow 149) by lia. unfold lnmin_down, lnmin_up. lra.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_LOG32 : EX_LOG32.
Proof.
  intros [L F].
  assert (T : forall e : Z, (0 < e)%Z -> 1 < bpow radix2 e) by (intros e E; apply (bpow_lt radix2 0 e); exact E).
  refine (conj _ (conj _ (conj _ (conj _ (conj _ _))))).
  - apply own; [apply generic_format_0 |]. rewrite <- ln_1 at 1.
    apply L; [apply (int32 1); lia | lra | apply T; lia].
  - apply (one_of_two _ _ 11629079 (-24) (ln 2)); [unfold ln2_down; simpl; lra | unfold ln2_up; simpl; lra | lia |
      lia | |].
    + pose proof ln2_low. pose proof ln2_high. unfold ln2_down, ln2_up. lra.
    + apply L; [apply (int32 2); lia | lra | change 2 with (bpow radix2 1); apply bpow_lt; lia].
  - apply (one_of_two _ _ 11629079 (-17) (ln largest)); [unfold lnmax_down; simpl; lra | unfold lnmax_up; simpl; lra |
      lia | lia | exact ln_largest_is |]. apply L; [exact largest32 | apply largest_in | apply largest_in].
  - apply (one_of_two_below _ _ (-13536976) (-17) (ln smallest)); [unfold lnmin_down; simpl; lra |
      unfold lnmin_up; simpl; lra | lia | lia | exact ln_smallest_is |].
    apply L; [exact smallest32 | apply smallest_in | apply smallest_in].
  - apply F; [exact largest32 | apply largest_in | apply largest_in].
  - apply F; [exact smallest32 | apply smallest_in | apply smallest_in].
Qed.
Print Assumptions ex_LOG32.
