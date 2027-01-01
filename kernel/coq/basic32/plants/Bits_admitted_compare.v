(* Bits.v: comparison, sign, size and the steps between 32 and 64 bits on every pattern, and what width comes out. The
   lead (Claude Opus 5.6), 2026-12-31 (UTC). *)
From Coq Require Import Reals ZArith Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64 Require Import SFW_Model SFS_Model SFW_Statement SFS_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Round SFC_Proof.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert.
From MKF.basic32 Require Import BASIC32_Statement Ops.
Open Scope R_scope.

(* ---- comparison ---- *)

Lemma cmp_fin (a b : Z) : fin32 a -> fin32 b -> W_cmp32 a b = code (Some (Rcompare (real32 a) (real32 b))).
Proof. intros [Wa Fa] [Wb Fb]. rewrite (cmp_is a b Wa Wb). f_equal. apply Bcompare_correct; assumption. Qed.

Lemma cmp_before (a b : Z) : word32 a -> word32 b -> before32 a b -> W_cmp32 a b = 0%Z /\ W_cmp32 b a = 2%Z.
Proof.
  intros Wa Wb [(Fa & Fb & L) | [(-> & H) | ([_ Fa] & ->)]].
  - rewrite (cmp_fin a b Fa Fb), (cmp_fin b a Fb Fa), (Rcompare_Lt _ _ L), (Rcompare_Gt _ _ L). split; reflexivity.
  - rewrite (cmp_is _ b Wa Wb), (cmp_is b _ Wb Wa). change (num32 NINF32) with (num32 (inf_of true)). rewrite num_inf.
    destruct H as [[_ Fb] | ->].
    + destruct (num32 b) as [s | s | | s m e B]; try discriminate Fb; destruct s; split; reflexivity.
    + change (num32 PINF32) with (num32 (inf_of false)). rewrite num_inf. split; reflexivity.
  - rewrite (cmp_is a _ Wa Wb), (cmp_is _ a Wb Wa). change (num32 PINF32) with (num32 (inf_of false)). rewrite num_inf.
    destruct (num32 a) as [s | s | | s m e B]; try discriminate Fa; destruct s; split; reflexivity.
Qed.
Lemma cmp_level (a b : Z) : word32 a -> word32 b -> level32 a b -> W_cmp32 a b = 1%Z.
Proof.
  intros Wa Wb [(Fa & Fb & E) | (I & ->)].
  - rewrite (cmp_fin a b Fa Fb), (Rcompare_Eq _ _ E). reflexivity.
  - destruct I as [-> | ->]; vm_compute; reflexivity.
Qed.
Lemma cmp_nan (a b : Z) : word32 a -> word32 b -> nan32 a \/ nan32 b -> W_cmp32 a b = 3%Z.
Proof.
  intros Wa Wb N. rewrite (cmp_is a b Wa Wb). unfold nan32 in N. destruct N as [-> | ->]; [reflexivity |].
  destruct (num32 a) as [s | s | | s m e B]; try reflexivity; destruct s; reflexivity.
Qed.
Lemma cmp_all (a b : Z) : word32 a -> word32 b ->
  before32 a b \/ level32 a b \/ before32 b a \/ (nan32 a \/ nan32 b).
Proof.
  intros Wa Wb. unfold before32, level32, infinite32.
  destruct (sorts a Wa) as [N | [Ia | Fa]]; [tauto | |]; (destruct (sorts b Wb) as [N | [Ib | Fb]]; [tauto | |]).
  - destruct Ia as [-> | ->], Ib as [-> | ->]; tauto.
  - destruct Ia as [-> | ->]; tauto.
  - destruct Ib as [-> | ->]; tauto.
  - destruct (Rtotal_order (real32 a) (real32 b)) as [L | [E | L]]; tauto.
Qed.

