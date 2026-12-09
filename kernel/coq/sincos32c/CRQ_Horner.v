(* CRQ_Horner.v, for version 2 of the statements: lemma L5 of the proof plan for SINCOS32_CR. The kernel
   evaluates c0 - w (c1 - w (c2 - ...)) on whole numbers, cutting each product down by a shift. This file bounds
   the distance between that and the same expression on real numbers, with the scale S of the coefficients and the
   width wb of w as parameters, so the kernel (S = 2^120, wb = 128) and a cheaper evaluator are two instances. No
   trigonometry here.
   Ported from version 1's CRQ_Horner.v (sha256 036ecf9673b5fbf1b17e944398eb6f698fb9783b89bfc98a926f84c7859f0ae5)
   by gen/port.py. What changed: no recursive definition of its own. hornerR, hornerG, close, tails_ok and alt_ok
   were five recursive definitions; here each is the standard library's recursor list_rect with the same cases,
   and its one-step unfolding equations are lemmas, each proved alone by reflexivity. The proofs rewrite with those
   equations where version 1 reduced by a tactic or took a hypothesis apart by reduction. horner (CRQ_Kernel.v) is a
   term in version 2 as well: horner_nil, horner_one and horner_cons2 are its equations, and horner_G rewrites
   with them where version 1 had a change step. b2 is CRQ_Clear.v's. The four lemmas in between (shiftr_real,
   horner_step_real and the statements of alt_bounds, alt_tails and hornerG_err) are version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool List.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Clear CRQ_Format.
Import ListNotations.
Local Open Scope R_scope.

(* ---- the two evaluations ---- *)

(* by list_rect, as the kernel's horner is written: 0 for an empty list; at r :: rest, g stands for the value on
   rest and is used only where rest is not empty *)
Definition hornerR (rs : list R) (w : R) : R :=
  @list_rect R (fun _ : list R => R) 0
    (fun (r : R) (rest : list R) (g : R) => match rest with [] => r | _ => r - g * w end) rs.

Definition hornerG (wb : Z) (cs : list Z) (W : Z) : Z :=
  @list_rect Z (fun _ : list Z => Z) 0%Z
    (fun (c : Z) (rest : list Z) (g : Z) =>
       match rest with [] => c | _ => (c - Z.shiftr (g * W) wb)%Z end) cs.

(* the unfolding equations: one step of list_rect each *)
Lemma hornerR_nil : forall w : R, hornerR [] w = 0.
Proof. reflexivity. Qed.

Lemma hornerR_one : forall r w : R, hornerR [r] w = r.
Proof. reflexivity. Qed.

Lemma hornerR_cons2 : forall (r r' : R) (rest : list R) (w : R),
  hornerR (r :: r' :: rest) w = r - hornerR (r' :: rest) w * w.
Proof. reflexivity. Qed.

Lemma hornerG_nil : forall wb W : Z, hornerG wb [] W = 0%Z.
Proof. reflexivity. Qed.

Lemma hornerG_one : forall wb c W : Z, hornerG wb [c] W = c.
Proof. reflexivity. Qed.

Lemma hornerG_cons2 : forall (wb c c' : Z) (rest : list Z) (W : Z),
  hornerG wb (c :: c' :: rest) W = (c - Z.shiftr (hornerG wb (c' :: rest) W * W) wb)%Z.
Proof. reflexivity. Qed.

(* the same three equations of the kernel's horner (CRQ_Kernel.v, version 2) *)
Lemma horner_nil : forall W : Z, horner [] W = 0%Z.
Proof. reflexivity. Qed.

Lemma horner_one : forall c W : Z, horner [c] W = c.
Proof. reflexivity. Qed.

Lemma horner_cons2 : forall (c c' : Z) (rest : list Z) (W : Z),
  horner (c :: c' :: rest) W = (c - mulhi (horner (c' :: rest) W) W)%Z.
Proof. reflexivity. Qed.

