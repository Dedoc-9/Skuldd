(* Ops.v: each operation of BASIC32_Statement.v is Flocq's operation of that name on the numbers of the patterns, and
   what a finite result says about the true value. The assistant (Claude Opus 5.6), 2026-12-31 (UTC), after the owner's
   sha256 of the statement (ec54226d...). *)
From Coq Require Import Reals ZArith Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.sf64 Require Import SFW_Model SFS_Model SFM_Model SFQ_Model SFW_Statement SFS_Statement SFM_Statement
  SFQ_Statement.
From MKF.sf64 Require SFA_Main SFS_Main SFS_Norm SFM_Proof SFQ_Proof.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Round SFC_Proof.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert.
From MKF.basic32 Require Import BASIC32_Statement.
Open Scope R_scope.

#[export] Instance i24 : Prec_gt_0 24 := eq_refl.
#[export] Instance v32 : Valid_exp fexp32 := FLT_exp_valid (-149) 24.

Definition b32 : Set := binary_float 24 128.
Definition G32 : Prec_gt_0 24 := Z.lt_lt_succ_r 0 23 P32.
(* the pattern of a number *)
Definition e32 (f : b32) : Z := enc 8 23 f.

Lemma num_e32 (f : b32) : num32 (e32 f) = f.
Proof. exact (dec_enc 32 8 23 lim32 P32 E32 X32 f). Qed.
Lemma e32_word (f : b32) : word32 (e32 f).
Proof. exact (SFS_Norm.enc_range 32 8 23 lim32 P32 E32 X32 f). Qed.

(* ---- the operations ---- *)

Lemma add_is (a b : Z) : word32 a -> word32 b ->
  W_add32 a b = e32 (@Bplus 24 128 G32 X32 mode_NE (num32 a) (num32 b)).
Proof. exact (SFA_Main.add_right 32 8 23 lim32 P32 E32 X32 honest32 a b SFA_Main.fair_model32). Qed.
Lemma sub_is (a b : Z) : word32 a -> word32 b ->
  W_sub32 a b = e32 (@Bminus 24 128 G32 X32 mode_NE (num32 a) (num32 b)).
Proof. exact (SFS_Main.sub_at 32 8 23 lim32 P32 E32 X32 honest32 SFA_Main.fair_model32 a b). Qed.
Lemma mul_is (a b : Z) : word32 a -> word32 b ->
  W_mul32 a b = e32 (@Bmult 24 128 G32 X32 mode_NE (num32 a) (num32 b)).
Proof.
  exact (SFM_Proof.mul_at 32 8 23 lim32 ltac:(split; [lia | reflexivity]) P32 E32 X32 honest32
    SFA_Main.fair_model32 a b).
Qed.
Lemma div_is (a b : Z) : word32 a -> word32 b ->
  W_div32 a b = e32 (@Bdiv 24 128 G32 X32 mode_NE (num32 a) (num32 b)).
Proof. exact (SFQ_Proof.div_at 32 8 23 lim32 P32 E32 X32 honest32 SFA_Main.fair_model32 a b). Qed.
Lemma root_is (a : Z) : word32 a -> W_root32 a = e32 (@Bsqrt 24 128 G32 X32 mode_NE (num32 a)).
Proof. exact (SFQ_Proof.root_at 32 8 23 lim32 P32 E32 X32 honest32 SFA_Main.fair_model32 a). Qed.
Lemma cmp_is (a b : Z) : word32 a -> word32 b -> W_cmp32 a b = code (Bcompare (num32 a) (num32 b)).
Proof. exact (SFS_Main.cmp_at 32 8 23 lim32 P32 E32 X32 a b). Qed.
Lemma neg_is (a : Z) : word32 a -> word32 (W_neg32 a) /\ num32 (W_neg32 a) = Bopp (num32 a).
Proof. exact (SFS_Main.neg_at 32 8 23 lim32 P32 E32 X32 a). Qed.
Lemma abs_is (a : Z) : word32 a -> word32 (W_abs32 a) /\ num32 (W_abs32 a) = Babs (num32 a).
Proof. exact (SFS_Main.abs_at 32 8 23 lim32 P32 E32 X32 a). Qed.
Lemma to64_is (u : Z) : word32 u -> W_to64 u = enc 11 52 (up32 u).
Proof. exact (SFS_Main.widen_at 32 8 23 lim32 P32 E32 X32 11 52 lim64 P64 X64 honest32 SFA_Main.fair_model32 u). Qed.
Lemma to32_is (p : Z) : word64 p -> W_to32 p = down32 (num64 p).
Proof.
  exact (SFS_Main.narrow_at 32 11 52 lim64 P64 E64 X64 8 23 lim32 P32 X32 honest32 SFA_Main.fair_model32
    ltac:(discriminate) p).
Qed.

(* ---- the numbers of the named patterns ---- *)