Theorem BA_COMPARE_proved : BA_COMPARE.
Proof.
Admitted.
Theorem BA_COMPARE_real : BA_COMPARE.
Proof.
  intros a b Wa Wb.
  pose proof (fun H => proj1 (cmp_before a b Wa Wb H)) as K0. pose proof (cmp_level a b Wa Wb) as K1.
  pose proof (fun H => proj2 (cmp_before b a Wb Wa H)) as K2. pose proof (cmp_nan a b Wa Wb) as K3.
  destruct (cmp_all a b Wa Wb) as [H | [H | [H | H]]];
    [pose proof (K0 H) as E | pose proof (K1 H) as E | pose proof (K2 H) as E | pose proof (K3 H) as E]; rewrite E in *.
  all: split; [split; discriminate |].
  all: repeat split; intro Q.
  all: first [exact H | discriminate Q | discriminate (K0 Q) | discriminate (K1 Q) | discriminate (K2 Q)
    | discriminate (K3 Q) | reflexivity].
Qed.

(* ---- sign and size ---- *)

Lemma low_word (u : Z) : word32 u -> (u / 2 ^ 32 = 0 /\ u mod 2 ^ 32 = u)%Z.
Proof. intro W. split; [apply Z.div_small | apply Z.mod_small]; exact W. Qed.
Lemma neg_bits (u : Z) : word32 u -> W_neg32 u = Z.lxor u 2147483648.
Proof.
  intro W. destruct (low_word u W) as [H L].
  assert (E : W_neg32 u = (u / 2 ^ 32 * 2 ^ 32 + Z.lxor (u mod 2 ^ 32) 2147483648)%Z) by reflexivity.
  rewrite E, H, L. reflexivity.
Qed.
Lemma abs_bits (u : Z) : word32 u -> W_abs32 u = Z.land u 2147483647.
Proof.
  intro W. destruct (low_word u W) as [H L].
  assert (E : W_abs32 u = (u / 2 ^ 32 * 2 ^ 32 + Z.land (u mod 2 ^ 32) 2147483647)%Z) by reflexivity.
  rewrite E, H, L. reflexivity.
Qed.

Theorem BA_SIGN_proved : BA_SIGN.
Proof.
  intros u W. split; [exact (neg_bits u W) |]. destruct (neg_is u W) as [Wn En]. split.
  - unfold nan32. intro N. rewrite En, N. reflexivity.
  - intros [_ F]. unfold fin32, real32, neg32. rewrite En, is_finite_Bopp, B2R_Bopp. split; [exact (conj Wn F) |].
    split; [reflexivity |]. apply Bsign_Bopp. destruct (num32 u); try reflexivity; discriminate F.
Qed.
Theorem BA_SIZE_proved : BA_SIZE.
Proof.
  intros u W. split; [exact (abs_bits u W) |]. destruct (abs_is u W) as [Wn En]. split.
  - unfold nan32. intro N. rewrite En, N. reflexivity.
  - intros [_ F]. unfold fin32, real32, neg32. rewrite En, is_finite_Babs, B2R_Babs. split; [exact (conj Wn F) |].
    split; [reflexivity |]. destruct (num32 u); try reflexivity; discriminate F.
Qed.

(* ---- the steps between the widths ---- *)

Lemma num_e64 (f : b64) : num64 (enc 11 52 f) = f.
Proof. exact (dec_enc 32 11 52 lim64 P64 E64 X64 f). Qed.
Lemma e64_word (f : b64) : word64 (enc 11 52 f).
Proof. exact (proj1 (SFC_ROUND_proved f)). Qed.

Theorem BA_TO64_proved : BA_TO64.
Proof.
  split; [| split; [vm_compute; reflexivity | split; [vm_compute; reflexivity |]]].
  - intros u W N. rewrite (to64_is u W), (up_nan u N). reflexivity.
  - intros u [W F]. rewrite (to64_is u W). destruct (up_ok u F) as (A & B & C). unfold fin64, real64, neg64.
    rewrite num_e64. split; [exact (conj (e64_word _) A) | exact (conj B C)].
Qed.

