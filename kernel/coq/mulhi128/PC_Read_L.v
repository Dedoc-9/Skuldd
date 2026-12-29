(* PC_Read_L.v: a small meaning for the law that print_free of PC_Print_Law2.v writes in the language Orlog, and for
   nothing else. Definitions only: trees, what a tree means, the tree of a program, a tree's text.
   Written by the assistant (Claude Opus 5.6) on 2026-12-28.

   "SPEC" is that language's own SPEC.md. An Int is within its checked 64 bits and does not wrap. What is trusted by
   reading: that the language gives the sentences below these meanings. Its limits that are not here: the budget of
   statements, the length of a text and of the output, time and memory. The title and the notes mean nothing to a run.
   A refusal, or a sentence outside this subset, has no value here (None). *)
From Coq Require Import ZArith List Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Print_Law2 PC_Read.
Import ListNotations.
Open Scope Z_scope.

(** 1. Trees. Two families of names, v<i> and o<j>. *)
Inductive lbin : Set := LPlus | LMinus | LTimes | LMod.
Inductive lexp : Set :=
| LV (i : nat) | LO (j : nat) | LN (z : Z)
| LPar (a : lexp)
| LBin (o : lbin) (a b : lexp)
| LQuot (a b : lexp).            (* the quotient of a by b *)
Inductive lrel : Set := RGe | RLe | RLt | REq.
Inductive lcond : Set := C1 (r : lrel) (a b : lexp) | CAnd2 (c d : lcond).
Inductive lst : Set :=
| SLetV (i : nat) (e : lexp) | SLetO (j : nat) (e : lexp)
| SSetV (i : nat) (e : lexp) | SSetO (j : nat) (e : lexp)
| SMust (c : lcond) | SClaim (c : lcond)
| SIfSet (c : lcond) (i : nat) (e : lexp)    (* If c, set v<i> to e. *)
| SPerform | SSay (j : nat).
(* the clauses before the procedure, its own clauses, the clauses after it *)
Record llaw : Set := mk_llaw { l_top : list lst; l_proc : list lst; l_after : list lst }.

(** 2. Meaning. *)
Record store : Type := mk_store { sv : env; so : env; said : list Z }.

(* an Int is a signed number of 64 bits, and what does not fit is refused (SPEC sections 5 and 8) *)
Definition chk (z : Z) : option Z := if (- 2 ^ 63 <=? z) && (z <? 2 ^ 63) then Some z else None.

Definition l_bin (o : lbin) (x y : Z) : option Z :=
  match o with
  | LPlus => chk (x + y) | LMinus => chk (x - y) | LTimes => chk (x * y)
  | LMod => if 0 <? y then chk (x mod y) else None      (* SPEC section 8: a = b q + r with 0 <= r < |b|; here b > 0 *)
  end.

Definition l_val (s : store) (x : lexp) : option Z :=
  lexp_rect (fun _ : lexp => option Z)
    (fun i : nat => look (sv s) i) (fun j : nat => look (so s) j)
    (fun z : Z => if (0 <=? z) && (z <? 2 ^ 63) then Some z else None)        (* SPEC section 5, Literals *)
    (fun (_ : lexp) (r : option Z) => r)
    (fun (o : lbin) (_ : lexp) (r : option Z) (_ : lexp) (t : option Z) =>
       match r, t with Some a, Some b => l_bin o a b | _, _ => None end)
    (fun (_ : lexp) (r : option Z) (_ : lexp) (t : option Z) =>
       match r, t with Some a, Some b => if 0 <? b then chk (a / b) else None | _, _ => None end)
    x.

Definition l_rel (r : lrel) (x y : Z) : bool :=
  match r with RGe => y <=? x | RLe => x <=? y | RLt => x <? y | REq => x =? y end.
Definition l_cond (s : store) (c : lcond) : option bool :=
  lcond_rect (fun _ : lcond => option bool)
    (fun (r : lrel) (a b : lexp) => match l_val s a, l_val s b with Some x, Some y => Some (l_rel r x y) | _, _ => None end)
    (fun (_ : lcond) (p : option bool) (_ : lcond) (q : option bool) =>       (* SPEC section 11, reading 35: `and` stops early *)
       match p with Some true => q | Some false => Some false | None => None end) c.

