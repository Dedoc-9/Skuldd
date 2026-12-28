(* PC_Sym.v: a program's exact meaning as formulas, and the kernel theorem that rests on it (the pilot's stage 1,
   ruling MH-1 (a), batch 2). Written by the lead (Claude Opus 5.6), 2026-12-28. Scratch; no independent reader yet.

   PC_Check.v proves that a program implements a specification once its exact meaning (xeval) is the specification's.
   For a long program that last step by conversion is slow, or does not end when the program is wrong. Here the
   program is run once on formulas: srun gives each value the formula of the inputs that its instruction writes. The
   formulas of the outputs are closed terms, so a kernel compares them with its specification's formulas by
   computation, and a wrong program fails at once.
   Only the instructions that stage 1 uses have a formula: const, add (where the bounds show that it cannot wrap),
   mulw16, shr and trunc16. Any other instruction makes srun give None, and nothing is claimed.
   No recursion of its own: the standard library's list_rect and the formulas' own sx_rect. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_W32_Unfold PC_W32_Words PC_Check.
Import ListNotations.
Open Scope Z_scope.

(** 1. Formulas over the inputs, and their value. *)
Inductive sx : Set :=
| V (i : nat)                 (* input i *)
| K (z : Z)                   (* a constant *)
| EAdd (x y : sx)             (* the exact sum *)
| EMul (x y : sx)             (* the exact product *)
| EMod (x : sx) (k : Z)       (* x modulo 2^k *)
| EDiv (x : sx) (k : Z).      (* floor (x / 2^k) *)

Definition den (ins : list Z) (e : sx) : Z :=
  sx_rect (fun _ : sx => Z) (fun i : nat => get ins i) (fun z : Z => z)
    (fun (_ : sx) (x : Z) (_ : sx) (y : Z) => x + y) (fun (_ : sx) (x : Z) (_ : sx) (y : Z) => x * y)
    (fun (_ : sx) (x k : Z) => x mod 2 ^ k) (fun (_ : sx) (x k : Z) => x / 2 ^ k) e.

Lemma den_V : forall ins i, den ins (V i) = get ins i.
Proof. reflexivity. Qed.
Lemma den_K : forall ins z, den ins (K z) = z.
Proof. reflexivity. Qed.
Lemma den_add : forall ins x y, den ins (EAdd x y) = den ins x + den ins y.
Proof. reflexivity. Qed.
Lemma den_mul : forall ins x y, den ins (EMul x y) = den ins x * den ins y.
Proof. reflexivity. Qed.
Lemma den_mod : forall ins x k, den ins (EMod x k) = den ins x mod 2 ^ k.
Proof. reflexivity. Qed.
Lemma den_div : forall ins x k, den ins (EDiv x k) = den ins x / 2 ^ k.
Proof. reflexivity. Qed.

Definition gets (es : list sx) (i : nat) : sx := nth i es (K 0).

Lemma gets_den : forall ins es i, get (map (den ins) es) i = den ins (gets es i).
Proof. intros ins es i. unfold get, gets. exact (map_nth (den ins) es (K 0) i). Qed.

(** 2. One instruction, then a body, on formulas. *)
Definition sop (ubs : list Z) (es : list sx) (o : op) : option sx :=
  match o with
  | Const c => Some (K c)
  | Add a b => if get ubs a + get ubs b <? W then Some (EAdd (gets es a) (gets es b)) else None
  | MulW16 a b => Some (EMul (gets es a) (gets es b))
  | Shr a k => Some (EDiv (gets es a) (amt_val k))
  | Trunc16 a => Some (EMod (gets es a) 16)
  | _ => None
  end.

Lemma sop_ok : forall ins ubs es o e, sop ubs es o = Some e -> xop ubs (map (den ins) es) o = den ins e.
Proof.
  intros ins ubs es o e H.
  destruct o as [c|a b|a b|a b|a b|a k|a k|a b|a b|a b|a|a b|m a b|a|a]; cbn [sop] in H; try discriminate;
    cbn [xop eval_op].
  - injection H as <-. reflexivity.
  - destruct (get ubs a + get ubs b <? W); [|discriminate]. injection H as <-.
    rewrite den_add, !gets_den. reflexivity.
  - injection H as <-. rewrite den_mul, !gets_den. reflexivity.
  - injection H as <-. rewrite den_div, gets_den. reflexivity.
  - injection H as <-. rewrite den_mod, gets_den. reflexivity.
