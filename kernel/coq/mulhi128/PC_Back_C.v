(* PC_Back_C.v: the C tree of a program means what the program means, and its text is what print_c writes; for every
   program of the word language. Written by the assistant (Claude Opus 5.6) on 2026-12-28. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_W32_Unfold PC_W32_Words PC_Print PC_Read PC_Read_C PC_Back.
Import ListNotations.
Open Scope Z_scope.

(** 4. The tree means what the program means. *)
Lemma c_rhs_ok : forall ins vs o, Forall is_word vs -> Forall (fun i => (i < length vs)%nat) (operands o) ->
  op_ok vs o -> c_init ins (nm vs) (c_rhs_tree o) = Some (eval_op vs o).
Proof.
  intros ins vs o Hw Hs Ho. pose proof (fun i => get_nonneg vs i Hw) as G. unfold c_init.
  destruct o as [c|a b|a b|a b|a b|a k|a k|a b|a b|a b|a|a b|m a b|a|a]; cbn [operands] in Hs;
    repeat match goal with H : Forall _ (_ :: _) |- _ => apply Forall_cons_iff in H; destruct H end;
    cbn [c_rhs_tree c_val cterm_rect eval_op op_ok] in *; rewrite ?look_nm, ?amt_i by assumption; cbn [c_bin]; rewrite ?amt_b;
    try reflexivity.
  - unfold is_word in Ho. destruct Ho as [H0 H1]. apply Z.leb_le in H0. apply Z.ltb_lt in H1. rewrite H0, H1. reflexivity.
  - destruct Ho as [Ha Hb]. change (2 ^ 16) with 65536 in Ha, Hb. pose proof (G a). pose proof (G b).
    rewrite Z.mod_small; [reflexivity|]. rewrite W_val. apply mul16; lia.
  - destruct (get vs a <? get vs b); reflexivity.
  - rewrite <- land16. reflexivity.
Qed.

Theorem c_tree_ok : forall p ins, well_scoped p -> inputs_ok p ins -> obligations ins (body p) ->
  c_run (c_tree p) ins = Some (eval p ins).
Proof.
  intros p ins [Hs Hout] [Hl Hw] Ho. unfold c_run, c_tree. cbn [c_nin c_nout c_decls c_outs].
  assert (B : forall ks j n, (j + length ks <= n)%nat ->
    forallb (fun d : nat * nat => Nat.ltb (fst d) n) (number (fun k : nat => k) j ks) = true).
  { induction ks as [|k ks IH]; intros j n H; [reflexivity|]. rewrite number_cons. cbn [forallb fst length] in *.
    apply andb_true_intro. split; [apply Nat.ltb_lt; lia | apply IH; lia]. }
  rewrite Hl, Nat.eqb_refl, B by lia. cbn [andb].
  rewrite lets_app, <- Hl, (lets_inputs cterm (c_init ins) CIn ins).
  2:{ intros e i Hi. unfold c_init, get. cbn [c_val cterm_rect]. rewrite (nth_error_nth' ins 0 Hi). reflexivity. }
  rewrite <- Hl in Hs, Hout. rewrite (lets_body cterm (c_init ins) c_rhs_tree (c_rhs_ok ins) (body p) ins Hw Hs Ho).
  rewrite <- run_length in Hout.
  pose proof (lets_cells (run ins (body p)) (outs p) [] Hout) as C. cbn [length app] in C.
  change (nm []) with (@nil (nat * Z)) in C. rewrite C.
  rewrite <- (length_map (get (run ins (body p))) (outs p)), all_cells. reflexivity.
Qed.

Lemma c_rhs_txt : forall o, c_txt (c_rhs_tree o) = c_rhs o.
Proof.
  destruct o; cbn [c_rhs_tree c_txt cterm_rect c_rhs c_sign]; unfold bin, amt_dec; rewrite <- ?app_assoc; reflexivity.
Qed.

Lemma lines_number : forall (A E : Type) (f : A -> E) (line : nat -> A -> list Byte.byte) (txt : nat * E -> list Byte.byte),
  (forall i x, txt (i, f x) = line i x) -> forall l i, lines_from A line i l = concat (map txt (number f i l)).
Proof.
  intros A E f line txt H. induction l as [|x l IH]; intro i; [reflexivity|].
  rewrite number_cons. cbn [map concat]. rewrite H, <- IH. reflexivity.
Qed.

Theorem c_text_ok : forall name hp hc hr p, c_text name hp hc hr (c_tree p) = print_c name hp hc hr p.
Proof.
  intros name hp hc hr p. unfold c_text, print_c, c_tree. cbn [c_nin c_nout c_decls c_outs].
  rewrite map_app, concat_app, <- !app_assoc.
  rewrite (lines_number op cterm c_rhs_tree c_op_line c_decl_txt) by
    (intros i x; unfold c_decl_txt, c_op_line; cbn [fst snd]; rewrite c_rhs_txt; reflexivity).
  rewrite (lines_number nat nat (fun k : nat => k) c_out_line c_store_txt) by (intros i x; reflexivity).
  unfold input_lines. rewrite map_map.
  rewrite (map_ext (fun x : nat => c_decl_txt (x, CIn x)) c_in_line)
    by (intro i; unfold c_decl_txt, c_in_line; cbn [fst snd c_txt cterm_rect]; rewrite <- ?app_assoc; reflexivity).
  reflexivity.
Qed.
