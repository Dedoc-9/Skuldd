(* PC_Back_L.v: the procedure of a program's law, called with any old outputs, sets the program's results, and the
   law's text is what print_law writes; for every program that has a law without gaps.
   Written by the assistant (Claude Opus 5.6) on 2026-12-28. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_W32_Unfold PC_W32_Words PC_Print_Law2 PC_Read PC_Read_L PC_Back.
Import ListNotations.
Open Scope Z_scope.

(** 4. Lemmas on lists of statements. *)
Lemma steps_nil : forall call s, steps call [] s = Some s.
Proof. reflexivity. Qed.
Lemma steps_none : forall call l,
  fold_left (fun (a : option store) (x : lst) => match a with Some s => l_step call s x | None => None end) l None = None.
Proof. intros call. induction l as [|x l IH]; [reflexivity | exact IH]. Qed.
Lemma steps_cons : forall call x l s, steps call (x :: l) s = match l_step call s x with Some t => steps call l t | None => None end.
Proof. intros call x l s. unfold steps. cbn [fold_left]. destruct (l_step call s x); [reflexivity | apply steps_none]. Qed.
Lemma steps_app : forall call a b s, steps call (app a b) s = match steps call a s with Some t => steps call b t | None => None end.
Proof.
  intros call a b s. unfold steps. rewrite fold_left_app.
  match goal with |- fold_left _ b ?t = _ => destruct t end; [reflexivity | apply steps_none].
Qed.
Lemma steps_same : forall call l s, Forall (fun x => l_step call s x = Some s) l -> steps call l s = Some s.
Proof. intros call l s H. induction H as [|x l Hx H IH]; [reflexivity|]. rewrite steps_cons, Hx. exact IH. Qed.

Lemma imap_nil : forall (A B : Type) (f : nat -> A -> B) i, imap f i [] = [].
Proof. reflexivity. Qed.
Lemma imap_cons : forall (A B : Type) (f : nat -> A -> B) i x l, imap f i (x :: l) = f i x :: imap f (S i) l.
Proof. reflexivity. Qed.
Lemma imap_seq : forall (B : Type) (f : nat -> Z -> B) l i,
  map (fun k => f (i + k)%nat (nth k l 0)) (seq 0 (length l)) = imap f i l.
Proof.
  intros B f. induction l as [|x l IH]; intro i; [reflexivity|]. rewrite imap_cons. cbn [length seq map nth].
  rewrite Nat.add_0_r, <- seq_shift, map_map. f_equal. rewrite <- IH. apply map_ext. intro k. rewrite Nat.add_succ_r. reflexivity.
Qed.

(* numbers that fit *)
Definition fits (z : Z) : Prop := 0 <= z < 9223372036854775808.
Lemma chk_ok : forall z, -9223372036854775808 <= z < 9223372036854775808 -> chk z = Some z.
Proof.
  intros z H. unfold chk. change (2 ^ 63) with 9223372036854775808.
  replace ((- (9223372036854775808) <=? z) && (z <? 9223372036854775808)) with true; [reflexivity|].
  symmetry. apply andb_true_intro. split; [apply Z.leb_le | apply Z.ltb_lt]; lia.
Qed.
Lemma l_num : forall s z, fits z -> l_val s (LN z) = Some z.
Proof.
  intros s z [H0 H1]. cbn [l_val lexp_rect]. change (2 ^ 63) with 9223372036854775808.
  apply Z.leb_le in H0. apply Z.ltb_lt in H1. rewrite H0, H1. reflexivity.
Qed.
Lemma word_fits : forall z, is_word z -> fits z.
Proof. intros z H. unfold is_word in H. rewrite W_val in H. unfold fits. lia. Qed.

(** 5. The body of the procedure. *)
Lemma get_app_l : forall vs x i, (i < length vs)%nat -> get (app vs [x]) i = get vs i.
Proof. intros vs x i H. unfold get. apply app_nth1. exact H. Qed.
Lemma pow_small : forall k, 1 <= 2 ^ amt_val k <= 2147483648.
Proof.
  intro k. pose proof (amt_small k) as [H0 H1]. split.
  - change 1 with (2 ^ 0). apply Z.pow_le_mono_r; lia.
  - change 2147483648 with (2 ^ 31). apply Z.pow_le_mono_r; lia.
Qed.

Lemma op_sts_ok : forall call vs os sd o, is_gap o = false -> Forall is_word vs ->
  Forall (fun i => (i < length vs)%nat) (operands o) -> op_ok vs o ->
  steps call (op_sts (length vs) o) (mk_store (nm vs) os sd) = Some (mk_store (nm (app vs [eval_op vs o])) os sd).
Proof.
  intros call vs os sd o Hg Hw Hs Ho. pose proof (fun i => get_nonneg vs i Hw) as G.
  assert (D : forall e v, l_val (mk_store (nm vs) os sd) e = Some v ->
    l_step call (mk_store (nm vs) os sd) (SLetV (length vs) e) = Some (mk_store (nm (app vs [v])) os sd)).
  { intros e v He. cbn [l_step]. rewrite He. cbn [sv]. rewrite bind_nm. reflexivity. }
  assert (B : forall a, (a < length vs)%nat -> get vs a < 65536 -> l_cond (mk_store (nm vs) os sd) (below a) = Some true).
  { intros a Ha Hb. unfold below. cbn [l_cond lcond_rect]. rewrite l_num by (unfold fits; lia).
    cbn [l_val lexp_rect sv]. rewrite look_nm by exact Ha. cbn [l_rel]. apply Z.ltb_lt in Hb. rewrite Hb. reflexivity. }
  destruct o as [c|a b|a b|a b|a b|a k|a k|a b|a b|a b|a|a b|m a b|a|a]; try discriminate Hg; cbn [operands] in Hs;
    repeat match goal with H : Forall _ (_ :: _) |- _ => apply Forall_cons_iff in H; destruct H end;
    cbn [op_sts op_ok eval_op] in *; rewrite ?steps_cons; unfold w32.
  - rewrite (D _ c); [reflexivity|]. apply l_num, word_fits. exact Ho.
  - rewrite (D _ ((get vs a + get vs b) mod W)); [reflexivity|]. pose proof (G a). pose proof (G b).
    cbn [l_val lexp_rect sv]. rewrite !look_nm by assumption. cbn [l_bin]. rewrite chk_ok by lia. cbn [Z.leb Z.ltb Z.compare Z.pow Z.pow_pos Pos.iter Z.mul Pos.mul Pos.compare Pos.compare_cont andb].
    rewrite W_val. apply chk_ok. pose proof (Z.mod_pos_bound (get vs a + get vs b) 4294967296 ltac:(lia)). lia.
  - rewrite (D _ ((get vs a - get vs b) mod W)); [reflexivity|]. pose proof (G a). pose proof (G b).
    cbn [l_val lexp_rect sv]. rewrite !look_nm by assumption. cbn [l_bin]. rewrite chk_ok by lia. cbn [Z.leb Z.ltb Z.compare Z.pow Z.pow_pos Pos.iter Z.mul Pos.mul Pos.compare Pos.compare_cont andb].
    rewrite W_val. apply chk_ok. pose proof (Z.mod_pos_bound (get vs a - get vs b) 4294967296 ltac:(lia)). lia.
  - destruct Ho as [Ha Hb]. change (2 ^ 16) with 65536 in Ha, Hb.
    unfold l_step at 1. unfold holds. cbn [l_cond lcond_rect]. fold (l_cond (mk_store (nm vs) os sd) (below a)). fold (l_cond (mk_store (nm vs) os sd) (below b)).
    rewrite !B by assumption. cbv iota beta. rewrite steps_cons. rewrite (D _ (get vs a * get vs b)); [reflexivity|]. pose proof (G a). pose proof (G b).
    pose proof (mul16 (get vs a) (get vs b) ltac:(lia) ltac:(lia)).
    cbn [l_val lexp_rect sv]. rewrite !look_nm by assumption. cbn [l_bin]. apply chk_ok. lia.
  - rewrite (D _ ((get vs a * 2 ^ amt_val k) mod W)); [reflexivity|]. pose proof (G a) as Ga. pose proof (pow_small k) as P.
    pose proof (l_num (mk_store (nm vs) os sd) (2 ^ amt_val k) ltac:(unfold fits; lia)) as Q.
    pose proof (l_num (mk_store (nm vs) os sd) 4294967296 ltac:(unfold fits; lia)) as Q2.
    cbn [l_val lexp_rect sv] in *. rewrite Q, Q2, !look_nm by assumption. cbn [l_bin].
    assert (M : 0 <= get vs a * 2 ^ amt_val k <= 4294967295 * 2147483648) by (split; [nia | apply Z.mul_le_mono_nonneg; lia]).
    rewrite chk_ok by lia. change (0 <? 4294967296) with true. cbv iota. rewrite W_val. apply chk_ok.
    pose proof (Z.mod_pos_bound (get vs a * 2 ^ amt_val k) 4294967296 ltac:(lia)). lia.
  - rewrite (D _ (get vs a / 2 ^ amt_val k)); [reflexivity|]. pose proof (G a) as Ga. pose proof (pow_small k) as P.
    pose proof (l_num (mk_store (nm vs) os sd) (2 ^ amt_val k) ltac:(unfold fits; lia)) as Q.
    cbn [l_val lexp_rect sv] in *. rewrite Q, !look_nm by assumption.
    replace (0 <? 2 ^ amt_val k) with true by (symmetry; apply Z.ltb_lt; lia). apply chk_ok.
    pose proof (Z.div_pos (get vs a) (2 ^ amt_val k) ltac:(lia) ltac:(lia)).
    pose proof (Z.div_le_upper_bound (get vs a) (2 ^ amt_val k) (get vs a) ltac:(lia) ltac:(nia)). lia.
  - rewrite (D _ (MASK - get vs a)); [reflexivity|]. pose proof (G a) as Ga.
    pose proof (l_num (mk_store (nm vs) os sd) 4294967295 ltac:(unfold fits; lia)) as Q.
    cbn [l_val lexp_rect sv] in *. rewrite Q, !look_nm by assumption. cbn [l_bin]. change MASK with 4294967295. apply chk_ok. lia.
  - rewrite (D _ 0) by reflexivity. rewrite steps_cons. unfold l_step at 1. cbn [l_cond lcond_rect l_val lexp_rect sv].
    rewrite !look_nm by (rewrite length_app; cbn [length]; lia). rewrite !get_app_l by assumption. cbn [l_rel].
    destruct (get vs a <? get vs b); [|reflexivity].
    change (if (0 <=? 4294967295) && (4294967295 <? 2 ^ 63) then Some 4294967295 else None) with (Some 4294967295).
    cbn [sv]. rewrite (upd_nm vs [] 0 4294967295). reflexivity.
  - rewrite (D _ (get vs a mod 2 ^ 16)); [reflexivity|]. pose proof (G a) as Ga.
    pose proof (l_num (mk_store (nm vs) os sd) 65536 ltac:(unfold fits; lia)) as Q.
    cbn [l_val lexp_rect sv] in *. rewrite Q, !look_nm by assumption. cbn [l_bin]. change (0 <? 65536) with true. cbv iota.
    change (2 ^ 16) with 65536. apply chk_ok. pose proof (Z.mod_pos_bound (get vs a) 65536 ltac:(lia)). lia.
  - change (2 ^ 16) with 65536 in Ho. unfold l_step at 1. unfold holds. rewrite B by assumption.
    cbv iota beta. rewrite steps_cons. rewrite (D _ (get vs a)); [reflexivity|]. cbn [l_val lexp_rect sv]. apply look_nm. assumption.
Qed.

Lemma body_sts : forall call b vs os sd, existsb is_gap b = false -> Forall is_word vs -> scoped (length vs) b -> obligations vs b ->
  steps call (concat (imap op_sts (length vs) b)) (mk_store (nm vs) os sd) = Some (mk_store (nm (run vs b)) os sd).
Proof.
  intros call. induction b as [|o r IH]; intros vs os sd Hg Hw Hs Ho;
    rewrite ?imap_nil, ?imap_cons, ?scoped_nil, ?scoped_cons, ?obligations_nil, ?obligations_cons, ?run_nil, ?run_cons in *;
    cbn [concat existsb] in *.
  - reflexivity.
  - apply orb_false_iff in Hg as [Hg1 Hg2]. destruct Hs as [Hs1 Hs2]. destruct Ho as [Ho1 Ho2].
    rewrite steps_app, (op_sts_ok call vs os sd o Hg1 Hw Hs1 Ho1).
    assert (L : length (app vs [eval_op vs o]) = S (length vs)) by (rewrite length_app; cbn [length]; lia).
    rewrite <- L. apply IH; [exact Hg2 | | rewrite L; exact Hs2 | exact Ho2].
    apply Forall_app. split; [exact Hw|]. constructor; [apply eval_op_word; assumption | constructor].
Qed.

(** 6. Guards, stores, ranges, sayings. *)
Lemma range_v : forall vs os sd i, Forall is_word vs -> (i < length vs)%nat ->
  l_cond (mk_store (nm vs) os sd) (in_range (LV i)) = Some true.
Proof.
  intros vs os sd i Hw Hi. pose proof (get_nonneg vs i Hw) as G. unfold in_range. cbn [l_cond lcond_rect].
  rewrite !l_num by (unfold fits; lia). cbn [l_val lexp_rect sv]. rewrite look_nm by exact Hi. cbn [l_rel].
  replace (0 <=? get vs i) with true by (symmetry; apply Z.leb_le; lia). f_equal. apply Z.leb_le. lia.
Qed.
Lemma range_o : forall vs os sd j, Forall is_word os -> (j < length os)%nat ->
  l_cond (mk_store vs (nm os) sd) (in_range (LO j)) = Some true.
Proof.
  intros vs os sd i Hw Hi. pose proof (get_nonneg os i Hw) as G. unfold in_range. cbn [l_cond lcond_rect].
  rewrite !l_num by (unfold fits; lia). cbn [l_val lexp_rect so]. rewrite look_nm by exact Hi. cbn [l_rel].
  replace (0 <=? get os i) with true by (symmetry; apply Z.leb_le; lia). f_equal. apply Z.leb_le. lia.
Qed.

Lemma set_outs : forall call vs sd ks acc old, Forall (fun k => (k < length vs)%nat) ks -> length old = length ks ->
  steps call (imap (fun j k => SSetO j (LV k)) (length acc) ks) (mk_store (nm vs) (nm (app acc old)) sd)
  = Some (mk_store (nm vs) (nm (app acc (map (get vs) ks))) sd).
Proof.
  intros call vs sd. induction ks as [|k ks IH]; intros acc old H L; destruct old as [|z old]; try discriminate L.
  - reflexivity.
  - pose proof (Forall_inv H) as Hk. pose proof (Forall_inv_tail H) as Ht. rewrite imap_cons, steps_cons.
    cbn [l_step l_val lexp_rect sv so]. rewrite look_nm by exact Hk. rewrite upd_nm. cbn [on_o].
    pose proof (IH (app acc [get vs k]) old Ht ltac:(cbn [length] in L; lia)) as I. rewrite length_app in I. cbn [length] in I.
    replace (length acc + 1)%nat with (S (length acc)) in I by lia. rewrite <- !app_assoc in I. exact I.
Qed.

Lemma set_ins : forall call os sd xs acc old, Forall is_word xs -> length old = length xs ->
  steps call (imap (fun i y => SSetV i (LN y)) (length acc) xs) (mk_store (nm (app acc old)) os sd)
  = Some (mk_store (nm (app acc xs)) os sd).
Proof.
  intros call os sd. induction xs as [|x xs IH]; intros acc old H L; destruct old as [|z old]; try discriminate L.
  - reflexivity.
  - rewrite imap_cons, steps_cons. cbn [l_step sv so]. rewrite l_num by (apply word_fits; exact (Forall_inv H)). rewrite upd_nm. cbn [on_v].
    pose proof (IH (app acc [x]) old (Forall_inv_tail H) ltac:(cbn [length] in L; lia)) as I. rewrite length_app in I. cbn [length] in I.
    replace (length acc + 1)%nat with (S (length acc)) in I by lia. rewrite <- !app_assoc in I. exact I.
Qed.

Lemma lets_v : forall call n os sd, steps call (map (fun i => SLetV i (LN 0)) (seq 0 n)) (mk_store [] os sd)
  = Some (mk_store (nm (repeat 0 n)) os sd).
Proof.
  intros call n os sd. induction n as [|n IH]; [reflexivity|]. rewrite seq_S, map_app, steps_app, IH. cbn [map Nat.add].
  rewrite steps_cons. cbn [l_step]. rewrite l_num by (unfold fits; lia). cbn [sv].
  pose proof (bind_nm (repeat 0 n) 0) as B. rewrite repeat_length in B. rewrite B. cbn [on_v sv so said].
  rewrite steps_nil, <- repeat_cons. reflexivity.
Qed.
Lemma lets_o : forall call n vs sd, steps call (map (fun j => SLetO j (LN 0)) (seq 0 n)) (mk_store vs [] sd)
  = Some (mk_store vs (nm (repeat 0 n)) sd).
Proof.
  intros call n vs sd. induction n as [|n IH]; [reflexivity|]. rewrite seq_S, map_app, steps_app, IH. cbn [map Nat.add].
  rewrite steps_cons. cbn [l_step]. rewrite l_num by (unfold fits; lia). cbn [so].
  pose proof (bind_nm (repeat 0 n) 0) as B. rewrite repeat_length in B. rewrite B. cbn [on_o sv so said].
  rewrite steps_nil, <- repeat_cons. reflexivity.
Qed.

Lemma says : forall call vs os n sd, (n <= length os)%nat ->
  steps call (map SSay (seq 0 n)) (mk_store vs (nm os) sd) = Some (mk_store vs (nm os) (app sd (firstn n os))).
Proof.
  intros call vs os n sd. induction n as [|n IH]; intro H.
  - cbn [seq map firstn]. rewrite app_nil_r. reflexivity.
  - rewrite seq_S, map_app, steps_app, IH by lia. cbn [map Nat.add]. rewrite steps_cons. cbn [l_step so sv said].
    rewrite look_nm by lia. rewrite steps_nil, <- app_assoc. unfold get. rewrite <- firstn_snoc by lia. reflexivity.
Qed.

Lemma imap_forall : forall (A B : Type) (f : nat -> A -> B) (P : B -> Prop) (d : A) l i,
  (forall k, (k < length l)%nat -> P (f (i + k)%nat (nth k l d))) -> Forall P (imap f i l).
Proof.
  intros A B f P d. induction l as [|x l IH]; intros i H; [constructor|]. rewrite imap_cons. constructor.
  - pose proof (H 0%nat ltac:(cbn [length]; lia)) as H0. rewrite Nat.add_0_r in H0. exact H0.
  - apply IH. intros k Hk. pose proof (H (S k) ltac:(cbn [length]; lia)) as Hs. rewrite Nat.add_succ_r in Hs. exact Hs.
Qed.

(** 7. One call: for every admissible input. *)
Definition fine (p : program) (ins : list Z) : Prop := inputs_ok p ins /\ obligations ins (body p).

Lemma eval_words : forall p ins, fine p ins -> Forall is_word (eval p ins) /\ length (eval p ins) = length (outs p).
Proof.
  intros p ins [[_ Hw] Ho]. unfold eval. split; [|apply length_map].
  apply Forall_forall. intros y Hy. apply in_map_iff in Hy as [k [<- _]]. apply get_word. exact (run_words _ _ Hw Ho).
Qed.

Lemma firstn_nm : forall a b, firstn (length (nm a)) (nm (app a b)) = nm a.
Proof.
  intros a b. unfold nm. rewrite nmf_app, firstn_app, Nat.sub_diag, firstn_O, app_nil_r. apply firstn_all.
Qed.

Lemma run_grows : forall b vs, exists t, run vs b = app vs t.
Proof.
  induction b as [|o r IH]; intro vs; rewrite ?run_nil, ?run_cons.
  - exists []. rewrite app_nil_r. reflexivity.
  - destruct (IH (app vs [eval_op vs o])) as [t Ht]. exists (eval_op vs o :: t). rewrite Ht, <- app_assoc. reflexivity.
Qed.

Theorem l_call_ok : forall cans p ins old sd, existsb is_gap (body p) = false -> well_scoped p -> fine p ins ->
  length old = length (outs p) ->
  l_call (l_tree cans p) (mk_store (nm ins) (nm old) sd) = Some (mk_store (nm ins) (nm (eval p ins)) sd).
Proof.
  intros cans p ins old sd Hg [Hs Hout] Hf Lo. pose proof (eval_words p ins Hf) as [Ew El]. destruct Hf as [[Hl Hw] Ho].
  unfold l_call, l_tree. cbn [l_proc]. unfold l_tree_proc. rewrite steps_app. rewrite steps_same.
  2:{ apply Forall_forall. intros x Hx. apply in_map_iff in Hx as [i [<- Hi]]. apply in_seq in Hi.
      cbn [l_step]. unfold holds. rewrite range_v; [reflexivity | exact Hw | lia]. }
  rewrite <- Hl in Hs, Hout |- *. cbv iota beta. rewrite steps_app, body_sts by assumption. cbv iota beta. rewrite steps_app. rewrite <- run_length in Hout.
  pose proof (set_outs (fun _ => None) (run ins (body p)) sd (outs p) [] old Hout Lo) as So. cbn [length app] in So.
  rewrite So. fold (eval p ins). cbv iota beta. rewrite steps_same.
  2:{ apply Forall_forall. intros x Hx. apply in_map_iff in Hx as [j [<- Hj]]. apply in_seq in Hj.
      cbn [l_step]. unfold holds. rewrite range_o; [reflexivity | exact Ew | rewrite El; lia]. }
  cbn [sv so said]. destruct (run_grows (body p) ins) as [t Ht]. rewrite Ht, firstn_nm. do 2 f_equal.
  replace (length (nm old)) with (length (nm (eval p ins))); [apply firstn_all|].
  unfold nm, nmf. rewrite !length_combine, !length_seq, El, Lo. reflexivity.
Qed.

(** 8. The whole law: it completes, and it says the program's results on its rows, in their order. *)
Lemma row_ok : forall cans p x vs old sd, existsb is_gap (body p) = false -> well_scoped p -> fine p x ->
  length vs = n_in p -> length old = length (outs p) ->
  steps (l_call (l_tree cans p)) (l_tree_row p x) (mk_store (nm vs) (nm old) sd)
  = Some (mk_store (nm x) (nm (eval p x)) (app sd (eval p x))).
Proof.
  intros cans p x vs old sd Hg Hs Hf Lv Lo. pose proof (eval_words p x Hf) as [Ew El]. pose proof Hf as [[Hl Hw] _].
  unfold l_tree_row. rewrite steps_app, <- Hl.
  pose proof (imap_seq lst (fun i y => SSetV i (LN y)) x 0) as Q. cbn [Nat.add] in Q. rewrite Q.
  pose proof (set_ins (l_call (l_tree cans p)) (nm old) sd x [] vs Hw ltac:(lia)) as I. cbn [length app] in I. rewrite I.
  cbv iota beta. rewrite steps_cons. cbn [l_step]. rewrite (l_call_ok cans p x old sd Hg Hs Hf Lo).
  rewrite steps_app, <- El, says by lia. rewrite firstn_all. apply steps_same.
  apply (imap_forall Z lst _ _ 0). intros k Hk. cbn [l_step]. unfold holds. cbn [l_cond lcond_rect].
  rewrite l_num.
  2:{ apply word_fits. rewrite Forall_forall in Ew. apply Ew. apply nth_In. exact Hk. }
  cbn [l_val lexp_rect so]. rewrite look_nm by exact Hk. cbn [l_rel Nat.add]. unfold get. rewrite Z.eqb_refl. reflexivity.
Qed.

Theorem l_run_ok : forall cans p, existsb is_gap (body p) = false -> well_scoped p -> Forall (fine p) cans ->
  l_run (l_tree cans p) = Some (concat (map (eval p) cans)).
Proof.
  intros cans p Hg Hs Hc. unfold l_run. set (call := l_call (l_tree cans p)). unfold l_tree. cbn [l_top l_after].
  rewrite steps_app, steps_app, lets_v, lets_o.
  assert (R : forall rows vs old sd, Forall (fine p) rows -> length vs = n_in p -> length old = length (outs p) ->
    exists v o, steps call (concat (map (l_tree_row p) rows)) (mk_store (nm vs) (nm old) sd)
      = Some (mk_store v o (app sd (concat (map (eval p) rows))))).
  { induction rows as [|x rows IH]; intros vs old sd H Lv Lo.
    - exists (nm vs), (nm old). cbn [map concat]. rewrite app_nil_r. reflexivity.
    - cbn [map concat]. rewrite steps_app. unfold call. rewrite (row_ok cans p x vs old sd Hg Hs (Forall_inv H) Lv Lo). fold call.
      pose proof (eval_words p x (Forall_inv H)) as [_ El]. pose proof (Forall_inv H) as [[Hl _] _].
      destruct (IH x (eval p x) (app sd (eval p x)) (Forall_inv_tail H) Hl El) as [v [o E]].
      exists v, o. rewrite E, app_assoc. reflexivity. }
  destruct (R cans (repeat 0 (n_in p)) (repeat 0 (length (outs p))) [] Hc (repeat_length _ _) (repeat_length _ _)) as [v [o E]].
  rewrite E. reflexivity.
Qed.

Lemma map_imap : forall (A B C : Type) (g : B -> C) (f : nat -> A -> B) l i, map g (imap f i l) = imap (fun k x => g (f k x)) i l.
Proof. intros A B C g f. induction l as [|x l IH]; intro i; [reflexivity|]. rewrite !imap_cons. cbn [map]. rewrite IH. reflexivity. Qed.
Lemma imap_ext : forall (A B : Type) (f g : nat -> A -> B), (forall k x, f k x = g k x) -> forall l i, imap f i l = imap g i l.
Proof. intros A B f g H. induction l as [|x l IH]; intro i; [reflexivity|]. rewrite !imap_cons, H, IH. reflexivity. Qed.

Lemma op_sts_txt : forall name i o, map (l_stxt name) (op_sts i o) = op_texts i o.
Proof.
  intros name i o. destruct o; cbn [op_sts map l_stxt l_etxt lexp_rect l_ctxt lcond_rect op_texts]; unfold let_be, pow2_dec, below, w32;
    cbn [l_ctxt lcond_rect l_etxt lexp_rect]; rewrite <- ?app_assoc; reflexivity.
Qed.
Lemma proc_txt : forall name p, map (l_stxt name) (l_tree_proc p) = proc_texts p.
Proof.
  intros name p. unfold l_tree_proc, proc_texts. rewrite !map_app, !map_map, concat_map, !map_imap.
  rewrite (imap_ext _ _ _ op_texts) by (intros k x; apply op_sts_txt). f_equal; [|f_equal; f_equal].
  all: apply map_ext; intro i; cbn [l_stxt]; unfold in_range; cbn [l_ctxt lcond_rect l_etxt lexp_rect]; rewrite <- ?app_assoc; reflexivity.
Qed.
Lemma row_txt : forall name p x, map (l_stxt name) (l_tree_row p x) = row_texts name p x.
Proof.
  intros name p x. unfold l_tree_row, row_texts. rewrite map_app. cbn [map]. rewrite map_app, !map_map, map_imap. do 3 f_equal.
  apply imap_ext. intros k y. cbn [l_stxt l_ctxt lcond_rect l_etxt lexp_rect]. rewrite <- ?app_assoc. reflexivity.
Qed.

Theorem l_text_ok : forall name hp hc hr cans p, l_text name hp hc hr p (l_tree cans p) = print_free name hp hc hr cans p.
Proof.
  intros name hp hc hr cans p. unfold l_text, print_free, l_tree. cbn [l_top l_proc l_after].
  rewrite proc_txt, concat_map, map_map. rewrite (map_ext _ _ (row_txt name p)).
  rewrite length_app, !length_map, !length_seq, map_app, !map_map, <- app_assoc. reflexivity.
Qed.
Corollary l_print_ok : forall name hp hc hr cans p, existsb is_gap (body p) = false ->
  l_text name hp hc hr p (l_tree cans p) = print_law name hp hc hr cans p.
Proof. intros name hp hc hr cans p H. unfold print_law. rewrite H. apply l_text_ok. Qed.
