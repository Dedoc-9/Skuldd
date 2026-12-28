(* SFX_Loops.v: the printed divide and square root beside the model's: a loop of the program turns as often as the
   model's, and after each turn its variables hold the model's words (SFX_Statement.v, the owner's sha256 f620361c...).
   Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia String Ascii.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFQ_Model.
From MKF.sf64c Require Import SFX_C SFX_Add SFX_Steps.
From MKF.sf64c Require Import SFX_Sem SFX_Low SFX_Pack SFX_Mid SFX_Mul.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

Notation P23 := (div_c 52 11 :: P22).
Notation P24 := (sqrt_c 52 11 :: P23).

Lemma turns_S {S : Type} (n : nat) (i : Z) (step : Z -> S -> M S) (s : S) :
  turns (Datatypes.S n) i step s = bind (step i s) (fun t => turns n (i + 1) step t).
Proof. reflexivity. Qed.
Lemma turns_ok {S : Type} (J : Z -> S -> env -> Prop) (step : Z -> S -> M S) (f : env -> option out) (N : Z) :
  (forall i s r, 0 <= i < N -> J i s r -> hold (step i s) (moves (f r) (J (i + 1)))) ->
  forall n i s r, 0 <= i -> i + Z.of_nat n <= N -> J i s r ->
  hold (turns n i step s) (moves (times n f r) (J (i + Z.of_nat n))).
Proof.
  intro H. induction n as [| n IH]; intros i s r Hi Hn HJ;
    [change (turns 0 i step s) with (ret s); change (times 0 f r) with (Some (Go r)) | rewrite turns_S, times_S].
  - apply hold_end. exists r. split; [reflexivity |]. replace (i + Z.of_nat 0) with i by lia. exact HJ.
  - rewrite Nat2Z.inj_succ in *. apply (hold_use _ (moves (f r) (J (i + 1)))); [apply H; [lia | exact HJ] |].
    intros s' (r' & E & HJ'). rewrite E. cbn [onward].
    replace (i + Z.succ (Z.of_nat n)) with (i + 1 + Z.of_nat n) by lia. apply IH; [lia | lia | exact HJ'].
Qed.

(* a loop beside a loop, and what comes after both *)
Lemma loop_ok {S A : Type} (J : Z -> S -> env -> Prop) (step : Z -> S -> M S) (n : nat) (s : S) (f : env -> option out)
  (r : env) (F : S -> M A) (K : env -> option out) (q : A -> list Z) (G : A -> Prop) :
  J 0 s r -> (forall i s r, 0 <= i < Z.of_nat n -> J i s r -> hold (step i s) (moves (f r) (J (i + 1)))) ->
  (forall s r, J (Z.of_nat n) s r -> hold (F s) (outs (K r) q G)) ->
  hold (bind (turns n 0 step s) F) (outs (onward (times n f r) K) q G).
Proof.
  intros H0 H1 H2. eapply hold_use; [exact (turns_ok J step f (Z.of_nat n) H1 n 0 s r ltac:(lia) ltac:(lia) H0) |].
  intros s' (r' & E & HJ). rewrite E. cbn [onward]. apply H2. exact HJ.
Qed.

(* ---- divide ---- *)

Definition holds_div (dh dl ax bx sg : Z) (i : Z) (s : Z * Z * Z * Z) (r : env) : Prop :=
  let '(rh, rl, qh, ql) := s in
  look "rh" r = Some rh /\ look "rl" r = Some rl /\ look "qh" r = Some qh /\ look "ql" r = Some ql /\
  look "i" r = Some i /\ look "dh" r = Some dh /\ look "dl" r = Some dl /\
  look "ax" r = Some ax /\ look "bx" r = Some bx /\ look "sg" r = Some sg /\ wd rh /\ wd rl /\ wd qh /\ wd ql.

Definition div_body : cmd :=
  Cal ["th"; "tl"] "sfx_sub64" [V "rh"; V "rl"; V "dh"; V "dl"]
  (Cnd ("th" [<] top)
     (Asg "rh" "th" (Asg "rl" "tl"
     (Cnd ("i" [<] 32) (Asg "qh" ("qh" [|] (top [>>] "i")) Fall) (Asg "ql" ("ql" [|] (top [>>] ("i" [-] 32))) Fall)
      Fall))) Fall
  (dbl "rh" "rl" (Asg "i" ("i" [+] 1) Fall))).

Ltac again := apply hold_end; eexists; split; [reflexivity |]; cbv beta iota delta [holds_div]; names; seen;
  parts; try assumption; try reflexivity; wds.

Ltac extra ::= match goal with |- context [?e mod 4294967296] =>
  lazymatch e with 53 - ?i + 1 => is_var i | ?i + 1 => is_var i | 53 - ?i => is_var i end;
  rewrite (Z.mod_small e 4294967296) by lia end.
Lemma div_turn (dh dl ax bx sg i : Z) (s : Z * Z * Z * Z) (r : env) :
  0 <= i < 55 -> holds_div dh dl ax bx sg i s r ->
  hold (div_step 32 dh dl i s) (moves (go (call P22) div_body [] r) (holds_div dh dl ax bx sg (i + 1))).
Proof.
  intros Hi. destruct s as [[[rh rl] qh] ql]. intros (? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ?).
  unfold div_step, div_body, twice, dbl, top. repeat closed. lock; again.
Qed.

Lemma div_ok (ah al bh bl : Z) : wd ah -> wd al -> wd bh -> wd bl ->
  makes P23 "sfx_div" [ah; al; bh; bl] q2 J2 (div_words honest32 fair_q 32 11 52 ah al bh bl).
Proof.
  intros H1 H2 H3 H4. enter_format (div_c 52 11). unfold div_c. cbn [f_body]. fold div_body.
  unfold div_words, div_fin, twice, both, isk, qnan_r, inf_r, zero_r, dbl, stick, count, top.
  change (rem_off fair_q) with false. change (one_less fair_q) with false. fair. repeat closed. lock; try fin.
  rewrite go_rep. eapply (loop_ok (holds_div _ _ _ _ _)).
  - unfold holds_div. names. parts; try reflexivity; wds.
  - intros i s1 r Hi HJ. apply div_turn; [exact Hi | exact HJ].
  - intros [[[rh rl] qh] ql] r HJ. destruct HJ as (? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ? & ?). lock; fin.
Qed.

(* ---- square root ---- *)

Definition holds_root (xe : Z) (i : Z) (s : Z * Z * Z * Z) (r : env) : Prop :=
  let '(wh, wl, qh, ql) := s in
  look "wh" r = Some wh /\ look "wl" r = Some wl /\ look "qh" r = Some qh /\ look "ql" r = Some ql /\
  look "pos" r = Some ((53 - i) mod 4294967296) /\ look "xe" r = Some xe /\ wd wh /\ wd wl /\ wd qh /\ wd ql.

Definition root_body : cmd :=
  Dec "th" "qh" (Dec "tl" "ql"
  (setbit "th" "tl" "pos"
  (Cal ["dh"; "dl"] "sfx_sub64" [V "wh"; V "wl"; V "th"; V "tl"]
  (Cnd ("dh" [<] top) (Asg "wh" "dh" (Asg "wl" "dl" (setbit "qh" "ql" ("pos" [+] 1) Fall))) Fall
  (dbl "wh" "wl" (Asg "pos" ("pos" [-] 1) Fall)))))).

Lemma root_turn (xe i : Z) (s : Z * Z * Z * Z) (r : env) :
  0 <= i < 54 -> holds_root xe i s r ->
  hold (root_step 32 52 i s) (moves (go (call P23) root_body [] r) (holds_root xe (i + 1))).
Proof.
  intros Hi. destruct s as [[[wh wl] qh] ql]. intros (? & ? & ? & ? & ? & ? & ? & ? & ? & ?).
  unfold root_step, root_body, set_bit, setbit, twice, dbl, top. repeat closed. lock;
  (apply hold_end; eexists; split; [reflexivity |]; cbv beta iota delta [holds_root]; names; seen;
   parts; try assumption; try reflexivity; try (do 2 f_equal; lia); wds).
Qed.

Lemma land_odd (x : Z) : Z.land x 1 = b01 (Z.odd x).
Proof. change 1 with (Z.ones 1) at 1. rewrite Z.land_ones by lia. change (2 ^ 1) with 2. rewrite Zmod_odd.
  reflexivity.
Qed.

Ltac more ::= lazymatch goal with
  | |- hold (if negb ?b then _ else _) _ => cut b
  | |- hold (bind (if Z.odd ?x then _ else _) _) _ => rewrite (land_odd x); destruct (Z.odd x) eqn:?
  | |- hold (bind (shr _ 16384 1) _) _ => apply hold_shr; intros ? ?; change (Z.shiftr 16384 1) with 8192
  end.

Lemma sqrt_ok (ah al : Z) : wd ah -> wd al ->
  makes P24 "sfx_sqrt" [ah; al] q2 J2 (root_words honest32 fair_q 32 11 52 ah al).
Proof.
  intros H1 H2. enter_format (sqrt_c 52 11). unfold sqrt_c. cbn [f_body]. fold root_body.
  unfold root_words, root_fin, twice, isk, qnan_r, dbl, stick, count, top.
  change (rem_off fair_q) with false. change (one_less fair_q) with false. fair. repeat closed. lock; try fin.
  all: rewrite go_rep; eapply (loop_ok (holds_root _));
    [ unfold holds_root; names; parts; try reflexivity; wds
    | intros i s1 r Hi HJ; apply root_turn; [exact Hi | exact HJ]
    | intros [[[wh wl] qh] ql] r HJ; destruct HJ as (? & ? & ? & ? & ? & ? & ? & ? & ? & ?); lock; fin ].
Qed.
