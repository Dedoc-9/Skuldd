(* PC_Back_RP.v: the Rust and the Python tree of a program mean what the program means, and their texts are what
   print_rust and print_py write; for every program of the word language.
   Written by the assistant (Claude Opus 5.6) on 2026-12-28. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_W32_Unfold PC_W32_Words PC_Print PC_Read PC_Read_RP PC_Back.
Import ListNotations.
Open Scope Z_scope.

Lemma lines_number : forall (A E : Type) (f : A -> E) (line : nat -> A -> list Byte.byte) (txt : nat * E -> list Byte.byte),
  (forall i x, txt (i, f x) = line i x) -> forall l i, lines_from A line i l = concat (map txt (number f i l)).
Proof.
  intros A E f line txt H. induction l as [|x l IH]; intro i; [reflexivity|].
  rewrite number_cons. cbn [map concat]. rewrite H, <- IH. reflexivity.
Qed.

Ltac open_op := match goal with Hs : Forall _ (operands ?o) |- _ =>
  destruct o as [c|a b|a b|a b|a b|a k|a k|a b|a b|a b|a|a b|m a b|a|a]; cbn [operands] in Hs;
  repeat match goal with H : Forall _ (_ :: _) |- _ => apply Forall_cons_iff in H; destruct H end end.

Lemma r_rhs_ok : forall ins vs o, Forall is_word vs -> Forall (fun i => (i < length vs)%nat) (operands o) ->
  op_ok vs o -> r_val ins (nm vs) (r_rhs_tree o) = Some (eval_op vs o).
Proof.
  intros ins vs o Hw Hs Ho. pose proof (fun i => get_nonneg vs i Hw) as G. open_op;
    cbn [r_rhs_tree r_val rexp_rect eval_op op_ok] in *; rewrite ?look_nm by assumption; cbn [r_bin]; rewrite ?amt_b;
    try reflexivity.
  - unfold is_word in Ho. destruct Ho as [H0 H1]. apply Z.leb_le in H0. apply Z.ltb_lt in H1. rewrite H0, H1. reflexivity.
  - destruct Ho as [Ha Hb]. change (2 ^ 16) with 65536 in Ha, Hb. pose proof (G a). pose proof (G b).
    rewrite Z.mod_small; [reflexivity|]. rewrite W_val. apply mul16; lia.
  - rewrite <- land16. reflexivity.
Qed.

Theorem r_tree_ok : forall p ins, well_scoped p -> inputs_ok p ins -> obligations ins (body p) ->
  r_run (r_tree p) ins = Some (eval p ins).
Proof.
  intros p ins [Hs Hout] [Hl Hw] Ho. unfold r_run, r_tree. cbn [r_nin r_nout r_lets r_res].
  rewrite Hl, !Nat.eqb_refl. cbn [andb]. rewrite lets_app, <- Hl, (lets_inputs rexp (r_val ins) RIn ins).
  2:{ intros e i Hi. unfold get. cbn [r_val rexp_rect]. exact (nth_error_nth' ins 0 Hi). }
  rewrite <- Hl in Hs, Hout. rewrite (lets_body rexp (r_val ins) r_rhs_tree (r_rhs_ok ins) (body p) ins Hw Hs Ho).
  rewrite <- run_length in Hout. exact (all_look _ _ Hout).
Qed.

Lemma r_rhs_txt : forall o, r_txt (r_rhs_tree o) = rust_rhs o.
Proof. destruct o; cbn [r_rhs_tree r_txt rexp_rect rust_rhs]; unfold bin, amt_dec; rewrite <- ?app_assoc; reflexivity. Qed.

Theorem r_text_ok : forall name hp hc hr p, r_text name hp hc hr (r_tree p) = print_rust name hp hc hr p.
Proof.
  intros name hp hc hr p. unfold r_text, print_rust, r_tree. cbn [r_nin r_nout r_lets r_res].
  rewrite map_app, concat_app, <- !app_assoc.
  rewrite (lines_number op rexp r_rhs_tree rust_op_line r_let_txt) by
    (intros i x; unfold r_let_txt, rust_op_line; cbn [fst snd]; rewrite r_rhs_txt; reflexivity).
  unfold input_lines. rewrite map_map.
  rewrite (map_ext (fun x : nat => r_let_txt (x, RIn x)) rust_in_line)
    by (intro i; unfold r_let_txt, rust_in_line; cbn [fst snd r_txt rexp_rect]; rewrite <- ?app_assoc; reflexivity).
  reflexivity.
Qed.

Lemma amt_0 : forall k, (0 <=? amt_val k) = true.
Proof. intro k. apply Z.leb_le. pose proof (amt_small k). lia. Qed.

Lemma p_rhs_ok : forall ins vs o, Forall is_word vs -> Forall (fun i => (i < length vs)%nat) (operands o) ->
  op_ok vs o -> p_val ins (nm vs) (p_rhs_tree o) = Some (eval_op vs o).
Proof.
  intros ins vs o Hw Hs Ho. pose proof (fun i => get_nonneg vs i Hw) as G. open_op;
    cbn [p_rhs_tree m32 p_val pexp_rect eval_op op_ok] in *; rewrite ?look_nm by assumption; rewrite ?amt_0; cbn [p_bin Z.leb Z.compare];
    rewrite ?amt_0, ?land32, ?land16; try reflexivity.
  unfold is_word in Ho. destruct Ho as [H0 H1]. apply Z.leb_le in H0. rewrite H0. reflexivity.
Qed.

Theorem p_tree_ok : forall p ins, well_scoped p -> inputs_ok p ins -> obligations ins (body p) ->
  p_run (p_tree p) ins = Some (eval p ins).
Proof.
  intros p ins [Hs Hout] [Hl Hw] Ho. unfold p_run, p_tree. cbn [p_sets p_res].
  rewrite lets_app, <- Hl, (lets_inputs pexp (p_val ins) PIn ins).
  2:{ intros e i Hi. unfold get. cbn [p_val pexp_rect]. exact (nth_error_nth' ins 0 Hi). }
  rewrite <- Hl in Hs, Hout. rewrite (lets_body pexp (p_val ins) p_rhs_tree (p_rhs_ok ins) (body p) ins Hw Hs Ho).
  rewrite <- run_length in Hout. exact (all_look _ _ Hout).
Qed.

Lemma p_rhs_txt : forall o, p_txt (p_rhs_tree o) = py_rhs o.
Proof. destruct o; unfold m32; cbn [p_rhs_tree m32 p_txt pexp_rect py_rhs p_sign]; unfold bin, amt_dec; rewrite <- ?app_assoc; reflexivity. Qed.

Theorem p_text_ok : forall name hp hc hr p, p_text name hp hc hr (p_tree p) = print_py name hp hc hr p.
Proof.
  intros name hp hc hr p. unfold p_text, print_py, p_tree. cbn [p_sets p_res].
  rewrite map_app, concat_app, <- !app_assoc.
  rewrite (lines_number op pexp p_rhs_tree py_op_line p_set_txt) by
    (intros i x; unfold p_set_txt, py_op_line; cbn [fst snd]; rewrite p_rhs_txt; reflexivity).
  unfold input_lines. rewrite map_map.
  rewrite (map_ext (fun x : nat => p_set_txt (x, PIn x)) py_in_line)
    by (intro i; unfold p_set_txt, py_in_line; cbn [fst snd p_txt pexp_rect]; rewrite <- ?app_assoc; reflexivity).
  reflexivity.
Qed.
