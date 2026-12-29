(* PC_Back.v: lemmas that the proofs about the four printed texts share. Written by the assistant (Claude Opus 5.6) on 2026-12-28.
   They say: if a language gives each instruction's right-hand side the contract's value, on every environment whose
   values are words and whose obligations hold, then the whole body gives the contract's run. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_W32_Unfold PC_W32_Words PC_Read.
Import ListNotations.
Open Scope Z_scope.

Lemma look_nmf_none : forall vs i x, (x < i \/ i + length vs <= x)%nat -> look (nmf i vs) x = None.
Proof.
  induction vs as [|v vs IH]; intros i x H; [reflexivity|]. cbn [length] in H.
  unfold look, nmf. cbn [length seq combine find fst].
  destruct (Nat.eqb_spec i x) as [E|E]; [lia|]. apply (IH (S i) x). lia.
Qed.

Lemma look_nmf_some : forall vs i x, (i <= x < i + length vs)%nat -> look (nmf i vs) x = Some (nth (x - i) vs 0).
Proof.
  induction vs as [|v vs IH]; intros i x H; cbn [length] in H; [lia|].
  unfold look, nmf. cbn [length seq combine find fst].
  destruct (Nat.eqb_spec i x) as [E|E].
  - subst x. rewrite Nat.sub_diag. reflexivity.
  - replace (x - i)%nat with (S (x - S i)) by lia. cbn [nth]. apply (IH (S i) x). lia.
Qed.

Lemma look_nm : forall vs x, (x < length vs)%nat -> look (nm vs) x = Some (get vs x).
Proof. intros vs x H. unfold nm, get. rewrite look_nmf_some by lia. rewrite Nat.sub_0_r. reflexivity. Qed.

Lemma nmf_app : forall a b i, nmf i (app a b) = app (nmf i a) (nmf (i + length a) b).
Proof.
  induction a as [|v a IH]; intros b i.
  - cbn [app length]. rewrite Nat.add_0_r. reflexivity.
  - unfold nmf in *. cbn [app length seq combine]. rewrite (IH b (S i)). cbn [app].
    replace (S i + length a)%nat with (i + S (length a))%nat by lia. reflexivity.
Qed.

Lemma bind_nm : forall vs v, bindn (nm vs) (length vs) v = Some (nm (app vs [v])).
Proof.
  intros vs v. unfold bindn, nm. rewrite look_nmf_none by lia. rewrite nmf_app. reflexivity.
Qed.

Lemma upd_far : forall vs i x v, (x < i \/ i + length vs <= x)%nat ->
  map (fun p => if Nat.eqb (fst p) x then (fst p, v) else p) (nmf i vs) = nmf i vs.
Proof.
  induction vs as [|y vs IH]; intros i x v H; [reflexivity|]. cbn [length] in H.
  unfold nmf in *. cbn [length seq combine map fst].
  destruct (Nat.eqb_spec i x) as [E|E]; [lia|]. f_equal. apply IH. lia.
Qed.

Lemma nmf_cons : forall x b i, nmf i (x :: b) = (i, x) :: nmf (S i) b.
Proof. reflexivity. Qed.

Lemma upd_nm : forall a b x v, upd (nm (app a (x :: b))) (length a) v = Some (nm (app a (v :: b))).
Proof.
  intros a b x v. unfold upd, nm. rewrite look_nmf_some by (rewrite length_app; cbn [length]; lia).
  rewrite !nmf_app, !nmf_cons, map_app, upd_far by lia. cbn [map fst]. rewrite Nat.add_0_l, Nat.eqb_refl.
  rewrite upd_far by lia. reflexivity.
Qed.

Lemma number_nil : forall (A E : Type) (f : A -> E) i, number f i [] = [].
Proof. reflexivity. Qed.
Lemma number_cons : forall (A E : Type) (f : A -> E) i x l, number f i (x :: l) = (i, f x) :: number f (S i) l.
Proof. reflexivity. Qed.

Lemma lets_nil : forall (E : Type) (val : env -> E -> option Z) e, lets val [] e = Some e.
Proof. reflexivity. Qed.

Lemma lets_none : forall (E : Type) (val : env -> E -> option Z) ds,
  fold_left (fun (s : option env) (d : nat * E) =>
               match s with
               | Some e => match val e (snd d) with Some v => bindn e (fst d) v | None => None end
               | None => None
               end) ds None = None.
Proof. intros E val. induction ds as [|d ds IH]; [reflexivity|]. exact IH. Qed.

Lemma lets_cons : forall (E : Type) (val : env -> E -> option Z) x r ds e,
  lets val ((x, r) :: ds) e =
  match val e r with
  | Some v => match bindn e x v with Some e' => lets val ds e' | None => None end
  | None => None
  end.
Proof.
  intros E val x r ds e. unfold lets. cbn [fold_left fst snd].
  destruct (val e r) as [v|]; [|apply lets_none]. destruct (bindn e x v) as [e'|]; [reflexivity|apply lets_none].
Qed.

Lemma lets_app : forall (E : Type) (val : env -> E -> option Z) a b e,
  lets val (app a b) e = match lets val a e with Some e' => lets val b e' | None => None end.
Proof.
  intros E val a b e. unfold lets. rewrite fold_left_app.
  match goal with |- fold_left _ b ?s = _ => destruct s as [e'|] end; [reflexivity | apply lets_none].
Qed.

(* the body *)
Lemma lets_body : forall (E : Type) (val : env -> E -> option Z) (rhs : op -> E),
  (forall vs o, Forall is_word vs -> Forall (fun i => (i < length vs)%nat) (operands o) -> op_ok vs o ->
     val (nm vs) (rhs o) = Some (eval_op vs o)) ->
  forall b vs, Forall is_word vs -> scoped (length vs) b -> obligations vs b ->
  lets val (number rhs (length vs) b) (nm vs) = Some (nm (run vs b)).
Proof.
  intros E val rhs H. induction b as [|o r IH]; intros vs Hw Hs Ho;
    rewrite ?number_nil, ?number_cons, ?scoped_nil, ?scoped_cons, ?obligations_nil, ?obligations_cons, ?run_nil, ?run_cons in *.
  - apply lets_nil.
  - destruct Hs as [Hs1 Hs2]. destruct Ho as [Ho1 Ho2].
    rewrite lets_cons, (H vs o Hw Hs1 Ho1), bind_nm.
    assert (L : length (app vs [eval_op vs o]) = S (length vs)) by (rewrite length_app; cbn [length]; lia).
    rewrite <- L. apply IH.
    + apply Forall_app. split; [exact Hw|]. constructor; [apply eval_op_word; assumption | constructor].
    + rewrite L. exact Hs2.
    + exact Ho2.
Qed.

(* the inputs *)
Lemma firstn_snoc : forall (l : list Z) k, (k < length l)%nat -> firstn (S k) l = app (firstn k l) [nth k l 0].
Proof.
  induction l as [|x l IH]; intros k H; cbn [length] in H; [lia|]. destruct k as [|k]; [reflexivity|].
  cbn [firstn nth app]. f_equal. exact (IH k ltac:(lia)).
Qed.

Lemma lets_inputs : forall (E : Type) (val : env -> E -> option Z) (inp : nat -> E) (ins : list Z),
  (forall e i, (i < length ins)%nat -> val e (inp i) = Some (get ins i)) ->
  lets val (map (fun i => (i, inp i)) (seq 0 (length ins))) [] = Some (nm ins).
Proof.
  intros E val inp ins H.
  assert (G : forall k, (k <= length ins)%nat ->
    lets val (map (fun i => (i, inp i)) (seq 0 k)) [] = Some (nm (firstn k ins))).
  { induction k as [|k IH]; intro Hk; [reflexivity|].
    rewrite seq_S, map_app, lets_app, IH by lia. cbn [map Nat.add]. rewrite lets_cons, H by lia.
    assert (L : length (firstn k ins) = k) by (rewrite length_firstn; lia).
    pose proof (bind_nm (firstn k ins) (get ins k)) as B. rewrite L in B. rewrite B, lets_nil.
    unfold get. rewrite <- firstn_snoc by lia. reflexivity. }
  rewrite (G (length ins) ltac:(lia)), firstn_all. reflexivity.
Qed.

Lemma all_look : forall vs ks, Forall (fun k => (k < length vs)%nat) ks ->
  all_some (map (look (nm vs)) ks) = Some (map (get vs) ks).
Proof.
  intros vs ks H. induction H as [|k ks Hk H IH]; [reflexivity|].
  cbn [map]. unfold all_some in *. cbn [fold_right]. rewrite IH, look_nm by exact Hk. reflexivity.
Qed.

Lemma get_seq : forall l : list Z, map (get l) (seq 0 (length l)) = l.
Proof.
  induction l as [|x l IH]; [reflexivity|]. cbn [length seq map]. unfold get at 1. cbn [nth]. f_equal.
  rewrite <- seq_shift, map_map. exact IH.
Qed.

Lemma all_cells : forall vs, all_some (map (look (nm vs)) (seq 0 (length vs))) = Some vs.
Proof.
  intro vs. rewrite all_look; [rewrite get_seq; reflexivity|].
  apply Forall_forall. intros x Hx. apply in_seq in Hx. lia.
Qed.

(* writes to numbered cells, each once *)
Lemma lets_cells : forall vs ks acc, Forall (fun k => (k < length vs)%nat) ks ->
  lets (fun (_ : env) (k : nat) => look (nm vs) k) (number (fun k : nat => k) (length acc) ks) (nm acc)
  = Some (nm (app acc (map (get vs) ks))).
Proof.
  intros vs ks. induction ks as [|k ks IH]; intros acc H.
  - rewrite number_nil, lets_nil. cbn [map]. rewrite app_nil_r. reflexivity.
  - pose proof (Forall_inv H) as Hk. pose proof (Forall_inv_tail H) as Ht.
    rewrite number_cons, lets_cons, look_nm by exact Hk. rewrite bind_nm.
    pose proof (IH (app acc [get vs k]) Ht) as I. rewrite length_app in I. cbn [length] in I.
    replace (length acc + 1)%nat with (S (length acc)) in I by lia. rewrite I, <- app_assoc. reflexivity.
Qed.

Lemma run_length : forall b vs, length (run vs b) = (length vs + length b)%nat.
Proof.
  induction b as [|o r IH]; intro vs; rewrite ?run_nil, ?run_cons; cbn [length]; [lia|].
  rewrite IH, length_app. cbn [length]. lia.
Qed.

(** 4. Arithmetic that every language needs. *)
Lemma get_nonneg : forall vs i, Forall is_word vs -> 0 <= get vs i < 4294967296.
Proof. intros vs i H. pose proof (get_word vs i H) as G. unfold is_word in G. rewrite W_val in G. exact G. Qed.

Lemma amt_small : forall k, 0 <= amt_val k < 32.
Proof. intro k. unfold amt_val. destruct (Fin.to_nat k) as [n Hn]. cbn [proj1_sig]. lia. Qed.

Lemma amt_b : forall k, (0 <=? amt_val k) && (amt_val k <? 32) = true.
Proof. intro k. pose proof (amt_small k). apply andb_true_intro. split; [apply Z.leb_le | apply Z.ltb_lt]; lia. Qed.

Lemma amt_i : forall k, (0 <=? amt_val k) && (amt_val k <? 2 ^ 31) = true.
Proof.
  intro k. pose proof (amt_small k). change (2 ^ 31) with 2147483648.
  apply andb_true_intro. split; [apply Z.leb_le | apply Z.ltb_lt]; lia.
Qed.

Lemma mul16 : forall x y, 0 <= x < 65536 -> 0 <= y < 65536 -> 0 <= x * y < 4294967296.
Proof. intros x y Hx Hy. split; [nia|]. apply Z.le_lt_trans with (65535 * 65535); [apply Z.mul_le_mono_nonneg; lia | lia]. Qed.

Lemma land16 : forall x, Z.land x 65535 = x mod 2 ^ 16.
Proof. intro x. change 65535 with (Z.ones 16). apply Z.land_ones. lia. Qed.

Lemma land32 : forall x, Z.land x 4294967295 = x mod W.
Proof. intro x. change 4294967295 with (Z.ones 32). unfold W. apply Z.land_ones. lia. Qed.
