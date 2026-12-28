(* PC_W32_Contract.v: the word language's contract, version 2 (ruling PF-1 (a), 2026-12-09), beside version 1
   (contract/PC_W32_Contract.v, sha256 15385ef8..., frozen in FROZEN-CONTRACT.txt). Version 2 is version 1 with
   no recursion of its own. It differs from version 1 in these lines only: this header; contract_version is 2
   (ruling PF-3 (a)); the record's constructor is named mk_program; run, scoped, obligations and ser_body are
   written with the standard library's list_rect, and uint_bytes with Decimal.uint_rect (ruling PF-4 (a)).
   Its reading is version 1's (PC-W32-CONTRACT-READING.md); PC_Bridge_Statement.v states that every other
   definition agrees with version 1's on all inputs. A statement file: definitions and statements only, no
   proof. Scratch; written by the assistant (Opus 5.5) on 2026-12-09 and 2026-12-10. Coq 8.20.1, standard
   library only. *)
From Coq Require Import ZArith NArith List.
Require Coq.Vectors.Fin.
Import ListNotations.
Open Scope Z_scope.

Definition contract_version : nat := 2.

(** 1. Words: unsigned, 32 bits. A value is a Z; a word is a value in [0, 2^32). *)
Definition W : Z := 2 ^ 32.
Definition MASK : Z := W - 1.
Definition is_word (x : Z) : Prop := 0 <= x < W.

(** 2. Shift amounts: a constant of type Fin 32, so a shift by 32 or more cannot be written. *)
Definition amt : Type := Fin.t 32.
Definition amt_val (k : amt) : Z := Z.of_nat (proj1_sig (Fin.to_nat k)).
Definition mk_amt (k : nat) (H : Nat.ltb k 32 = true) : amt := Fin.of_nat_lt (proj1 (Nat.ltb_lt k 32) H).

(** 3. Instructions. Operands name earlier values by number: inputs are v0 .. v(n-1), and the instruction at
    position j of the body defines v(n + j). No division, remainder, runtime-dependent index, branch or loop. *)
Inductive op : Type :=
| Const (c : Z)                 (* a 32-bit constant; obligation: c is a word *)
| Add (a b : nat)               (* a + b modulo 2^32 *)
| Sub (a b : nat)               (* a - b modulo 2^32 *)
| Mul (a b : nat)               (* a * b modulo 2^32 *)
| MulW16 (a b : nat)            (* the widening multiply: the exact product; obligation: a, b below 2^16 *)
| Shl (a : nat) (k : amt)       (* a * 2^k modulo 2^32 *)
| Shr (a : nat) (k : amt)       (* floor (a / 2^k) *)
| And (a b : nat) | Or (a b : nat) | Xor (a b : nat)
| Not (a : nat)                 (* 2^32 - 1 - a *)
| LtuMask (a b : nat)           (* the unsigned compare: all ones if a < b, else zero *)
| Sel (m a b : nat)             (* select by mask: (a and m) or (b and not m) *)
| Trunc16 (a : nat)             (* truncation: a modulo 2^16 *)
| Zext16 (a : nat).             (* zero-extension of a 16-bit value: the same value; obligation: a below 2^16 *)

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
  | MulW16 a b => get env a * get env b
  | Shl a k => (get env a * 2 ^ amt_val k) mod W
  | Shr a k => get env a / 2 ^ amt_val k
  | And a b => Z.land (get env a) (get env b)
  | Or a b => Z.lor (get env a) (get env b)
  | Xor a b => Z.lxor (get env a) (get env b)
  | Not a => MASK - get env a
  | LtuMask a b => if get env a <? get env b then MASK else 0
  | Sel m a b => Z.lor (Z.land (get env a) (get env m)) (Z.land (get env b) (MASK - get env m))
  | Trunc16 a => get env a mod 2 ^ 16
  | Zext16 a => get env a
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
  | Add a b | Sub a b | Mul a b | MulW16 a b | And a b | Or a b | Xor a b | LtuMask a b => [a; b]
  | Shl a _ | Shr a _ | Not a | Trunc16 a | Zext16 a => [a]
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
    of a zero-extension are below 2^16. *)
Definition op_ok (env : list Z) (o : op) : Prop :=
  match o with
  | Const c => is_word c
  | MulW16 a b => get env a < 2 ^ 16 /\ get env b < 2 ^ 16
  | Zext16 a => get env a < 2 ^ 16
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

(** 9. The language's own statement, proved once (later, in its own proof file): every value of a run whose
    obligations hold is a word. *)
