(* Ex_BASIC32.v: plain examples of what the statement BASIC32 says (kernel/coq/basic32/BASIC32_Statement.v).

   Each fact of EX_BASIC32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the steps. If the statement said nothing, or if a
   part of it that is used here did, this file would not compile.

   What it is about. Plus, minus, times, divide, the square root, comparison, sign, size and the steps between 32 and
   64 bits, on patterns: whole numbers from 0 to 2^32 - 1 that stand for the 32 bits. The names below are patterns.

   How to read the facts. gives q v: the pattern q stands for a finite number, and that number is v. zero_with q s: the
   pattern q stands for a zero, and it is -0 if s is true, +0 if not. rest r g v: some 32-bit number is the difference
   between r and g, exactly, and it is v. *)
From Coq Require Import Reals ZArith Bool Lia Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.sf64f Require Import SFC_Statement.
From MKF.every32 Require Import EV_Model EVERY32_Statement.
From MKF.basic32 Require Import BASIC32_Statement.
From Examples Require Import Numbers.
Open Scope R_scope.

(* 1. The patterns. *)
Definition pzero : Z := 0x00000000.           (* +0 *)
Definition mzero : Z := 0x80000000.           (* -0 *)
Definition smallest : Z := 0x00000001.        (* 2^-149, the smallest number above 0 *)
Definition half : Z := 0x3F000000.            (* 0.5 *)
Definition one : Z := 0x3F800000.             (* 1 *)
Definition mone : Z := 0xBF800000.            (* -1 *)
Definition two : Z := 0x40000000.             (* 2 *)
Definition mtwo : Z := 0xC0000000.            (* -2 *)
Definition three : Z := 0x40400000.           (* 3 *)
Definition four : Z := 0x40800000.            (* 4 *)
Definition tenth : Z := 0x3DCCCCCD.           (* the 32-bit number nearest to 0.1 *)
Definition fifth : Z := 0x3E4CCCCD.           (* the 32-bit number nearest to 0.2 *)
Definition two24 : Z := 0x4B800000.           (* 2^24 *)
Definition largest : Z := 0x7F7FFFFF.         (* the largest finite number *)
Definition inf : Z := 0x7F800000.             (* +infinity *)
Definition minf : Z := 0xFF800000.            (* -infinity *)
Definition the_nan : Z := 0x7FC00000.         (* the one NaN that comes out *)
Definition a_nan : Z := 0xFFC00001.           (* another NaN *)
Definition the_nan64 : Z := 0x7FF8000000000000. (* 64 bits *)
Definition a_nan64 : Z := 0x7FF0000000000001. (* 64 bits *)
Definition inf64 : Z := 0x7FF0000000000000.   (* 64 bits *)
Definition minf64 : Z := 0xFFF0000000000000.  (* 64 bits *)
Definition tenth64 : Z := 0x3FB999999999999A. (* the 64-bit number nearest to 0.1 *)
Definition halftiny64 : Z := 0xB690000000000000. (* -2^-150 *)

