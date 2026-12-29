(* PC_Read.v: what the meanings of the four printed texts share. Definitions only.
   Written by the assistant (Claude Opus 5.6) on 2026-12-28.

   Every printed text is a straight line of named values. An environment is a list of names with their values, oldest
   first; a name is looked up by its number. A name that is not there has no value, and a name is bound once: a text
   that reads an unknown name, or binds one twice, has no meaning here (None).
   No recursion of its own: the standard library's list_rect, fold_left and fold_right. *)
From Coq Require Import ZArith List.
Import ListNotations.
Open Scope Z_scope.

(** 1. Environments. *)
Definition env : Type := list (nat * Z).
Definition look (e : env) (x : nat) : option Z :=
  match find (fun p => Nat.eqb (fst p) x) e with Some p => Some (snd p) | None => None end.
Definition bindn (e : env) (x : nat) (v : Z) : option env :=
  match look e x with None => Some (app e [(x, v)]) | Some _ => None end.
Definition upd (e : env) (x : nat) (v : Z) : option env :=
  match look e x with
  | Some _ => Some (map (fun p => if Nat.eqb (fst p) x then (fst p, v) else p) e)
  | None => None
  end.

(* values numbered from 0 on *)
Definition nmf (i : nat) (vs : list Z) : env := combine (seq i (length vs)) vs.
Definition nm (vs : list Z) : env := nmf 0 vs.

(** 2. A straight line of bindings. *)
Definition lets {E : Type} (val : env -> E -> option Z) (ds : list (nat * E)) (e : env) : option env :=
  fold_left (fun (s : option env) (d : nat * E) =>
               match s with
               | Some e => match val e (snd d) with Some v => bindn e (fst d) v | None => None end
               | None => None
               end) ds (Some e).

Definition number {A E : Type} (f : A -> E) (i : nat) (l : list A) : list (nat * E) :=
  list_rect (fun _ : list A => nat -> list (nat * E)) (fun _ : nat => [])
    (fun (x : A) (_ : list A) (rest : nat -> list (nat * E)) (j : nat) => (j, f x) :: rest (S j)) l i.

(** 3. Outputs. *)
Definition all_some (l : list (option Z)) : option (list Z) :=
  fold_right (fun (x : option Z) (acc : option (list Z)) =>
                match x, acc with Some v, Some r => Some (v :: r) | _, _ => None end) (Some []) l.
