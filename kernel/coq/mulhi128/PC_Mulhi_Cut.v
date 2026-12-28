(* PC_Mulhi_Cut.v: the kernel behind sixteen cuts (the pilot's stage 1, ruling MH-1 (a), batch 6). Written by the lead
   (Claude Opus 5.6), 2026-12-28. Scratch; no independent reader yet.

   PC bundle format version 1 asks for canary rows whose inputs are any 32-bit words. The program of batch 3 needs its
   inputs below 2^16. The program of batch 6 first cuts each input to its low 16 bits and then runs the same steps, so
   it needs nothing: cut_total says that on any sixteen words it gives what the frozen specification gives on the cut
   inputs, and cut_steps says that it meets the frozen statement 1. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Check PC_Sym PC_Mulhi_Statement PC_Mulhi_Steps.
Import ListNotations.
Open Scope Z_scope.

Definition cut (x : Z) : Z := x mod 2 ^ 16.

(** 1. The same formula, with every input read through its cut. *)
Definition scut (e : sx) : sx :=
  sx_rect (fun _ : sx => sx) (fun i : nat => EMod (V i) 16) (fun z : Z => K z)
    (fun (_ : sx) (x : sx) (_ : sx) (y : sx) => EAdd x y) (fun (_ : sx) (x : sx) (_ : sx) (y : sx) => EMul x y)
    (fun (_ : sx) (x : sx) (k : Z) => EMod x k) (fun (_ : sx) (x : sx) (k : Z) => EDiv x k) e.

Lemma cut_get : forall ins i, get (map cut ins) i = get ins i mod 2 ^ 16.
Proof. intros ins i. unfold get. exact (map_nth cut ins 0 i). Qed.

Lemma scut_den : forall ins e, den ins (scut e) = den (map cut ins) e.
Proof.
  intros ins e. induction e as [i|z|x IHx y IHy|x IHx y IHy|x IHx k|x IHx k].
  - change (scut (V i)) with (EMod (V i) 16). rewrite den_mod, !den_V, cut_get. reflexivity.
  - reflexivity.
  - change (scut (EAdd x y)) with (EAdd (scut x) (scut y)). rewrite !den_add, IHx, IHy. reflexivity.
  - change (scut (EMul x y)) with (EMul (scut x) (scut y)). rewrite !den_mul, IHx, IHy. reflexivity.
  - change (scut (EMod x k)) with (EMod (scut x) k). rewrite !den_mod, IHx. reflexivity.
  - change (scut (EDiv x k)) with (EDiv (scut x) k). rewrite !den_div, IHx. reflexivity.
Qed.

(** 2. Cut inputs are limbs, and a limb is its own cut. *)
Lemma cut_lim : forall ins, mulhi_pre (map cut ins).
Proof.
  intro ins. apply Forall_forall. intros y Hy. apply in_map_iff in Hy as (x & <- & _). unfold lim, cut.
  change (2 ^ 16) with 65536. apply Z.mod_pos_bound. lia.
Qed.

Lemma cut_id : forall ins, mulhi_pre ins -> map cut ins = ins.
Proof.
  intros ins H. rewrite <- (map_id ins) at 2. apply map_ext_in. intros x Hx.
  pose proof (proj1 (Forall_forall _ _) H x Hx) as L. unfold lim in L. unfold cut. change (2 ^ 16) with 65536.
  apply Z.mod_small. exact L.
Qed.

Lemma word_bounds : forall ins, Forall is_word ins -> Forall2 (fun x u => x <= u) ins (repeat MASK (length ins)).
Proof.
  intros ins H. induction H as [|x l Hx _ IH]; [apply Forall2_nil|]. cbn [length repeat]. apply Forall2_cons; [|exact IH].
  unfold is_word in Hx. unfold MASK. lia.
Qed.

(** 3. The program: on any sixteen words, and then the frozen statement. *)
Theorem cut_total : forall p, n_in p = 16%nat -> check p (repeat MASK 16) = true ->
  seval (repeat MASK 16) p = Some (map scut mulhi_formulas) ->
  implements p (fun _ => True) (fun ins => mulhi_spec (map cut ins)).
Proof.
  intros p Hn Hc Hs.
  apply (sym_implements p (repeat MASK 16) (fun _ => True) _ (map scut mulhi_formulas) Hc); [|exact Hs|].
  - intros ins [Hl Hw] _. rewrite Hn in Hl. rewrite <- Hl. exact (word_bounds ins Hw).
  - intros ins [Hl _] _. rewrite Hn in Hl. rewrite map_map.
    rewrite <- (mulhi_spec_sym (map cut ins) (eq_trans (length_map cut ins) Hl) (cut_lim ins)).
    apply map_ext. intro e. apply scut_den.
Qed.

Theorem cut_steps : forall p, n_in p = 16%nat -> length (outs p) = 8%nat ->
  implements p (fun _ => True) (fun ins => mulhi_spec (map cut ins)) -> Mulhi_Steps_Statement p.
Proof.
  intros p Hn Ho [Hs H]. split; [exact Hn|]. split; [exact Ho|]. split; [exact Hs|].
  intros ins Hi Hp. destruct (H ins Hi Logic.I) as [Hob E]. split; [exact Hob|]. rewrite E, (cut_id ins Hp). reflexivity.
Qed.
