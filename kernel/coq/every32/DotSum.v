(* DotSum.v: the 75 words. After any list of terms the word k holds the sum of what the terms give it, cut to 32 bits
   (sum_is); so the order and the split of the work do not matter (DOT_ORDER_proved, DOT_SPLIT_proved), and up to 65,535
   terms nothing is cut (DOT_NOWRAP_proved). For finite terms the two halves of the words, read as numbers in digits,
     are
   the sum of the positive and of the negative products (halves_are). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra Permutation.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.every32 Require Import EV_Model EVERY32_Statement DOT_Model DOT32_Statement Number Dot16 DotTerm.
Import ListNotations.
Open Scope Z_scope.

(* what a list of terms gives the word k *)
Definition gives (p : Z * Z) (k : Z) : Z := d32_gives (d32_term (fst p) (snd p)) k.
Definition cnt (l : terms) (k : Z) : Z := fold_right (fun p z => gives p k + z) 0 l.

Lemma cnt_app (l m : terms) (k : Z) : cnt (l ++ m) k = cnt l k + cnt m k.
Proof. induction l as [| p l IH]; [reflexivity |]. cbn [app cnt fold_right]. fold (cnt (l ++ m) k). fold (cnt l k).
  lia. Qed.
Lemma cnt_order (l m : terms) (k : Z) : Permutation l m -> cnt l k = cnt m k.
Proof.
  intro H. induction H as [| p l m _ IH | p q l | l m n _ IH1 _ IH2]; cbn [cnt fold_right]; try reflexivity.
  - fold (cnt l k). fold (cnt m k). lia.
  - lia.
  - lia.
Qed.

Lemma cut_add (a b : Z) : wcut (wcut a + b) = wcut (a + b).
Proof. unfold wcut. apply Zplus_mod_idemp_l. Qed.
Lemma cut_both (a b : Z) : wcut (wcut a + wcut b) = wcut (a + b).
Proof. rewrite cut_add. unfold wcut. apply Zplus_mod_idemp_r. Qed.

Lemma sum_from (l : terms) (f : Z -> Z) :
  fold_left (fun s xy => d32_add s (d32_term (fst xy) (snd xy))) l (map (fun k => wcut (f k)) (places 75)) =
  map (fun k => wcut (f k + cnt l k)) (places 75).
Proof.
  revert f. induction l as [| p l IH]; intro f.
  - cbn [fold_left cnt fold_right]. apply map_ext. intro k. rewrite Z.add_0_r. reflexivity.
  - cbn [fold_left]. replace (d32_add _ _) with (map (fun k => wcut (f k + gives p k)) (places 75)).
    + rewrite IH. apply map_ext. intro k. cbn [cnt fold_right]. fold (cnt l k). rewrite Z.add_assoc. reflexivity.
    + unfold d32_add. apply map_ext_in. intros k H. apply places_in in H.
      rewrite (at_map (fun k => wcut (f k))) by exact H. rewrite cut_add. reflexivity.
Qed.
Lemma sum_is (l : terms) : d32_sum l = map (fun k => wcut (cnt l k)) (places 75).
Proof. exact (sum_from l (fun _ => 0)). Qed.
Lemma word_is (l : terms) (k : Z) : 0 <= k < 75 -> at_word (d32_sum l) k = wcut (cnt l k).
Proof. intro H. rewrite sum_is. exact (at_map (fun k => wcut (cnt l k)) 75 k H). Qed.

Theorem DOT_ORDER_proved : DOT_ORDER.
Proof. intros l k H. rewrite !sum_is. apply map_ext. intro i. rewrite (cnt_order l k i H). reflexivity. Qed.
Theorem DOT_SPLIT_proved : DOT_SPLIT.
Proof.
  intros l k. rewrite (sum_is (l ++ k)). unfold d32_join. apply map_ext_in. intros i H. apply places_in in H.
  rewrite !word_is, cnt_app, cut_both by exact H. reflexivity.
Qed.

(* ---- how much one term gives a word ---- *)

Lemma field_or (x : Z) : field x = 255 \/ field x <> 255.
Proof. lia. Qed.
Lemma gives_range (p : Z * Z) (k : Z) : word32 (fst p) -> word32 (snd p) -> 0 <= gives p k <= 65535.
Proof.
  intros X Y. unfold gives. assert (B : field (fst p) = 255 \/ field (snd p) = 255 \/
    (field (fst p) <> 255 /\ field (snd p) <> 255)) by lia.
  destruct B as [B | [B | [Bx By]]].
  - rewrite (term_bad _ _ X Y (or_introl B)). unfold d32_gives.
    repeat (match goal with |- context [if ?c then _ else _] => destruct c end); lia.
  - rewrite (term_bad _ _ X Y (or_intror B)). unfold d32_gives.
    repeat (match goal with |- context [if ?c then _ else _] => destruct c end); lia.
  - destruct (term_fin _ _ X Y Bx By) as (j & p0 & p1 & p2 & p3 & _ & -> & D0 & D1 & D2 & D3 & _).
    unfold digit in *. unfold d32_gives.
    repeat (match goal with |- context [if ?c then _ else _] => destruct c end); lia.
Qed.
Lemma cnt_range (l : terms) (k : Z) : words32 l -> 0 <= cnt l k <= 65535 * Z.of_nat (length l).
Proof.
  intro H. induction H as [| p l [X Y] _ IH]; [cbn; lia |]. cbn [cnt fold_right length]. fold (cnt l k).
  pose proof (gives_range p k X Y). lia.
Qed.

Theorem DOT_NOWRAP_proved : DOT_NOWRAP.
Proof.
  intros l i W S H. cbv zeta. change (fold_right _ 0 l) with (cnt l i). unfold short in S.
  pose proof (cnt_range l i W) as R. change (2 ^ 32) with 4294967296. split; [| lia].
  rewrite word_is by exact H. apply cut_small. lia.
Qed.

(* ---- finite terms: the last word stays zero, a bad one shows there ---- *)

Lemma fin_field (u : Z) : word32 u -> (fin32 u <-> field u <> 255).
Proof.
  intro W. rewrite field_is. split.
  - intro F. destruct (fin_form u F) as (a & Ha & [(E & _) | (E & _)]); unfold PINF32 in Ha; subst u;
      Z.to_euclidean_division_equations; lia.
  - intro N. split; [exact W |]. destruct (kinds u W) as [_ H | H _ | H _ | _ F _ _ | a _ _ F _ _]; try exact F;
      exfalso; apply N; unfold PINF32, NINF32 in *; Z.to_euclidean_division_equations; lia.
Qed.
Lemma gives_bad (p : Z * Z) : word32 (fst p) -> word32 (snd p) ->
  (fin32 (fst p) /\ fin32 (snd p) /\ gives p 74 = 0) \/ (~ (fin32 (fst p) /\ fin32 (snd p)) /\ gives p 74 = 1).
Proof.
  intros X Y. pose proof (fin_field _ X) as Fx. pose proof (fin_field _ Y) as Fy. unfold gives.
  destruct (Z.eq_dec (field (fst p)) 255) as [Ex | Ex]; [| destruct (Z.eq_dec (field (snd p)) 255) as [Ey | Ey]].
  - right. rewrite (term_bad _ _ X Y (or_introl Ex)). split; [tauto | reflexivity].
  - right. rewrite (term_bad _ _ X Y (or_intror Ey)). split; [tauto | reflexivity].
  - left. destruct (term_fin _ _ X Y Ex Ey) as (j & p0 & p1 & p2 & p3 & _ & -> & _). split; [tauto | split; [tauto |]].
    reflexivity.
Qed.
Lemma all_words (l : terms) : all_finite l -> words32 l.
Proof. intro H. induction H as [| p l [[X _] [Y _]] _ IH]; constructor; [split; assumption | exact IH]. Qed.
Lemma bad_count (l : terms) : words32 l -> (all_finite l <-> cnt l 74 = 0).
Proof.
  intro H. induction H as [| p l [X Y] W IH]; [split; [reflexivity | constructor] |].
  cbn [cnt fold_right]. fold (cnt l 74). pose proof (cnt_range l 74 W) as R.
  destruct (gives_bad p X Y) as [(Fx & Fy & G) | (N & G)]; rewrite G; split.
  - intro A. inversion A. apply IH in H2. lia.
  - intro A. constructor; [split; assumption | apply IH; lia].
  - intro A. inversion A. tauto.
  - intro A. exfalso. lia.
Qed.

(* ---- finite terms: the two halves ---- *)

Definition half (l : terms) (c : Z) : Z := ds (fun i => cnt l (c + i)) 37.
Lemma half_cons (p : Z * Z) (l : terms) (c : Z) :
  half (p :: l) c = ds (fun i => gives p (c + i)) 37 + half l c.
Proof. unfold half. rewrite <- ds_add. apply ds_ext. intros j _. reflexivity. Qed.

(* the pieces of one term, read in the half that begins at the word c *)
Lemma four (c : Z) (j : nat) (p0 p1 p2 p3 : Z) : (j + 3 < 37)%nat -> c = 0 \/ c = 37 ->
  ds (fun i => d32_gives (0, c + Z.of_nat j, (p0, p1, p2, p3)) (c + i)) 37 =
  (p0 + p1 * 65536 + p2 * 4294967296 + p3 * 281474976710656) * U j.
Proof.
  intros J C. transitivity (ds (fun i => ((if i =? Z.of_nat j then p0 else 0) + (if i =? Z.of_nat (S j) then p1 else
    0)) +
    ((if i =? Z.of_nat (S (S j)) then p2 else 0) + (if i =? Z.of_nat (S (S (S j))) then p3 else 0))) 37).
  - apply ds_ext. intros i Hi. change (Z.of_nat 37) with 37 in Hi. unfold d32_gives.
    repeat (match goal with |- context [Z.eqb ?a ?b] => destruct (Z.eqb_spec a b) end); lia.
  - rewrite !ds_add, !ds_one, !U_S by lia. ring.
Qed.
Lemma other (c d : Z) (j : nat) (p0 p1 p2 p3 : Z) : (j + 3 < 37)%nat -> (c = 0 /\ d = 37) \/ (c = 37 /\ d = 0) ->
  ds (fun i => d32_gives (0, d + Z.of_nat j, (p0, p1, p2, p3)) (c + i)) 37 = 0.
Proof.
  intros J C. rewrite <- (ds_none 37). apply ds_ext. intros i Hi. change (Z.of_nat 37) with 37 in Hi. unfold d32_gives.
  repeat (match goal with |- context [Z.eqb ?a ?b] => destruct (Z.eqb_spec a b) end); lia.
Qed.

(* the largest size of a finite number *)
Definition TOP : Z := 2 ^ 277.
Lemma size_top (a : Z) : 0 <= a < PINF32 -> 0 <= size a < TOP.
Proof.
  intro H. split; [apply size_0; lia |]. replace TOP with (size PINF32) by (vm_compute; reflexivity). apply size_lt.
    exact H.
Qed.

Open Scope R_scope.

(* a finite pattern by its sign bit and its size *)
Lemma signed_size (u : Z) : fin32 u -> (0 <= u mod 2147483648 < PINF32)%Z /\
  ((sg u = 0%Z /\ real32 u = worth (u mod 2147483648)) \/ (sg u = 1%Z /\ real32 u = - worth (u mod 2147483648))).
Proof.
  intro F. destruct (fin_form u F) as (a & Ha & [(E & V & _) | (E & V & _)]); unfold PINF32 in *; subst u; unfold sg.
  - rewrite Z.mod_small, Z.div_small by lia. split; [exact Ha | left; split; [reflexivity | exact V]].
  - assert (M : ((2147483648 + a) mod 2147483648 = a)%Z) by (Z.to_euclidean_division_equations; lia).
    assert (D : ((2147483648 + a) / 2147483648 = 1)%Z) by (Z.to_euclidean_division_equations; lia).
    rewrite M, D. split; [exact Ha | right; split; [reflexivity | exact V]].
Qed.
Lemma worth_mul (a b : Z) : worth a * worth b = IZR (size a * size b) * bpow radix2 (-298).
Proof.
  unfold worth. rewrite mult_IZR. change (-298)%Z with (-149 + -149)%Z. rewrite bpow_plus. ring.
Qed.

(* one finite term: its two halves, and the product *)
Lemma one_term (p : Z * Z) : fin32 (fst p) -> fin32 (snd p) -> exists P N : Z,
  ds (fun i => gives p (0 + i)%Z) 37 = P /\ ds (fun i => gives p (37 + i)%Z) 37 = N /\
  (0 <= P <= TOP * TOP)%Z /\ (0 <= N <= TOP * TOP)%Z /\
  real32 (fst p) * real32 (snd p) = IZR (P - N) * bpow radix2 (-298).
Proof.
  intros Fx Fy. pose proof Fx as [X _]. pose proof Fy as [Y _].
  destruct (signed_size _ Fx) as [Rx Cx]. destruct (signed_size _ Fy) as [Ry Cy].
  pose proof (size_top _ Rx) as Tx. pose proof (size_top _ Ry) as Ty.
  destruct (term_fin _ _ X Y (proj1 (fin_field _ X) Fx) (proj1 (fin_field _ Y) Fy)) as
    (j & p0 & p1 & p2 & p3 & J & T & _ & _ & _ & _ & V).
  unfold gives. rewrite T. set (a := (fst p mod 2147483648)%Z) in *. set (b := (snd p mod 2147483648)%Z) in *.
  assert (B : (0 <= size a * size b <= TOP * TOP)%Z) by (split; [nia | apply Z.mul_le_mono_nonneg; lia]).
  assert (Z0 : (0 <= 0 <= TOP * TOP)%Z) by (split; [lia | vm_compute; discriminate]).
  assert (C : (apart (fst p) (snd p) = 0%Z /\ real32 (fst p) * real32 (snd p) = worth a * worth b) \/
              (apart (fst p) (snd p) = 1%Z /\ real32 (fst p) * real32 (snd p) = - (worth a * worth b))).
  { unfold apart. destruct Cx as [(Sx & Vx) | (Sx & Vx)]; destruct Cy as [(Sy & Vy) | (Sy & Vy)];
    rewrite Sx, Sy, Vx, Vy;
      [left | right | right | left]; (split; [reflexivity | ring]). }
  destruct C as [(S & W) | (S & W)]; rewrite S, W, worth_mul.
  - change (0 * 37 + Z.of_nat j)%Z with (0 + Z.of_nat j)%Z. exists (size a * size b)%Z, 0%Z.
    split; [rewrite four by (try exact J; left; reflexivity); exact V |].
    split; [apply other; [exact J | right; split; reflexivity] |]. split; [exact B | split; [exact Z0 |]].
    rewrite Z.sub_0_r. reflexivity.
  - change (1 * 37 + Z.of_nat j)%Z with (37 + Z.of_nat j)%Z. exists 0%Z, (size a * size b)%Z.
    split; [apply other; [exact J | left; split; reflexivity] |].
    split; [rewrite four by (try exact J; right; reflexivity); exact V |]. split; [exact Z0 | split; [exact B |]].
    rewrite minus_IZR. ring.
Qed.

(* one step of the count below, on whole numbers and on real ones *)
Lemma half_step (P N A B n t : Z) : (0 <= P <= t)%Z -> (0 <= N <= t)%Z -> (0 <= A <= n * t)%Z -> (0 <= B <= n * t)%Z ->
  (0 <= n)%Z -> (0 <= P + A <= Z.succ n * t)%Z /\ (0 <= N + B <= Z.succ n * t)%Z.
Proof. intros. split; nia. Qed.
Lemma half_sum (P N A B : Z) (w : R) : IZR (P - N) * w + IZR (A - B) * w = IZR ((P + A) - (N + B)) * w.
Proof. rewrite !minus_IZR, !plus_IZR. ring. Qed.
Lemma exact_cons (p : Z * Z) (l : terms) : exact_dot (p :: l) = real32 (fst p) * real32 (snd p) + exact_dot l.
Proof. reflexivity. Qed.

Lemma halves_are (l : terms) : all_finite l ->
  (0 <= half l 0 <= Z.of_nat (length l) * (TOP * TOP))%Z /\ (0 <= half l 37 <= Z.of_nat (length l) * (TOP * TOP))%Z /\
  exact_dot l = IZR (half l 0 - half l 37) * bpow radix2 (-298).
Proof.
  intro H. induction H as [| p l [Fx Fy] _ (IP & IN & IV)].
  - assert (E : forall c : Z, half [] c = 0%Z) by (intro c; exact (ds_none 37)). rewrite !E.
    cbn [length exact_dot fold_right]. split; [lia | split; [lia |]]. change (0 - 0)%Z with 0%Z. ring.
  - destruct (one_term p Fx Fy) as (P & N & HP & HN & BP & BN & V).
    pose proof (half_cons p l 0) as H0. rewrite HP in H0. pose proof (half_cons p l 37) as H1. rewrite HN in H1.
    rewrite H0, H1. clear H0 H1 HP HN. pose proof (Nat2Z.inj_succ (length l)) as Sl.
      change (length (p :: l)) with (S (length l)).
    rewrite Sl. destruct (half_step P N _ _ _ _ BP BN IP IN (Nat2Z.is_nonneg (length l))) as [A B].
    split; [exact A | split; [exact B |]]. rewrite exact_cons, V, IV. apply half_sum.
Qed.
