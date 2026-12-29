(* SFX_IEEE.v: the proof of SFX_IEEE_Statement.v. Written by the assistant (Claude Opus 5.6) on 2026-12-28, after the
   owner had given the statement's sha256. It joins SFX_Proof.v (the program does what the models do; no axiom) with the
   theorems of the folder sf64 (the models give the standard's results; the four axioms of Coq's real numbers).
   One thing is new: by the meaning in SFX_C.v every function of every program, handed words of 32 bits, hands back
   words of 32 bits. So the two numbers that come back are the two halves of one pattern. *)
From Coq Require Import ZArith List Bool Lia String.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFW_Join_Statement SFS_Model SFS_Statement.
From MKF.sf64 Require Import SFM_Model SFM_Statement SFQ_Model SFQ_Statement.
From MKF.sf64c Require Import SFX_C SFX_Add SFX_Steps SFX_Statement SFX_File SFX_Sem SFX_IEEE_Statement.
From MKF.sf64 Require SFA_Main SFS_Main SFM_Proof SFQ_Proof.
From MKF.sf64c Require SFX_Proof.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

(* ---- words go in, words come out: of every program ---- *)

Definition words_in (r : env) : Prop := Forall (fun xv => wd (snd xv)) r.
Definition words_out (o : option out) : Prop :=
  match o with Some (Go r) => words_in r | Some (Val vs) => Forall wd vs | None => True end.

Lemma look_words (x : string) (r : env) (v : Z) : words_in r -> look x r = Some v -> wd v.
Proof.
  intro H. induction H as [| [y u] t Hu Ht IH]; [discriminate |].
  change (look x ((y, u) :: t)) with (if String.eqb x y then Some u else look x t).
  destruct (String.eqb x y); [intro E; injection E as <-; exact Hu | exact IH].
Qed.

Lemma shr_words (a b : Z) : wd a -> wd b -> wd (Z.shiftr a b).
Proof. intros A B. apply shr_word; [exact A | apply B]. Qed.

Lemma doop_words (o : op) (a b v : Z) : wd a -> wd b -> doop o a b = Some v -> wd v.
Proof.
  intros A B. destruct o; cbn [doop]; change W with 4294967296;
    try (destruct (b <? 32); [| discriminate]); intro E; injection E as <-;
    first [ apply mod_word | apply b01_word | apply land_word; [exact A | apply B]
          | apply lor_word; assumption | apply lxor_word; assumption | apply shr_words; assumption ].
Qed.

Lemma val_words (e : ex) (r : env) : words_in r -> forall v, val e r = Some v -> wd v.
Proof.
  intro H. induction e as [x | n | o a IHa b IHb]; intro v.
  - exact (look_words x r v H).
  - change (val (N n) r) with (if (0 <=? n) && (n <? W) then Some n else None).
    destruct (0 <=? n) eqn:L; [| discriminate]. destruct (n <? W) eqn:U; [| discriminate].
    intro E. injection E as <-. apply Z.leb_le in L. apply Z.ltb_lt in U. split; [exact L | exact U].
  - rewrite val_B. destruct (val a r) as [x |]; [| discriminate]. destruct (val b r) as [y |]; [| discriminate].
    exact (doop_words o x y v (IHa x eq_refl) (IHb y eq_refl)).
Qed.

Lemma vals_words (es : list ex) (r : env) : words_in r -> forall vs, vals es r = Some vs -> Forall wd vs.
Proof.
  intro H. induction es as [| e t IH]; intro vs.
  - intro E. injection E as <-. constructor.
  - rewrite vals_cons. destruct (val e r) as [v |] eqn:Ev; [| discriminate].
    destruct (vals t r) as [us |]; [| discriminate].
    intro E. injection E as <-. constructor; [exact (val_words e r H v Ev) | exact (IH us eq_refl)].
Qed.

Lemma give_cons (x : string) (xs : list string) (vs : list Z) (r : env) : give (x :: xs) vs r =
  match vs with v :: vt => match give xs vt r with Some r' => Some ((x, v) :: r') | None => None end | [] => None end.
Proof. destruct vs; reflexivity. Qed.

Lemma give_words (xs : list string) (r : env) : words_in r ->
  forall vs r', Forall wd vs -> give xs vs r = Some r' -> words_in r'.
Proof.
  intro H. induction xs as [| x t IH]; intros vs r' Hv.
  - destruct vs; [| discriminate]. intro E. injection E as <-. exact H.
  - rewrite give_cons. destruct Hv as [| v vt Hv Ht]; [discriminate |].
    destruct (give t vt r) as [r1 |] eqn:G; [| discriminate].
    intro E. injection E as <-. constructor; [exact Hv | exact (IH vt r1 Ht G)].
Qed.

