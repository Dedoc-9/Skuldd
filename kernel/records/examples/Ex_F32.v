(* Ex_F32.v: plain examples of what the statement F32_REL says (kernel/coq/f32/F32_Statement.v).

   Each fact of EX_F32 is about numbers that are written out, and no condition is left in it. Coq derives each one from
   the statement alone, not from its proof. If no number met a condition of the statement, or if a part of it said
   nothing, this file would not compile.

   What it is about. RN32 y is the binary32 number nearest to y, in a format without an upper limit. Let f be an exact
   value, and let y be off by at most 2^-27 of the size of f. The statement says that RN32 y is one of the two binary32
   numbers around f, and so f itself if f is a binary32 number.

   How to read the facts. A \/ B means "A or B". *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
Open Scope R_scope.

(* 1. The numbers. Beside each: its value, and its 32 bits in base 16 if it is a binary32 number. (1 has the bits
   3F800000 and -3 the bits C0400000.) *)
Definition above_one : R := 1 + / 134217728.       (* 1.000000007450580596923828125, that is 1 + 2^-27 *)
Definition under_one : R := 1 - / 134217728.       (* 0.999999992549419403076171875, that is 1 - 2^-27 *)
Definition nine_threes : R := 333333333 / 1000000000.      (* 0.333333333 *)
Definition third_down : R := 11184810 / 33554432.  (* 0.333333313465118408203125, bits 3EAAAAAA *)
Definition third_up : R := 11184811 / 33554432.    (* 0.3333333432674407958984375, bits 3EAAAAAB *)
Definition smallest : R := bpow radix2 (-149).     (* about 1.4E-45, bits 00000001: the smallest above 0 *)
Definition largest : R := 340282346638528859811704183484516925440.      (* the largest one, bits 7F7FFFFF *)

(* 2. The facts, part by part of the statement. *)
Definition EX_F32 : Prop := F32_REL ->
  (* The exact value is 1, and the number that is rounded is off by 2^-27, upwards or downwards: the answer is 1. *)
  RN32 above_one = 1 /\
  RN32 under_one = 1 /\
  (* The same below 0: the exact value is -3, and the number that is rounded is off by 2^-27 of its size. *)
  RN32 (-3 * above_one) = -3 /\
  (* The exact value is 1/3, which is not a binary32 number, and the number that is rounded is 0.333333333: the answer
     is one of the two binary32 numbers around 1/3. *)
  (RN32 nine_threes = third_down \/ RN32 nine_threes = third_up) /\
  (* The smallest and the largest binary32 number above 0, each off by 2^-27 of its size. *)
  RN32 (smallest * above_one) = smallest /\
  RN32 (largest * under_one) = largest /\
  (* The exact value 0 leaves no room for an error: 0 is rounded to 0. *)
  RN32 0 = 0.

(* 3. What the derivation needs. (This file does not use Numbers.v, which rests on the same definitions as the
   statement.) First: which numbers are binary32 numbers. *)
Lemma valid32 : Valid_exp fexp32.
Proof. apply FLT_exp_valid. reflexivity. Qed.
Lemma dy32 (n e : Z) : (Z.abs n < 2 ^ 24)%Z -> (-149 <= e)%Z -> format32 (IZR n * bpow radix2 e).
Proof. intros N E. apply generic_format_FLT. exists (Float radix2 n e); [reflexivity | exact N | exact E]. Qed.
(* If the exact value f is itself a binary32 number, one of the two numbers around f is f. *)
Lemma own (f v : R) : format32 f -> faithful32 f v -> v = f.
Proof. intros F [E | E]; rewrite E; apply round_generic; auto using valid32 with typeclass_instances. Qed.
(* From the statement: f is the exact value, and f * (1 + e) is what is rounded. *)
Lemma off_by (f e : R) : F32_REL -> Rabs e <= / 134217728 -> faithful32 f (RN32 (f * (1 + e))).
Proof.
  intros H E. apply H. replace (f * (1 + e) - f) with (e * f) by ring. rewrite Rabs_mult.
  apply Rmult_le_compat_r; [apply Rabs_pos | exact E].
Qed.
(* The two binary32 numbers around 1/3. *)
Lemma around_third : RD32 (1 / 3) = third_down /\ RU32 (1 / 3) = third_up.
Proof.
  assert (C : cexp radix2 fexp32 (1 / 3) = (-25)%Z).
  { unfold cexp. rewrite (mag_unique radix2 (1 / 3) (-1)); [reflexivity |]. rewrite Rabs_pos_eq by lra. simpl. lra. }
  unfold round, F2R, scaled_mantissa. rewrite C. simpl (Fnum _). simpl (Fexp _). split.
  - rewrite (Zfloor_imp 11184810) by (simpl; lra). unfold third_down. simpl. lra.
  - rewrite (Zceil_imp 11184811) by (simpl; lra). unfold third_up. simpl. lra.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_F32 : EX_F32.
Proof.
  intro H.
  assert (A : Rabs (/ 134217728) <= / 134217728) by (rewrite Rabs_pos_eq by lra; apply Rle_refl).
  assert (B : Rabs (- / 134217728) <= / 134217728) by (rewrite Rabs_Ropp; exact A).
  assert (F1 : format32 1) by (replace 1 with (IZR 1 * bpow radix2 0) by (simpl; ring); apply dy32; lia).
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))).
  - replace above_one with (1 * (1 + / 134217728)) by (unfold above_one; ring).
    exact (own _ _ F1 (off_by 1 _ H A)).
  - replace under_one with (1 * (1 + - / 134217728)) by (unfold under_one; ring).
    exact (own _ _ F1 (off_by 1 _ H B)).
  - refine (own _ _ _ (off_by (-3) _ H A)).
    replace (-3) with (IZR (-3) * bpow radix2 0) by (simpl; ring). apply dy32; lia.
  - replace nine_threes with (1 / 3 * (1 + - / 1000000000)) by (unfold nine_threes; lra).
    destruct around_third as [D U]. rewrite <- D, <- U. apply (off_by (1 / 3) _ H).
    rewrite Rabs_Ropp, Rabs_pos_eq; lra.
  - refine (own _ _ _ (off_by smallest _ H A)).
    replace smallest with (IZR 1 * bpow radix2 (-149)) by (unfold smallest; ring). apply dy32; lia.
  - replace (largest * under_one) with (largest * (1 + - / 134217728)) by (unfold under_one; ring).
    refine (own _ _ _ (off_by largest _ H B)).
    replace largest with (IZR 16777215 * bpow radix2 104) by (unfold largest; simpl; lra). apply dy32; lia.
  - replace 0 with (0 * (1 + / 134217728)) at 1 by ring. refine (own _ _ _ (off_by 0 _ H A)). apply generic_format_0.
Qed.
Print Assumptions ex_F32.
