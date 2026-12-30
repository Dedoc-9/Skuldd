(* Convert.v: the two conversions at the ends of a text, and what one text needs. Every binary32 number is a binary64
   number (up_ok), and a result that is a binary32 number not above the largest one keeps its value and its sign
   (down_ok). So a binary64 result that is finite and has the rounded value of r gives the pattern that is right for r
   (right_of), and one beside r gives a pattern beside r (beside_of). Then a few facts on rounding to a binary32 number:
   what rounds to a finite number is below the threshold of overflow (rn_small), and what rounds to zero is at most half
   the smallest number (rn_zero). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFS_Statement.
From MKF.sf64 Require SFS_Norm.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Round SFC_Proof.
From MKF.raise32 Require Import Round64.
From MKF.raise32 Require OneRound.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number.
Open Scope R_scope.

(* ---- rounding a number that the other format holds changes nothing ---- *)

Lemma rounded_fin (eb fb : Z) (Hfb : (0 < fb)%Z) (Hmax : (fb + 1 < 2 ^ (eb - 1))%Z) (prec emax : Z)
  (x : binary_float prec emax) : is_finite x = true -> Rabs (B2R x) < bpow radix2 (2 ^ (eb - 1)) ->
  generic_format radix2 (SpecFloat.fexp (fb + 1) (2 ^ (eb - 1))) (B2R x) ->
  is_finite (rounded eb fb Hfb Hmax prec emax x) = true /\ B2R (rounded eb fb Hfb Hmax prec emax x) = B2R x /\
  Bsign (rounded eb fb Hfb Hmax prec emax x) = Bsign x.
Proof.
  destruct x as [s | s | | s m e B]; try discriminate; [intros _ _ _; repeat split |].
  intros _ L G. cbn [rounded]. cbn [B2R Bsign] in *.
  pose proof (binary_normalize_correct (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax mode_NE
    (cond_Zopp s (Z.pos m)) e s) as C. cbv zeta in C.
  match type of C with context [round radix2 ?f ?r ?v] =>
    assert (E : round radix2 f r v = v) by (apply round_generic; [apply valid_rnd_round_mode | exact G]) end.
  rewrite E in C. rewrite Rlt_bool_true in C by exact L. destruct C as (C1 & C2 & C3).
  split; [exact C2 | split; [exact C1 |]]. rewrite C3. destruct s.
  - rewrite Rcompare_Lt; [reflexivity |]. apply F2R_lt_0. reflexivity.
  - rewrite Rcompare_Gt; [reflexivity |]. apply F2R_gt_0. reflexivity.
Qed.

Lemma fmax_is : bpow radix2 128 - bpow radix2 (128 - 24) = FMAX32.
Proof.
  unfold FMAX32. change (128 - 24)%Z with 104%Z. replace (bpow radix2 128) with (bpow radix2 24 * bpow radix2 104).
  - ring.
  - rewrite <- bpow_plus. reflexivity.
Qed.

Lemma b32_in (f : binary_float 24 128) : finite32 (B2R f).
Proof.
  split; [exact (generic_format_B2R 24 128 f) |]. rewrite <- fmax_is.
  exact (abs_B2R_le_emax_minus_prec 24 128 _ f).
Qed.
Lemma real_in (u : Z) : finite32 (real32 u).
Proof. exact (b32_in (num32 u)). Qed.

Lemma up_ok (u : Z) : is_finite (num32 u) = true ->
  is_finite (up32 u) = true /\ B2R (up32 u) = real32 u /\ Bsign (up32 u) = neg32 u.
Proof.
  intros F. destruct (b32_in (num32 u)) as [G B]. apply (rounded_fin 11 52 P64 X64 24 128 (num32 u) F).
  - apply Rle_lt_trans with (1 := B). apply Rlt_trans with (1 := fmax_lt). apply bpow_lt. reflexivity.
  - exact (f32_64 _ G).
Qed.
Lemma up_nan (u : Z) : num32 u = B754_nan -> up32 u = B754_nan.
Proof. intro E. exact (f_equal (fun z : binary_float 24 128 => rounded 11 52 P64 X64 24 128 z) E). Qed.
Lemma up_inf (u : Z) (s : bool) : num32 u = B754_infinity s -> up32 u = B754_infinity s.
Proof. intro E. exact (f_equal (fun z : binary_float 24 128 => rounded 11 52 P64 X64 24 128 z) E). Qed.

Lemma down_is (f : b64) : num32 (down32 f) = rounded 8 23 P32 X32 53 1024 f.
Proof. exact (dec_enc 32 8 23 lim32 P32 E32 X32 (rounded 8 23 P32 X32 53 1024 f)). Qed.
Lemma down_word (f : b64) : word32 (down32 f).
Proof. exact (SFS_Norm.enc_range 32 8 23 lim32 P32 E32 X32 (rounded 8 23 P32 X32 53 1024 f)). Qed.

Lemma down_ok (f : b64) : is_finite f = true -> finite32 (B2R f) ->
  fin32 (down32 f) /\ real32 (down32 f) = B2R f /\ neg32 (down32 f) = Bsign f.
Proof.
  intros F [G B]. unfold fin32, real32, neg32. rewrite down_is.
  destruct (rounded_fin 8 23 P32 X32 53 1024 f F (Rle_lt_trans _ _ _ B fmax_lt) G) as (A1 & A2 & A3).
  split; [exact (conj (down_word f) A1) | exact (conj A2 A3)].
Qed.
(* a positive number from 2^128 on becomes plus infinity *)
Lemma down_over (f : b64) : is_finite f = true -> Bsign f = false -> format32 (B2R f) -> bpow radix2 128 <= B2R f ->
  down32 f = PINF32.
Proof.
  destruct f as [s | s | | s m e B]; try discriminate.
  - intros _ _ _ H. exfalso. pose proof (bpow_gt_0 radix2 128) as P. apply (Rlt_not_le _ _ P). exact H.
  - intros _ S G H. cbn [Bsign] in S. subst s. unfold down32. cbn [rounded]. cbn [B2R] in G, H.
    pose proof (binary_normalize_correct (23 + 1) (2 ^ (8 - 1)) (Z.lt_lt_succ_r 0 23 P32) X32 mode_NE
      (cond_Zopp false (Z.pos m)) e false) as C. cbv zeta in C.
    match type of C with context [round radix2 ?f ?r ?v] =>
      assert (E : round radix2 f r v = v) by (apply round_generic; [apply valid_rnd_round_mode | exact G]) end.
    rewrite E in C. rewrite Rlt_bool_false in C.
    + rewrite Rlt_bool_false in C by (apply Rle_trans with (2 := H); apply bpow_ge_0).
      match goal with |- enc 8 23 ?z = _ => destruct z as [s' | s' | | s' m' e' B'] end; try discriminate C.
      injection C as C. subst s'. reflexivity.
    + apply Rle_trans with (1 := H). apply Rle_abs.
Qed.

(* ---- rounding to a binary32 number ---- *)

Lemma rn_le (a b : R) : a <= b -> RN32 a <= RN32 b.
Proof. intro H. apply round_le; [apply FLT_exp_valid; reflexivity | apply valid_rnd_N | exact H]. Qed.
Lemma rn_same (v : R) : format32 v -> RN32 v = v.
Proof. intro F. apply round_generic; [apply valid_rnd_N | exact F]. Qed.
Lemma zero32 : format32 0.
Proof. apply generic_format_0. Qed.

Lemma ovf_up : RN32 OVF32 = bpow radix2 128.
Proof. rewrite <- (T32_proof OVF32 ovf_format64). exact narrow_sharp. Qed.

Lemma rn_small (r : R) : finite32 (RN32 r) -> Rabs r < OVF32.
Proof.
  intros [_ H]. destruct (Rlt_or_le (Rabs r) OVF32) as [L | L]; [exact L | exfalso].
  rewrite <- (round_NE_abs radix2 fexp32 r) in H. pose proof (rn_le _ _ L) as M. rewrite ovf_up in M.
  pose proof fmax_lt. lra.
Qed.

Lemma next_zero : succ radix2 fexp32 0 = bpow radix2 (-149).
Proof. rewrite succ_0. apply ulp_FLT_0. reflexivity. Qed.
Lemma half_unit : bpow radix2 (-149) / 2 = bpow radix2 (-150).
Proof. change (-149)%Z with (-150 + 1)%Z. rewrite bpow_plus. change (bpow radix2 1) with 2. field. Qed.

Lemma rn_zero (r : R) : RN32 r = 0 -> Rabs r <= bpow radix2 (-150).
Proof.
  intro H. pose proof (OneRound.around r) as A. rewrite H, next_zero in A. unfold pred in A.
  rewrite Ropp_0, next_zero in A. rewrite <- half_unit. apply Rabs_le. lra.
Qed.
Lemma rn_tiny (r : R) : 0 < r < bpow radix2 (-150) -> RN32 r = 0.
Proof.
  intros [A B]. apply OneRound.near_f; [exact zero32 |]. unfold pred. rewrite Ropp_0, next_zero.
  rewrite <- half_unit in B. pose proof (bpow_gt_0 radix2 (-149)). lra.
Qed.

(* ---- what one text needs ---- *)

Lemma right_of (r : R) (s : bool) (f : b64) : is_finite f = true -> B2R f = RN32 r -> finite32 (B2R f) ->
  (RN32 r = 0 -> neg32 (down32 f) = s) -> right32 r s (down32 f).
Proof.
  intros F V I S. destruct (down_ok f F I) as ([W G] & E & _). split; [exact W | split].
  - intros _. split; [exact G | split; [rewrite E; exact V | exact S]].
  - intro L. exfalso. rewrite V in I. pose proof (rn_small r I). lra.
Qed.

Lemma faithful_same (r v : R) : faithful32 r v -> format32 r -> v = r.
Proof. intros [-> | ->] F; apply round_generic; try exact F; typeclasses eauto. Qed.
Lemma beside_of (r : R) (f : b64) : is_finite f = true -> finite32 (B2R f) -> faithful32 r (B2R f) ->
  beside32 r (down32 f).
Proof.
  intros F I H. destruct (down_ok f F I) as (G & E & _). split; [exact G |]. rewrite E.
  split; [exact H | exact (faithful_same r _ H)].
Qed.

(* the infinity that is right from the threshold of overflow on *)
Lemma right_over (r : R) (s : bool) : OVF32 <= r -> right32 r s PINF32.
Proof.
  intro H. assert (P : 0 < r).
  { apply Rlt_le_trans with (2 := H). unfold OVF32. pose proof (bpow_lt radix2 103 128 eq_refl). lra. }
  split; [apply is_word; unfold PINF32; lia | rewrite Rabs_pos_eq by lra; split; [intro L; lra |]].
  intros _. rewrite Rlt_bool_false by lra. vm_compute. reflexivity.
Qed.