Lemma onward_words (o : option out) (k : env -> option out) :
  words_out o -> (forall r, words_in r -> words_out (k r)) -> words_out (onward o k).
Proof. destruct o as [[r | vs] |]; cbn [onward]; intros H K; [exact (K r H) | exact H | exact I]. Qed.

Lemma times_words (n : nat) (f : env -> option out) :
  (forall r, words_in r -> words_out (f r)) -> forall r, words_in r -> words_out (times n f r).
Proof.
  intro F. induction n as [| n IH]; intros r H; [exact H |].
  rewrite times_S. exact (onward_words _ _ (F r H) IH).
Qed.

Lemma does_words (cl : string -> list Z -> option (list Z)) :
  (forall f vs ws, Forall wd vs -> cl f vs = Some ws -> Forall wd ws) ->
  forall c r, words_in r -> words_out (does cl c r).
Proof.
  intros C c. induction c as [| es | x e k IHk | x e k IHk | xs f es k IHk | c t IHt e IHe k IHk | n b IHb k IHk];
    intros r H; rewrite does_on.
  - exact H.
  - destruct (vals es r) as [vs |] eqn:E; [exact (vals_words es r H vs E) | exact I].
  - destruct (val e r) as [v |] eqn:E; [| exact I]. apply IHk. constructor; [exact (val_words e r H v E) | exact H].
  - destruct (val e r) as [v |] eqn:E; [| exact I]. apply IHk. constructor; [exact (val_words e r H v E) | exact H].
  - destruct (vals es r) as [vs |] eqn:E; [| exact I]. destruct (cl f vs) as [ws |] eqn:F; [| exact I].
    destruct (give xs ws r) as [r1 |] eqn:G; [| exact I].
    exact (IHk r1 (give_words xs r H ws r1 (C f vs ws (vals_words es r H vs E) F) G)).
  - destruct (val c r) as [v |]; [| exact I]. apply onward_words; [| exact IHk].
    destruct (v =? 0); [exact (IHe r H) | exact (IHt r H)].
  - exact (onward_words _ _ (times_words n _ IHb r H) IHk).
Qed.

Axiom call_words : forall (p : list fn) (f : string) (vs ws : list Z),
  Forall wd vs -> call p f vs = Some ws -> Forall wd ws.
Theorem call_words_real (p : list fn) (f : string) (vs ws : list Z) : Forall wd vs -> call p f vs = Some ws -> Forall wd ws.
Proof.
  revert f vs ws. induction p as [| F rest IH]; intros f vs ws H; [discriminate |].
  rewrite call_cons. destruct (String.eqb f (f_name F)); [| exact (IH f vs ws H)].
  destruct (give (f_args F) vs []) as [r |] eqn:G; [| discriminate].
  pose proof (does_words (call rest) IH (f_body F) r (give_words _ [] (Forall_nil _) vs r H G)) as D.
  destruct (does (call rest) (f_body F) r) as [[r1 | us] |]; [discriminate | | discriminate].
  intro E. injection E as <-. exact D.
Qed.

(* ---- a pattern and its two words ---- *)

Lemma halves_words (a : Z) : 0 <= a < 2 ^ 64 -> Forall wd (halves a).
Proof.
  change (2 ^ 64) with (4294967296 * 4294967296). intro H. unfold halves, wd. change (2 ^ 32) with 4294967296.
  repeat constructor; try (apply Z.mod_pos_bound; reflexivity).
  - apply Z.div_pos; [apply H | reflexivity].
  - apply Z.div_lt_upper_bound; [reflexivity | apply H].
Qed.

Lemma halves_word (a : Z) : 0 <= a < 2 ^ 64 -> word (a / 2 ^ 32) /\ word (a mod 2 ^ 32).
Proof.
  intro H. pose proof (halves_words a H) as F. inversion F as [| x l A B]; subst. inversion B; subst. split; assumption.
Qed.

Lemma halves_of (h l : Z) : wd l -> halves (h * 2 ^ 32 + l) = [h; l].
Proof.
  unfold wd, halves. change (2 ^ 32) with 4294967296. intro L.
  rewrite Z.div_add_l by discriminate. rewrite (Z.div_small l) by exact L. rewrite Z.add_0_r.
  rewrite Z.add_comm, Z.mod_add by discriminate. rewrite (Z.mod_small l) by exact L. reflexivity.
Qed.

(* the function f hands back the two words of the model m; so it hands back the halves of the pattern m makes of them *)
Lemma handed (f : string) (vs : list Z) (m : M (Z * Z)) (p : Z) :
  Forall wd vs -> call prog64 f vs = two (fst m) -> fst (pat2 32 m) = p -> hands f vs p.