(* 2. The facts, part by part of the statement. *)
Definition gives (q : Z) (v : R) : Prop := fin32 q /\ real32 q = v.
Definition zero_with (q : Z) (s : bool) : Prop := gives q 0 /\ neg32 q = s.
Definition rest (r g v : R) : Prop := exists t : Z, fin32 t /\ real32 t = v /\ r = g + v.
Definition EX_BASIC32 : Prop := BASIC32 ->
  (* BA_WORDS: whatever goes in, a pattern of the right width comes out; here for NaNs and infinities. *)
  word32 (W_add32 a_nan inf) /\ word32 (W_sub32 a_nan inf) /\ word32 (W_mul32 a_nan inf) /\
  word32 (W_div32 a_nan inf) /\ word32 (W_root32 a_nan) /\ word32 (W_neg32 a_nan) /\ word32 (W_abs32 a_nan) /\
  word64 (W_to64 a_nan) /\ word32 (W_to32 a_nan64) /\
  (* BA_PLUS. A NaN on either side gives the one NaN. *)
  W_add32 a_nan one = the_nan /\ W_add32 one a_nan = the_nan /\
  (* Two like infinities stay, two unlike ones have no answer; a finite number does not move an infinity. *)
  W_add32 inf inf = inf /\ W_add32 inf minf = the_nan /\ W_add32 minf one = minf /\ W_add32 one minf = minf /\
  (* The numbers nearest to 0.1 and to 0.2 give the one nearest to 0.3. *)
  gives (W_add32 tenth fifth) (10066330 / 33554432) /\
  (* 2^24 + 1 is a tie between 2^24 and 2^24 + 2 and goes to 2^24. *)
  gives (W_add32 two24 one) 16777216 /\
  (* 1 + -1 is +0; -0 + -0 is -0. Twice the largest number is an infinity. *)
  zero_with (W_add32 one mone) false /\ zero_with (W_add32 mzero mzero) true /\
  num32 (W_add32 largest largest) = B754_infinity false /\
  (* BA_MINUS. *)
  W_sub32 a_nan one = the_nan /\ W_sub32 one a_nan = the_nan /\
  W_sub32 inf inf = the_nan /\ W_sub32 inf minf = inf /\ W_sub32 inf one = inf /\ W_sub32 one inf = minf /\
  gives (W_sub32 one tenth) (15099494 / 16777216) /\
  zero_with (W_sub32 one one) false /\ zero_with (W_sub32 mzero pzero) true /\
  (* BA_TIMES. Zero times an infinity has no answer; else the sign is that of the two together. *)
  W_mul32 a_nan one = the_nan /\ W_mul32 one a_nan = the_nan /\ W_mul32 inf minf = minf /\
  W_mul32 inf pzero = the_nan /\ W_mul32 inf mtwo = minf /\ W_mul32 mzero inf = the_nan /\ W_mul32 mtwo minf = inf /\
  gives (W_mul32 tenth three) (10066330 / 33554432) /\ zero_with (W_mul32 mtwo pzero) true /\
  (* Half the smallest number is a tie between 0 and the smallest number and goes to 0. *)
  zero_with (W_mul32 smallest half) false /\
  (* BA_DIVIDE. *)
  W_div32 a_nan one = the_nan /\ W_div32 one a_nan = the_nan /\ W_div32 inf inf = the_nan /\
  W_div32 inf mtwo = minf /\ W_div32 one minf = mzero /\
  W_div32 one mzero = minf /\ W_div32 pzero pzero = the_nan /\
  gives (W_div32 one three) (11184811 / 33554432) /\ zero_with (W_div32 pzero mtwo) true /\
  (* BA_ROOT. The last fact: the same 32 bits as the root of EVERY32. *)
  W_root32 a_nan = the_nan /\ W_root32 inf = inf /\ W_root32 minf = the_nan /\ W_root32 mone = the_nan /\
  gives (W_root32 four) 2 /\ gives (W_root32 two) (11863283 / 8388608) /\ zero_with (W_root32 mzero) true /\
  W_root32 three = W_sqrt32 three /\
  (* BA_COMPARE: 0 before, 1 level, 2 after, 3 a NaN. The two zeros are level. *)
  (0 <= W_cmp32 two inf <= 3)%Z /\ W_cmp32 one two = 0%Z /\ W_cmp32 minf one = 0%Z /\ W_cmp32 two one <> 0%Z /\
  W_cmp32 mzero pzero = 1%Z /\ W_cmp32 one two <> 1%Z /\
  W_cmp32 two one = 2%Z /\ W_cmp32 one two <> 2%Z /\ W_cmp32 one a_nan = 3%Z /\ W_cmp32 one two <> 3%Z /\
  (* BA_SIGN: every other bit is kept, also those of a NaN. *)
  W_neg32 a_nan = 0x7FC00001%Z /\ num32 (W_neg32 a_nan) = B754_nan /\
  gives (W_neg32 one) (-1) /\ zero_with (W_neg32 pzero) true /\
  (* BA_SIZE. *)
  W_abs32 a_nan = 0x7FC00001%Z /\ num32 (W_abs32 a_nan) = B754_nan /\
  gives (W_abs32 mtwo) 2 /\ zero_with (W_abs32 mzero) false /\
  (* BA_TO64: the same number, exactly. *)
  W_to64 a_nan = the_nan64 /\ W_to64 inf = inf64 /\ W_to64 minf = minf64 /\
  fin64 (W_to64 tenth) /\ real64 (W_to64 tenth) = 13421773 / 134217728 /\ neg64 (W_to64 mzero) = true /\
  (* BA_TO32: the 64-bit number nearest to 0.1 goes to the 32-bit number nearest to 0.1; -2^-150 goes to -0. *)
  W_to32 a_nan64 = the_nan /\ W_to32 inf64 = inf /\ W_to32 minf64 = minf /\
  gives (W_to32 tenth64) (13421773 / 134217728) /\ zero_with (W_to32 halftiny64) true /\
  (* BA_BACK. *)
  W_to32 (W_to64 smallest) = smallest /\
  (* BA_PAIR: what the rounding dropped is one more 32-bit number. The 1 that 2^24 + 1 lost; what 1 minus a tenth and
     three times a tenth are off; and for divide and the root the number that goes in, made up exactly:
     1 = 3 q - 2^-25 and 2 = r r + 4817239 * 2^-46, with q and r the rounded answers. *)
  rest (16777216 + 1) 16777216 1 /\
  rest (1 - 13421773 / 134217728) (15099494 / 16777216) (3 / 134217728) /\
  rest (13421773 / 134217728 * 3) (10066330 / 33554432) (-1 / 134217728) /\
  rest 1 (11184811 / 33554432 * 3) (-1 / 33554432) /\
  rest 2 (11863283 / 8388608 * (11863283 / 8388608)) (4817239 / 70368744177664).