Qed.

Definition srun (ubs : list Z) (es : list sx) (b : list op) : option (list sx) :=
  list_rect (fun _ : list op => list Z -> list sx -> option (list sx)) (fun (_ : list Z) (es : list sx) => Some es)
    (fun (o : op) (_ : list op) (rest : list Z -> list sx -> option (list sx)) (ubs : list Z) (es : list sx) =>
       match bound_op ubs o with
       | Some u => match sop ubs es o with Some e => rest (app ubs [u]) (app es [e]) | None => None end
       | None => None
       end)
    b ubs es.

Lemma srun_nil : forall ubs es, srun ubs es [] = Some es.
Proof. reflexivity. Qed.

Lemma srun_cons : forall ubs es o r,
  srun ubs es (o :: r) =
  match bound_op ubs o with
  | Some u => match sop ubs es o with Some e => srun (app ubs [u]) (app es [e]) r | None => None end
  | None => None
  end.
Proof. reflexivity. Qed.

Lemma srun_ok : forall ins b ubs es es', srun ubs es b = Some es' ->
  xrun ubs (map (den ins) es) b = map (den ins) es'.
Proof.
  intros ins. induction b as [|o r IH]; intros ubs es es' H.
  - rewrite srun_nil in H. injection H as <-. apply xrun_nil.
  - rewrite srun_cons in H. rewrite xrun_cons. destruct (bound_op ubs o) as [u|]; [|discriminate].
    destruct (sop ubs es o) as [e|] eqn:E; [|discriminate].
    rewrite (sop_ok ins ubs es o e E).
    assert (A : app (map (den ins) es) [den ins e] = map (den ins) (app es [e])) by (rewrite map_app; reflexivity).
    rewrite A. exact (IH _ _ _ H).
Qed.

(** 3. The outputs of a program as formulas of its inputs. *)
Definition vars (i n : nat) : list sx := map V (seq i n).

Definition seval (ibs : list Z) (p : program) : option (list sx) :=
  match srun ibs (vars 0 (n_in p)) (body p) with
  | Some es => Some (map (gets es) (outs p))
  | None => None
  end.

Lemma nth_seq_id : forall l : list Z, map (fun i => nth i l 0) (seq 0 (length l)) = l.
Proof.
  induction l as [|x l IH]; [reflexivity|]. cbn [length seq map]. f_equal.
  rewrite <- seq_shift, map_map. exact IH.
Qed.

Lemma vars_den : forall ins, map (den ins) (vars 0 (length ins)) = ins.
Proof. intro ins. unfold vars. rewrite map_map. exact (nth_seq_id ins). Qed.

Lemma seval_ok : forall ibs p ins rs, seval ibs p = Some rs -> length ins = n_in p ->
  xeval ibs p ins = map (den ins) rs.
Proof.
  intros ibs p ins rs H Hl. unfold seval in H.
  destruct (srun ibs (vars 0 (n_in p)) (body p)) as [es|] eqn:E; [|discriminate]. injection H as <-.
  pose proof (srun_ok ins _ _ _ _ E) as R. rewrite <- Hl in R. rewrite vars_den in R.
  unfold xeval. rewrite R, map_map. apply map_ext. intro i. apply gets_den.
Qed.

(** 4. What a kernel uses. *)
Theorem sym_implements : forall p ibs pre spec rs,
  check p ibs = true ->
  (forall ins, inputs_ok p ins -> pre ins -> Forall2 (fun x u => x <= u) ins ibs) ->
  seval ibs p = Some rs ->
  (forall ins, inputs_ok p ins -> pre ins -> map (den ins) rs = spec ins) ->
  implements p pre spec.
Proof.
  intros p ibs pre spec rs Hc Hb Hs Hx. apply (check_implements p ibs pre spec Hc Hb).
  intros ins Hi Hp. rewrite (seval_ok ibs p ins rs Hs (proj1 Hi)). exact (Hx ins Hi Hp).
Qed.
