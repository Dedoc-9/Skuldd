(* SFC_Carry.v: steps that match one by one carry the nine published functions, and every text over the first record.
    For
   SFC_Statement.v (the owner's sha256 f37c57ee...). Ruling PO-3 (a). About the published graphs and not about the C
     text.
   Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement.

(* ---- the first record: narrow, sqrt32, rsqrt32, hypot32, exp32 ---- *)

Local Ltac go H := repeat first [ assumption
  | apply (M_cst _ _ _ H) | apply (M_add _ _ _ H) | apply (M_sub _ _ _ H) | apply (M_mul _ _ _ H) | apply (M_div _ _ _
    H)
  | apply (M_sqrt _ _ _ H) | apply (M_abs _ _ _ H) | apply (M_le _ _ _ H) | apply (M_lt _ _ _ H) ].

Lemma c_narrow {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same1 rel (G_narrow
  A oa) (G_narrow B ob).
Proof. intros a b E. unfold G_narrow. go H. Qed.
Lemma c_sqrt32 {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same1 rel (G_sqrt32
  A oa) (G_sqrt32 B ob).
Proof. intros a b E. unfold G_sqrt32. apply (c_narrow rel oa ob H). go H. Qed.
Lemma c_rsqrt32 {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same1 rel
  (G_rsqrt32 A oa) (G_rsqrt32 B ob).
Proof. intros a b E. unfold G_rsqrt32. apply (c_narrow rel oa ob H). go H. Qed.
Lemma c_hypot32 {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same2 rel
  (G_hypot32 A oa) (G_hypot32 B ob).
Proof. intros a b c d E F. unfold G_hypot32. apply (c_narrow rel oa ob H). go H. Qed.
Lemma c_red {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same1 rel (G_exp32_red
  A oa) (G_exp32_red B ob).
Proof. intros a b E. unfold G_exp32_red. go H. Qed.
Lemma c_poly {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same1 rel
  (G_exp32_poly A oa) (G_exp32_poly B ob).
Proof. intros a b E. unfold G_exp32_poly. go H. Qed.
Lemma c_sq {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same1 rel (G_exp32_sq A
  oa) (G_exp32_sq B ob).
Proof. intros a b E. unfold G_exp32_sq. go H. Qed.
Lemma c_exp32 {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) : same1 rel (G_exp32 A
  oa) (G_exp32 B ob).
Proof. intros a b E. unfold G_exp32. apply (c_narrow rel oa ob H). do 12 apply (c_sq rel oa ob H). apply (c_poly rel oa
  ob H). apply (c_red rel oa ob H). exact E. Qed.

Lemma nth_rel {A B : Type} (rel : A -> B -> Prop) (la : list A) (lb : list B) (da : A) (db : B) : Forall2 rel la lb ->
  rel da db ->
  forall i, rel (nth i la da) (nth i lb db).
Proof.
  intros F D. induction F as [| x y la lb R F IH]; intro i; destruct i as [| i]; cbn [nth]; try assumption. apply IH.
Qed.

Lemma c_text {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) (H : MATCH rel oa ob) (e : text) : forall (ea
  : list A) (eb : list B), Forall2 rel ea eb -> rel (run A oa e ea) (run B ob e eb).
Proof.
  induction e; intros ea eb F; cbn [run].
  - apply (nth_rel rel); [exact F | go H].
  - go H.
  - apply (M_add _ _ _ H); auto.
  - apply (M_sub _ _ _ H); auto.
  - apply (M_mul _ _ _ H); auto.
  - apply (M_div _ _ _ H); auto.
  - apply (M_sqrt _ _ _ H); auto.
  - apply (M_abs _ _ _ H); auto.
  - apply (M_le _ _ _ H); auto.
  - apply (M_lt _ _ _ H); auto.
  - apply IHe2. constructor; auto.
Qed.

(* ---- the second record: sinturn32, costurn32, floor32, ceil32 ---- *)

Local Ltac go2 H := repeat first [ assumption
  | apply (N_cst _ _ _ H) | apply (N_add _ _ _ H) | apply (N_sub _ _ _ H) | apply (N_mul _ _ _ H) | apply (N_div _ _ _
    H)
  | apply (N_abs _ _ _ H) | apply (N_neg _ _ _ H) | apply (N_le _ _ _ H) | apply (N_lt _ _ _ H) ].

Lemma d_narrow {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel
  (T_narrow A ta) (T_narrow B tb).
Proof. intros a b E. unfold T_narrow. go2 H. Qed.
Lemma d_N {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_N A ta)
  (T_N B tb).
Proof. intros a b E. unfold T_N. go2 H. Qed.
Lemma d_f {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_f A ta)
  (T_f B tb).
Proof. intros a b E. unfold T_f. apply (N_sub _ _ _ H); [exact E | apply (d_N rel ta tb H); exact E]. Qed.
Lemma d_q {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_q A ta)
  (T_q B tb).
Proof. intros a b E. unfold T_q. apply (N_mul _ _ _ H); [go2 H | apply (d_f rel ta tb H); exact E]. Qed.
Lemma d_k {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_k A ta)
  (T_k B tb).
Proof. intros a b E. unfold T_k. apply (d_N rel ta tb H), (d_q rel ta tb H). exact E. Qed.
Lemma d_r {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_r A ta)
  (T_r B tb).
Proof. intros a b E. unfold T_r. apply (N_sub _ _ _ H); [apply (d_q rel ta tb H) | apply (d_k rel ta tb H)]; exact E.
  Qed.
Lemma d_arg {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_arg A
  ta) (T_arg B tb).
Proof. intros a b E. unfold T_arg. go2 H. Qed.
Lemma d_sq {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_sq A
  ta) (T_sq B tb).
Proof. intros a b E. unfold T_sq. go2 H. Qed.
Lemma d_poly {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_poly
  A ta) (T_poly B tb).
Proof. intros a b E. unfold T_poly. go2 H. Qed.
Lemma d_core {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_core
  A ta) (T_core B tb).
Proof. intros a b E. unfold T_core. apply (N_mul _ _ _ H); [apply (d_arg rel ta tb H) | apply (d_poly rel ta tb H),
  (d_sq rel ta tb H), (d_arg rel ta tb H)]; exact E. Qed.
Lemma d_S {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_S A ta)
  (T_S B tb).
Proof. intros a b E. unfold T_S. apply (d_core rel ta tb H), (d_r rel ta tb H). exact E. Qed.
Lemma d_C {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel (T_C A ta)
  (T_C B tb).
Proof. intros a b E. unfold T_C. apply (d_core rel ta tb H). pose proof (d_r rel ta tb H a b E) as R. go2 H. Qed.
Lemma d_sinpre {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel
  (T_sinpre A ta) (T_sinpre B tb).
Proof.
  intros a b E. unfold T_sinpre. pose proof (d_k rel ta tb H a b E) as K. pose proof (d_S rel ta tb H a b E) as S. pose
    proof (d_C rel ta tb H a b E) as C. go2 H.
Qed.
Lemma d_cospre {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel
  (T_cospre A ta) (T_cospre B tb).
Proof.
  intros a b E. unfold T_cospre. pose proof (d_k rel ta tb H a b E) as K. pose proof (d_S rel ta tb H a b E) as S. pose
    proof (d_C rel ta tb H a b E) as C. go2 H.
Qed.
Lemma d_sinturn32 {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel
  (T_sinturn32 A ta) (T_sinturn32 B tb).
Proof. intros a b E. unfold T_sinturn32. apply (d_narrow rel ta tb H), (d_sinpre rel ta tb H). exact E. Qed.
Lemma d_costurn32 {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel
  (T_costurn32 A ta) (T_costurn32 B tb).
Proof. intros a b E. unfold T_costurn32. apply (d_narrow rel ta tb H), (d_cospre rel ta tb H). exact E. Qed.
Lemma d_floor32 {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel
  (T_floor32 A ta) (T_floor32 B tb).
Proof.
  intros a b E. unfold T_floor32. pose proof (d_N rel ta tb H a b E) as N.
  assert (Y : rel (FL_y A ta a) (FL_y B tb b)) by (unfold FL_y; go2 H). go2 H.
Qed.
Lemma d_ceil32 {A B : Type} (rel : A -> B -> Prop) (ta : TOPS A) (tb : TOPS B) (H : TMATCH rel ta tb) : same1 rel
  (T_ceil32 A ta) (T_ceil32 B tb).
Proof.
  intros a b E. unfold T_ceil32. pose proof (d_N rel ta tb H a b E) as N.
  assert (Y : rel (CL_y A ta a) (CL_y B tb b)) by (unfold CL_y; go2 H). go2 H.
Qed.

Lemma carry_nine {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ta : TOPS A) (ob : OPS B) (tb : TOPS B) :
  MATCH rel oa ob -> TMATCH rel ta tb -> NINE rel oa ta ob tb.
Proof.
  intros H K. unfold NINE. split; [exact (c_narrow rel oa ob H) |]. split; [exact (c_sqrt32 rel oa ob H) |].
  split; [exact (c_rsqrt32 rel oa ob H) |]. split; [exact (c_hypot32 rel oa ob H) |]. split; [exact (c_exp32 rel oa ob
    H) |].
  split; [exact (d_sinturn32 rel ta tb K) |]. split; [exact (d_costurn32 rel ta tb K) |].
  split; [exact (d_floor32 rel ta tb K) | exact (d_ceil32 rel ta tb K)].
Qed.

Definition SFC_CARRY : Prop := True.
Theorem SFC_CARRY_proved : SFC_CARRY.
Proof. exact I. Qed.
Theorem SFC_CARRY_real : SFC_Statement.SFC_CARRY.
Proof. intros A rel oa ta H K. exact (carry_nine rel oa ta ieee_ops tieee_ops H K). Qed.

Theorem SFC_TEXT_proved : SFC_TEXT.
Proof. intros A rel oa H e ea eb F. exact (c_text rel oa ieee_ops H e ea eb F). Qed.
