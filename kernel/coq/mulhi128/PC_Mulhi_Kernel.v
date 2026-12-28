(* PC_Mulhi_Kernel.v: what the two frozen statements give together (the pilot's stage 1, ruling MH-1 (a), batch 3).
   Written by the lead (Claude Opus 5.6), 2026-12-28. Scratch; no independent reader yet.

   Statement 1 says that a program computes the steps of mulhi_l; statement 2 says what those steps give as numbers.
   kernel_value joins them: on the limbs of two numbers a and b the program's outputs are the eight limbs of the
   integer part of a times b over 2^128. refute turns one input on which a program differs from the steps into a proof
   that statement 1 is false of it; the planted wrong kernels use it. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Sym PC_Mulhi_Statement PC_Mulhi_Steps.
Import ListNotations.
Open Scope Z_scope.

Lemma halves_app : forall a b : list Z, length a = 8%nat -> firstn 8 (app a b) = a /\ skipn 8 (app a b) = b.
Proof.
  intros a b La. rewrite <- La. split.
  - rewrite firstn_app, Nat.sub_diag, firstn_O, app_nil_r. apply firstn_all.
  - rewrite skipn_app, Nat.sub_diag, skipn_all. reflexivity.
Qed.

Lemma pre_words : forall p ins, n_in p = 16%nat -> length ins = 16%nat -> mulhi_pre ins -> inputs_ok p ins.
Proof.
  intros p ins Hn Hl Hp. split; [rewrite Hn; exact Hl|]. eapply Forall_impl; [|exact Hp].
  intros x Hx. unfold lim in Hx. change (0 <= x < 4294967296). lia.
Qed.

Theorem kernel_value : forall p, Mulhi_Steps_Statement p ->
  forall a b, Forall lim a -> Forall lim b -> length a = 8%nat -> length b = 8%nat ->
  eval p (app a b) = limbsn 8 (val a * val b / 2 ^ 128).
Proof.
  intros p (Hn & _ & _ & H) a b Ha Hb La Lb.
  assert (Hl : length (app a b) = 16%nat) by (rewrite length_app, La, Lb; reflexivity).
  assert (Hp : mulhi_pre (app a b)) by (apply Forall_app; split; assumption).
  destruct (H (app a b) (pre_words p _ Hn Hl Hp) Hp) as [_ E]. rewrite E. unfold mulhi_spec.
  destruct (halves_app a b La) as [Ea Eb]. rewrite Ea, Eb, (mulhi_value a b Ha Hb La Lb). reflexivity.
Qed.

Lemma refute : forall p ins, length ins = 16%nat -> mulhi_pre ins -> eval p ins <> mulhi_spec ins ->
  ~ Mulhi_Steps_Statement p.
Proof.
  intros p ins Hl Hp Hd (Hn & _ & _ & H). apply Hd. exact (proj2 (H ins (pre_words p ins Hn Hl Hp) Hp)).
Qed.

(* the input on which every planted wrong kernel differs: all sixteen limbs at their largest *)
Definition top : list Z := repeat 65535 16.
Lemma top_pre : mulhi_pre top.
Proof. apply Forall_forall. intros x Hx. apply repeat_spec in Hx. unfold lim. lia. Qed.
