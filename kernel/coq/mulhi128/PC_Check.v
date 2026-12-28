(* PC_Check.v: the word language's checker and its soundness, proved once for the language (ruling PC-6 (a)), over
   the contract version 2 (ruling PF-1 (a)). Version 1's checker (check/src/PC_Check.v, entry 79) with its three
   recursive definitions written with list_rect, each followed by its unfolding equations (by reflexivity), and
   the three proofs that unfolded them by cbn now rewriting by the equations.
   - A bounds pass gives every value an upper bound and decides every obligation on the bounds.
   - The exact meaning (xrun) drops the modulus of an add, a multiply or a left shift where the bounds show it cannot
     wrap; every other instruction keeps the contract's meaning.
   - check_implements: if the check passes on a program, its exact meaning on every admissible input is the
     specification's, then the program implements the specification. A kernel proves that last premise by itself:
     by conversion (`reflexivity`, no virtual machine) when its specification is the exact meaning's own shape, or by
     a lemma about that shape.
   The check is one pass over the instructions; each step reads bounds by list position. Written by the assistant
   (Opus 5.5) on 2026-12-09. Scratch; no independent reader yet. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_W32_Unfold PC_W32_Words.
Import ListNotations.
Open Scope Z_scope.

Lemma MASK_val : MASK = 4294967295.
Proof. reflexivity. Qed.

Lemma P16_val : 2 ^ 16 = 65536.
Proof. reflexivity. Qed.

(** 1. Scoping, decided. *)
Definition scoped_b (n : nat) (b : list op) : bool :=
  list_rect (fun _ : list op => nat -> bool) (fun _ : nat => true)
    (fun (o : op) (_ : list op) (rest : nat -> bool) (n : nat) =>
       forallb (fun i => Nat.ltb i n) (operands o) && rest (S n))
    b n.

Lemma scoped_b_nil : forall n, scoped_b n [] = true.
Proof. reflexivity. Qed.

Lemma scoped_b_cons : forall n o r,
  scoped_b n (o :: r) = forallb (fun i => Nat.ltb i n) (operands o) && scoped_b (S n) r.
Proof. reflexivity. Qed.

Definition well_scoped_b (p : program) : bool :=
  scoped_b (n_in p) (body p) && forallb (fun i => Nat.ltb i (n_in p + length (body p))) (outs p).

Lemma forallb_lt : forall (l : list nat) n,
  forallb (fun i => Nat.ltb i n) l = true -> Forall (fun i => (i < n)%nat) l.
Proof.
  intros l n H. apply Forall_forall. intros x Hx. rewrite forallb_forall in H. apply Nat.ltb_lt. apply H. exact Hx.
Qed.

Lemma scoped_b_ok : forall b n, scoped_b n b = true -> scoped n b.
Proof.
  induction b as [|o r IH]; intros n H; rewrite ?scoped_b_nil, ?scoped_b_cons, ?scoped_nil, ?scoped_cons in *.
  - exact I.
  - apply andb_prop in H as [H1 H2]. split; [apply forallb_lt; exact H1 | apply IH; exact H2].
Qed.

Lemma well_scoped_b_ok : forall p, well_scoped_b p = true -> well_scoped p.
Proof.
  intros p H. unfold well_scoped_b in H. apply andb_prop in H as [H1 H2].
  split; [apply scoped_b_ok; exact H1 | apply forallb_lt; exact H2].
Qed.

(** 2. Bounds. None: an obligation cannot be shown from the bounds. *)
Definition wrap_or (s : Z) : Z := if s <? W then s else MASK.

Definition bound_op (ubs : list Z) (o : op) : option Z :=
  match o with
  | Const c => if (0 <=? c) && (c <? W) then Some c else None
  | Add a b => Some (wrap_or (get ubs a + get ubs b))
  | Mul a b => Some (wrap_or (get ubs a * get ubs b))
  | MulW16 a b => if (get ubs a <? 2 ^ 16) && (get ubs b <? 2 ^ 16) then Some (get ubs a * get ubs b) else None
  | Shl a k => Some (wrap_or (get ubs a * 2 ^ amt_val k))
  | Shr a k => Some (get ubs a / 2 ^ amt_val k)
  | Trunc16 a => Some (Z.min (get ubs a) (2 ^ 16 - 1))
  | Zext16 a => if get ubs a <? 2 ^ 16 then Some (get ubs a) else None
  | _ => Some MASK
  end.

Definition bounds (ubs : list Z) (b : list op) : option (list Z) :=
  list_rect (fun _ : list op => list Z -> option (list Z)) (fun ubs : list Z => Some ubs)
    (fun (o : op) (_ : list op) (rest : list Z -> option (list Z)) (ubs : list Z) =>
       match bound_op ubs o with Some u => rest (app ubs [u]) | None => None end)
    b ubs.

Lemma bounds_nil : forall ubs, bounds ubs [] = Some ubs.
Proof. reflexivity. Qed.

Lemma bounds_cons : forall ubs o r,
  bounds ubs (o :: r) = match bound_op ubs o with Some u => bounds (app ubs [u]) r | None => None end.
Proof. reflexivity. Qed.

Definition within (x u : Z) : Prop := 0 <= x <= u /\ u <= MASK.
Definition inv (env ubs : list Z) : Prop := Forall2 within env ubs.

Lemma inv_get : forall env ubs, inv env ubs -> forall i, 0 <= get env i <= get ubs i /\ get ubs i <= MASK.
Proof.
  unfold inv, get. intros env ubs H. induction H as [|x u env ubs Hxu H IH]; intro i.
  - rewrite MASK_val. destruct i; cbn [nth]; lia.
  - destruct i; cbn [nth]; [unfold within in Hxu; lia | apply IH].
Qed.

Lemma inv_words : forall env ubs, inv env ubs -> Forall is_word env.
Proof.
  intros env ubs H. induction H as [|x u env ubs Hxu H IH]; constructor; [|exact IH].
  unfold within, MASK in Hxu. unfold is_word. lia.
Qed.

Lemma inv_app : forall env ubs x u, inv env ubs -> within x u -> inv (app env [x]) (app ubs [u]).
Proof. unfold inv. intros env ubs x u H Hx. apply Forall2_app; [exact H | constructor; [exact Hx | constructor]]. Qed.

Lemma W_pos : 0 < W.
Proof. rewrite W_val. lia. Qed.

Lemma mask_case : forall env ubs o, inv env ubs -> op_ok env o -> within (eval_op env o) MASK.
Proof.
  intros env ubs o H Hok. pose proof (eval_op_word env o (inv_words env ubs H) Hok) as [H0 H1].
  unfold within, MASK. lia.
Qed.

Lemma wrap_case : forall x s, 0 <= x <= s -> within (x mod W) (wrap_or s).
Proof.
  intros x s Hx. pose proof W_pos as Wp. unfold wrap_or, within. destruct (s <? W) eqn:E.
  - apply Z.ltb_lt in E. rewrite Z.mod_small by lia. unfold MASK. lia.
  - pose proof (Z.mod_pos_bound x W Wp). unfold MASK. lia.
Qed.

Lemma pow_amt_pos : forall k, 0 < 2 ^ amt_val k.
Proof. intro k. apply Z.pow_pos_nonneg; [lia | unfold amt_val; lia]. Qed.

Lemma bound_op_ok : forall env ubs o u, inv env ubs -> bound_op ubs o = Some u ->
  op_ok env o /\ within (eval_op env o) u.
Proof.
  intros env ubs o u H Hb. pose proof (inv_get env ubs H) as G. pose proof W_pos as Wp.
  destruct o as [c|a b|a b|a b|a b|a k|a k|a b|a b|a b|a|a b|m a b|a|a]; cbn [bound_op eval_op op_ok] in *.
  - (* Const *) destruct ((0 <=? c) && (c <? W)) eqn:E; [|discriminate]. injection Hb as <-.
    apply andb_prop in E as [E1 E2]. apply Z.leb_le in E1. apply Z.ltb_lt in E2.
    split; [unfold is_word; lia | unfold within, MASK; lia].
  - (* Add *) injection Hb as <-. split; [exact I|]. apply wrap_case.
    destruct (G a), (G b). lia.
  - (* Sub *) injection Hb as <-. split; [exact I|]. apply (mask_case env ubs (Sub a b) H I).
  - (* Mul *) injection Hb as <-. split; [exact I|]. apply wrap_case.
    destruct (G a), (G b). nia.
  - (* MulW16 *) destruct ((get ubs a <? 2 ^ 16) && (get ubs b <? 2 ^ 16)) eqn:E; [|discriminate].
    injection Hb as <-. apply andb_prop in E as [E1 E2]. apply Z.ltb_lt in E1. apply Z.ltb_lt in E2.
    rewrite P16_val in *. destruct (G a), (G b). split; [lia|]. unfold within. rewrite MASK_val in *. nia.
  - (* Shl *) injection Hb as <-. split; [exact I|]. apply wrap_case.
    pose proof (pow_amt_pos k). destruct (G a). nia.
  - (* Shr *) injection Hb as <-. split; [exact I|]. pose proof (pow_amt_pos k) as Pp. destruct (G a) as [Ga Gm].
    unfold within. split; [split|].
    + apply Z.div_pos; lia.
    + apply Z.div_le_mono; lia.
    + assert (get ubs a / 2 ^ amt_val k <= get ubs a) by (apply Z.div_le_upper_bound; nia). lia.
  - (* And *) injection Hb as <-. split; [exact I|]. apply (mask_case env ubs (And a b) H I).
  - (* Or *) injection Hb as <-. split; [exact I|]. apply (mask_case env ubs (Or a b) H I).
  - (* Xor *) injection Hb as <-. split; [exact I|]. apply (mask_case env ubs (Xor a b) H I).
  - (* Not *) injection Hb as <-. split; [exact I|]. apply (mask_case env ubs (Not a) H I).
  - (* LtuMask *) injection Hb as <-. split; [exact I|]. apply (mask_case env ubs (LtuMask a b) H I).
  - (* Sel *) injection Hb as <-. split; [exact I|]. apply (mask_case env ubs (Sel m a b) H I).
  - (* Trunc16 *) injection Hb as <-. split; [exact I|]. destruct (G a) as [Ga Gm].
    assert (P : 0 < 2 ^ 16) by (rewrite P16_val; lia).
    pose proof (Z.mod_pos_bound (get env a) (2 ^ 16) P). pose proof (Z.mod_le (get env a) (2 ^ 16) ltac:(lia) P).
    rewrite P16_val in *. unfold within. rewrite MASK_val. lia.
  - (* Zext16 *) destruct (get ubs a <? 2 ^ 16) eqn:E; [|discriminate]. injection Hb as <-.
    apply Z.ltb_lt in E. destruct (G a). split; [lia | unfold within; lia].
Qed.

Lemma bounds_ok : forall b env ubs ubs', inv env ubs -> bounds ubs b = Some ubs' ->
  obligations env b /\ inv (run env b) ubs'.
Proof.
  induction b as [|o r IH]; intros env ubs ubs' H Hb;
    rewrite ?bounds_nil, ?bounds_cons, ?obligations_nil, ?obligations_cons, ?run_nil, ?run_cons in *.
  - injection Hb as <-. split; [exact I | exact H].
  - destruct (bound_op ubs o) as [u|] eqn:E; [|discriminate].
    destruct (bound_op_ok env ubs o u H E) as [Hok Hw].
    destruct (IH (app env [eval_op env o]) (app ubs [u]) ubs' (inv_app env ubs _ u H Hw) Hb) as [Ho Hi].
    split; [split; [exact Hok | exact Ho] | exact Hi].
Qed.

(** 3. The exact meaning. *)
Definition xop (ubs env : list Z) (o : op) : Z :=
  match o with
  | Add a b => if get ubs a + get ubs b <? W then get env a + get env b else eval_op env o
  | Mul a b => if get ubs a * get ubs b <? W then get env a * get env b else eval_op env o
  | Shl a k => if get ubs a * 2 ^ amt_val k <? W then get env a * 2 ^ amt_val k else eval_op env o
  | _ => eval_op env o
  end.

Definition xrun (ubs env : list Z) (b : list op) : list Z :=
  list_rect (fun _ : list op => list Z -> list Z -> list Z) (fun (_ env : list Z) => env)
    (fun (o : op) (_ : list op) (rest : list Z -> list Z -> list Z) (ubs env : list Z) =>
       match bound_op ubs o with
       | Some u => rest (app ubs [u]) (app env [xop ubs env o])
       | None => env
       end)
    b ubs env.

Lemma xrun_nil : forall ubs env, xrun ubs env [] = env.
Proof. reflexivity. Qed.

Lemma xrun_cons : forall ubs env o r,
  xrun ubs env (o :: r) =
  match bound_op ubs o with Some u => xrun (app ubs [u]) (app env [xop ubs env o]) r | None => env end.
Proof. reflexivity. Qed.

Definition xeval (ibs : list Z) (p : program) (ins : list Z) : list Z := map (get (xrun ibs ins (body p))) (outs p).

Lemma xop_ok : forall env ubs o, inv env ubs -> xop ubs env o = eval_op env o.
Proof.
  intros env ubs o H. pose proof (inv_get env ubs H) as G. pose proof W_pos as Wp.
  destruct o as [c|a b|a b|a b|a b|a k|a k|a b|a b|a b|a|a b|m a b|a|a]; cbn [xop]; try reflexivity.
  - destruct (get ubs a + get ubs b <? W) eqn:E; [|reflexivity]. apply Z.ltb_lt in E.
    cbn [eval_op]. destruct (G a), (G b). rewrite Z.mod_small by lia. reflexivity.
  - destruct (get ubs a * get ubs b <? W) eqn:E; [|reflexivity]. apply Z.ltb_lt in E.
    cbn [eval_op]. destruct (G a), (G b). rewrite Z.mod_small by nia. reflexivity.
  - destruct (get ubs a * 2 ^ amt_val k <? W) eqn:E; [|reflexivity]. apply Z.ltb_lt in E.
    cbn [eval_op]. pose proof (pow_amt_pos k). destruct (G a). rewrite Z.mod_small by nia. reflexivity.
Qed.

Lemma xrun_ok : forall b env ubs ubs', inv env ubs -> bounds ubs b = Some ubs' -> xrun ubs env b = run env b.
Proof.
  induction b as [|o r IH]; intros env ubs ubs' H Hb;
    rewrite ?bounds_nil, ?bounds_cons, ?xrun_nil, ?xrun_cons, ?run_nil, ?run_cons in *.
  - reflexivity.
  - destruct (bound_op ubs o) as [u|] eqn:E; [|discriminate].
    rewrite (xop_ok env ubs o H).
    destruct (bound_op_ok env ubs o u H E) as [_ Hw].
    exact (IH _ _ ubs' (inv_app env ubs _ u H Hw) Hb).
Qed.

(** 4. The checker: one pass over the program. *)
Definition ibs_ok (ibs : list Z) : bool := forallb (fun u => (0 <=? u) && (u <=? MASK)) ibs.

Definition check (p : program) (ibs : list Z) : bool :=
  well_scoped_b p && ibs_ok ibs && match bounds ibs (body p) with Some _ => true | None => false end.

Lemma inv_inputs : forall ins ibs, Forall is_word ins -> Forall2 (fun x u => x <= u) ins ibs ->
  ibs_ok ibs = true -> inv ins ibs.
Proof.
  unfold ibs_ok, inv. intros ins ibs Hw H Hf. revert Hw Hf.
  induction H as [|x u ins ibs Hxu H IH]; intros Hw Hf; constructor.
  - cbn [forallb] in Hf. apply andb_prop in Hf as [Hf _]. apply andb_prop in Hf as [H0 H1].
    apply Z.leb_le in H0. apply Z.leb_le in H1. pose proof (Forall_inv Hw) as [Hx0 _]. unfold within. lia.
  - cbn [forallb] in Hf. apply andb_prop in Hf as [_ Hf]. exact (IH (Forall_inv_tail Hw) Hf).
Qed.

Theorem check_implements : forall p ibs pre spec,
  check p ibs = true ->
  (forall ins, inputs_ok p ins -> pre ins -> Forall2 (fun x u => x <= u) ins ibs) ->
  (forall ins, inputs_ok p ins -> pre ins -> xeval ibs p ins = spec ins) ->
  implements p pre spec.
Proof.
  intros p ibs pre spec Hc Hb Hx. unfold check in Hc.
  apply andb_prop in Hc as [Hc Hbd]. apply andb_prop in Hc as [Hs Hi].
  destruct (bounds ibs (body p)) as [ubs'|] eqn:E; [|discriminate].
  unfold implements. split; [apply well_scoped_b_ok; exact Hs|].
  intros ins Hin Hpre.
  assert (H : inv ins ibs) by (apply inv_inputs; [exact (proj2 Hin) | exact (Hb ins Hin Hpre) | exact Hi]).
  destruct (bounds_ok _ _ _ _ H E) as [Ho _].
  split; [exact Ho|].
  rewrite <- (Hx ins Hin Hpre). unfold eval, xeval. rewrite (xrun_ok _ _ _ _ H E). reflexivity.
Qed.

(** 5. The common case: no input condition beyond the contract's (every input a word). *)
Lemma words_under_mask : forall ins, Forall is_word ins -> Forall2 (fun x u => x <= u) ins (repeat MASK (length ins)).
Proof.
  induction ins as [|x ins IH]; intro H; cbn [repeat length]; constructor.
  - pose proof (Forall_inv H) as [_ Hx]. unfold MASK. lia.
  - apply IH. exact (Forall_inv_tail H).
Qed.

Corollary check_implements_words : forall p pre spec,
  check p (repeat MASK (n_in p)) = true ->
  (forall ins, inputs_ok p ins -> pre ins -> xeval (repeat MASK (n_in p)) p ins = spec ins) ->
  implements p pre spec.
Proof.
  intros p pre spec Hc Hx. apply (check_implements p (repeat MASK (n_in p))); [exact Hc | | exact Hx].
  intros ins [Hl Hw] _. rewrite <- Hl. apply words_under_mask. exact Hw.
Qed.