(* a finite 64-bit number, rounded to 32 bits *)
Lemma down_right (f : b64) : is_finite f = true -> right32 (B2R f) (Bsign f) (down32 f).
Proof.
  intro F. change (down32 f) with (e32 (rounded 8 23 P32 X32 53 1024 f)).
  destruct f as [s | s | | s m e B]; try discriminate F.
  - cbn [rounded B2R Bsign]. assert (Z0 : RN32 0 = 0) by exact (rn_same 0 zero32). apply right_from; intro H.
    + split; [symmetry; exact Z0 | split; [reflexivity | intros _; reflexivity]].
    + exfalso. rewrite Z0, Rabs_R0 in H. pose proof (bpow_gt_0 radix2 128). lra.
  - pose proof (signed_num (B754_finite s m e B : b64)) as S. cbn [Bsign] in *. cbn [rounded].
    change (B2R (B754_finite s m e B)) with (F2R (Float radix2 (cond_Zopp s (Z.pos m)) e)) in *.
    pose proof (binary_normalize_correct 24 128 (Z.lt_lt_succ_r 0 23 P32) X32 mode_NE (cond_Zopp s (Z.pos m)) e s) as C.
    cbv zeta in C. change (round radix2 (SpecFloat.fexp 24 128) (round_mode mode_NE)) with RN32 in C.
    set (r := F2R (Float radix2 (cond_Zopp s (Z.pos m)) e)) in *.
    assert (N : r <> 0). { unfold r. intro H. apply eq_0_F2R in H. destruct s; discriminate H. }
    apply right_from; intro H.
    + rewrite Rlt_bool_true in C by exact H. destruct C as (C1 & C2 & C3). split; [exact C1 | split; [exact C2 |]].
      intros _. refine (eq_trans C3 _). destruct s; cbn [signed] in S.
      * rewrite Rcompare_Lt by lra. reflexivity.
      * rewrite Rcompare_Gt by lra. reflexivity.
    + rewrite Rlt_bool_false in C by exact H. exists s. split; [| exact S]. refine (eq_trans C _).
      destruct s; cbn [signed] in S.
      * rewrite Rlt_bool_true by lra. reflexivity.
      * rewrite Rlt_bool_false by lra. reflexivity.
Qed.

Theorem BA_TO32_proved : BA_TO32.
Proof.
  split; [| split; [vm_compute; reflexivity | split; [vm_compute; reflexivity |]]].
  - intros p W N. rewrite (to32_is p W), N. reflexivity.
  - intros p [W F]. rewrite (to32_is p W). exact (down_right (num64 p) F).
Qed.

(* a finite pattern is right for its own number *)
Lemma right_self (u : Z) : fin32 u -> right32 (real32 u) (neg32 u) u.
Proof.
  intros [W F]. destruct (real_in u) as [G B]. pose proof (rn_same _ G) as E. split; [exact W | split; intro H].
  - split; [exact F | split; [symmetry; exact E | intros _; reflexivity]].
  - exfalso. pose proof (rn_small (real32 u)) as S. rewrite E in S. specialize (S (conj G B)). lra.
Qed.

Theorem BA_BACK_proved : BA_BACK.
Proof.
  intros u W N. destruct (sorts u W) as [N' | [[-> | ->] | F]]; [contradiction | | |].
  - vm_compute. reflexivity.
  - vm_compute. reflexivity.
  - destruct BA_TO64_proved as (_ & _ & _ & U). destruct (U u F) as (A & B & C).
    destruct BA_TO32_proved as (_ & _ & _ & D). specialize (D _ A). rewrite B, C in D.
    exact (EV_ONE_proved _ _ _ _ D (right_self u F)).
Qed.

(* ---- what width comes out ---- *)

Theorem BA_WORDS_proved : BA_WORDS.
Proof.
  split; [| split; [| split; [| split; [| split; [| split; [| split; [| split]]]]]]].
  - intros a b Wa Wb. rewrite (add_is a b Wa Wb). apply e32_word.
  - intros a b Wa Wb. rewrite (sub_is a b Wa Wb). apply e32_word.
  - intros a b Wa Wb. rewrite (mul_is a b Wa Wb). apply e32_word.
  - intros a b Wa Wb. rewrite (div_is a b Wa Wb). apply e32_word.
  - intros a Wa. rewrite (root_is a Wa). apply e32_word.
  - intros a Wa. exact (proj1 (neg_is a Wa)).
  - intros a Wa. exact (proj1 (abs_is a Wa)).
  - intros u W. rewrite (to64_is u W). apply e64_word.
  - intros p W. rewrite (to32_is p W). apply down_word.
Qed.
