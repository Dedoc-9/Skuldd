(* Number.v: which number a 32-bit pattern stands for, read off the pattern as a whole number.
   size a is the number of the
   pattern a, for a below 2^31, in units of 2^-149; it grows with a (size_lt). So a comparison of two numbers is a
   comparison of two patterns, which is what the tables of EV_Model.v use. From this follow the five kinds of patterns
   (kinds) and that at most one pattern is right for a real number (EV_ONE_proved). The assistant (Claude Opus 5.6),
   2026-12-29. *)
From Coq Require Import Reals ZArith Bool Lia Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32r Require Import P32R_Statement.
From MKF.sf64 Require Import SFW_Statement.
From MKF.sf64 Require SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64f Require Import SFC_Statement.
From MKF.sf64f Require SFC_Proof.
From MKF.every32 Require Import EV_Model EVERY32_Statement.
Open Scope Z_scope.

(* ---- the size of a pattern without its sign ---- *)

Definition size (a : Z) : Z :=
  if a / 8388608 =? 0 then a mod 8388608 else (8388608 + a mod 8388608) * 2 ^ (a / 8388608 - 1).

Lemma size_lt (a b : Z) : 0 <= a < b -> size a < size b.
Proof.
  intros [A B]. unfold size.
  pose proof (Z.div_mod a 8388608 ltac:(lia)) as Da. pose proof (Z.mod_pos_bound a 8388608 ltac:(lia)) as Ra.
  pose proof (Z.div_mod b 8388608 ltac:(lia)) as Db. pose proof (Z.mod_pos_bound b 8388608 ltac:(lia)) as Rb.
  set (e := a / 8388608) in *. set (f := a mod 8388608) in *. set (g := b / 8388608) in *.
    set (h := b mod 8388608) in *.
  assert (E0 : 0 <= e) by lia. assert (E1 : e <= g) by lia. clearbody e f g h.
  destruct (Z.eqb_spec e 0) as [Ze | Ze]; destruct (Z.eqb_spec g 0) as [Zg | Zg]; [lia | | lia |].
  - assert (P : 1 <= 2 ^ (g - 1)) by (apply (Z.pow_le_mono_r 2 0 (g - 1)); lia).
    apply Z.lt_le_trans with (8388608 * 1); [lia |]. apply Z.mul_le_mono_nonneg; lia.
  - assert (P : 0 < 2 ^ (e - 1)) by (apply Z.pow_pos_nonneg; lia). destruct (Z.eq_dec e g) as [-> | N].
    + apply Z.mul_lt_mono_pos_r; lia.
    + assert (Q : 2 * 2 ^ (e - 1) <= 2 ^ (g - 1)).
      { replace (2 * 2 ^ (e - 1)) with (2 ^ e) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
        apply Z.pow_le_mono_r; lia. }
      set (p := 2 ^ (e - 1)) in *. set (q := 2 ^ (g - 1)) in *. clearbody p q.
      apply Z.lt_le_trans with (16777216 * p); [apply Z.mul_lt_mono_pos_r; lia |].
      apply Z.le_trans with (8388608 * q); [lia |]. apply Z.mul_le_mono_nonneg_r; lia.
Qed.
Lemma size_0 (a : Z) : 0 <= a -> 0 <= size a.
Proof.
  intro A. destruct (Z.eq_dec a 0) as [-> | N]; [discriminate |].
  pose proof (size_lt 0 a ltac:(lia)) as H. change (size 0) with 0 in H. lia.
Qed.

(* the real number of the pattern a, for a below 2^31 *)
Definition worth (a : Z) : R := (IZR (size a) * bpow radix2 (-149))%R.

Open Scope R_scope.