Lemma num_inf (s : bool) : num32 (inf_of s) = B754_infinity s.
Proof. destruct s; vm_compute; reflexivity. Qed.
Lemma num_zero (s : bool) : num32 (zero_of s) = B754_zero s.
Proof. destruct s; vm_compute; reflexivity. Qed.
Lemma e32_nan : e32 B754_nan = QNAN32.
Proof. reflexivity. Qed.
Lemma e32_inf (s : bool) : e32 (B754_infinity s) = inf_of s.
Proof. destruct s; reflexivity. Qed.
Lemma e32_zero (s : bool) : e32 (B754_zero s) = zero_of s.
Proof. destruct s; reflexivity. Qed.
Lemma inf_word (s : bool) : word32 (inf_of s).
Proof. apply is_word. destruct s; vm_compute; split; congruence. Qed.
Lemma inf_is (u : Z) : infinite32 u -> u = inf_of (neg32 u) /\ num32 u = B754_infinity (neg32 u).
Proof. intros [-> | ->]; vm_compute; split; reflexivity. Qed.
Lemma inf_two (s t : bool) : (inf_of s =? inf_of t)%Z = Bool.eqb s t.
Proof. destruct s, t; reflexivity. Qed.

(* every pattern is one of three *)
Lemma sorts (u : Z) : word32 u -> nan32 u \/ infinite32 u \/ fin32 u.
Proof.
  intro W. destruct (kinds u W) as [N _ | E _ | E _ | _ F _ _ | a _ _ F _ _]; [left; exact N | | | |].
  - right. left. left. exact E.
  - right. left. right. exact E.
  - right. right. exact (conj W F).
  - right. right. exact (conj W F).
Qed.

(* ---- the threshold of overflow, for any real number ---- *)

Lemma fits (r : R) : Rabs r < OVF32 -> Rabs (RN32 r) < bpow radix2 128.
Proof.
  intro H. rewrite <- (round_NE_abs radix2 fexp32 r). exact (Rle_lt_trans _ _ _ (rn32_below (Rabs r) H) fmax_lt).
Qed.
Lemma over (r : R) : OVF32 <= Rabs r -> bpow radix2 128 <= Rabs (RN32 r).
Proof. intro H. rewrite <- (round_NE_abs radix2 fexp32 r), <- ovf_up. exact (rn_le _ _ H). Qed.

(* the sign bit s may stand before the number r *)
Definition signed (s : bool) (r : R) : Prop := if s then r <= 0 else 0 <= r.
Lemma signed_num {p e : Z} (f : binary_float p e) : signed (Bsign f) (B2R f).
Proof.
  destruct f as [s | s | | s m x B]; try (destruct s; exact (Rle_refl 0)); [exact (Rle_refl 0) |].
  destruct s; cbn [signed Bsign B2R].
  - left. apply F2R_lt_0. reflexivity.
  - left. apply F2R_gt_0. reflexivity.
Qed.
Lemma signed_mul (s t : bool) (x y : R) : signed s x -> signed t y -> signed (xorb s t) (x * y).
Proof. destruct s, t; cbn [signed xorb]; intros H K; nra. Qed.
Lemma signed_inv (s : bool) (y : R) : signed s y -> y <> 0 -> signed s (/ y).
Proof.
  destruct s; cbn [signed]; intros H N; left.
  - apply Rinv_lt_0_compat. lra.
  - apply Rinv_0_lt_compat. lra.
Qed.

(* what Flocq's theorems say of a result f, and what right32 asks of its pattern *)
Lemma right_from (r : R) (s : bool) (f : b32) :
  (Rabs (RN32 r) < bpow radix2 128 -> B2R f = RN32 r /\ is_finite f = true /\ (RN32 r = 0 -> Bsign f = s)) ->
  (bpow radix2 128 <= Rabs (RN32 r) -> exists t : bool, B2SF f = SpecFloat.S754_infinity t /\ signed t r) ->
  right32 r s (e32 f).
Proof.
  intros A B. split; [apply e32_word |]. unfold real32, neg32. rewrite num_e32. split; intro H.
  - destruct (A (fits r H)) as (V & F & S). split; [exact F | split; [exact V | exact S]].
  - destruct (B (over r H)) as (t & E & S). destruct f as [t' | t' | | t' m e K]; try discriminate E. injection E as ->.
    f_equal. unfold OVF32 in H. pose proof (bpow_lt radix2 103 128 eq_refl) as P. destruct t; cbn [signed] in S.
    + symmetry. apply Rlt_bool_true. destruct S as [S | S]; [exact S | exfalso; rewrite S, Rabs_R0 in H; lra].
    + symmetry. apply Rlt_bool_false. exact S.
Qed.

(* ---- a pattern for a real number of the format ---- *)

Lemma pattern_of (v : R) : format32 v -> Rabs v < bpow radix2 128 -> exists t : Z, fin32 t /\ real32 t = v.
Proof.
  intros F L. set (m := Ztrunc (scaled_mantissa radix2 fexp32 v)). set (e := cexp radix2 fexp32 v).
  assert (V : v = F2R (Float radix2 m e)) by exact F.
  pose proof (binary_normalize_correct 24 128 G32 X32 mode_NE m e false) as C. cbv zeta in C.
  change (round radix2 (SpecFloat.fexp 24 128) (round_mode mode_NE)) with RN32 in C.
  rewrite <- V, (rn_same v F), (Rlt_bool_true _ _ L) in C. destruct C as (C1 & C2 & _).
  exists (e32 (binary_normalize 24 128 G32 X32 mode_NE m e false)). unfold fin32, real32. rewrite num_e32.
  split; [split; [apply e32_word | exact C2] | exact C1].
Qed.