Definition holds (s : store) (c : lcond) : option store := match l_cond s c with Some true => Some s | _ => None end.
Definition on_v (s : store) (e : option env) : option store := match e with Some e => Some (mk_store e (so s) (said s)) | None => None end.
Definition on_o (s : store) (e : option env) : option store := match e with Some e => Some (mk_store (sv s) e (said s)) | None => None end.

(* one statement (SPEC section 7, the table of statements); call is what Perform does *)
Definition l_step (call : store -> option store) (s : store) (x : lst) : option store :=
  match x with
  | SLetV i e => match l_val s e with Some v => on_v s (bindn (sv s) i v) | None => None end
  | SLetO j e => match l_val s e with Some v => on_o s (bindn (so s) j v) | None => None end
  | SSetV i e => match l_val s e with Some v => on_v s (upd (sv s) i v) | None => None end
  | SSetO j e => match l_val s e with Some v => on_o s (upd (so s) j v) | None => None end
  | SMust c => holds s c                                   (* else MUST-FAILED *)
  | SClaim c => holds s c                                  (* else CLAIM-REFUTED *)
  | SIfSet c i e =>
      match l_cond s c with
      | Some true => match l_val s e with Some v => on_v s (upd (sv s) i v) | None => None end
      | Some false => Some s
      | None => None
      end
  | SPerform => call s
  | SSay j => match look (so s) j with Some v => Some (mk_store (sv s) (so s) (app (said s) [v])) | None => None end
  end.

Definition steps (call : store -> option store) (l : list lst) (s : store) : option store :=
  fold_left (fun (a : option store) (x : lst) => match a with Some s => l_step call s x | None => None end) l (Some s).

(* a procedure performs nothing itself here; the names it declares end with it (SPEC section 5, scopes) *)
Definition l_call (f : llaw) (s : store) : option store :=
  match steps (fun _ => None) (l_proc f) s with
  | Some t => Some (mk_store (firstn (length (sv s)) (sv t)) (firstn (length (so s)) (so t)) (said t))
  | None => None
  end.

(* the whole law from the empty store: what it says, if it completes *)
Definition l_run (f : llaw) : option (list Z) :=
  match steps (l_call f) (app (l_top f) (l_after f)) (mk_store [] [] []) with Some s => Some (said s) | None => None end.

(** 3. The law of a gap-free program. *)
Definition w32 : lexp := LN 4294967296.
Definition below (a : nat) : lcond := C1 RLt (LV a) (LN 65536).
Definition op_sts (i : nat) (o : op) : list lst :=
  match o with
  | Const c => [SLetV i (LN c)]
  | Add a b => [SLetV i (LBin LMod (LPar (LBin LPlus (LV a) (LV b))) w32)]
  | Sub a b => [SLetV i (LBin LMod (LPar (LBin LMinus (LV a) (LV b))) w32)]
  | MulW16 a b => [SMust (CAnd2 (below a) (below b)); SLetV i (LBin LTimes (LV a) (LV b))]
  | Shl a k => [SLetV i (LBin LMod (LPar (LBin LTimes (LV a) (LN (2 ^ amt_val k)))) w32)]
  | Shr a k => [SLetV i (LQuot (LV a) (LN (2 ^ amt_val k)))]
  | Not a => [SLetV i (LBin LMinus (LN 4294967295) (LV a))]
  | LtuMask a b => [SLetV i (LN 0); SIfSet (C1 RLt (LV a) (LV b)) i (LN 4294967295)]
  | Trunc16 a => [SLetV i (LBin LMod (LV a) (LN 65536))]
  | Zext16 a => [SMust (below a); SLetV i (LV a)]
  | Mul _ _ | And _ _ | Or _ _ | Xor _ _ | Sel _ _ _ => []
  end.
Definition in_range (x : lexp) : lcond := CAnd2 (C1 RGe x (LN 0)) (C1 RLe x (LN 4294967295)).

Definition l_tree_proc (p : program) : list lst :=
  app (map (fun i => SMust (in_range (LV i))) (seq 0 (n_in p)))
    (app (concat (imap op_sts (n_in p) (body p)))
       (app (imap (fun j k => SSetO j (LV k)) 0 (outs p)) (map (fun j => SClaim (in_range (LO j))) (seq 0 (length (outs p)))))).