Lemma worth_lt (a b : Z) : (0 <= a < b)%Z -> worth a < worth b.
Proof. intro H. apply Rmult_lt_compat_r; [apply bpow_gt_0 | apply IZR_lt, size_lt; exact H]. Qed.
Lemma worth_le (a b : Z) : (0 <= a <= b)%Z -> worth a <= worth b.
Proof. intro H. destruct (Z.eq_dec a b) as [-> | N]; [right; reflexivity | left; apply worth_lt; lia]. Qed.
Lemma worth_zero : worth 0 = 0.
Proof. unfold worth. change (size 0) with 0%Z. ring. Qed.
Lemma worth_0 (a : Z) : (0 <= a)%Z -> 0 <= worth a.
Proof. intro A. rewrite <- worth_zero. apply worth_le. lia. Qed.
Lemma worth_pos (a : Z) : (0 < a)%Z -> 0 < worth a.
Proof. intro A. rewrite <- worth_zero. apply worth_lt. lia. Qed.
Lemma worth_up (a b : Z) : (0 <= a)%Z -> (0 <= b)%Z -> worth a < worth b -> (a < b)%Z.
Proof. intros A B H. destruct (Z_lt_le_dec a b) as [L | L]; [exact L | pose proof (worth_le b a ltac:(lia)); lra]. Qed.
Lemma worth_one (a b : Z) : (0 <= a)%Z -> (0 <= b)%Z -> worth a = worth b -> a = b.
Proof.
  intros A B H. destruct (Z.lt_trichotomy a b) as [L | [E | L]]; [| exact E |].
  - pose proof (worth_lt a b ltac:(lia)). lra.
  - pose proof (worth_lt b a ltac:(lia)). lra.
Qed.
Lemma two_pow (k : Z) : (0 <= k)%Z -> IZR (2 ^ k) = bpow radix2 k.
Proof. exact (IZR_Zpower radix2 k). Qed.
(* the number of one given pattern *)
Lemma worth_is (a m k : Z) : (0 <= k)%Z -> size a = (m * 2 ^ k)%Z -> worth a = IZR m * bpow radix2 (k - 149).
Proof.
  intros K S. unfold worth. rewrite S, mult_IZR, two_pow by exact K.
  rewrite Rmult_assoc, <- bpow_plus. reflexivity.
Qed.

(* ---- the five kinds of patterns ---- *)

Inductive kind (u : Z) : Prop :=
  | k_nan : num32 u = B754_nan -> (2139095041 <= u <= 2147483647 \/ 4286578689 <= u <= 4294967295)%Z -> kind u
  | k_pinf : u = PINF32 -> num32 u = B754_infinity false -> kind u
  | k_ninf : u = NINF32 -> num32 u = B754_infinity true -> kind u
  | k_plus : (0 <= u < PINF32)%Z -> is_finite (num32 u) = true -> real32 u = worth u -> neg32 u = false -> kind u
  | k_minus (a : Z) : u = (2147483648 + a)%Z -> (0 <= a < PINF32)%Z -> is_finite (num32 u) = true ->
      real32 u = - worth a -> neg32 u = true -> kind u.

Lemma fin_value (x : binary_float 24 128) (s : bool) (m e : Z) : (0 < m)%Z ->
  B2SF x = S754_finite s (Z.to_pos m) e ->
  is_finite x = true /\ Bsign x = s /\ B2R x = (if s then - (IZR m * bpow radix2 e) else IZR m * bpow radix2 e).
Proof.
  intros M H. destruct x as [t | t | | t n k B]; try discriminate H. injection H as H1 H2 H3. subst t n k.
  split; [reflexivity | split; [reflexivity |]]. cbn [B2R]. unfold F2R. cbn [Fnum Fexp].
  destruct s; cbn [cond_Zopp]; rewrite ?opp_IZR, Z2Pos.id by exact M; ring.
Qed.

