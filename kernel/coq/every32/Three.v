(* Three.v: each step of exp32d, log32c, sin32c and cos32c on whole numbers gives the pattern of what the standard's
   step
   gives, and both stand for the value of the step on real numbers.

   tri p b v e: the pattern p stands for the binary64 number b, b is finite, its real number is v, and |v| <= 2^e. The
   first part comes from the matching of the steps (SFC_MATCH of sf64f), the others from raise32's Walk.v. The bound e
   is used once: a number that names a place in a list must be below 2^32 for the whole-number step (t_idx). The
   assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Carry SFC_Proof.
From MKF.hypot32c Require Import IEEE.
From MKF.raise32 Require Import Steps Walk.
From MKF.every32 Require Import EV_Model Trunc.
Import ListNotations.
Open Scope R_scope.

Notation Ws := whole_steps.
Definition tri (p : Z) (b : b64) (v : R) (e : Z) : Prop := stands p b /\ at_ b v e.

Lemma t_up (p : Z) (b : b64) (v : R) (e f : Z) : tri p b v e -> (e <= f)%Z -> tri p b v f.
Proof. intros [P A] H. exact (conj P (at_up _ _ _ _ A H)). Qed.
Lemma t_tight (p : Z) (b : b64) (v : R) (e f : Z) : tri p b v e -> Rabs v <= bpow radix2 f -> tri p b v f.
Proof. intros [P A] H. exact (conj P (at_tight _ _ _ _ A H)). Qed.

(* ---- constants and places in lists ---- *)

Lemma s_dy_ok (q : Z * Z) : stands (s_dy Ws q) (s_dy Is q).
Proof. exact (SFC_ROUND_proved (s_dy Is q)). Qed.
Lemma t_dy (q : Z * Z) (E : Z) : at_ (s_dy Is q) (s_dy Ms q) E -> tri (s_dy Ws q) (s_dy Is q) (s_dy Ms q) E.
Proof. intro A. exact (conj (s_dy_ok q) A). Qed.
Lemma t_dyc (q : Z * Z) : okd q = true -> tri (s_dy Ws q) (s_dy Is q) (s_dy Ms q) (dyb q).
Proof. intro H. exact (t_dy q _ (at_dyc q H)). Qed.
Lemma t_nth (l : list (Z * Z)) (i : nat) : forallb okd l = true ->
  tri (s_dy Ws (nth i l (0, 0)%Z)) (s_dy Is (nth i l (0, 0)%Z)) (s_dy Ms (nth i l (0, 0)%Z)) (lmax l).
Proof. intro H. exact (t_dy _ _ (at_nth l i H)). Qed.

Lemma t_idx (p : Z) (b : b64) (v : R) (e : Z) : tri p b v e -> (e <=? 31)%Z = true -> s_idx Ws p = s_idx Is b.
Proof.
  intros [P (F & V & B)] H. apply Z.leb_le in H. apply (place_same p b P F).
  rewrite whole_part, V. apply Z.le_lt_trans with (2 ^ 31)%Z; [| reflexivity].
  rewrite <- (Ztrunc_IZR (2 ^ 31)). apply Ztrunc_le. apply Rle_trans with (1 := Rle_abs v).
    apply Rle_trans with (1 := B).
  change (IZR (2 ^ 31)) with (bpow radix2 31). apply bpow_le. exact H.
Qed.
Lemma t_idx2 (p : Z) (b : b64) (v : R) (e : Z) : tri p b v e -> (e <=? 31)%Z = true -> s_idx Ws p = s_idx Ms v.
Proof. intros T H. rewrite (t_idx p b v e T H). exact (idx_same b v e (proj2 T)). Qed.

Lemma t_look (l : list (Z * Z)) (p : Z) (b : b64) (v : R) (e : Z) : tri p b v e -> (e <=? 31)%Z = true ->
  forallb okd l = true ->
  tri (s_dy Ws (nth (s_idx Ws p) l (0, 0)%Z)) (s_dy Is (nth (s_idx Is b) l (0, 0)%Z)) (s_dy Ms (nth (s_idx Ms v) l (0,
    0)%Z)) (lmax l).
Proof. intros T H L. rewrite (t_idx p b v e T H), (idx_same b v e (proj2 T)). exact (t_nth l _ L). Qed.

(* ---- the operations ---- *)

Lemma t_add (p q : Z) (a b : b64) (u v : R) (e f : Z) : tri p a u e -> tri q b v f -> two e f 900 = true ->
  tri (o_add (s_ops Ws) p q) (o_add (s_ops Is) a b) (o_add (s_ops Ms) u v) (Z.max e f + 1).
Proof. intros [P A] [Q B] H. exact (conj (M_add _ _ _ SFC_MATCH_proved _ _ _ _ P Q) (w_add _ _ _ _ _ _ A B H)). Qed.
Lemma t_sub (p q : Z) (a b : b64) (u v : R) (e f : Z) : tri p a u e -> tri q b v f -> two e f 900 = true ->
  tri (o_sub (s_ops Ws) p q) (o_sub (s_ops Is) a b) (o_sub (s_ops Ms) u v) (Z.max e f + 1).
Proof. intros [P A] [Q B] H. exact (conj (M_sub _ _ _ SFC_MATCH_proved _ _ _ _ P Q) (w_sub _ _ _ _ _ _ A B H)). Qed.
Lemma t_mul (p q : Z) (a b : b64) (u v : R) (e f : Z) : tri p a u e -> tri q b v f -> two e f 500 = true ->
  tri (o_mul (s_ops Ws) p q) (o_mul (s_ops Is) a b) (o_mul (s_ops Ms) u v) (e + f).
Proof. intros [P A] [Q B] H. exact (conj (M_mul _ _ _ SFC_MATCH_proved _ _ _ _ P Q) (w_mul _ _ _ _ _ _ A B H)). Qed.
Lemma t_abs (p : Z) (a : b64) (u : R) (e : Z) : tri p a u e -> tri (o_abs (s_ops Ws) p) (o_abs (s_ops Is) a) (o_abs
  (s_ops Ms) u) e.
Proof. intros [P A]. exact (conj (M_abs _ _ _ SFC_MATCH_proved _ _ P) (w_abs _ _ _ A)). Qed.
Lemma t_neg (p : Z) (a : b64) (u : R) (e : Z) : tri p a u e -> tri (s_neg Ws p) (s_neg Is a) (s_neg Ms u) e.
Proof. intros [P A]. exact (conj (N_neg _ _ _ SFC_TMATCH_proved _ _ P) (w_neg _ _ _ A)). Qed.
Lemma t_le (p q r s : Z) (a b c d : b64) (u v w z : R) (e f g h : Z) :
  tri p a u e -> tri q b v f -> tri r c w g -> tri s d z h ->
  tri (o_sel_le (s_ops Ws) p q r s) (o_sel_le (s_ops Is) a b c d) (o_sel_le (s_ops Ms) u v w z) (Z.max g h).
Proof.
  intros [P A] [Q B] [R1 C] [S D].
  exact (conj (M_le _ _ _ SFC_MATCH_proved _ _ _ _ _ _ _ _ P Q R1 S) (w_le _ _ _ _ _ _ _ _ _ _ _ _ A B C D)).
Qed.
Lemma t_lt (p q r s : Z) (a b c d : b64) (u v w z : R) (e f g h : Z) :
  tri p a u e -> tri q b v f -> tri r c w g -> tri s d z h ->
  tri (o_sel_lt (s_ops Ws) p q r s) (o_sel_lt (s_ops Is) a b c d) (o_sel_lt (s_ops Ms) u v w z) (Z.max g h).
Proof.
  intros [P A] [Q B] [R1 C] [S D].
  exact (conj (M_lt _ _ _ SFC_MATCH_proved _ _ _ _ _ _ _ _ P Q R1 S) (w_lt _ _ _ _ _ _ _ _ _ _ _ _ A B C D)).
Qed.
Lemma t_nar (p : Z) (a : b64) (u : R) (e : Z) : tri p a u e -> (e <=? 400)%Z = true ->
  tri (G_narrow Z (s_ops Ws) p) (G_narrow b64 (s_ops Is) a) (G_narrow R (s_ops Ms) u) (Z.max 30 e + 32).
Proof. intros [P A] H. exact (conj (c_narrow stands whole_ops ieee_ops SFC_MATCH_proved _ _ P) (w_nar _ _ _ A H)). Qed.

Lemma t_whole (p : Z) (a : b64) (u : R) (e : Z) : tri p a u e -> two e e 50 = true ->
  tri (o_sub (s_ops Ws) (o_add (s_ops Ws) p (s_dy Ws (3, 51)%Z)) (s_dy Ws (3, 51)%Z))
      (o_sub (s_ops Is) (o_add (s_ops Is) a (s_dy Is (3, 51)%Z)) (s_dy Is (3, 51)%Z))
      (o_sub (s_ops Ms) (o_add (s_ops Ms) u (s_dy Ms (3, 51)%Z)) (s_dy Ms (3, 51)%Z)) e.
Proof.
  intros [P A] H. split; [| exact (w_whole _ _ _ A H)].
  apply (M_sub _ _ _ SFC_MATCH_proved); [apply (M_add _ _ _ SFC_MATCH_proved); [exact P |] |]; apply s_dy_ok.
Qed.

Lemma s_horner (l : list (Z * Z)) (p : Z) (r : b64) : stands p r -> stands (horner Ws l p) (horner Is l r).
Proof.
  intros P. induction l as [| c t IH]; [exact (s_dy_ok (0, 0)%Z) |]. destruct t as [| d t]; [exact (s_dy_ok c) |].
  exact (M_add _ _ _ SFC_MATCH_proved _ _ _ _ (s_dy_ok c) (M_mul _ _ _ SFC_MATCH_proved _ _ _ _ P IH)).
Qed.
Lemma t_horner (l : list (Z * Z)) (p : Z) (r : b64) (v : R) (e : Z) : tri p r v e -> hok l e = true ->
  tri (horner Ws l p) (horner Is l r) (horner Ms l v) (hbd l e).
Proof. intros [P A] H. exact (conj (s_horner l p r P) (w_horner l r v e A H)). Qed.

(* ---- walking a graph ---- *)

Ltac tw := cbv beta; lazymatch goal with
  | H : tri ?p _ _ _ |- tri ?p _ _ _ => exact H
  | |- tri (o_sub _ (o_add _ _ (s_dy _ (3, 51)%Z)) (s_dy _ (3, 51)%Z)) _ _ _ => eapply t_whole; [tw | sid]
  | |- tri (o_add _ _ _) _ _ _ => eapply t_add; [tw | tw | sid]
  | |- tri (o_sub _ _ _) _ _ _ => eapply t_sub; [tw | tw | sid]
  | |- tri (o_mul _ _ _) _ _ _ => eapply t_mul; [tw | tw | sid]
  | |- tri (o_abs _ _) _ _ _ => eapply t_abs; tw
  | |- tri (s_neg _ _) _ _ _ => eapply t_neg; tw
  | |- tri (o_sel_le _ _ _ _ _) _ _ _ => eapply t_le; tw
  | |- tri (o_sel_lt _ _ _ _ _) _ _ _ => eapply t_lt; tw
  | |- tri (G_narrow _ _ _) _ _ _ => eapply t_nar; [tw | sid]
  | |- tri (horner _ _ _) _ _ _ => eapply t_horner; [tw | sid]
  | |- tri (s_dy _ (nth (s_idx _ _) _ _)) _ _ _ => eapply t_look; [tw | sid | sid]
  | |- tri (s_dy _ (nth _ _ _)) _ _ _ => eapply t_nth; sid
  | |- tri (s_dy _ _) _ _ _ => eapply t_dyc; sid
  end.
Ltac tws := eapply t_up; [tw | vm_compute; discriminate].

(* the last step of log32c, sin32c and cos32c *)
Lemma t_narrow2 (p q : Z) (a b : b64) (u v : R) : tri p a u 200 -> tri q b v 200 ->
  tri (narrow2 Ws p q) (narrow2 Is a b) (narrow2 Ms u v) 300.
Proof. intros A B. unfold narrow2. cbv zeta. tws. Qed.