Definition l_tree_row (p : program) (x : list Z) : list lst :=
  app (map (fun i => SSetV i (LN (nth i x 0))) (seq 0 (n_in p)))
    (SPerform :: app (map SSay (seq 0 (length (outs p)))) (imap (fun j y => SClaim (C1 REq (LO j) (LN y))) 0 (eval p x))).
Definition l_tree (cans : list (list Z)) (p : program) : llaw :=
  mk_llaw (app (map (fun i => SLetV i (LN 0)) (seq 0 (n_in p))) (map (fun j => SLetO j (LN 0)) (seq 0 (length (outs p)))))
    (l_tree_proc p) (concat (map (l_tree_row p) cans)).

(** 4. The tree's text is the printer's. *)
Definition l_etxt (x : lexp) : list Byte.byte :=
  lexp_rect (fun _ : lexp => list Byte.byte) (fun i : nat => var i) (fun j : nat => ovar j) (fun z : Z => dec_Z z)
    (fun (_ : lexp) (t : list Byte.byte) => to_lb "("%bytes ++ t ++ to_lb ")"%bytes)
    (fun (o : lbin) (_ : lexp) (s : list Byte.byte) (_ : lexp) (t : list Byte.byte) =>
       s ++ match o with LPlus => to_lb " plus "%bytes | LMinus => to_lb " minus "%bytes | LTimes => to_lb " times "%bytes | LMod => to_lb " modulo "%bytes end ++ t)
    (fun (_ : lexp) (s : list Byte.byte) (_ : lexp) (t : list Byte.byte) => to_lb "the quotient of "%bytes ++ s ++ to_lb " by "%bytes ++ t) x.
Definition l_ctxt (c : lcond) : list Byte.byte :=
  lcond_rect (fun _ : lcond => list Byte.byte)
    (fun (r : lrel) (a b : lexp) => l_etxt a ++ match r with RGe => to_lb " is at least "%bytes | RLe => to_lb " is at most "%bytes
       | RLt => to_lb " is less than "%bytes | REq => to_lb " equals "%bytes end ++ l_etxt b)
    (fun (_ : lcond) (s : list Byte.byte) (_ : lcond) (t : list Byte.byte) => s ++ to_lb " and "%bytes ++ t) c.
Definition l_stxt (name : list Byte.byte) (x : lst) : list Byte.byte :=
  match x with
  | SLetV i e => to_lb "Let "%bytes ++ var i ++ to_lb " be "%bytes ++ l_etxt e ++ to_lb "."%bytes
  | SLetO j e => to_lb "Let "%bytes ++ ovar j ++ to_lb " be "%bytes ++ l_etxt e ++ to_lb "."%bytes
  | SSetV i e => to_lb "Set "%bytes ++ var i ++ to_lb " to "%bytes ++ l_etxt e ++ to_lb "."%bytes
  | SSetO j e => to_lb "Set "%bytes ++ ovar j ++ to_lb " to "%bytes ++ l_etxt e ++ to_lb "."%bytes
  | SMust c => to_lb "It must hold that "%bytes ++ l_ctxt c ++ to_lb "."%bytes
  | SClaim c => to_lb "We claim that "%bytes ++ l_ctxt c ++ to_lb "."%bytes
  | SIfSet c i e => to_lb "If "%bytes ++ l_ctxt c ++ to_lb ", set "%bytes ++ var i ++ to_lb " to "%bytes ++ l_etxt e ++ to_lb "."%bytes
  | SPerform => to_lb "Perform compute "%bytes ++ name ++ to_lb "."%bytes
  | SSay j => to_lb "Say "%bytes ++ ovar j ++ to_lb "."%bytes
  end.
(* the title and the notes are the printer's own functions: they mean nothing to a run *)
Definition l_text (name hp hc hr : list Byte.byte) (p : program) (f : llaw) : list Byte.byte :=
  law_head name hp hc hr ++ law_notes name p ++
  top_clauses 1%nat (map (l_stxt name) (l_top f) ++ (to_lb "To compute "%bytes ++ name ++ to_lb ", do the following."%bytes) :: nil) ++
  child_clauses (S (length (l_top f))) (map (l_stxt name) (l_proc f)) ++
  top_clauses (S (S (length (l_top f)))) (map (l_stxt name) (l_after f)).
