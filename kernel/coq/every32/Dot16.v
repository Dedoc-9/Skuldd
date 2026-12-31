(* Dot16.v: numbers written in digits of 16 bits, as dot32 keeps them. ds f n is the number whose digits are f 0 to
   f (n - 1), the lowest first; f may be larger than a digit, then it is a sum of columns. walk is the one rule by which
   every loop of DOT_Model.v over the places 0 to n - 1 is followed. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.every32 Require Import DOT_Model.
Import ListNotations.
Open Scope Z_scope.

(* ---- the places of a loop ---- *)

Lemma places_S (n : nat) : places (S n) = places n ++ [Z.of_nat n].
Proof. unfold places. rewrite seq_S, map_app. reflexivity. Qed.
Lemma places_length (n : nat) : length (places n) = n.
Proof. unfold places. rewrite length_map, length_seq. reflexivity. Qed.
Lemma places_in (n : nat) (k : Z) : In k (places n) -> 0 <= k < Z.of_nat n.
Proof. unfold places. intro H. apply in_map_iff in H. destruct H as (i & <- & H). apply in_seq in H. lia. Qed.
Lemma places_nth (n : nat) (k : Z) : 0 <= k < Z.of_nat n -> nth (Z.to_nat k) (places n) 0 = k.
Proof.
  intro H. unfold places. change 0 with (Z.of_nat 0) at 1. rewrite map_nth, seq_nth by lia. lia.
Qed.

Lemma walk (A : Type) (step : A -> Z -> A) (a0 : A) (P : nat -> A -> Prop) (N : nat) : P 0%nat a0 ->
  (forall (n : nat) (a : A), (n < N)%nat -> P n a -> P (S n) (step a (Z.of_nat n))) ->
  P N (fold_left step (places N) a0).
Proof.
  intros H0 H. assert (G : forall n : nat, (n <= N)%nat -> P n (fold_left step (places n) a0)).
  { induction n as [| n IH]; intro L; [exact H0 |]. rewrite places_S, fold_left_app. cbn [fold_left].
    apply H; [lia | apply IH; lia]. }
  apply G. lia.
Qed.

(* ---- a word of a list ---- *)

Lemma at_map (g : Z -> Z) (n : nat) (k : Z) : 0 <= k < Z.of_nat n -> at_word (map g (places n)) k = g k.
Proof.
  intro H. unfold at_word. rewrite (nth_indep _ 0 (g 0)) by (rewrite length_map, places_length; lia).
  rewrite map_nth, places_nth by exact H. reflexivity.
Qed.
Lemma at_old (z r : list Z) (k : Z) : 0 <= k < Z.of_nat (length z) -> at_word (z ++ r) k = at_word z k.
Proof. intro H. unfold at_word. apply app_nth1. lia. Qed.
Lemma at_new (z : list Z) (d : Z) : at_word (z ++ [d]) (Z.of_nat (length z)) = d.
Proof. unfold at_word. rewrite Nat2Z.id, app_nth2, Nat.sub_diag by lia. reflexivity. Qed.

(* ---- numbers in digits ---- *)

Definition digit (d : Z) : Prop := 0 <= d < 65536.
Definition U (n : nat) : Z := 2 ^ (16 * Z.of_nat n).
Definition ds (f : Z -> Z) (n : nat) : Z :=
  nat_rect (fun _ => Z) 0 (fun j r => r + f (Z.of_nat j) * U j) n.
Definition digits (f : Z -> Z) (n : nat) : Prop := forall j : Z, 0 <= j < Z.of_nat n -> digit (f j).

Lemma U_0 : U 0 = 1. Proof. reflexivity. Qed.
Lemma U_S (n : nat) : U (S n) = U n * 65536.
Proof.
  unfold U. replace (16 * Z.of_nat (S n)) with (16 * Z.of_nat n + 16) by lia. rewrite Z.pow_add_r by lia. reflexivity.
Qed.
Lemma U_pos (n : nat) : 0 < U n. Proof. apply Z.pow_pos_nonneg; lia. Qed.
Lemma ds_0 (f : Z -> Z) : ds f 0 = 0. Proof. reflexivity. Qed.
Lemma ds_S (f : Z -> Z) (n : nat) : ds f (S n) = ds f n + f (Z.of_nat n) * U n. Proof. reflexivity. Qed.

Lemma ds_ext (f g : Z -> Z) (n : nat) : (forall j : Z, 0 <= j < Z.of_nat n -> f j = g j) -> ds f n = ds g n.
Proof.
  induction n as [| n IH]; intro H; [reflexivity |]. rewrite !ds_S, IH, H by (intros; try apply H; lia). reflexivity.
Qed.
Lemma ds_add (f g : Z -> Z) (n : nat) : ds (fun i => f i + g i) n = ds f n + ds g n.
Proof. induction n as [| n IH]; [reflexivity |]. rewrite !ds_S, IH. ring. Qed.
Lemma ds_none (n : nat) : ds (fun _ => 0) n = 0.
Proof. induction n as [| n IH]; [reflexivity |]. rewrite ds_S, IH. ring. Qed.
(* one digit alone *)
Lemma ds_one (p : Z) (j n : nat) : (j < n)%nat -> ds (fun i => if i =? Z.of_nat j then p else 0) n = p * U j.
Proof.
  induction n as [| n IH]; intro H; [lia |]. rewrite ds_S. destruct (Nat.eq_dec j n) as [-> | N].
  - rewrite Z.eqb_refl. rewrite (ds_ext _ (fun _ => 0)), ds_none; [ring |].
    intros i Hi. destruct (Z.eqb_spec i (Z.of_nat n)); [lia | reflexivity].
  - rewrite IH by lia. destruct (Z.eqb_spec (Z.of_nat n) (Z.of_nat j)); [lia | ring].
Qed.

Lemma ds_range (f : Z -> Z) (n : nat) : digits f n -> 0 <= ds f n < U n.
Proof.
  induction n as [| n IH]; intro H; [rewrite ds_0, U_0; lia |]. rewrite ds_S, U_S. pose proof (U_pos n) as P.
  assert (R : 0 <= ds f n < U n) by (apply IH; intros j Hj; apply H; lia).
  pose proof (H (Z.of_nat n) ltac:(lia)) as D. unfold digit in D. nia.
Qed.
Lemma digits_less (f : Z -> Z) (m n : nat) : (m <= n)%nat -> digits f n -> digits f m.
Proof. intros L H j Hj. apply H. lia. Qed.

(* the part from the digit i on *)
Lemma ds_high (f : Z -> Z) (n i : nat) : digits f n -> (i <= n)%nat -> exists q : Z, 0 <= q /\
  ds f n = ds f i + q * U i.
Proof.
  induction n as [| n IH]; intros H L.
  - exists 0. replace i with 0%nat by lia. split; [lia | ring].
  - destruct (Nat.eq_dec i (S n)) as [-> | N]; [exists 0; split; [lia | ring] |].
    destruct (IH (digits_less f n (S n) ltac:(lia) H) ltac:(lia)) as (q & Q0 & Q). rewrite ds_S, Q.
    pose proof (H (Z.of_nat n) ltac:(lia)) as D. unfold digit in D.
    assert (E : U n = 2 ^ (16 * Z.of_nat (n - i)) * U i).
    { unfold U. rewrite <- Z.pow_add_r by lia. f_equal. lia. }
    exists (q + f (Z.of_nat n) * 2 ^ (16 * Z.of_nat (n - i))). split; [| rewrite E; ring].
    pose proof (Z.pow_pos_nonneg 2 (16 * Z.of_nat (n - i)) ltac:(lia) ltac:(lia)). nia.
Qed.
Lemma ds_div (f : Z -> Z) (n i : nat) : digits f n -> (i < n)%nat ->
  exists q : Z, 0 <= q /\ ds f n = ds f i + (f (Z.of_nat i) + 65536 * q) * U i.
Proof.
  intros H L. destruct (ds_high f n (S i) H ltac:(lia)) as (q & Q0 & Q). exists q. split; [exact Q0 |].
  rewrite Q, ds_S, U_S. ring.
Qed.

(* the digits from m on are zero *)
Lemma ds_top (f : Z -> Z) (m n : nat) : (m <= n)%nat -> (forall j : Z, Z.of_nat m <= j < Z.of_nat n -> f j = 0) ->
  ds f n = ds f m.
Proof.
  induction n as [| n IH]; intros L H; [replace m with 0%nat by lia; reflexivity |].
  destruct (Nat.eq_dec m (S n)) as [-> | N]; [reflexivity |].
  rewrite ds_S, H, IH by (intros; try apply H; lia). ring.
Qed.
Lemma ds_zero (f : Z -> Z) (n : nat) : digits f n -> (ds f n = 0 <-> forall j : Z, 0 <= j < Z.of_nat n -> f j = 0).
Proof.
  intro H. split.
  - induction n as [| n IH]; intros E j Hj; [lia |]. rewrite ds_S in E.
    pose proof (ds_range f n (digits_less f n (S n) ltac:(lia) H)) as R. pose proof (U_pos n) as P.
    pose proof (H (Z.of_nat n) ltac:(lia)) as D. unfold digit in D.
    assert (F : f (Z.of_nat n) = 0) by nia. rewrite F in E. destruct (Z.eq_dec j (Z.of_nat n)) as [-> | N]; [exact F |].
    apply IH; [exact (digits_less f n (S n) ltac:(lia) H) | lia | lia].
  - intro E. rewrite (ds_ext f (fun _ => 0) n E). apply ds_none.
Qed.
