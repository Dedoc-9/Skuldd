(* Rayline7w.v: proofs of the four parts of RL7_CODE (stated in RL7_CODE_Statement.v, which this file does not
   change). A CANDIDATE, scratch. Written by the builder (the assistant, Opus 5.5), 2026-12-14, after that statement
   was frozen (2026-12-14T00:33:09Z) and read by the lead.

   The route. List to test: Coq computes the four-point test on each of the 120 words. Test to list: a word below
   3^20 stands for a table in the normal form of Rayline7.v, so its row list is in level 5 (level_complete); Coq
   computes that the table of every row list of level 5 agrees, on the pairs of eight things, with the table of a
   word of CODE; two words below 3^20 whose tables agree there have the same 20 trits (each trit is one pair's ray)
   and so are equal. No word outside CODE is ever enumerated. Points: Coq finds, for each word of CODE, one of
   Rayline7.v's 120 lists of eight points over F_7 (cands7) whose brackets have exactly the word's rays. Distance:
   Coq computes trit_dist over all pairs of CODE. No axiom is used, and this file defines nothing recursive (no
   Fixpoint); Rayline7.v, which it imports, has five. *)

From MKF.rayline7 Require Import RAYLINE7_Statement Rayline7.
From MKF.rayline7w Require Import RL7_CODE_Statement.
Require Import Coq.Lists.List Coq.Bool.Bool Coq.Arith.Arith Coq.NArith.NArith Coq.ZArith.ZArith Coq.micromega.Lia.
Import ListNotations.

(* ---- the list ---- *)

Lemma code_len : length CODE = 120.
Proof. vm_compute. reflexivity. Qed.

Lemma code_nd_b : forallb (fun i => forallb (fun j =>
    orb (Nat.eqb i j) (negb (N.eqb (nth i CODE 0%N) (nth j CODE 0%N)))) (seq 0 120)) (seq 0 120) = true.
Proof. vm_compute. reflexivity. Qed.

Lemma code_nodup : NoDup CODE.
Proof.
  apply (proj2 (NoDup_nth CODE 0%N)). intros i j Hi Hj E. rewrite code_len in Hi, Hj.
  pose proof (proj1 (forallb_forall _ _) code_nd_b i ltac:(apply in_seq; lia)) as A. cbv beta in A.
  pose proof (proj1 (forallb_forall _ _) A j ltac:(apply in_seq; lia)) as B. cbv beta in B.
  rewrite E, N.eqb_refl in B. cbn [negb] in B. rewrite orb_false_r in B. apply Nat.eqb_eq. exact B.
Qed.

Lemma code_below_b : forallb (fun w => N.ltb w (3 ^ 20)%N) CODE = true.
Proof. vm_compute. reflexivity. Qed.

Lemma code_below w : In w CODE -> (w < 3 ^ 20)%N.
Proof.
  intros H. pose proof (proj1 (forallb_forall _ _) code_below_b w H) as Q. cbv beta in Q.
  apply N.ltb_lt. exact Q.
Qed.

Theorem RL7W_LIST_proof : RL7W_LIST.
Proof.
  unfold RL7W_LIST. split; [exact code_len|]. split; [exact code_nodup|].
  apply Forall_forall. exact code_below.
Qed.

(* ---- list to test ---- *)

Lemma code_pass_b : forallb (fun w => forallb (chk (word_chi w)) (quads 8)) CODE = true.
Proof. vm_compute. reflexivity. Qed.

Lemma code_GP w : In w CODE -> GP 8 (word_chi w).
Proof.
  intros H a b c d Hab Hbc Hcd Hd.
  pose proof (proj1 (forallb_forall _ _) code_pass_b w H) as A. cbv beta in A.
  pose proof (proj1 (forallb_forall _ _) A (a, b, c, d) (quads_in 8 a b c d Hab Hbc Hcd Hd)) as Q.
  unfold chk in Q. cbv beta iota in Q. rewrite <- zero3_tab in Q. exact Q.
Qed.

(* ---- points over F_7 ---- *)

Definition m7w (w : N) (ps : list (Z * Z)) : bool :=
  forallb (fun ab => is_ray (ray7 (det7 (nth (fst ab) ps (0%Z, 0%Z)) (nth (snd ab) ps (0%Z, 0%Z))))
                            (word_chi w (fst ab) (snd ab))) (pairs 8).

Lemma code_points_b : forallb (fun w => existsb (m7w w) cands7) CODE = true.
Proof. vm_compute. reflexivity. Qed.

Theorem RL7W_POINTS_proof : RL7W_POINTS.
Proof.
  unfold RL7W_POINTS. intros w H. unfold realized7.
  pose proof (proj1 (forallb_forall _ _) code_points_b w H) as E. cbv beta in E.
  apply existsb_exists in E. destruct E as [ps [_ M]].
  exists ps. intros a b Hab Hb. unfold m7w in M.
  pose proof (proj1 (forallb_forall _ _) M (a, b) (pairs_in 8 a b Hab Hb)) as Q.
  cbv beta in Q. cbn [fst snd] in Q. apply is_ray_true in Q. exact Q.
Qed.

(* ---- distance ---- *)

Lemma code_dist_b :
  forallb (fun v => forallb (fun w => orb (N.eqb v w) (Nat.leb 8 (trit_dist v w))) CODE) CODE = true.
Proof. vm_compute. reflexivity. Qed.

Theorem RL7W_DIST_proof : RL7W_DIST.
Proof.
  unfold RL7W_DIST. intros v w Hv Hw Hne.
  pose proof (proj1 (forallb_forall _ _) code_dist_b v Hv) as A. cbv beta in A.
  pose proof (proj1 (forallb_forall _ _) A w Hw) as B. cbv beta in B.
  apply orb_true_iff in B. destruct B as [B|B].
  - apply N.eqb_eq in B. contradiction.
  - apply Nat.leb_le. exact B.
Qed.

(* ---- test to list: a word is its 20 trits ---- *)

Lemma trit_lt w i : (trit w i < 3)%N.
Proof. unfold trit. apply N.mod_lt. discriminate. Qed.

Lemma t2r_inj x y : (x < 3)%N -> (y < 3)%N -> t2r x = t2r y -> x = y.
Proof.
  intros Hx Hy E.
  assert (Cx : x = 0%N \/ x = 1%N \/ x = 2%N) by lia.
  assert (Cy : y = 0%N \/ y = 1%N \/ y = 2%N) by lia.
  destruct Cx as [Cx|[Cx|Cx]]; destruct Cy as [Cy|[Cy|Cy]]; subst; simpl in E; (reflexivity || discriminate E).
Qed.

Lemma trit_0 w : trit w 0 = (w mod 3)%N.
Proof. unfold trit. change (N.pow 3 (N.of_nat 0)) with 1%N. rewrite N.div_1_r. reflexivity. Qed.

Lemma trit_S w i : trit w (S i) = trit (w / 3)%N i.
Proof.
  unfold trit. f_equal. rewrite Nat2N.inj_succ, N.pow_succ_r'.
  rewrite N.div_div; [reflexivity | discriminate | apply N.pow_nonzero; discriminate].
Qed.

Lemma trits_eq : forall n w v, (w < 3 ^ N.of_nat n)%N -> (v < 3 ^ N.of_nat n)%N ->
  (forall i, i < n -> trit w i = trit v i) -> w = v.
Proof.
  induction n as [|n IH]; intros w v Hw Hv H.
  - change (3 ^ N.of_nat 0)%N with 1%N in Hw, Hv. lia.
  - rewrite Nat2N.inj_succ, N.pow_succ_r' in Hw, Hv.
    assert (M : (w mod 3 = v mod 3)%N) by (rewrite <- !trit_0; apply H; lia).
    assert (D : (w / 3 = v / 3)%N).
    { apply IH.
      - apply N.div_lt_upper_bound; lia.
      - apply N.div_lt_upper_bound; lia.
      - intros i Hi. rewrite <- !trit_S. apply H. lia. }
    rewrite (N.div_mod w 3) by discriminate. rewrite (N.div_mod v 3) by discriminate.
    rewrite M, D. reflexivity.
Qed.

Definition idx (a b : nat) : nat := (b - 1) * (b - 2) / 2 - 1 + a - 1.

Lemma word_chi_idx w a b : 0 < a -> a < b -> 3 <= b -> word_chi w a b = t2r (trit w (idx a b)).
Proof.
  intros H1 H2 H3. unfold word_chi, idx.
  rewrite (proj2 (Nat.ltb_lt 0 a) H1), (proj2 (Nat.ltb_lt a b) H2), (proj2 (Nat.leb_le 3 b) H3).
  reflexivity.
Qed.

Definition ab_tab : list (nat * nat) :=
  [(1, 3); (2, 3); (1, 4); (2, 4); (3, 4); (1, 5); (2, 5); (3, 5); (4, 5); (1, 6); (2, 6); (3, 6); (4, 6);
   (5, 6); (1, 7); (2, 7); (3, 7); (4, 7); (5, 7); (6, 7)].

Definition ab_okb (i : nat) : bool :=
  let ab := nth i ab_tab (0, 0) in
  andb (Nat.ltb 0 (fst ab)) (andb (Nat.ltb (fst ab) (snd ab)) (andb (Nat.ltb (snd ab) 8)
    (andb (Nat.leb 3 (snd ab)) (Nat.eqb (idx (fst ab) (snd ab)) i)))).

Lemma ab_tab_b : forallb ab_okb (seq 0 20) = true.
Proof. vm_compute. reflexivity. Qed.

Lemma ab_of i : i < 20 -> exists a b, 0 < a /\ a < b /\ b < 8 /\ 3 <= b /\ idx a b = i.
Proof.
  intros H.
  pose proof (proj1 (forallb_forall _ _) ab_tab_b i ltac:(apply in_seq; lia)) as Q.
  unfold ab_okb in Q. cbv zeta in Q. revert Q. destruct (nth i ab_tab (0, 0)) as [a b]. intros Q. cbn [fst snd] in Q.
  repeat rewrite andb_true_iff in Q. destruct Q as (Q1 & Q2 & Q3 & Q4 & Q5).
  apply Nat.ltb_lt in Q1. apply Nat.ltb_lt in Q2. apply Nat.ltb_lt in Q3.
  apply Nat.leb_le in Q4. apply Nat.eqb_eq in Q5.
  exists a, b. split; [|split; [|split; [|split]]]; assumption.
Qed.

Lemma word_eq w v : (w < 3 ^ 20)%N -> (v < 3 ^ 20)%N ->
  (forall a b, a < b -> b < 8 -> word_chi w a b = word_chi v a b) -> w = v.
Proof.
  intros Hw Hv H. apply (trits_eq 20); [exact Hw | exact Hv |].
  intros i Hi. destruct (ab_of i Hi) as (a & b & H1 & H2 & H3 & H4 & H5).
  pose proof (H a b H2 H3) as E. rewrite !word_chi_idx in E by assumption. rewrite H5 in E.
  apply t2r_inj; [apply trit_lt | apply trit_lt | exact E].
Qed.

(* ---- test to list: through the normal form ---- *)

Lemma word_chi_normal w : normal (word_chi w).
Proof. split; [intros j Hj; reflexivity | reflexivity]. Qed.

Lemma ray_eqb_eq a b : ray_eqb a b = true -> a = b.
Proof. destruct a, b; simpl; intros H; (reflexivity || discriminate H). Qed.

Definition agree8 (c : cfg) (v : N) : bool :=
  forallb (fun ab => ray_eqb (fn_of c (fst ab) (snd ab)) (word_chi v (fst ab) (snd ab))) (pairs 8).

Lemma level5_code_b : forallb (fun c => existsb (agree8 c) CODE) (level 5) = true.
Proof. vm_compute. reflexivity. Qed.

Lemma test_to_list w : (w < 3 ^ 20)%N -> GP 8 (word_chi w) -> In w CODE.
Proof.
  intros Hw G.
  pose proof (level_complete (word_chi w) (word_chi_normal w) 5 G) as Hin.
  pose proof (proj1 (forallb_forall _ _) level5_code_b _ Hin) as E. cbv beta in E.
  apply existsb_exists in E. destruct E as [v [Hv Q]].
  assert (Ev : v = w).
  { apply word_eq; [exact (code_below v Hv) | exact Hw |].
    intros a b Hab Hb. unfold agree8 in Q.
    pose proof (proj1 (forallb_forall _ _) Q (a, b) (pairs_in 8 a b Hab Hb)) as R.
    cbv beta in R. cbn [fst snd] in R. apply ray_eqb_eq in R.
    rewrite (fn_agree (word_chi w) 5 (word_chi_normal w) a b Hab ltac:(lia)) in R.
    symmetry. exact R. }
  rewrite <- Ev. exact Hv.
Qed.

Theorem RL7W_TEST_proof : RL7W_TEST.
Proof.
  unfold RL7W_TEST. intros w Hw. split; [exact (test_to_list w Hw) | exact (code_GP w)].
Qed.