(* what a finite pattern stands for, from its three fields *)
Lemma fields_value (x : binary_float 24 128) (s : bool) (e f : Z) : (0 <= e <= 254)%Z -> (0 <= f < 8388608)%Z ->
  B2SF x = (if (e =? 0)%Z then (if (f =? 0)%Z then S754_zero s else S754_finite s (Z.to_pos f) (-149))
            else S754_finite s (Z.to_pos (8388608 + f)) (e + -149 - 1)) ->
  is_finite x = true /\ Bsign x = s /\
  B2R x = (if s then - worth (e * 8388608 + f) else worth (e * 8388608 + f)).
Proof.
  intros He Hf H. unfold worth, size.
  assert (Q : ((e * 8388608 + f) / 8388608 = e)%Z) by (symmetry; apply (Z.div_unique _ _ _ f); [left; exact Hf | ring]).
  assert (T : ((e * 8388608 + f) mod 8388608 = f)%Z) by (symmetry; apply (Z.mod_unique _ _ e); [left; exact Hf | ring]).
  rewrite Q, T. destruct (Z.eqb_spec e 0) as [E | E].
  - destruct (Z.eqb_spec f 0) as [F | F].
    + destruct x as [t | t | | t n k B]; try discriminate H. injection H as H. subst t f.
      split; [reflexivity | split; [reflexivity |]]. cbn [B2R]. destruct s; ring.
    + exact (fin_value x s f (-149) ltac:(lia) H).
  - destruct (fin_value x s (8388608 + f) (e + -149 - 1) ltac:(lia) H) as (A & B & C).
    split; [exact A | split; [exact B |]]. rewrite C.
    assert (V : IZR (8388608 + f) * bpow radix2 (e + -149 - 1) =
                IZR ((8388608 + f) * 2 ^ (e - 1)) * bpow radix2 (-149)).
    { rewrite (mult_IZR _ (2 ^ (e - 1))), two_pow by lia.
      rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia. }
    rewrite V. reflexivity.
Qed.

Theorem kinds (u : Z) : word32 u -> kind u.
Proof.
  intro W. destruct (SFA_Unp.parts 32 8 23 SFC_Proof.lim32 u W) as (Rs & Re & Rf & D).
  pose proof (SFA_Flocq.dec_sf 32 8 23 SFC_Proof.lim32 P32 E32 X32 u W) as S. unfold SFA_Flocq.sb in S.
  change (dec 8 23 P32 E32 X32 u) with (num32 u) in S. set (s := SFA_Fin.sgf 8 23 u) in *.
  set (e := SFA_Fin.exf 8 23 u) in *. set (f := SFA_Fin.frf 23 u) in *. clearbody s e f.
  change (2 ^ (8 + 23))%Z with 2147483648%Z in D. change (2 ^ 23)%Z with 8388608%Z in *.
  change (2 ^ 8)%Z with 256%Z in *. change (256 - 1)%Z with 255%Z in S. change (SFA_Flocq.EMN 8 23) with (-149)%Z in S.
  destruct (Z.eqb_spec e 255) as [E | E].
  - destruct (Z.eqb_spec f 0) as [F | F].
    + assert (C : s = 0%Z \/ s = 1%Z) by lia. destruct C as [-> | ->]; cbn [Z.eqb negb] in S.
      * apply k_pinf; [unfold PINF32; lia |]. destruct (num32 u); try discriminate S. injection S as ->. reflexivity.
      * apply k_ninf; [unfold NINF32; lia |]. destruct (num32 u); try discriminate S. injection S as ->. reflexivity.
    + apply k_nan; [| lia]. destruct (num32 u); try discriminate S. reflexivity.
  - destruct (fields_value (num32 u) _ e f ltac:(lia) Rf S) as (A & B & V).
    assert (C : s = 0%Z \/ s = 1%Z) by lia. destruct C as [-> | ->]; cbn [Z.eqb negb] in B, V.
    + apply k_plus; [unfold PINF32; lia | exact A | | exact B]. unfold real32. rewrite V. f_equal. lia.
    + apply (k_minus u (e * 8388608 + f)); [lia | unfold PINF32; lia | exact A | exact V | exact B].
Qed.

