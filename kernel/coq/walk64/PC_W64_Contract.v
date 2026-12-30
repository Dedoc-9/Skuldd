(* PC_W64_Contract.v: the contract of a word language with 64-bit unsigned words, for straight-line programs. It is the
   contract of mulhi128/PC_W32_Contract.v with every width doubled: words of 64 bits, shifts below 64, the widening
   multiply of values below 2^32 (MulW32), truncation to and extension from 32 bits (Trunc32, Zext32). Two things
   differ. A shift amount is a number with the check that it is below 64; in the other file it is a member of Fin 32.
   And two parts are left out: the sentence that every value of a run is a word, and how a program is written as a text.
   A signed number is not a kind of value here: a statement that needs one says how a word is read as one.
   Definitions only, no proof. Written by the assistant (Claude Opus 5.6) on 2026-12-29. Coq 8.20.1, standard library
   only. *)
From Coq Require Import ZArith NArith List.
Import ListNotations.
Open Scope Z_scope.

Definition contract_version : nat := 1.

(** 1. Words: unsigned, 64 bits. A value is a Z; a word is a value in [0, 2^64). *)
Definition W : Z := 2 ^ 64.
Definition MASK : Z := W - 1.
Definition is_word (x : Z) : Prop := 0 <= x < W.

(** 2. Shift amounts: a number with the check that it is below 64, so a shift by 64 or more cannot be written. *)
Definition amt : Type := {k : nat | Nat.ltb k 64 = true}.
Definition amt_val (k : amt) : Z := Z.of_nat (proj1_sig k).
Definition mk_amt (k : nat) (H : Nat.ltb k 64 = true) : amt := exist _ k H.

(** 3. Instructions. Operands name earlier values by number: inputs are v0 .. v(n-1), and the instruction at
    position j of the body defines v(n + j). No division, remainder, runtime-dependent index, branch or loop. *)
Inductive op : Type :=
| Const (c : Z)                 (* a 64-bit constant; obligation: c is a word *)
| Add (a b : nat)               (* a + b modulo 2^64 *)
| Sub (a b : nat)               (* a - b modulo 2^64 *)
| Mul (a b : nat)               (* a * b modulo 2^64 *)
| MulW32 (a b : nat)            (* the widening multiply: the exact product; obligation: a, b below 2^32 *)
| Shl (a : nat) (k : amt)       (* a * 2^k modulo 2^64 *)
| Shr (a : nat) (k : amt)       (* floor (a / 2^k) *)
| And (a b : nat) | Or (a b : nat) | Xor (a b : nat)
| Not (a : nat)                 (* 2^64 - 1 - a *)
| LtuMask (a b : nat)           (* the unsigned compare: all ones if a < b, else zero *)
| Sel (m a b : nat)             (* select by mask: (a and m) or (b and not m) *)
| Trunc32 (a : nat)             (* truncation: a modulo 2^32 *)
| Zext32 (a : nat).             (* zero-extension of a 32-bit value: the same value; obligation: a below 2^32 *)

(** 4. Programs: a fixed number of inputs, a straight-line body, a fixed tuple of outputs. *)
Record program : Type := mk_program { n_in : nat; body : list op; outs : list nat }.

(** 5. Meaning. *)
Definition get (env : list Z) (i : nat) : Z := nth i env 0.

Definition eval_op (env : list Z) (o : op) : Z :=
  match o with
  | Const c => c
  | Add a b => (get env a + get env b) mod W
  | Sub a b => (get env a - get env b) mod W
  | Mul a b => (get env a * get env b) mod W
  | MulW32 a b => get env a * get env b
  | Shl a k => (get env a * 2 ^ amt_val k) mod W
  | Shr a k => get env a / 2 ^ amt_val k
  | And a b => Z.land (get env a) (get env b)
  | Or a b => Z.lor (get env a) (get env b)
  | Xor a b => Z.lxor (get env a) (get env b)
  | Not a => MASK - get env a
  | LtuMask a b => if get env a <? get env b then MASK else 0
  | Sel m a b => Z.lor (Z.land (get env a) (get env m)) (Z.land (get env b) (MASK - get env m))
  | Trunc32 a => get env a mod 2 ^ 32
  | Zext32 a => get env a
  end.

Definition run (env : list Z) (b : list op) : list Z :=
  list_rect (fun _ : list op => list Z -> list Z) (fun env : list Z => env)
    (fun (o : op) (_ : list op) (rest : list Z -> list Z) (env : list Z) => rest (app env [eval_op env o]))
    b env.

Definition eval (p : program) (ins : list Z) : list Z := map (get (run ins (body p))) (outs p).

(** 6. Well-formedness: every operand names an earlier value; every output names a value. *)
Definition operands (o : op) : list nat :=
  match o with
  | Const _ => []
  | Add a b | Sub a b | Mul a b | MulW32 a b | And a b | Or a b | Xor a b | LtuMask a b => [a; b]
  | Shl a _ | Shr a _ | Not a | Trunc32 a | Zext32 a => [a]
  | Sel m a b => [m; a; b]
  end.

Definition scoped (n : nat) (b : list op) : Prop :=
  list_rect (fun _ : list op => nat -> Prop) (fun _ : nat => True)
    (fun (o : op) (_ : list op) (rest : nat -> Prop) (n : nat) =>
       Forall (fun i => (i < n)%nat) (operands o) /\ rest (S n))
    b n.

Definition well_scoped (p : program) : Prop :=
  scoped (n_in p) (body p) /\ Forall (fun i => (i < n_in p + length (body p))%nat) (outs p).

(** 7. Obligations, on the values met during a run: a constant is a word; the operands of a widening multiply and
    of a zero-extension are below 2^32. *)
Definition op_ok (env : list Z) (o : op) : Prop :=
  match o with
  | Const c => is_word c
  | MulW32 a b => get env a < 2 ^ 32 /\ get env b < 2 ^ 32
  | Zext32 a => get env a < 2 ^ 32
  | _ => True
  end.

Definition obligations (env : list Z) (b : list op) : Prop :=
  list_rect (fun _ : list op => list Z -> Prop) (fun _ : list Z => True)
    (fun (o : op) (_ : list op) (rest : list Z -> Prop) (env : list Z) =>
       op_ok env o /\ rest (app env [eval_op env o]))
    b env.

Definition inputs_ok (p : program) (ins : list Z) : Prop := length ins = n_in p /\ Forall is_word ins.

(** 8. What a kernel's statement says: the program is well formed, and on every admissible input its obligations
    hold and its outputs are the specification's. *)
Definition implements (p : program) (pre : list Z -> Prop) (spec : list Z -> list Z) : Prop :=
  well_scoped p /\
  forall ins, inputs_ok p ins -> pre ins -> obligations ins (body p) /\ eval p ins = spec ins.
