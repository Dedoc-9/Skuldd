(* Near.v: from "the answer lies on this side of the true value" and "the answer is one of the two numbers beside it" to
   the whole of the statement's sided: rounding down and up from the answer and its side alone (sided_from), and past
   the largest number (sided_over). A finite pattern has a key, a whole number that grows by 1 from each binary32 number
   to the next (key_lt); so next_up and next_down are a step of the key. And two 64-bit patterns held against each other
   compare the numbers they stand for (against_ok). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFS_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Proof.
From MKF.hypot32c Require Import IEEE.
From MKF.raise32 Require Import Steps Walk Round64.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert Three.
From MKF.side32 Require Import SD_Model SIDE32_Statement.
Open Scope R_scope.

(* ---- a 64-bit pattern and the number it stands for ---- *)

Definition num (p : Z) (v : R) (e : Z) : Prop := exists b : b64, tri p b v e.

Lemma n_mul (p q : Z) (u v : R) (e f : Z) : num p u e -> num q v f -> two e f 500 = true ->
  num (wmul p q) (RN64 (u * v)) (e + f).
Proof. intros (a & A) (b & B) H. exists (o_mul (s_ops ieee_steps) a b). exact (t_mul _ _ _ _ _ _ _ _ A B H). Qed.
Lemma n_add (p q : Z) (u v : R) (e f : Z) : num p u e -> num q v f -> two e f 900 = true ->
  num (wadd p q) (RN64 (u + v)) (Z.max e f + 1).
Proof. intros (a & A) (b & B) H. exists (o_add (s_ops ieee_steps) a b). exact (t_add _ _ _ _ _ _ _ _ A B H). Qed.
Lemma n_sub (p q : Z) (u v : R) (e f : Z) : num p u e -> num q v f -> two e f 900 = true ->
  num (wsub p q) (RN64 (u - v)) (Z.max e f + 1).
Proof. intros (a & A) (b & B) H. exists (o_sub (s_ops ieee_steps) a b). exact (t_sub _ _ _ _ _ _ _ _ A B H). Qed.
Lemma n_neg (p : Z) (u : R) (e : Z) : num p u e -> num (wneg p) (- u) e.
Proof. intros (a & A). exists (s_neg ieee_steps a). exact (t_neg _ _ _ _ A). Qed.
Lemma n_one : num ONE64 1 1.
Proof.
  assert (V : s_dy model_steps (1, 0)%Z = 1) by (change (1 * 1 = 1); ring).
  assert (P : s_dy whole_steps (1, 0)%Z = ONE64) by (vm_compute; reflexivity).
  exists (s_dy ieee_steps (1, 0)%Z). rewrite <- V, <- P. exact (t_dyc (1, 0)%Z eq_refl).
Qed.
Lemma n_in (u : Z) : fin32 u -> num (widen32 u) (real32 u) 128.
Proof.
  intros [W F]. destruct (up_ok u F) as (A & B & _). exists (up32 u). split; [exact (s_up u W) |].
  split; [exact A | split; [exact B |]]. destruct (real_in u) as [_ H].
  apply Rle_trans with (1 := H). left. exact fmax_lt.
Qed.

(* ---- two of them held against each other ---- *)

Definition told (x y : R) (s : Z) : Prop :=
  (s = BELOW /\ x < y) \/ (s = ABOVE /\ y < x) \/ (s = EXACT /\ x = y).

Lemma against_ok (p q : Z) (u v : R) (e f : Z) : num p u e -> num q v f -> told u v (against p q).
Proof.
  intros (a & P & Fa & Va & _) (b & Q & Fb & Vb & _). unfold against.
  rewrite (s_lt p q a b P Q), (s_lt q p b a Q P), !Bltb_correct by assumption. rewrite Va, Vb.
  destruct (Rlt_bool_spec u v) as [L | L]; [left; split; [reflexivity | exact L] | right].
  destruct (Rlt_bool_spec v u) as [M | M]; [left; split; [reflexivity | exact M] | right].
  split; [reflexivity | lra].
Qed.
Lemma against_three (p q : Z) : (0 <= against p q <= 2)%Z.
Proof. unfold against, BELOW, ABOVE, EXACT. destruct (wlt p q); [lia |]. destruct (wlt q p); lia. Qed.

Lemma told_side (r : R) (q s : Z) : fin32 q -> told (real32 q) r s -> right_side r q s.
Proof.
  intros F [[-> H] | [[-> H] | [-> H]]].
  - right. left. split; [reflexivity | left; exact (conj F H)].
  - right. right. split; [reflexivity | left; exact (conj F H)].
  - left. exact (conj eq_refl (conj F H)).
Qed.

(* ---- the 32-bit pattern of any 64-bit number that does not round past the largest one ---- *)

Lemma down_any (f : b64) : is_finite f = true -> Rabs (RN32 (B2R f)) < bpow radix2 128 ->
  fin32 (down32 f) /\ real32 (down32 f) = RN32 (B2R f).
Proof.
  intros F L. unfold fin32, real32. rewrite down_is.
  assert (H : is_finite (rounded 8 23 P32 X32 53 1024 f) = true /\ B2R (rounded 8 23 P32 X32 53 1024 f) = RN32 (B2R f)).
  { destruct f as [s | s | | s m e B]; try discriminate F.
    - split; [reflexivity |]. cbn [rounded B2R]. symmetry. apply round_0. apply valid_rnd_N.
    - cbn [rounded]. cbn [B2R] in *.
      pose proof (binary_normalize_correct (23 + 1) (2 ^ (8 - 1)) (Z.lt_lt_succ_r 0 23 P32) X32 mode_NE
        (cond_Zopp s (Z.pos m)) e s) as C. cbv zeta in C.
      rewrite Rlt_bool_true in C by exact L. destruct C as (C1 & C2 & _). exact (conj C2 C1). }
  destruct H as [H1 H2]. exact (conj (conj (down_word f) H1) H2).
Qed.
Lemma n_narrow (p : Z) (u : R) (e : Z) : num p u e -> Rabs (RN32 u) < bpow radix2 128 ->
  fin32 (narrow32 p) /\ real32 (narrow32 p) = RN32 u.
Proof.
  intros (b & P & F & V & _) L. rewrite (s_down p b P). rewrite <- V in L |- *. exact (down_any b F L).
Qed.

(* ---- the key of a finite pattern ---- *)

Definition key (u : Z) : Z := if (u <? 2147483648)%Z then u else (2147483648 - u)%Z.

Lemma key_form (u : Z) : fin32 u -> exists a : Z, (0 <= a < PINF32)%Z /\
  ((u = a /\ key u = a /\ real32 u = worth a /\ neg32 u = false) \/
   (u = (2147483648 + a)%Z /\ key u = (- a)%Z /\ real32 u = - worth a /\ neg32 u = true)).
Proof.
  intro F. destruct (fin_form u F) as (a & Ha & C). exists a. split; [exact Ha |]. unfold PINF32 in Ha. unfold key.
  destruct C as [(E & V & S) | (E & V & S)]; [left | right]; (split; [exact E | split; [| exact (conj V S)]]);
    destruct (Z.ltb_spec u 2147483648); lia.
Qed.
Lemma key_lt (p q : Z) : fin32 p -> fin32 q -> (real32 p < real32 q <-> (key p < key q)%Z).
Proof.
  intros P Q. destruct (key_form p P) as (a & Ha & Ca). destruct (key_form q Q) as (b & Hb & Cb).
  pose proof (worth_0 a ltac:(lia)) as A0. pose proof (worth_0 b ltac:(lia)) as B0. unfold PINF32 in *.
  destruct Ca as [(_ & -> & -> & _) | (_ & -> & -> & _)]; destruct Cb as [(_ & -> & -> & _) | (_ & -> & -> & _)].
  - split; [apply worth_up; lia | intro H; apply worth_lt; lia].
  - split; intro H; exfalso; [lra | lia].
  - split; intro H.
    + destruct (Z.eq_dec a 0) as [-> | N]; [| lia]. destruct (Z.eq_dec b 0) as [-> | N]; [| lia]. exfalso. pose proof worth_zero. lra.
    + destruct (Z.eq_dec a 0) as [-> | N].
      * pose proof (worth_pos b ltac:(lia)). pose proof worth_zero. lra.
      * pose proof (worth_pos a ltac:(lia)). lra.
  - split; intro H.
    + assert (b < a)%Z; [| lia]. apply worth_up; [lia | lia | lra].
    + pose proof (worth_lt b a ltac:(lia)). lra.
Qed.
Lemma fin_at (u : Z) : (0 <= u < PINF32 \/ 2147483648 <= u < NINF32)%Z -> fin32 u.
Proof.
  intro H. unfold PINF32, NINF32 in H. assert (W : word32 u) by (apply is_word; lia).
  destruct (kinds u W) as [_ K | K _ | K _ | _ F _ _ | a _ _ F _ _]; [| | | exact (conj W F) ..];
    exfalso; unfold PINF32, NINF32 in *; lia.
Qed.
Lemma fin_is (u : Z) : fin32 u -> (0 <= u < PINF32 \/ 2147483648 <= u < NINF32)%Z.
Proof.
  intro F. destruct (key_form u F) as (a & Ha & [(E & _) | (E & _)]); unfold PINF32, NINF32 in *; lia.
Qed.

(* ---- the two ends ---- *)

Lemma pinf_not : ~ fin32 PINF32.
Proof. intro F. apply fin_is in F. unfold PINF32, NINF32 in F. lia. Qed.
Lemma ninf_not : ~ fin32 NINF32.
Proof. intro F. apply fin_is in F. unfold PINF32, NINF32 in F. lia. Qed.
Lemma top_worth : worth 2139095039 = FMAX32.
Proof.
  rewrite (worth_is 2139095039 16777215 253 ltac:(discriminate) eq_refl). unfold FMAX32.
  change (253 - 149)%Z with 104%Z. f_equal. change (bpow radix2 24) with 16777216. lra.
Qed.
Lemma top_fin : fin32 2139095039.
Proof. apply fin_at. unfold PINF32. lia. Qed.
Lemma top_is : real32 2139095039 = FMAX32.
Proof.
  destruct (key_form _ top_fin) as (a & Ha & [(E & _ & V & _) | (E & _)]); [| exfalso; lia].
  rewrite V, <- E. exact top_worth.
Qed.
Lemma most (t : Z) : fin32 t -> - FMAX32 <= real32 t <= FMAX32.
Proof. intros _. destruct (real_in t) as [_ H]. apply Rabs_le_inv in H. exact H. Qed.
Lemma fmax_ovf : FMAX32 < OVF32.
Proof. rewrite <- fmax_is. unfold OVF32. pose proof (bpow_lt radix2 103 (128 - 24) eq_refl). lra. Qed.

(* ---- from the side and "one of the two numbers beside it" to rounding down and up ---- *)

Lemma up_key (q : Z) : fin32 q -> q <> 2147483648%Z -> key (next_up q) = (key q + 1)%Z.
Proof.
  intros F N. apply fin_is in F. unfold PINF32, NINF32 in F. unfold next_up, key.
  destruct (Z.ltb_spec q 2147483648).
  - destruct (Z.ltb_spec (q + 1) 2147483648); lia.
  - destruct (Z.ltb_spec (q - 1) 2147483648); lia.
Qed.
Lemma down_key (q : Z) : fin32 q -> q <> 0%Z -> key (next_down q) = (key q - 1)%Z.
Proof.
  intros F N. apply fin_is in F. unfold PINF32, NINF32 in F. unfold next_down, key.
  destruct (Z.ltb_spec q 2147483648).
  - destruct (Z.ltb_spec (q - 1) 2147483648); lia.
  - destruct (Z.ltb_spec (q + 1) 2147483648); lia.
Qed.

Theorem sided_from (r : R) (q s : Z) : fin32 q -> faithful32 r (real32 q) -> told (real32 q) r s -> - FMAX32 <= r ->
  (real32 q = 0 -> s <> EXACT -> neg32 q = false /\ 0 <= r) -> sided r (q, s).
Proof.
  intros F H S Lo Zr. split; [exact (told_side r q s F S) |]. unfold round_down, round_up. cbn [fst snd].
  destruct (round_DN_pt radix2 fexp32 r) as (_ & D1 & D2). destruct (round_UP_pt radix2 fexp32 r) as (_ & U1 & U2).
  destruct S as [[-> S] | [[-> S] | [-> S]]].
  - (* the answer lies below: it is the number below, and the next one is the number above *)
    change (BELOW =? ABOVE)%Z with false. change (BELOW =? BELOW)%Z with true. cbv iota.
    assert (E : real32 q = RD32 r) by (destruct H as [H | H]; [exact H | exfalso; lra]). rewrite <- E in D2.
    split.
    { split; [exact F | split; [lra |]]. intros t _ Ht. exact (D2 _ (proj1 (real_in t)) Ht). }
    assert (N : q <> 2147483648%Z).
    { intros ->. destruct Zr as [Z1 _]; [| discriminate | vm_compute in Z1; discriminate Z1].
      destruct (key_form _ F) as (a & Ha & [(Ea & _) | (Ea & _ & V & _)]); [exfalso; unfold PINF32 in Ha; lia |].
      rewrite V. replace a with 0%Z by lia. rewrite worth_zero. ring. }
    pose proof (up_key q F N) as K. pose proof (fin_is q F) as Rq.
    destruct (Z.eq_dec q 2139095039) as [-> | T].
    + right. split; [reflexivity |]. intros t Ft. rewrite top_is in S. pose proof (most t Ft). lra.
    + assert (G : fin32 (next_up q)).
      { apply fin_at. unfold PINF32, NINF32 in *. unfold next_up. destruct (Z.ltb_spec q 2147483648); lia. }
      assert (L : real32 q < real32 (next_up q)) by (apply key_lt; [exact F | exact G | lia]).
      left. split; [exact G | split].
      * apply Rnot_lt_le. intro C. pose proof (D2 _ (proj1 (real_in (next_up q))) (Rlt_le _ _ C)). lra.
      * intros t Ft Ht. apply Rnot_lt_le. intro C. apply key_lt in C; [| exact Ft | exact G].
        assert (B : (key q < key t)%Z) by (apply key_lt; [exact F | exact Ft | lra]). lia.
  - (* the answer lies above *)
    change (ABOVE =? ABOVE)%Z with true. change (ABOVE =? BELOW)%Z with false. cbv iota.
    assert (E : real32 q = RU32 r) by (destruct H as [H | H]; [exfalso; lra | exact H]). rewrite <- E in U2.
    split.
    2: { left. split; [exact F | split; [lra |]]. intros t _ Ht. exact (U2 _ (proj1 (real_in t)) Ht). }
    assert (N : q <> 0%Z).
    { intros ->. destruct Zr as [_ Z1]; [| discriminate |]; [| assert (V0 : real32 0 = 0); [| lra]];
        change (real32 0) with (B2R (num32 0)); vm_compute; reflexivity. }
    pose proof (down_key q F N) as K. pose proof (fin_is q F) as Rq.
    assert (T : q <> 4286578687%Z).
    { intros ->. destruct (key_form _ F) as (a & Ha & [(Ea & _) | (Ea & _ & V & _)]); [unfold PINF32 in Ha; lia |].
      replace a with 2139095039%Z in V by lia. rewrite top_worth in V. lra. }
    assert (G : fin32 (next_down q)).
    { apply fin_at. unfold PINF32, NINF32 in *. unfold next_down. destruct (Z.ltb_spec q 2147483648); lia. }
    assert (L : real32 (next_down q) < real32 q) by (apply key_lt; [exact G | exact F | lia]).
    split; [exact G | split].
    + apply Rnot_lt_le. intro C. pose proof (U2 _ (proj1 (real_in (next_down q))) (Rlt_le _ _ C)). lra.
    + intros t Ft Ht. apply Rnot_lt_le. intro C. apply key_lt in C; [| exact G | exact Ft].
      assert (B : (key t < key q)%Z) by (apply key_lt; [exact Ft | exact F | lra]). lia.
  - (* the answer is the true value *)
    change (EXACT =? ABOVE)%Z with false. change (EXACT =? BELOW)%Z with false. cbv iota.
    split; [split; [exact F | split; [lra | intros t _ Ht; lra]] |].
    left. split; [exact F | split; [lra | intros t _ Ht; lra]].
Qed.

(* past the largest number the answer is an infinity, and the largest number is the one below *)
Theorem sided_over (r : R) : OVF32 <= r -> sided r (PINF32, ABOVE).
Proof.
  intro H. pose proof fmax_ovf as O. split; [right; right; split; [reflexivity | right; reflexivity] |].
  split.
  - change (round_down (PINF32, ABOVE)) with 2139095039%Z. split; [exact top_fin | rewrite top_is; split; [lra |]].
    intros t Ft _. exact (proj2 (most t Ft)).
  - right. split; [reflexivity |]. intros t Ft. pose proof (most t Ft). lra.
Qed.

(* ---- what EVERY32 says of an answer, in the form used here ---- *)

Lemma rn_faithful (r : R) : faithful32 r (RN32 r).
Proof. exact (round_DN_or_UP radix2 fexp32 ZnearestE r). Qed.
Lemma of_right (r : R) (s : bool) (q : Z) : right32 r s q ->
  (Rabs r < OVF32 /\ fin32 q /\ real32 q = RN32 r /\ (real32 q = 0 -> neg32 q = s)) \/
  (OVF32 <= Rabs r /\ q = if Rlt_bool r 0 then NINF32 else PINF32).
Proof.
  intros (W & A & B). destruct (Rlt_or_le (Rabs r) OVF32) as [L | L].
  - left. destruct (A L) as (F & V & S). split; [exact L | split; [exact (conj W F) | split; [exact V |]]].
    intro H. apply S. rewrite <- V. exact H.
  - right. split; [exact L | exact (inf_at q _ W (B L))].
Qed.
Lemma rn_pos (r : R) : 0 <= r -> 0 <= RN32 r.
Proof. intro H. rewrite <- (rn_same 0 zero32). apply rn_le. exact H. Qed.
Lemma fmax_pos : 0 < FMAX32.
Proof. rewrite <- top_worth. apply worth_pos. lia. Qed.

(* a zero is the true value *)
Lemma exact_zero (u : Z) : u = 0%Z \/ u = MZERO32 -> sided 0 (u, EXACT).
Proof.
  intro H. assert (F : fin32 u) by (apply fin_at; unfold MZERO32, PINF32, NINF32 in *; lia).
  assert (V : real32 u = 0) by (destruct H as [-> | ->]; vm_compute; reflexivity). pose proof fmax_pos.
  apply sided_from; [exact F | | right; right; split; [reflexivity | exact V] | lra |].
  - rewrite V. left. symmetry. apply round_0. apply valid_rnd_DN.
  - intros _ N. exfalso. apply N. reflexivity.
Qed.