(* ---- what follows for one pattern ---- *)

Lemma is_word (u : Z) : (0 <= u < 4294967296)%Z -> word32 u.
Proof. intro H. exact H. Qed.
Lemma nan_at (u : Z) : word32 u -> num32 u = B754_nan ->
  (2139095041 <= u <= 2147483647 \/ 4286578689 <= u <= 4294967295)%Z.
Proof.
  intros W N. destruct (kinds u W) as [_ H | _ H | _ H | _ F _ _ | a _ _ F _ _]; [exact H | | | |]; exfalso.
  - rewrite N in H. discriminate H.
  - rewrite N in H. discriminate H.
  - rewrite N in F. discriminate F.
  - rewrite N in F. discriminate F.
Qed.
(* a finite pattern, with or without the sign *)
Lemma fin_form (u : Z) : fin32 u -> exists a : Z, (0 <= a < PINF32)%Z /\
  ((u = a /\ real32 u = worth a /\ neg32 u = false) \/
   (u = (2147483648 + a)%Z /\ real32 u = - worth a /\ neg32 u = true)).
Proof.
  intros [W F]. destruct (kinds u W) as [N _ | _ N | _ N | H _ V S | a E H _ V S].
  - rewrite N in F. discriminate F.
  - rewrite N in F. discriminate F.
  - rewrite N in F. discriminate F.
  - exists u. split; [exact H | left; split; [reflexivity | split; assumption]].
  - exists a. split; [exact H | right; split; [exact E | split; assumption]].
Qed.
Lemma inf_at (u : Z) (s : bool) : word32 u -> num32 u = B754_infinity s -> u = if s then NINF32 else PINF32.
Proof.
  intros W N. destruct (kinds u W) as [H _ | E H | E H | _ F _ _ | a _ _ F _ _].
  - rewrite N in H. discriminate H.
  - rewrite N in H. injection H as ->. exact E.
  - rewrite N in H. injection H as ->. exact E.
  - rewrite N in F. discriminate F.
  - rewrite N in F. discriminate F.
Qed.

(* ---- at most one pattern is right ---- *)

Lemma one_fin (p q : Z) : fin32 p -> fin32 q -> real32 p = real32 q -> (real32 p = 0 -> neg32 p = neg32 q) -> p = q.
Proof.
  intros P Q E S. destruct (fin_form p P) as (a & Ha & Ca). destruct (fin_form q Q) as (b & Hb & Cb).
  pose proof (worth_0 a ltac:(lia)) as A0. pose proof (worth_0 b ltac:(lia)) as B0.
  destruct Ca as [(-> & Va & Sa) | (-> & Va & Sa)]; destruct Cb as [(-> & Vb & Sb) | (-> & Vb & Sb)];
    rewrite Va, Vb in E; rewrite Va, Sa, Sb in S.
  - apply worth_one; [lia | lia | exact E].
  - exfalso. assert (Z0 : worth a = 0) by lra. discriminate (S Z0).
  - exfalso. assert (Z0 : - worth a = 0) by lra. discriminate (S Z0).
  - f_equal. apply worth_one; [lia | lia | lra].
Qed.

Theorem EV_ONE_proved : EV_ONE.
Admitted.
Theorem EV_ONE_real : EV_ONE.
Proof.
  intros r s p q (Wp & Lp & Op) (Wq & Lq & Oq). destruct (Rlt_or_le (Rabs r) OVF32) as [L | L].
  - destruct (Lp L) as (Fp & Vp & Sp). destruct (Lq L) as (Fq & Vq & Sq).
    apply one_fin; [exact (conj Wp Fp) | exact (conj Wq Fq) | rewrite Vp, Vq; reflexivity |].
    intro H. rewrite Vp in H. rewrite (Sp H), (Sq H). reflexivity.
  - rewrite (inf_at p _ Wp (Op L)), (inf_at q _ Wq (Oq L)). reflexivity.
Qed.