(* the kernel's horner is the instance with 128-bit w *)
Lemma horner_G : forall (cs : list Z) (W : Z), horner cs W = hornerG 128 cs W.
Proof.
  induction cs as [|c rest IH]; intro W; [rewrite horner_nil, hornerG_nil; reflexivity|].
  destruct rest as [|c' rest']; [rewrite horner_one, hornerG_one; reflexivity|].
  rewrite horner_cons2, hornerG_cons2. unfold mulhi. rewrite IH. reflexivity.
Qed.

(* ---- a shift is a division rounded down ---- *)

Lemma shiftr_real : forall a wb : Z, (0 <= wb)%Z ->
  IZR a * b2 (- wb) - 1 < IZR (Z.shiftr a wb) <= IZR a * b2 (- wb).
Proof.
  intros a wb Hwb. rewrite Z.shiftr_div_pow2 by exact Hwb.
  assert (Hp : (0 < 2 ^ wb)%Z) by (apply Z.pow_pos_nonneg; lia).
  pose proof (Z.div_mod a (2 ^ wb) ltac:(lia)) as Hdm.
  pose proof (Z.mod_pos_bound a (2 ^ wb) Hp) as [Hm0 Hm1].
  set (q := (a / 2 ^ wb)%Z) in *. set (r := (a mod 2 ^ wb)%Z) in *.
  assert (Hpr : 0 < b2 wb) by apply bpow_gt_0.
  apply (f_equal IZR) in Hdm. rewrite plus_IZR, mult_IZR, IZR_pow2 in Hdm by exact Hwb.
  apply IZR_le in Hm0. apply IZR_lt in Hm1. rewrite IZR_pow2 in Hm1 by exact Hwb.
  assert (Hrho : 0 <= IZR r * / b2 wb < 1).
  { split.
    - apply Rmult_le_pos; [exact Hm0 | left; apply Rinv_0_lt_compat; exact Hpr].
    - apply Rmult_lt_reg_r with (b2 wb); [exact Hpr|].
      rewrite Rmult_assoc, Rinv_l by (apply Rgt_not_eq; exact Hpr). lra. }
  rewrite bpow_opp, Hdm.
  replace ((b2 wb * IZR q + IZR r) * / b2 wb) with (IZR q + IZR r * / b2 wb)
    by (field; apply Rgt_not_eq; exact Hpr).
  lra.
Qed.

(* ---- one step, on real numbers ---- *)

Lemma horner_step_real : forall S eps M D c r h t f Wr w beta : R,
  0 <= S -> 0 <= D -> 0 <= beta ->
  Rabs (c - S * r) <= eps -> Rabs (h - S * t) <= D -> Rabs t <= M ->
  h * Wr - 1 < f -> f <= h * Wr ->
  0 <= Wr -> Wr <= w -> w < Wr + beta -> w <= / 64 ->
  eps + 1 + S * M * beta + D / 64 <= D ->
  Rabs ((c - f) - S * (r - t * w)) <= D.
Proof.
  intros S eps M D c r h t f Wr w beta HS HD Hb Hc Hh Ht Hf1 Hf2 HW0 HW1 HW2 Hw HDD.
  apply Rabs_le_inv in Hc.
  assert (HB : Rabs ((h - S * t) * Wr) <= D / 64).
  { rewrite Rabs_mult. rewrite (Rabs_pos_eq Wr HW0).
    apply Rle_trans with (D * Wr).
    - apply Rmult_le_compat_r; assumption.
    - unfold Rdiv. apply Rmult_le_compat_l; lra. }
  assert (HC : Rabs (S * t * (Wr - w)) <= S * M * beta).
  { rewrite !Rabs_mult. rewrite (Rabs_pos_eq S HS).
    assert (Hd : Rabs (Wr - w) <= beta) by (apply Rabs_le; lra).
    assert (H0 : 0 <= Rabs t) by apply Rabs_pos.
    assert (H1 : 0 <= Rabs (Wr - w)) by apply Rabs_pos.
    assert (HM : 0 <= M) by lra.
    apply Rle_trans with (S * M * Rabs (Wr - w)).
    - apply Rmult_le_compat_r; [exact H1|]. apply Rmult_le_compat_l; assumption.
    - apply Rmult_le_compat_l; [|exact Hd]. apply Rmult_le_pos; assumption. }
  apply Rabs_le_inv in HB. apply Rabs_le_inv in HC.
  replace (c - f - S * (r - t * w))
    with ((c - S * r) - (h - S * t) * Wr - S * t * (Wr - w) + (h * Wr - f)) by ring.
  apply Rabs_le. lra.
Qed.

(* ---- the hypotheses on the coefficients ---- *)

(* every whole coefficient within eps of S times its real one: by list_rect on the whole coefficients, the real
   ones taken off one at a time; lists of unequal length are not close *)
Definition close (S eps : R) (cs : list Z) (rs : list R) : Prop :=
  @list_rect Z (fun _ : list Z => list R -> Prop)
    (fun rs0 : list R => match rs0 with [] => True | _ :: _ => False end)
    (fun (c : Z) (cs' : list Z) (ih : list R -> Prop) (rs0 : list R) =>
       match rs0 with [] => False | r :: rs' => Rabs (IZR c - S * r) <= eps /\ ih rs' end) cs rs.

(* every tail of the real expression at most M in size *)
Definition tails_ok (M : R) (rs : list R) (w : R) : Prop :=
  @list_rect R (fun _ : list R => Prop) True
    (fun (r : R) (rest : list R) (ih : Prop) => Rabs (hornerR (r :: rest) w) <= M /\ ih) rs.

(* real coefficients between 0 and M, each at most 64 times the one before: for w up to 1/64 the tails
   alternate and stay between 0 and their first coefficient *)
Definition alt_ok (M : R) (rs : list R) : Prop :=
  @list_rect R (fun _ : list R => Prop) True
    (fun (r : R) (rest : list R) (ih : Prop) =>
       0 <= r <= M /\ match rest with [] => True | r' :: _ => r' <= 64 * r end /\ ih) rs.

(* their unfolding equations: one step of list_rect each *)
Lemma close_nil : forall S eps : R, close S eps [] [] = True.
Proof. reflexivity. Qed.

Lemma close_nil_cons : forall (S eps r : R) (rs : list R), close S eps [] (r :: rs) = False.
Proof. reflexivity. Qed.

Lemma close_cons_nil : forall (S eps : R) (c : Z) (cs : list Z), close S eps (c :: cs) [] = False.
Proof. reflexivity. Qed.

Lemma close_cons : forall (S eps : R) (c : Z) (cs : list Z) (r : R) (rs : list R),
  close S eps (c :: cs) (r :: rs) = (Rabs (IZR c - S * r) <= eps /\ close S eps cs rs).
Proof. reflexivity. Qed.

Lemma tails_ok_nil : forall M w : R, tails_ok M [] w = True.
Proof. reflexivity. Qed.

Lemma tails_ok_cons : forall (M r : R) (rest : list R) (w : R),
  tails_ok M (r :: rest) w = (Rabs (hornerR (r :: rest) w) <= M /\ tails_ok M rest w).
Proof. reflexivity. Qed.

Lemma alt_ok_nil : forall M : R, alt_ok M [] = True.
Proof. reflexivity. Qed.

Lemma alt_ok_cons : forall (M r : R) (rest : list R),
  alt_ok M (r :: rest) =
    (0 <= r <= M /\ match rest with [] => True | r' :: _ => r' <= 64 * r end /\ alt_ok M rest).
Proof. reflexivity. Qed.

Lemma alt_bounds : forall (M : R) (rs : list R) (w : R), 0 <= w -> w <= / 64 -> alt_ok M rs ->
  match rs with [] => True | r :: _ => 0 <= hornerR rs w <= r end.
Proof.
  intros M rs w Hw0 Hw1. induction rs as [|r rs IH]; intro H; [exact I|].
  rewrite alt_ok_cons in H.
  destruct H as (Hr & Hstep & Hrest).
  destruct rs as [|r' rs'].
  - cbv beta iota. rewrite hornerR_one. lra.
  - rewrite hornerR_cons2. specialize (IH Hrest). cbv beta iota in IH.
    assert (H1 : 0 <= hornerR (r' :: rs') w * w) by (apply Rmult_le_pos; lra).
    assert (H2 : hornerR (r' :: rs') w * w <= r' * w) by (apply Rmult_le_compat_r; lra).
    assert (H3 : r' * w <= r' * / 64).
    { apply Rmult_le_compat_l; [|exact Hw1].
      rewrite alt_ok_cons in Hrest. destruct Hrest as ((Hr0 & _) & _). exact Hr0. }
    lra.
Qed.

Lemma alt_tails : forall (M : R) (rs : list R) (w : R), 0 <= w -> w <= / 64 -> alt_ok M rs ->
  tails_ok M rs w.
Proof.
  intros M rs w Hw0 Hw1. induction rs as [|r rs IH]; intro H; [rewrite tails_ok_nil; exact I|].
  pose proof (alt_bounds M (r :: rs) w Hw0 Hw1 H) as Hb. cbv beta iota in Hb.
  rewrite alt_ok_cons in H.
  destruct H as (Hr & _ & Hrest).
  rewrite tails_ok_cons.
  split.
  - rewrite Rabs_pos_eq; lra.
  - apply IH. exact Hrest.
Qed.

(* ---- L5: the distance between the two evaluations ---- *)

Theorem hornerG_err : forall (S : R) (wb : Z) (eps M D : R) (cs : list Z) (rs : list R) (W : Z) (w : R),
  (0 <= wb)%Z -> 0 <= S -> 0 <= D -> eps <= D ->
  eps + 1 + S * M * b2 (- wb) + D / 64 <= D ->
  (0 <= W)%Z -> IZR W * b2 (- wb) <= w -> w < IZR W * b2 (- wb) + b2 (- wb) -> w <= / 64 ->
  cs <> [] -> close S eps cs rs -> tails_ok M rs w ->
  Rabs (IZR (hornerG wb cs W) - S * hornerR rs w) <= D.
Proof.
  intros S wb eps M D cs rs W w Hwb HS HD Heps HDD HW Hw1 Hw2 Hw3.
  revert rs. induction cs as [|c cs IH]; intros rs Hne Hc Ht.
  - exfalso. apply Hne. reflexivity.
  - destruct rs as [|r rs]; [rewrite close_cons_nil in Hc; exact (False_ind _ Hc)|].
    rewrite close_cons in Hc.
    destruct Hc as [Hc0 Hc].
    destruct cs as [|c' cs'].
    + destruct rs as [|r' rs']; [|rewrite close_nil_cons in Hc; exact (False_ind _ Hc)].
      rewrite hornerG_one, hornerR_one. apply Rle_trans with eps; assumption.
    + destruct rs as [|r' rs']; [rewrite close_cons_nil in Hc; exact (False_ind _ Hc)|].
      rewrite tails_ok_cons in Ht.
      destruct Ht as [_ Ht].
      assert (IHc := IH (r' :: rs') ltac:(discriminate) Hc Ht).
      rewrite tails_ok_cons in Ht.
      destruct Ht as [Ht0 _].
      rewrite hornerG_cons2, hornerR_cons2.
      destruct (shiftr_real (hornerG wb (c' :: cs') W * W) wb Hwb) as [Hf1 Hf2].
      rewrite mult_IZR in Hf1, Hf2.
      rewrite minus_IZR.
      apply (horner_step_real S eps M D (IZR c) r (IZR (hornerG wb (c' :: cs') W))
               (hornerR (r' :: rs') w) _ (IZR W * b2 (- wb)) w (b2 (- wb))); try assumption.
      * apply bpow_ge_0.
      * rewrite <- Rmult_assoc. exact Hf1.
      * rewrite <- Rmult_assoc. exact Hf2.
      * apply Rmult_le_pos; [apply IZR_le; exact HW | apply bpow_ge_0].
Qed.