(* 3. What the derivation needs. First the numbers that the patterns stand for, by Flocq's own reading. *)
Lemma real_of (u : Z) (s : bool) (m : positive) (e : Z) (v : R) : B2SF (num32 u) = S754_finite s m e ->
  IZR (cond_Zopp s (Zpos m)) * bpow radix2 e = v -> real32 u = v.
Proof. intros B V. unfold real32. rewrite <- SF2R_B2SF, B. exact V. Qed.
Lemma real64_of (u : Z) (s : bool) (m : positive) (e : Z) (v : R) : B2SF (num64 u) = S754_finite s m e ->
  IZR (cond_Zopp s (Zpos m)) * bpow radix2 e = v -> real64 u = v.
Proof. intros B V. unfold real64. rewrite <- SF2R_B2SF, B. exact V. Qed.
Ltac num s m e := apply (real_of _ s m e); [vm_compute; reflexivity | simpl; lra].
Lemma r_pzero : real32 pzero = 0. Proof. reflexivity. Qed.
Lemma r_mzero : real32 mzero = 0. Proof. reflexivity. Qed.
Lemma r_smallest : real32 smallest = bpow radix2 (-149).
Proof. apply (real_of _ false 1 (-149)); [vm_compute; reflexivity | apply Rmult_1_l]. Qed.
Lemma r_half : real32 half = / 2. Proof. num false 8388608%positive (-24)%Z. Qed.
Lemma r_one : real32 one = 1. Proof. num false 8388608%positive (-23)%Z. Qed.
Lemma r_mone : real32 mone = -1. Proof. num true 8388608%positive (-23)%Z. Qed.
Lemma r_two : real32 two = 2. Proof. num false 8388608%positive (-22)%Z. Qed.
Lemma r_mtwo : real32 mtwo = -2. Proof. num true 8388608%positive (-22)%Z. Qed.
Lemma r_three : real32 three = 3. Proof. num false 12582912%positive (-22)%Z. Qed.
Lemma r_four : real32 four = 4. Proof. num false 8388608%positive (-21)%Z. Qed.
Lemma r_tenth : real32 tenth = 13421773 / 134217728. Proof. num false 13421773%positive (-27)%Z. Qed.
Lemma r_fifth : real32 fifth = 13421773 / 67108864. Proof. num false 13421773%positive (-26)%Z. Qed.
Lemma r_two24 : real32 two24 = 16777216. Proof. num false 8388608%positive 1%Z. Qed.
Lemma r_largest : real32 largest = 16777215 * bpow radix2 104.
Proof. apply (real_of _ false 16777215 104); [vm_compute; reflexivity | reflexivity]. Qed.
Lemma r_tenth64 : real64 tenth64 = 7205759403792794 / 72057594037927936.
Proof. apply (real64_of _ false 7205759403792794 (-56)); [vm_compute; reflexivity | simpl; lra]. Qed.
Lemma r_halftiny64 : real64 halftiny64 = - bpow radix2 (-150).
Proof.
  apply (real64_of _ true 4503599627370496 (-202)); [vm_compute; reflexivity |].
  change (IZR (cond_Zopp true 4503599627370496)) with (- bpow radix2 52). rewrite <- Ropp_mult_distr_l, <- bpow_plus.
  reflexivity.
Qed.
(* a pattern that is written out has the right width, and is finite *)
Ltac wide := split; vm_compute; [discriminate | reflexivity].
Ltac fin := split; [wide | vm_compute; reflexivity].
Ltac nan := vm_compute; reflexivity.

(* Then how an answer is read off the word right32. *)
Lemma big : OVF32 = 340282356779733661637539395458142568448. Proof. unfold OVF32. simpl. lra. Qed.
Lemma answer (r v : R) (s : bool) (q : Z) : right32 r s q -> Rabs r < 2 ^ 100 -> RN32 r = v -> gives q v.
Proof.
  intros [W [F _]] L V. assert (B : Rabs r < OVF32) by (rewrite big; simpl in L; lra).
  destruct (F B) as (A & E & _). split; [split; assumption | rewrite E; exact V].
Qed.
Lemma answer_zero (r : R) (s : bool) (q : Z) : right32 r s q -> Rabs r < 2 ^ 100 -> RN32 r = 0 -> zero_with q s.
Proof.
  intros H L V. split; [exact (answer r 0 s q H L V) |]. destruct H as [_ [F _]].
  apply F; [rewrite big; simpl in L; lra | exact V].
Qed.
Lemma answer_over (r : R) (s : bool) (q : Z) : right32 r s q -> OVF32 <= r -> num32 q = B754_infinity false.
Proof.
  intros [_ [_ O]] L. pose proof big as G. rewrite <- (Rlt_bool_false r 0) by lra.
  apply O. rewrite Rabs_pos_eq by lra. exact L.
Qed.
Lemma zero32 : RN32 0 = 0. Proof. apply round_0. auto with typeclass_instances. Qed.
Lemma own32 (x : R) : format32 x -> RN32 x = x.
Proof. intro F. apply round_generic; [auto with typeclass_instances | exact F]. Qed.
Lemma as_rest (r g v : R) : rest32 r g -> v = r - g -> rest r g v.
Proof. intros (t & T & E) V. exists t. split; [exact T |]. split; lra. Qed.
Ltac small := apply Rabs_lt; simpl; lra.
Ltac to m e := rewrite (near m e); [simpl; lra | lia | lia | apply Rabs_lt; simpl; lra | simpl; lra].

(* 4. The facts follow. *)
Theorem ex_BASIC32 : EX_BASIC32.
Proof.
  intros ((X1 & X2 & X3 & X4 & X5 & X6 & X7 & X8 & X9) & PL & MI & TI & DI & ((RN & RP & RM) & RB & RO & RS) & CO & SI
    & SZ &
          (HN & HP & HM & HF) & (LN & LP & LM & LF) & BK & (P1 & P2 & P3 & P4 & P5)).
  pose proof r_one as N1. pose proof r_two as N2. pose proof r_three as N3. pose proof r_tenth as NT.
  assert (NN : nan32 a_nan) by nan. assert (WN : word32 a_nan) by wide. assert (W1 : word32 one) by wide.
  assert (W2 : word32 two) by wide.
  assert (WI : word32 inf) by wide. assert (WM : word32 minf) by wide. assert (WZ : word32 pzero) by wide.
  assert (Wz : word32 mzero) by wide.
  assert (Wm : word32 mtwo) by wide. assert (F1 : fin32 one) by fin. assert (F2 : fin32 two) by fin.
  assert (F3 : fin32 three) by fin.
  assert (FT : fin32 tenth) by fin. assert (F5 : fin32 fifth) by fin. assert (FB : fin32 two24) by fin.
  assert (Fm : fin32 mtwo) by fin.
  assert (FZ : fin32 pzero) by fin. assert (Fz : fin32 mzero) by fin. assert (F0 : fin32 mone) by fin.
  assert (FL : fin32 largest) by fin.
  assert (FH : fin32 half) by fin. assert (FS : fin32 smallest) by fin. assert (F4 : fin32 four) by fin.
  assert (II : infinite32 inf) by (left; reflexivity). assert (IM : infinite32 minf) by (right; reflexivity).
  assert (A1 : gives (W_add32 two24 one) 16777216).
  { eapply answer; [apply (PL two24 one); [apply FB | apply F1 | exact FB | exact F1] | |]; rewrite r_two24, N1;
    [small |].
    replace (16777216 + 1) with 16777217 by lra. apply round_tie. }
  assert (A2 : gives (W_sub32 one tenth) (15099494 / 16777216)).
  { eapply answer; [apply (MI one tenth); [apply F1 | apply FT | exact F1 | exact FT] | |]; rewrite N1, NT; [small |].
    to 15099494%Z (-24)%Z. }
  assert (A3 : gives (W_mul32 tenth three) (10066330 / 33554432)).
  { eapply answer; [apply (TI tenth three); [apply FT | apply F3 | exact FT | exact F3] | |]; rewrite N3, NT;
    [small |]. to 10066330%Z (-25)%Z. }
  assert (A4 : gives (W_div32 one three) (11184811 / 33554432)).
  { eapply answer; [apply (DI one three); [apply F1 | apply F3 | exact F1 | exact F3 | rewrite N3; lra] | |];
    rewrite N1, N3; [small |].
    to 11184811%Z (-25)%Z. }
  assert (A5 : gives (W_root32 two) (11863283 / 8388608)).
  { pose proof root2_is as [Q1 Q2]. assert (Q3 : sqrt 2 * sqrt 2 = 2) by (apply sqrt_sqrt; lra).
    eapply answer; [apply (RO two F2); rewrite N2; lra | |]; rewrite N2; [apply Rabs_lt; simpl; lra |].
    assert (Q4 : sqrt 2 < 23726567 / 16777216).
    { destruct (Rlt_or_le (sqrt 2) (23726567 / 16777216)) as [G | G]; [exact G | exfalso].
      assert (23726567 / 16777216 * (23726567 / 16777216) <= sqrt 2 * sqrt 2) by (apply Rmult_le_compat; lra). lra. }
    rewrite (near 11863283 (-23)); [simpl; lra | lia | lia | apply Rabs_lt; simpl; lra | simpl; lra]. }
  repeat match goal with |- _ /\ _ => split end.
  (* the widths *)
  { exact (X1 _ _ WN WI). } { exact (X2 _ _ WN WI). } { exact (X3 _ _ WN WI). } { exact (X4 _ _ WN WI). }
  { exact (X5 _ WN). } { exact (X6 _ WN). }
  { exact (X7 _ WN). } { exact (X8 _ WN). } { apply X9. wide. }
  (* plus *)
  { exact (proj1 (PL _ _ WN W1) (or_introl NN)). } { exact (proj1 (PL _ _ W1 WN) (or_intror NN)). }
  { exact (proj1 (proj2 (PL _ _ WI WI)) II II). } { exact (proj1 (proj2 (PL _ _ WI WM)) II IM). }
  { exact (proj1 (proj2 (proj2 (PL _ _ WM W1))) IM F1). }
  { exact (proj1 (proj2 (proj2 (proj2 (PL _ _ W1 WM)))) F1 IM). }
  { eapply answer; [apply (PL tenth fifth); [apply FT | apply F5 | exact FT | exact F5] | |]; rewrite NT, r_fifth;
    [small |]. to 10066330%Z (-25)%Z. }
  { exact A1. }
  { eapply (answer_zero _ (neg32 one && neg32 mone)); [apply (PL one mone);
    [apply F1 | apply F0 | exact F1 | exact F0] | |]; rewrite N1, r_mone; [small |].
    replace (1 + -1) with 0 by lra. exact zero32. }
  { eapply (answer_zero _ (neg32 mzero && neg32 mzero)); [apply (PL mzero mzero);
    [apply Fz | apply Fz | exact Fz | exact Fz] | |]; rewrite r_mzero; [small |].
    replace (0 + 0) with 0 by lra. exact zero32. }
  { eapply answer_over; [apply (PL largest largest); [apply FL | apply FL | exact FL | exact FL] |].
    rewrite r_largest, big. simpl. lra. }
  (* minus *)
  { exact (proj1 (MI _ _ WN W1) (or_introl NN)). } { exact (proj1 (MI _ _ W1 WN) (or_intror NN)). }
  { exact (proj1 (proj2 (MI _ _ WI WI)) II II). } { exact (proj1 (proj2 (MI _ _ WI WM)) II IM). }
  { exact (proj1 (proj2 (proj2 (MI _ _ WI W1))) II F1). }
  { exact (proj1 (proj2 (proj2 (proj2 (MI _ _ W1 WI)))) F1 II). }
  { exact A2. }
  { eapply (answer_zero _ (neg32 one && negb (neg32 one))); [apply (MI one one);
    [apply F1 | apply F1 | exact F1 | exact F1] | |]; rewrite N1; [small |].
    replace (1 - 1) with 0 by lra. exact zero32. }
  { eapply (answer_zero _ (neg32 mzero && negb (neg32 pzero))); [apply (MI mzero pzero);
    [apply Fz | apply FZ | exact Fz | exact FZ] | |]; rewrite r_mzero, r_pzero; [small |].
    replace (0 - 0) with 0 by lra. exact zero32. }
  (* times *)
  { exact (proj1 (TI _ _ WN W1) (or_introl NN)). } { exact (proj1 (TI _ _ W1 WN) (or_intror NN)). }
  { exact (proj1 (proj2 (TI _ _ WI WM)) II IM). }
  { rewrite (proj1 (proj2 (proj2 (TI _ _ WI WZ))) II FZ), Req_bool_true by exact r_pzero. reflexivity. }
  { rewrite (proj1 (proj2 (proj2 (TI _ _ WI Wm))) II Fm), Req_bool_false by (rewrite r_mtwo; lra). reflexivity. }
  { rewrite (proj1 (proj2 (proj2 (proj2 (TI _ _ Wz WI)))) Fz II), Req_bool_true by exact r_mzero. reflexivity. }
  { rewrite (proj1 (proj2 (proj2 (proj2 (TI _ _ Wm WM)))) Fm IM), Req_bool_false by (rewrite r_mtwo; lra). reflexivity.
    }
  { exact A3. }
  { eapply (answer_zero _ (unlike mtwo pzero)); [apply (TI mtwo pzero);
    [apply Fm | apply FZ | exact Fm | exact FZ] | |]; rewrite r_mtwo, r_pzero; [small |].
    replace (-2 * 0) with 0 by lra. exact zero32. }
  { assert (E : bpow radix2 (-149) * / 2 = bpow radix2 (-150)) by (change (/ 2) with (bpow radix2 (-1));
    rewrite <- bpow_plus; reflexivity).
    eapply (answer_zero _ (unlike smallest half)); [apply (TI smallest half);
      [apply FS | apply FH | exact FS | exact FH] | |]; rewrite r_smallest, r_half, E;
      [rewrite Rabs_pos_eq by apply bpow_ge_0; pose proof (bpow_lt radix2 (-150) 0 ltac:(lia)) as G;
        simpl (bpow radix2 0) in G; simpl (2 ^ 100); lra | exact round_halftiny]. }
  (* divide *)
  { exact (proj1 (DI _ _ WN W1) (or_introl NN)). } { exact (proj1 (DI _ _ W1 WN) (or_intror NN)). }
  { exact (proj1 (proj2 (DI _ _ WI WI)) II II). }
  { exact (proj1 (proj2 (proj2 (DI _ _ WI Wm))) II Fm). }
  { exact (proj1 (proj2 (proj2 (proj2 (DI _ _ W1 WM)))) F1 IM). }
  { rewrite (proj1 (proj2 (proj2 (proj2 (proj2 (DI _ _ W1 Wz))))) F1 Fz r_mzero), Req_bool_false by (rewrite N1; lra).
    reflexivity. }
  { rewrite (proj1 (proj2 (proj2 (proj2 (proj2 (DI _ _ WZ WZ))))) FZ FZ r_pzero), Req_bool_true by exact r_pzero.
    reflexivity. }
  { exact A4. }
  { eapply (answer_zero _ (unlike pzero mtwo)); [apply (DI pzero mtwo);
    [apply FZ | apply Fm | exact FZ | exact Fm | rewrite r_mtwo; lra] | |]; rewrite r_mtwo, r_pzero;
      replace (0 / -2) with 0 by lra; [small | exact zero32]. }
  (* the root *)
  { exact (RN _ WN NN). } { exact RP. } { exact RM. } { apply (RB mone F0). rewrite r_mone. lra. }
  { eapply answer; [apply (RO four F4); rewrite r_four; lra | |]; rewrite r_four, sqrt4;
    [small | apply own32, (int32 2); lia]. }
  { exact A5. }
  { eapply (answer_zero _ (neg32 mzero)); [apply (RO mzero Fz); rewrite r_mzero; lra | |]; rewrite r_mzero, sqrt_0;
    [small | exact zero32]. }
  { apply RS. apply F3. }
  (* the comparison *)
  { exact (proj1 (proj1 (CO _ _ W2 WI))). } { exact (proj2 (proj1 (CO _ _ W2 WI))). }
  { apply (proj1 (proj2 (CO _ _ W1 W2))). left. rewrite N1, N2. split; [exact F1 | split; [exact F2 | lra]]. }
  { apply (proj1 (proj2 (CO _ _ WM W1))). right. left. split; [reflexivity | left; exact F1]. }
  { intro C. apply (proj1 (proj2 (CO _ _ W2 W1))) in C.
    destruct C as [(_ & _ & C) | [(C & _) | (_ & C)]]; [rewrite N1, N2 in C; lra | discriminate C | discriminate C]. }
  { apply (proj1 (proj2 (proj2 (CO _ _ Wz WZ)))). left. split; [exact Fz | split; [exact FZ | reflexivity]]. }
  { intro C. apply (proj1 (proj2 (proj2 (CO _ _ W1 W2)))) in C.
    destruct C as [(_ & _ & C) | (_ & C)]; [rewrite N1, N2 in C; lra | discriminate C]. }
  { apply (proj1 (proj2 (proj2 (proj2 (CO _ _ W2 W1))))). left. rewrite N1, N2.
    split; [exact F1 | split; [exact F2 | lra]]. }
  { intro C. apply (proj1 (proj2 (proj2 (proj2 (CO _ _ W1 W2))))) in C.
    destruct C as [(_ & _ & C) | [(C & _) | (_ & C)]]; [rewrite N1, N2 in C; lra | discriminate C | discriminate C]. }
  { apply (proj2 (proj2 (proj2 (proj2 (CO _ _ W1 WN))))). right. exact NN. }
  { intro C. apply (proj2 (proj2 (proj2 (proj2 (CO _ _ W1 W2))))) in C.
    destruct C as [C | C]; vm_compute in C; discriminate C. }
  (* sign *)
  { rewrite (proj1 (SI _ WN)). reflexivity. } { exact (proj1 (proj2 (SI _ WN)) NN). }
  { destruct (proj2 (proj2 (SI _ W1)) F1) as (A & B & _). split; [exact A | rewrite B, N1; lra]. }
  { destruct (proj2 (proj2 (SI _ WZ)) FZ) as (A & B & C).
    split; [split; [exact A | rewrite B, r_pzero; lra] | rewrite C; reflexivity]. }
  (* size *)
  { rewrite (proj1 (SZ _ WN)). reflexivity. } { exact (proj1 (proj2 (SZ _ WN)) NN). }
  { destruct (proj2 (proj2 (SZ _ Wm)) Fm) as (A & B & _). split; [exact A | rewrite B, r_mtwo, Rabs_left by lra; lra]. }
  { destruct (proj2 (proj2 (SZ _ Wz)) Fz) as (A & B & C).
    split; [split; [exact A | rewrite B, r_mzero; apply Rabs_R0] | exact C]. }
  (* to 64 bits *)
  { exact (HN _ WN NN). } { exact HP. } { exact HM. } { exact (proj1 (HF _ FT)). }
  { rewrite (proj1 (proj2 (HF _ FT))). exact NT. } { rewrite (proj2 (proj2 (HF _ Fz))). reflexivity. }
  (* to 32 bits *)
  { apply LN; [wide | nan]. } { exact LP. } { exact LM. }
  { eapply answer; [apply (LF tenth64); fin | |]; rewrite r_tenth64; [small | exact round_tenth]. }
  { eapply (answer_zero _ (neg64 halftiny64)); [apply (LF halftiny64); fin | |]; rewrite r_halftiny64;
      [rewrite Rabs_Ropp, Rabs_pos_eq by apply bpow_ge_0; pose proof (bpow_lt radix2 (-150) 0 ltac:(lia)) as G;
        simpl (bpow radix2 0) in G; simpl (2 ^ 100); lra |].
    rewrite round_NE_opp, round_halftiny. lra. }
  (* there and back *)
  { apply BK; [apply FS |]. intro C. vm_compute in C. discriminate C. }
  (* the rests *)
  { apply as_rest; [| lra]. pose proof (P1 _ _ FB F1 (proj1 A1)) as H. rewrite (proj2 A1), r_two24, N1 in H. exact H. }
  { apply as_rest; [| lra]. pose proof (P2 _ _ F1 FT (proj1 A2)) as H. rewrite (proj2 A2), N1, NT in H. exact H. }
  { apply as_rest; [| lra]. pose proof (P3 _ _ FT F3 (proj1 A3)) as H. rewrite (proj2 A3), N3, NT in H. apply H.
    right. rewrite Rabs_pos_eq by lra. apply Rle_trans with (bpow radix2 (-10)); [apply bpow_le; lia | simpl; lra]. }
  { apply as_rest; [| lra]. pose proof (P4 _ _ F1 F3 ltac:(rewrite N3; lra) (proj1 A4)) as H.
    rewrite (proj2 A4), N1, N3 in H. apply H.
    right. rewrite Rabs_pos_eq by lra. apply (bpow_le radix2 (-102) 0). lia. }
  { apply as_rest; [| lra]. pose proof (P5 _ F2 ltac:(rewrite N2; lra)) as H. rewrite (proj2 A5), N2 in H. apply H.
    right. rewrite Rabs_pos_eq by lra. apply Rle_trans with (bpow radix2 0); [apply bpow_le; lia | simpl; lra]. }
Qed.
Print Assumptions ex_BASIC32.
