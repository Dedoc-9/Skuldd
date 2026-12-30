(* CRQF_Tables.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   THE TABLE FACTS the first tier's proof needs, each by one small computation (vm_compute or reflexivity) over the
   frozen plan table CRQF_Plan.v (325a22cc...2368):
     A48_plan, B48_plan   the C arrays CRQF_A48 and CRQF_B48 are CRQ_NDefs.v's A48 and B48, the kernel's constants
                          cut to 2^-48 (CRQ_A and CRQ_B shifted right by 72);
     tables_in_word       every constant of both arrays is a 64-bit word;
     row_facts, cell_facts  every row of CRQF_ROW from index 1 on, and every cell of CRQF_K26, has
                          1 <= ns <= 7, 1 <= nc <= 7, js >= 0, jc >= 0, bs = 525 + rem48 A48 ns js and
                          bc = 525 + rem48 B48 nc jc: the allowances of nsin and ncos, so that crqf_nsin and
                          crqf_ncos check what CRQ_Narrow.v's nsin_sound and ncos_sound prove sound.
   Row 0 of CRQF_ROW, all zeros, is not checked: crqf_fast reads CRQF_ROW at k - 26 for 27 <= k <= 43 and at 18
   and 19, never at 0. Integers only; nothing assumed. These are the only computations the proof needs. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQL_Limb_Statement.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
From MKF.sincos32c_fast Require Import CRQ_NDefs.
Import ListNotations.
Local Open Scope Z_scope.

Lemma A48_plan : CRQF_A48 = A48.
Proof. vm_compute. reflexivity. Qed.

Lemma B48_plan : CRQF_B48 = B48.
Proof. vm_compute. reflexivity. Qed.

Lemma A48_length : length CRQF_A48 = 14%nat.
Proof. reflexivity. Qed.

Lemma B48_length : length CRQF_B48 = 15%nat.
Proof. reflexivity. Qed.

Definition in_word (c : Z) : bool := (0 <=? c) && (c <? 18446744073709551616).

Lemma tables_in_word_b : forallb in_word (CRQF_A48 ++ CRQF_B48) = true.
Proof. vm_compute. reflexivity. Qed.

Lemma tables_in_word : forall c : Z, In c (CRQF_A48 ++ CRQF_B48) -> 0 <= c < 18446744073709551616.
Proof.
  intros c H. pose proof tables_in_word_b as B. rewrite forallb_forall in B.
  specialize (B c H). unfold in_word in B. apply andb_true_iff in B. destruct B as [B1 B2].
  apply Z.leb_le in B1. apply Z.ltb_lt in B2. lia.
Qed.

(* the facts of one row (ns, js, nc, jc, bs, bc) *)
Definition row_ok (r : Z * Z * Z * Z * Z * Z) : bool :=
  let '(ns, js, nc, jc, bs, bc) := r in
  (1 <=? ns) && (ns <=? 7) && (1 <=? nc) && (nc <=? 7) && (0 <=? js) && (js <=? 100) &&
  (0 <=? jc) && (jc <=? 100) && (0 <=? bs) && (bs <? 2097152) && (0 <=? bc) && (bc <? 2097152) &&
  (bs =? 525 + rem48 A48 (Z.to_nat ns) js) && (bc =? 525 + rem48 B48 (Z.to_nat nc) jc).

Definition row_prop (r : Z * Z * Z * Z * Z * Z) : Prop :=
  let '(ns, js, nc, jc, bs, bc) := r in
  1 <= ns <= 7 /\ 1 <= nc <= 7 /\ 0 <= js <= 100 /\ 0 <= jc <= 100 /\ 0 <= bs < 2097152 /\
  0 <= bc < 2097152 /\ bs = 525 + rem48 A48 (Z.to_nat ns) js /\ bc = 525 + rem48 B48 (Z.to_nat nc) jc.

Lemma row_ok_prop : forall r, row_ok r = true -> row_prop r.
Proof.
  intros [[[[[ns js] nc] jc] bs] bc] H. unfold row_ok in H. unfold row_prop.
  cbv beta iota in H. cbv beta iota.
  repeat match goal with Hb : (_ && _) = true |- _ => apply andb_true_iff in Hb; destruct Hb end.
  repeat match goal with
         | Hb : (_ <=? _) = true |- _ => apply Z.leb_le in Hb
         | Hb : (_ <? _) = true |- _ => apply Z.ltb_lt in Hb
         | Hb : (_ =? _) = true |- _ => apply Z.eqb_eq in Hb
         end.
  repeat split; assumption.
Qed.

Lemma rows_ok_b : forallb row_ok (tl CRQF_ROW) = true.
Proof. vm_compute. reflexivity. Qed.

Lemma cells_ok_b : forallb row_ok CRQF_K26 = true.
Proof. vm_compute. reflexivity. Qed.

Lemma crqf_at_in : forall {A : Type} (t : list A) (i : Z) (x : A), crqf_at t i = Some x ->
  0 <= i /\ nth_error t (Z.to_nat i) = Some x.
Proof.
  intros A t i x H. unfold crqf_at in H. destruct (Z.ltb_spec i 0) as [Hi|Hi]; [discriminate H|].
  split; [exact Hi | exact H].
Qed.

Theorem row_facts : forall (i : Z) (r : Z * Z * Z * Z * Z * Z), 1 <= i -> crqf_at CRQF_ROW i = Some r ->
  row_prop r.
Proof.
  intros i r Hi H. apply crqf_at_in in H. destruct H as [_ H].
  apply row_ok_prop. pose proof rows_ok_b as B. rewrite forallb_forall in B. apply B.
  revert H. destruct (Z.to_nat i) as [|n] eqn:En; intro H; [lia|].
  change CRQF_ROW with (hd (0, 0, 0, 0, 0, 0) CRQF_ROW :: tl CRQF_ROW) in H.
  cbn [nth_error] in H. exact (nth_error_In _ _ H).
Qed.

Theorem cell_facts : forall (i : Z) (r : Z * Z * Z * Z * Z * Z), crqf_at CRQF_K26 i = Some r -> row_prop r.
Proof.
  intros i r H. apply crqf_at_in in H. destruct H as [_ H].
  apply row_ok_prop. pose proof cells_ok_b as B. rewrite forallb_forall in B. apply B.
  exact (nth_error_In _ _ H).
Qed.

Print Assumptions A48_plan.
Print Assumptions tables_in_word.
Print Assumptions row_facts.
Print Assumptions cell_facts.