Proof.
  intros V E P. unfold hands. pose proof (call_words prog64 f vs _ V E) as O. unfold two in E, O.
  unfold pat2 in P. rewrite fst_bind' in P. destruct (fst m) as [h l]. cbn [fst snd ret] in *. subst p.
  inversion O as [| x t A B]; subst. inversion B; subst. rewrite halves_of by assumption. exact E.
Qed.

Lemma fmt64_words : Forall wd fmt64.
Proof. repeat constructor; discriminate || reflexivity. Qed.
Lemma fmt32_words : Forall wd fmt32.
Proof. repeat constructor; discriminate || reflexivity. Qed.

(* ---- the two statements ---- *)

Theorem SFX_PRINTED_proved : SFX_PRINTED.
Proof. vm_cast_no_check (eq_refl sfx64_file). Qed.

Ltac all_words := repeat match goal with |- Forall _ (app _ _) => apply Forall_app; split end;
  first [apply halves_words; assumption | exact fmt64_words | exact fmt32_words].
(* what the program does, E, is put beside what the model gives *)
Ltac joined E := eapply handed; [all_words | exact E |].

Theorem SFX_IEEE_proved : SFX_IEEE.
Proof.
  destruct SFX_Proof.SFX_ALL_proved as (_ & ADD & SUB & NEG & ABS & CMP & WIDEN & NARROW & MUL & DIV & SQRT).
  intros H1 H2 H3 K1 K2 K3.
  destruct (SFS_Main.SFS_64_proved H1 H2 H3 K1 K2 K3) as (Sub & Neg & Abs & Cmp & _ & Wide & Low).
  destruct (SFQ_Proof.SFQ_64_proved H1 H2 H3) as (Div & Root).
  pose proof (SFM_Proof.SFM_MUL_64_proved H1 H2 H3) as Mul. pose proof (SFA_Main.SFW_ADD_64_proved H1 H2 H3) as Add_.
  split; [| split].
  - intros a b Pa Pb. assert (Ra : 0 <= a < 2 ^ 64) by exact Pa. assert (Rb : 0 <= b < 2 ^ 64) by exact Pb.
    destruct (halves_word a Ra) as [Wa Va]. destruct (halves_word b Rb) as [Wb Vb].
    split; [| split; [| split; [| split]]].
    + joined (ADD _ _ _ _ Wa Va Wb Vb). exact (Add_ a b Ra Rb).
    + joined (SUB _ _ _ _ Wa Va Wb Vb). exact (Sub a b Pa Pb).
    + joined (MUL _ _ _ _ Wa Va Wb Vb). exact (Mul a b Pa Pb).
    + joined (DIV _ _ _ _ Wa Va Wb Vb). exact (Div a b Pa Pb).
    + rewrite <- (Cmp a b Pa Pb). exact (CMP _ _ _ _ Wa Va Wb Vb).
  - intros a Pa. assert (Ra : 0 <= a < 2 ^ 64) by exact Pa. destruct (halves_word a Ra) as [Wa Va].
    destruct (Neg a Pa) as [Np Nv]. destruct (Abs a Pa) as [Ap Av].
    split; [| split; [| split]].
    + joined (SQRT _ _ Wa Va). exact (Root a Pa).
    + exists (fst (neg_run 32 11 52 a)). split; [exact Np | split; [| exact Nv]].
      joined (NEG _ _ Wa Va). reflexivity.
    + exists (fst (abs_run 32 11 52 a)). split; [exact Ap | split; [| exact Av]].
      joined (ABS _ _ Wa Va). reflexivity.
    + rewrite <- (Low a Pa). unfold narrow_run. rewrite fst_bind'.
      exists (fst (fst (conv_words honest32 32 11 52 8 23 (a / 2 ^ 32) (a mod 2 ^ 32)))).
      etransitivity; [exact (NARROW _ _ Wa Va) |].
      destruct (fst (conv_words honest32 32 11 52 8 23 (a / 2 ^ 32) (a mod 2 ^ 32))). reflexivity.
  - intros a Pa. assert (Sa : 0 <= a < 4294967296) by exact Pa.
    assert (Ra : 0 <= a < 2 ^ 64) by (change (2 ^ 64) with (4294967296 * 4294967296); lia).
    rewrite <- (Wide a Pa). unfold widen_run.
    assert (Z0 : a / 2 ^ 32 = 0) by (change (2 ^ 32) with 4294967296; apply Z.div_small; exact Sa).
    assert (Z1 : a mod 2 ^ 32 = a) by (change (2 ^ 32) with 4294967296; apply Z.mod_small; exact Sa).
    assert (E : halves a = [0; a]) by (unfold halves; rewrite Z0, Z1; reflexivity).
    apply (handed _ _ (conv_words honest32 32 8 23 11 52 (a / 2 ^ 32) (a mod 2 ^ 32))); [all_words | | reflexivity].
    rewrite E, Z0, Z1. exact (WIDEN a Sa).
Qed.