Definition Words_Statement : Prop :=
  forall p ins, well_scoped p -> inputs_ok p ins -> obligations ins (body p) -> Forall is_word (run ins (body p)).

(** 10. Literals (PC-9 (a), the form chosen by the literal spike of 2026-12-09): a generated file is handed to Coq as
    a list of bytes, written as a string literal in bytes_scope. *)
Inductive bytes : Set := Bytes (l : list Byte.byte).
Definition of_lb (l : list Byte.byte) : bytes := Bytes l.
Definition to_lb (b : bytes) : list Byte.byte := match b with Bytes l => l end.
Declare Scope bytes_scope.
Delimit Scope bytes_scope with bytes.
String Notation bytes of_lb to_lb : bytes_scope.

(** 11. The canonical serialization: its sha256 names the program (PC-9 (a)). ASCII, LF, one instruction a line:
      w32-program 1
      inputs <n>
      v<i> = <name> <operands>        (variables as v<number>; constants and shift amounts in decimal)
      outputs v<a> v<b> ...                                                                                  *)
Definition uint_bytes (u : Decimal.uint) : list Byte.byte :=
  Decimal.uint_rect (fun _ : Decimal.uint => list Byte.byte) []
    (fun _ r => Byte.x30 :: r) (fun _ r => Byte.x31 :: r) (fun _ r => Byte.x32 :: r)
    (fun _ r => Byte.x33 :: r) (fun _ r => Byte.x34 :: r) (fun _ r => Byte.x35 :: r)
    (fun _ r => Byte.x36 :: r) (fun _ r => Byte.x37 :: r) (fun _ r => Byte.x38 :: r)
    (fun _ r => Byte.x39 :: r)
    u.
Definition dec_N (n : N) : list Byte.byte := uint_bytes (N.to_uint n).
Definition dec_nat (n : nat) : list Byte.byte := dec_N (N.of_nat n).
Definition dec_Z (z : Z) : list Byte.byte := dec_N (Z.to_N z).
Definition SP : list Byte.byte := [Byte.x20].
Definition NL : list Byte.byte := [Byte.x0a].
Definition var (i : nat) : list Byte.byte := Byte.x76 :: dec_nat i.

Definition op_name (o : op) : list Byte.byte :=
  match o with
  | Const _ => to_lb "const"%bytes | Add _ _ => to_lb "add"%bytes | Sub _ _ => to_lb "sub"%bytes
  | Mul _ _ => to_lb "mul"%bytes | MulW16 _ _ => to_lb "mulw16"%bytes | Shl _ _ => to_lb "shl"%bytes
  | Shr _ _ => to_lb "shr"%bytes | And _ _ => to_lb "and"%bytes | Or _ _ => to_lb "or"%bytes
  | Xor _ _ => to_lb "xor"%bytes | Not _ => to_lb "not"%bytes | LtuMask _ _ => to_lb "ltumask"%bytes
  | Sel _ _ _ => to_lb "sel"%bytes | Trunc16 _ => to_lb "trunc16"%bytes | Zext16 _ => to_lb "zext16"%bytes
  end.

Definition op_rest (o : op) : list Byte.byte :=
  match o with
  | Const c => app SP (dec_Z c)
  | Add a b | Sub a b | Mul a b | MulW16 a b | And a b | Or a b | Xor a b | LtuMask a b =>
      app SP (app (var a) (app SP (var b)))
  | Shl a k | Shr a k => app SP (app (var a) (app SP (dec_Z (amt_val k))))
  | Not a | Trunc16 a | Zext16 a => app SP (var a)
  | Sel m a b => app SP (app (var m) (app SP (app (var a) (app SP (var b)))))
  end.

Definition ser_body (i : nat) (b : list op) : list Byte.byte :=
  list_rect (fun _ : list op => nat -> list Byte.byte) (fun _ : nat => [])
    (fun (o : op) (_ : list op) (rest : nat -> list Byte.byte) (i : nat) =>
       app (var i) (app (to_lb " = "%bytes) (app (op_name o) (app (op_rest o) (app NL (rest (S i)))))))
    b i.

Definition serialize (p : program) : list Byte.byte :=
  app (to_lb "w32-program 1"%bytes) (app NL (app (to_lb "inputs "%bytes) (app (dec_nat (n_in p)) (app NL
  (app (ser_body (n_in p) (body p)) (app (to_lb "outputs"%bytes)
  (app (concat (map (fun i => app SP (var i)) (outs p))) NL))))))).
