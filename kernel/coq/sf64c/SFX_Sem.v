(* SFX_Sem.v: how a printed program is run beside the model it was printed from. For SFX_Statement.v (the owner's sha256
   f620361c...). Ruling PO-3 (a). About the meaning in SFX_C.v and not about a compiler. Scratch, private; the lead
   (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia String Ascii.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64c Require Import SFX_C.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

(* ---- the same meaning, with every number of the text looked at once and for all ---- *)

Definition doop' (o : op) (a b : Z) : option Z :=
  match o with
  | Add => Some ((a + b) mod 4294967296) | Sub => Some ((a - b) mod 4294967296) | Mul => Some ((a * b) mod 4294967296)
  | And => Some (Z.land a b) | Or => Some (Z.lor a b) | Xor => Some (Z.lxor a b)
  | Shl => if b <? 32 then Some (Z.shiftl a b mod 4294967296) else None
  | Shr => if b <? 32 then Some (Z.shiftr a b) else None
  | Lt => Some (b01 (a <? b)) | Le => Some (b01 (a <=? b)) | Gt => Some (b01 (b <? a)) | Ge => Some (b01 (b <=? a))
  | Eq => Some (b01 (a =? b)) | Ne => Some (b01 (negb (a =? b)))
  end.
(* written as in SFX_C.v: by the recursor of the type, with go, va, vb, dt, de and db for the smaller parts *)
Definition val' (e : ex) (r : env) : option Z :=
  ex_rect (fun _ : ex => option Z)
    (fun x => look x r)
    (fun n => Some n)
    (fun o _ va _ vb => match va, vb with Some x, Some y => doop' o x y | _, _ => None end) e.
Definition vals' (es : list ex) (r : env) : option (list Z) :=
  @list_rect ex (fun _ : list ex => option (list Z))
    (Some [])
    (fun e _ go => match val' e r, go with Some v, Some vs => Some (v :: vs) | _, _ => None end) es.
Definition does' (call : string -> list Z -> option (list Z)) (c : cmd) (r : env) : option out :=
  cmd_rect (fun _ : cmd => env -> option out)
    (* Fall *) (fun r => Some (Go r))
    (* Ret *)  (fun es r => match vals' es r with Some vs => Some (Val vs) | None => None end)
    (* Dec *)  (fun x e _ go r => match val' e r with Some v => go ((x, v) :: r) | None => None end)
    (* Asg *)  (fun x e _ go r => match val' e r with Some v => go ((x, v) :: r) | None => None end)
    (* Cal *)  (fun xs f es _ go r => match vals' es r with
                     | Some vs => match call f vs with
                                  | Some ws => match give xs ws r with Some r' => go r' | None => None end
                                  | None => None end
                     | None => None end)
    (* Cnd *)  (fun c _ dt _ de _ go r => match val' c r with
                   | Some v => onward (if v =? 0 then de r else dt r) go
                   | None => None end)
    (* Rep *)  (fun n _ db _ go r => onward (times n db r) go) c r.

Definition good (e : ex) : bool :=
  ex_rect (fun _ : ex => bool) (fun _ => true) (fun n => (0 <=? n) && (n <? W)) (fun _ _ ga _ gb => ga && gb) e.
Definition goods (c : cmd) : bool :=
  cmd_rect (fun _ : cmd => bool)
    (* Fall *) true
    (* Ret *)  (fun es => forallb good es)
    (* Dec *)  (fun _ e _ go => good e && go)
    (* Asg *)  (fun _ e _ go => good e && go)
    (* Cal *)  (fun _ _ es _ go => forallb good es && go)
    (* Cnd *)  (fun c _ gt _ ge _ go => good c && gt && ge && go)
    (* Rep *)  (fun _ _ gb _ go => gb && go) c.

(* one step of each: what the recursor gives for a B, a longer list and each command *)
Lemma val_B (o : op) (a b : ex) (r : env) :
  val (B o a b) r = match val a r, val b r with Some x, Some y => doop o x y | _, _ => None end.
Proof. reflexivity. Qed.
Lemma val'_B (o : op) (a b : ex) (r : env) :
  val' (B o a b) r = match val' a r, val' b r with Some x, Some y => doop' o x y | _, _ => None end.
Proof. reflexivity. Qed.
Lemma vals_cons (e : ex) (t : list ex) (r : env) :
  vals (e :: t) r = match val e r, vals t r with Some v, Some vs => Some (v :: vs) | _, _ => None end.
Proof. reflexivity. Qed.
Lemma vals'_cons (e : ex) (t : list ex) (r : env) :
  vals' (e :: t) r = match val' e r, vals' t r with Some v, Some vs => Some (v :: vs) | _, _ => None end.
Proof. reflexivity. Qed.
Lemma times_S (n : nat) (f : env -> option out) (r : env) : times (S n) f r = onward (f r) (times n f).
Proof. reflexivity. Qed.
Lemma does_on (call : string -> list Z -> option (list Z)) (c : cmd) (r : env) : does call c r =
  match c with
  | Fall => Some (Go r)
  | Ret es => match vals es r with Some vs => Some (Val vs) | None => None end
  | Dec x e k => match val e r with Some v => does call k ((x, v) :: r) | None => None end
  | Asg x e k => match val e r with Some v => does call k ((x, v) :: r) | None => None end
  | Cal xs f es k => match vals es r with
                     | Some vs => match call f vs with
                                  | Some ws => match give xs ws r with Some r' => does call k r' | None => None end
                                  | None => None end
                     | None => None end
  | Cnd c t e k => match val c r with
                   | Some v => onward (if v =? 0 then does call e r else does call t r) (does call k)
                   | None => None end
  | Rep n b k => onward (times n (does call b) r) (does call k)
  end.
Proof. destruct c; reflexivity. Qed.
Lemma does'_on (call : string -> list Z -> option (list Z)) (c : cmd) (r : env) : does' call c r =
  match c with
  | Fall => Some (Go r)
  | Ret es => match vals' es r with Some vs => Some (Val vs) | None => None end
  | Dec x e k => match val' e r with Some v => does' call k ((x, v) :: r) | None => None end
  | Asg x e k => match val' e r with Some v => does' call k ((x, v) :: r) | None => None end
  | Cal xs f es k => match vals' es r with
                     | Some vs => match call f vs with
                                  | Some ws => match give xs ws r with Some r' => does' call k r' | None => None end
                                  | None => None end
                     | None => None end
  | Cnd c t e k => match val' c r with
                   | Some v => onward (if v =? 0 then does' call e r else does' call t r) (does' call k)
                   | None => None end
  | Rep n b k => onward (times n (does' call b) r) (does' call k)
  end.
Proof. destruct c; reflexivity. Qed.
Lemma goods_on (c : cmd) : goods c =
  match c with
  | Fall => true
  | Ret es => forallb good es
  | Dec _ e k | Asg _ e k => good e && goods k
  | Cal _ _ es k => forallb good es && goods k
  | Cnd c t e k => good c && goods t && goods e && goods k
  | Rep _ b k => goods b && goods k
  end.
Proof. destruct c; reflexivity. Qed.
Lemma call_cons (F : fn) (rest : list fn) (f : string) (vs : list Z) : call (F :: rest) f vs =
  if String.eqb f (f_name F)
  then match give (f_args F) vs [] with
       | Some r => match does (call rest) (f_body F) r with Some (Val ws) => Some ws | _ => None end
       | None => None end
  else call rest f vs.
Proof. reflexivity. Qed.

Lemma val_eq (e : ex) (r : env) : good e = true -> val e r = val' e r.
Proof.
  induction e as [x | n | o a IHa b IHb]; intro H.
  - reflexivity.
  - change (good (N n)) with ((0 <=? n) && (n <? W)) in H.
    change (val (N n) r) with (if (0 <=? n) && (n <? W) then Some n else None). rewrite H. reflexivity.
  - change (good (B o a b)) with (good a && good b) in H. rewrite val_B, val'_B. apply andb_true_iff in H. destruct H as [Ha Hb]. rewrite (IHa Ha), (IHb Hb).
    destruct (val' a r); [| reflexivity]. destruct (val' b r); [| reflexivity]. destruct o; reflexivity.
Qed.
Lemma vals_eq (es : list ex) (r : env) : forallb good es = true -> vals es r = vals' es r.
Proof.
  induction es as [| e es IH]; cbn [forallb]; intro H; [reflexivity |]. rewrite vals_cons, vals'_cons.
  apply andb_true_iff in H. destruct H as [H1 H2]. rewrite (val_eq e r H1), (IH H2). reflexivity.
Qed.
Lemma onward_ext (o : option out) (f g : env -> option out) : (forall r, f r = g r) -> onward o f = onward o g.
Proof. intro H. destruct o as [[r | vs] |]; cbn [onward]; [apply H | reflexivity | reflexivity]. Qed.
Lemma times_ext (n : nat) (f g : env -> option out) : (forall r, f r = g r) -> forall r, times n f r = times n g r.
Proof.
  intro H. induction n as [| n IH]; intro r; [reflexivity |]. rewrite !times_S, (H r). apply onward_ext. exact IH.
Qed.
Lemma does_eq (call : string -> list Z -> option (list Z)) (c : cmd) :
  goods c = true -> forall r, does call c r = does' call c r.
Proof.
  induction c as [| es | x e k IH | x e k IH | xs f es k IH | c t IHt e IHe k IHk | n b IHb k IHk];
    intros H r; rewrite goods_on in H; rewrite does_on, does'_on; cbv beta iota in H |- *; rewrite ?andb_true_iff in H.
  - reflexivity.
  - rewrite (vals_eq es r H). reflexivity.
  - rewrite (val_eq e r (proj1 H)). destruct (val' e r); [apply IH, H | reflexivity].
  - rewrite (val_eq e r (proj1 H)). destruct (val' e r); [apply IH, H | reflexivity].
  - rewrite (vals_eq es r (proj1 H)). destruct (vals' es r) as [vs |]; [| reflexivity].
    destruct (call f vs) as [ws |]; [| reflexivity].
    destruct (give xs ws r); [apply IH, H | reflexivity].
  - destruct H as [[[H1 H2] H3] H4]. rewrite (val_eq c r H1). destruct (val' c r) as [v |]; [| reflexivity].
    rewrite (IHt H2), (IHe H3). apply onward_ext. exact (IHk H4).
  - rewrite (times_ext n _ _ (IHb (proj1 H))). apply onward_ext. exact (IHk (proj2 H)).
Qed.

(* a call: past the functions of another name, and into the one of this name *)
Lemma skip (F : fn) (rest : list fn) (f : string) (vs : list Z) :
  String.eqb f (f_name F) = false -> call (F :: rest) f vs = call rest f vs.
Proof. intro H. rewrite call_cons, H. reflexivity. Qed.

(* a command with what is to be done after it, as a list of commands: the run then goes on at one place only *)
Lemma onward_assoc (o : option out) (f g : env -> option out) :
  onward (onward o f) g = onward o (fun r => onward (f r) g).
Proof. destruct o as [[r | vs] |]; reflexivity. Qed.
Definition after (cl : string -> list Z -> option (list Z)) (ks : list cmd) (r : env) : option out :=
  @list_rect cmd (fun _ : list cmd => env -> option out)
    (fun r => Some (Go r))
    (fun k _ go r => onward (does' cl k r) go) ks r.
Definition go (cl : string -> list Z -> option (list Z)) (c : cmd) (ks : list cmd) (r : env) : option out :=
  onward (does' cl c r) (after cl ks).
Lemma go_all (cl : string -> list Z -> option (list Z)) (c : cmd) (r : env) : go cl c [] r = does' cl c r.
Proof. unfold go. destruct (does' cl c r) as [[r' | vs] |]; reflexivity. Qed.
Lemma go_done (cl : string -> list Z -> option (list Z)) (r : env) : go cl Fall [] r = Some (Go r). Proof. reflexivity. Qed.
Lemma go_next (cl : string -> list Z -> option (list Z)) (k : cmd) (ks : list cmd) (r : env) :
  go cl Fall (k :: ks) r = go cl k ks r. Proof. reflexivity. Qed.
Lemma go_ret (cl : string -> list Z -> option (list Z)) (es : list ex) (ks : list cmd) (r : env) :
  go cl (Ret es) ks r = match vals' es r with Some vs => Some (Val vs) | None => None end.
Proof. unfold go. rewrite does'_on. destruct (vals' es r); reflexivity. Qed.
Lemma go_dec (cl : string -> list Z -> option (list Z)) (x : string) (e : ex) (k : cmd) (ks : list cmd) (r : env) :
  go cl (Dec x e k) ks r = match val' e r with Some v => go cl k ks ((x, v) :: r) | None => None end.
Proof. unfold go. rewrite does'_on. destruct (val' e r); reflexivity. Qed.
Lemma go_asg (cl : string -> list Z -> option (list Z)) (x : string) (e : ex) (k : cmd) (ks : list cmd) (r : env) :
  go cl (Asg x e k) ks r = match val' e r with Some v => go cl k ks ((x, v) :: r) | None => None end.
Proof. unfold go. rewrite does'_on. destruct (val' e r); reflexivity. Qed.
Lemma go_cal (cl : string -> list Z -> option (list Z)) (xs : list string) (f : string) (es : list ex) (k : cmd)
  (ks : list cmd) (r : env) :
  go cl (Cal xs f es k) ks r = match vals' es r with
    | Some vs => match cl f vs with
                 | Some ws => match give xs ws r with Some r' => go cl k ks r' | None => None end | None => None end
    | None => None end.
Proof.
  unfold go. rewrite does'_on. destruct (vals' es r) as [vs |]; [| reflexivity].
  destruct (cl f vs) as [ws |]; [| reflexivity].
  destruct (give xs ws r); reflexivity.
Qed.
Lemma go_cnd (cl : string -> list Z -> option (list Z)) (c : ex) (t e k : cmd) (ks : list cmd) (r : env) :
  go cl (Cnd c t e k) ks r = match val' c r with
    | Some v => if v =? 0 then go cl e (k :: ks) r else go cl t (k :: ks) r | None => None end.
Proof.
  unfold go. rewrite does'_on. destruct (val' c r) as [v |]; [| reflexivity]. rewrite onward_assoc.
  destruct (v =? 0); reflexivity.
Qed.
Lemma go_rep (cl : string -> list Z -> option (list Z)) (n : nat) (b k : cmd) (ks : list cmd) (r : env) :
  go cl (Rep n b k) ks r = onward (times n (go cl b []) r) (go cl k ks).
Proof.
  unfold go at 1. rewrite does'_on, onward_assoc.
  rewrite (times_ext n (go cl b []) (does' cl b) (go_all cl b)). reflexivity.
Qed.

(* ---- what a run of the model gives, when all that it writes down is in range ---- *)

Definition hold {A : Type} (m : M A) (P : A -> Prop) : Prop := Forall in_range (snd m) -> P (fst m).

Lemma snd_bind {A B} (m : M A) (f : A -> M B) : snd (bind m f) = (snd m ++ snd (f (fst m)))%list.
Proof. unfold bind. destruct m as [x l]. cbn [fst snd]. destruct (f x) as [y k]. reflexivity. Qed.
Lemma fst_bind' {A B} (m : M A) (f : A -> M B) : fst (bind m f) = fst (f (fst m)).
Proof. unfold bind. destruct m as [x l]. cbn [fst snd]. destruct (f x) as [y k]. reflexivity. Qed.
Lemma hold_use {A B} (m : M A) (Q : A -> Prop) (f : A -> M B) (P : B -> Prop) :
  hold m Q -> (forall x, Q x -> hold (f x) P) -> hold (bind m f) P.
Proof.
  unfold hold. intros H K F. rewrite snd_bind in F. apply Forall_app in F. destruct F as [F1 F2]. rewrite fst_bind'.
  exact (K _ (H F1) F2).
Qed.
Lemma hold_ex {B} (l v : Z) (f : Z -> M B) (P : B -> Prop) :
  (0 <= v < 4294967296 -> hold (f v) P) -> hold (bind (SFW_Model.ex l v) f) P.
Proof.
  intro H. apply (hold_use _ (fun x => x = v /\ 0 <= v < 4294967296)); [| intros x [-> R]; exact (H R)].
  intro F. inversion F. split; [reflexivity | assumption].
Qed.
Lemma low32 (n : Z) : 0 <= n <= 31 -> (n <? 32) = true.
Proof. intro H. apply Z.ltb_lt. lia. Qed.
Lemma hold_shl {B} (l v n : Z) (f : Z -> M B) (P : B -> Prop) :
  (0 <= n <= 31 -> (n <? 32) = true -> 0 <= Z.shiftl v n mod 4294967296 < 4294967296 ->
   hold (f (Z.shiftl v n mod 4294967296)) P) -> hold (bind (shl 32 l v n) f) P.
Proof.
  intro H. apply (hold_use _ (fun x => x = Z.shiftl v n mod 4294967296 /\ 0 <= n <= 31)).
  - intro F. inversion F. split; [reflexivity | assumption].
  - intros x [-> R]. apply H; [exact R | exact (low32 n R) | apply Z.mod_pos_bound; reflexivity].
Qed.
Lemma shr_word (v n : Z) : 0 <= v < 4294967296 -> 0 <= n -> 0 <= Z.shiftr v n < 4294967296.
Proof.
  intros H K. rewrite Z.shiftr_div_pow2 by exact K. pose proof (Z.pow_pos_nonneg 2 n ltac:(lia) K) as P.
  split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; [exact P | nia]].
Qed.
Lemma hold_shr {B} (l v n : Z) (f : Z -> M B) (P : B -> Prop) :
  (0 <= n <= 31 -> (n <? 32) = true -> hold (f (Z.shiftr v n)) P) -> hold (bind (shr l v n) f) P.
Proof.
  intro H. apply (hold_use _ (fun x => x = Z.shiftr v n /\ 0 <= n <= 31)).
  - intro F. inversion F. split; [reflexivity | assumption].
  - intros x [-> R]. apply H; [exact R | exact (low32 n R)].
Qed.
Lemma hold_ret {A B} (x : A) (f : A -> M B) (P : B -> Prop) : hold (f x) P -> hold (bind (ret x) f) P.
Proof. intro H. apply (hold_use _ (fun y => y = x)); [intros _; reflexivity | intros y ->; exact H]. Qed.
Lemma hold_two {A B C} (m : M A) (g : A -> M B) (f : B -> M C) (P : C -> Prop) :
  hold (bind m (fun x => bind (g x) f)) P -> hold (bind (bind m g) f) P.
Proof.
  unfold hold. intros H F. rewrite !snd_bind, fst_bind', <- app_assoc in F. rewrite !fst_bind'.
  rewrite snd_bind, fst_bind', snd_bind, fst_bind' in H. exact (H F).
Qed.
Lemma hold_end {A} (x : A) (P : A -> Prop) : P x -> hold (ret x) P.
Proof. intros H _. exact H. Qed.
Lemma hold_last (l v : Z) (P : Z -> Prop) : (0 <= v < 4294967296 -> P v) -> hold (SFW_Model.ex l v) P.
Proof. intros H F. inversion F. exact (H ltac:(assumption)). Qed.
Lemma hold_weak {A} (m : M A) (Q P : A -> Prop) : hold m Q -> (forall x, Q x -> P x) -> hold m P.
Proof. intros H K F. exact (K _ (H F)). Qed.

(* ---- small facts about words ---- *)

Definition wd (x : Z) : Prop := 0 <= x < 4294967296.
Lemma lor_word (a b : Z) : wd a -> wd b -> wd (Z.lor a b).
Proof.
  unfold wd. intros Ha Hb. assert (N : 0 <= Z.lor a b) by (apply Z.lor_nonneg; lia). split; [exact N |].
  destruct (Z.eq_dec (Z.lor a b) 0) as [E | E]; [rewrite E; reflexivity |].
  change 4294967296 with (2 ^ 32). apply Z.log2_lt_pow2; [lia |]. rewrite Z.log2_lor by lia.
  assert (Q : forall x, wd x -> Z.log2 x < 32).
  { intros x [X1 X2]. destruct (Z.eq_dec x 0) as [-> | X]; [reflexivity |]. apply Z.log2_lt_pow2; [lia | exact X2]. }
  apply Z.max_lub_lt; apply Q; assumption.
Qed.
Lemma land_word (a b : Z) : wd a -> 0 <= b -> wd (Z.land a b).
Proof.
  unfold wd. intros Ha Hb. split; [apply Z.land_nonneg; lia |].
  assert (Z.land a b <= a); [| lia]. apply Z.ldiff_le; [lia |].
  apply Z.bits_inj'. intros n Hn. rewrite Z.ldiff_spec, Z.land_spec, Z.bits_0.
  destruct (Z.testbit a n), (Z.testbit b n); reflexivity.
Qed.
Lemma lxor_word (a b : Z) : wd a -> wd b -> wd (Z.lxor a b).
Proof.
  unfold wd. intros Ha Hb. assert (N : 0 <= Z.lxor a b) by (apply Z.lxor_nonneg; lia). split; [exact N |].
  destruct (Z.eq_dec (Z.lxor a b) 0) as [E | E]; [rewrite E; reflexivity |].
  change 4294967296 with (2 ^ 32). apply Z.log2_lt_pow2; [lia |].
  eapply Z.le_lt_trans; [apply Z.log2_lxor; lia |].
  assert (Q : forall x, wd x -> Z.log2 x < 32).
  { intros x [X1 X2]. destruct (Z.eq_dec x 0) as [-> | X]; [reflexivity |]. apply Z.log2_lt_pow2; [lia | exact X2]. }
  apply Z.max_lub_lt; apply Q; assumption.
Qed.
Lemma b01_word (b : bool) : wd (b01 b). Proof. destruct b; split; reflexivity || discriminate. Qed.
Lemma mod_word (x : Z) : wd (x mod 4294967296). Proof. apply Z.mod_pos_bound. reflexivity. Qed.
Lemma b01_or (a b : bool) : Z.lor (b01 a) (b01 b) = b01 (a || b). Proof. destruct a, b; reflexivity. Qed.
Lemma b01_and (a b : bool) : Z.land (b01 a) (b01 b) = b01 (a && b). Proof. destruct a, b; reflexivity. Qed.
Lemma b01_zero (b : bool) : (b01 b =? 0) = negb b. Proof. destruct b; reflexivity. Qed.

Ltac wds := repeat first [ assumption | apply lor_word | apply lxor_word | apply b01_word | apply mod_word
  | (apply shr_word; [| unfold wd in *; lia]) | (apply land_word; [| unfold wd in *; lia]) | (unfold wd; lia) ].


(* what is said of a function: when all that the model writes down is in range, the call gives the model's answer,
   and J *)
Definition makes {A : Type} (P : list fn) (f : string) (vs : list Z) (q : A -> list Z) (J : A -> Prop)
  (m : M A) : Prop :=
  hold m (fun p => call P f vs = Some (q p) /\ J p).
(* the two forms of the goal while both sides run: a body that returns, and a turn of a loop that goes on *)
Definition outs {A : Type} (o : option out) (q : A -> list Z) (J : A -> Prop) (p : A) : Prop :=
  o = Some (Val (q p)) /\ J p.
Definition moves {A : Type} (o : option out) (J : A -> env -> Prop) (p : A) : Prop :=
  exists r, o = Some (Go r) /\ J p r.

Lemma enter {A : Type} (F : fn) (rest : list fn) (vs : list Z) (r : env) (q : A -> list Z) (J : A -> Prop) (m : M A) :
  goods (f_body F) = true -> give (f_args F) vs [] = Some r ->
  hold m (outs (go (call rest) (f_body F) [] r) q J) -> makes (F :: rest) (f_name F) vs q J m.
Proof.
  intros G V H R. destruct (H R) as [E K]. split; [| exact K].
  rewrite call_cons, String.eqb_refl, V, (does_eq (call rest) (f_body F) G r), <- go_all, E. reflexivity.
Qed.
Lemma hold_tail {A} (m : M A) (P : A -> Prop) : hold (bind m ret) P -> hold m P.
Proof. unfold hold. rewrite snd_bind, fst_bind'. cbn [ret fst snd]. rewrite app_nil_r. exact (fun H => H). Qed.
Lemma hold_pure {A} (x : A) (P : A -> Prop) : hold (ret x) P -> P x.
Proof. intro H. exact (H (Forall_nil _)). Qed.

(* pairs, triples *)
Definition q2 (p : Z * Z) : list Z := [fst p; snd p].
Definition J2 (p : Z * Z) : Prop := wd (fst p) /\ wd (snd p).
Definition q3 (p : Z * Z * Z) : list Z := [fst (fst p); snd (fst p); snd p].
Definition J3 (p : Z * Z * Z) : Prop := wd (fst (fst p)) /\ wd (snd (fst p)) /\ wd (snd p).

(* ---- the tactics: the program goes on as far as it can, then the model makes a step ---- *)

Ltac isc t := lazymatch t with Z0 => idtac | Zpos ?p => isp p | Zneg ?p => isp p end
with isp p := lazymatch p with xH => idtac | xO ?q => isp q | xI ?q => isp q end.
Ltac num t := let c := eval vm_compute in t in change t with c.
Ltac closed := match goal with
  | |- context [Z.sub ?a ?b] => isc a; isc b; num (Z.sub a b)
  | |- context [Z.add ?a ?b] => isc a; isc b; num (Z.add a b)
  | |- context [Z.mul ?a ?b] => isc a; isc b; num (Z.mul a b)
  | |- context [Z.div ?a ?b] => isc a; isc b; num (Z.div a b)
  | |- context [Z.pow ?a ?b] => isc a; isc b; num (Z.pow a b)
  | |- context [Z.modulo ?a ?b] => isc a; isc b; num (Z.modulo a b)
  | |- context [Z.ltb ?a ?b] => isc a; isc b; num (Z.ltb a b)
  | |- context [Z.leb ?a ?b] => isc a; isc b; num (Z.leb a b)
  | |- context [Z.eqb ?a ?b] => isc a; isc b; num (Z.eqb a b)
  | |- context [Z.lor ?a ?b] => isc a; isc b; num (Z.lor a b)
  | |- context [Z.land ?a ?b] => isc a; isc b; num (Z.land a b)
  end.
(* a sum that the model wrote down as in range loses its "mod"; extra: a hook for sums it did not write down *)
Ltac small := match goal with H : 0 <= ?e < 4294967296 |- _ => rewrite (Z.mod_small e 4294967296 H) end.
Ltac extra := fail.
Ltac settle1 := first
  [ closed
  | match goal with E : _ = true |- _ => rewrite E | E : _ = false |- _ => rewrite E end
  | rewrite b01_or | rewrite b01_and | rewrite b01_zero
  | progress cbn [negb andb orb b01]
  | small | extra ].
Ltac settle := repeat settle1; cbv beta iota.
(* a look past the names in sight, one comparison of two written names at a time; past the last of them it is a look
   again *)
Ltac past x r := lazymatch r with
  | (?y, ?v) :: ?t => let b := eval vm_compute in (String.eqb x y) in
      lazymatch b with true => constr:(Some v) | false => past x t end
  | _ => constr:(look x r) end.
Ltac looks := repeat match goal with |- context [look ?x (?p :: ?t)] =>
  let w := past x (p :: t) in change (look x (p :: t)) with w end; cbv beta iota.
Ltac names := cbn [val' vals' ex_rect list_rect doop']; looks.
Ltac seen := repeat (match goal with |- context [look ?x ?r] =>
  match goal with E : look x r = _ |- _ => rewrite E end end; names).
Ltac reach := repeat match goal with |- context [call (?F :: ?R) ?f ?vs] => rewrite (skip F R f vs eq_refl) end.
Ltac target := lazymatch goal with |- hold _ (outs ?o _ _) => o | |- hold _ (moves ?o _) => o end.
Ltac cstep := let o := target in lazymatch o with
  | go _ Fall (_ :: _) _ => rewrite go_next
  | go _ Fall [] _ => rewrite go_done
  | go _ (Ret _) _ _ => rewrite go_ret; names; seen; settle
  | go _ (Dec _ _ _) _ _ => rewrite go_dec; names; seen; settle
  | go _ (Asg _ _ _) _ _ => rewrite go_asg; names; seen; settle
  | go _ (Cnd _ _ _ _) _ _ => rewrite go_cnd; names; seen; settle
  | go _ (Cal _ _ _ _) _ _ => rewrite go_cal; names; seen; settle; reach
  | match call _ _ _ with _ => _ end =>
      first [ match goal with E : call _ _ _ = _ |- _ => rewrite E end; cbv beta iota; cbn [give list_rect]; cbv beta iota
            | progress reach | progress settle ]
  | Some _ => fail
  | onward _ _ => fail
  | _ => progress settle
  end.
Ltac known := fail.
Ltac mstep := cbv beta iota zeta; first [ known | lazymatch goal with
  | |- hold (bind (bind _ _) _) _ => apply hold_two
  | |- hold (bind (SFW_Model.ex _ ?v) _) _ => apply hold_ex; first [isc v; intros _ | intro]
  | |- hold (bind (shl 32 _ _ _) _) _ => apply hold_shl; intros ? ? ?
  | |- hold (bind (shr _ _ _) _) _ => apply hold_shr; intros ? ?
  | |- hold (bind (ret _) _) _ => apply hold_ret
  | |- hold (bind (if ?b then _ else _) _) _ => destruct b eqn:?
  | |- hold (if ?b then _ else _) _ => destruct b eqn:?
  | |- hold (SFW_Model.ex _ _) _ => apply hold_last; intro
  end ].
Ltac lock := repeat first [ cstep | mstep ].
Ltac parts := repeat match goal with |- _ /\ _ => split end.
Ltac fin := try apply hold_end; settle; split; [reflexivity | cbv beta delta [J2 J3]; parts; cbn [fst snd]; wds].
Ltac use L := eapply hold_use; [apply L; wds |].
Ltac open2 := let h := fresh "h" in let l := fresh "l" in let E := fresh "E" in let H1 := fresh "H" in
  let H2 := fresh "H" in intros [h l] (E & H1 & H2); unfold q2 in E; cbn [fst snd] in E, H1, H2.
Ltac open3 := let h := fresh "h" in let l := fresh "l" in let n := fresh "n" in let E := fresh "E" in
  let H1 := fresh "H" in let H2 := fresh "H" in let H3 := fresh "H" in
  intros [[h l] n] (E & H1 & H2 & H3); unfold q3 in E; cbn [fst snd] in E, H1, H2, H3.
Ltac into F := eapply (enter F); [vm_compute; reflexivity | reflexivity |]; cbn [f_body F].
