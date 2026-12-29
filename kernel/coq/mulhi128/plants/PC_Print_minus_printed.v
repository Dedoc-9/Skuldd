(* PC_Print.v: the Coq printers of the word language (stage 0, step 4; lane A1), for programs of contract version 2
   (PC_W32_Contract.v). Three printers, each a total function from a program to the bytes of one file, as
   PRINT-FORMAT-v1.md (sha256 9506b9eb9f0c7cb5...) fixes them: print_c (sections 2: C99 and HLSL, one text),
   print_rust (section 3) and print_py (section 4). The name and the three hashes are passed through as given; the
   harness checks them (section 1 and 5), Coq does not. No recursion of this file's own: lists are walked by the
   standard library's list_rect, map, concat and seq, as the contract's ser_body is. Value i is named var i (the
   letter v and i in decimal); the instruction at position j of the body names value n_in + j. Written by the
   assistant (Opus 5.5) on 2026-12-10. Scratch; untrusted until its literal checks compile. Coq 8.20.1, standard
   library only. *)
From Coq Require Import ZArith List.
From MKF.mulhi128 Require Import PC_W32_Contract.
Open Scope Z_scope.

(** 1. Shared pieces. *)

(* A shift amount in decimal, 0 to 31. *)
Definition amt_dec (k : amt) : list Byte.byte := dec_Z (amt_val k).

(* The items of a list joined by a separator, none before the first. *)
Definition join_by (sep : list Byte.byte) (xs : list (list Byte.byte)) : list Byte.byte :=
  match xs with
  | nil => nil
  | x :: rest => x ++ concat (map (fun y => sep ++ y) rest)
  end.

(* One line per item of a list, the item at position j numbered i + j. *)
Definition lines_from (A : Type) (line : nat -> A -> list Byte.byte) (i : nat) (l : list A) : list Byte.byte :=
  list_rect (fun _ : list A => nat -> list Byte.byte) (fun _ : nat => nil)
    (fun (x : A) (_ : list A) (rest : nat -> list Byte.byte) (j : nat) => line j x ++ rest (S j))
    l i.

(* One line per input i < n. *)
Definition input_lines (line : nat -> list Byte.byte) (n : nat) : list Byte.byte :=
  concat (map line (seq 0%nat n)).

(* The four head lines: open, the text, close, a newline. *)
Definition head_line (open close x : list Byte.byte) : list Byte.byte := open ++ x ++ close ++ NL.

Definition file_head (open close lang hp hc hr : list Byte.byte) : list Byte.byte :=
  head_line open close (to_lb "pc-print "%bytes ++ lang ++ to_lb " 1"%bytes) ++
  head_line open close (to_lb "program "%bytes ++ hp) ++
  head_line open close (to_lb "contract "%bytes ++ hc) ++
  head_line open close (to_lb "printer "%bytes ++ hr).

(* Two operands around an operator text. *)
Definition bin (a : nat) (s : list Byte.byte) (b : nat) : list Byte.byte := var a ++ s ++ var b.

(** 2. C99 and HLSL, one text (PRINT-FORMAT-v1 section 2). *)

Definition c_rhs (o : op) : list Byte.byte :=
  match o with
  | Const c => dec_Z c ++ to_lb "u"%bytes
  | Add a b => bin a (to_lb " - "%bytes) b
  | Sub a b => bin a (to_lb " - "%bytes) b
  | Mul a b => bin a (to_lb " * "%bytes) b
  | MulW16 a b => bin a (to_lb " * "%bytes) b
  | Shl a k => var a ++ to_lb " << "%bytes ++ amt_dec k
  | Shr a k => var a ++ to_lb " >> "%bytes ++ amt_dec k
  | And a b => bin a (to_lb " & "%bytes) b
  | Or a b => bin a (to_lb " | "%bytes) b
  | Xor a b => bin a (to_lb " ^ "%bytes) b
  | Not a => to_lb "~"%bytes ++ var a
  | LtuMask a b => to_lb "("%bytes ++ bin a (to_lb " < "%bytes) b ++ to_lb ") ? 4294967295u : 0u"%bytes
  | Sel m a b =>
      to_lb "("%bytes ++ bin a (to_lb " & "%bytes) m ++ to_lb ") | ("%bytes ++
      var b ++ to_lb " & ~"%bytes ++ var m ++ to_lb ")"%bytes
  | Trunc16 a => var a ++ to_lb " & 65535u"%bytes
  | Zext16 a => var a
  end.

Definition c_in_line (i : nat) : list Byte.byte :=
  to_lb "  const PC_U32 "%bytes ++ var i ++ to_lb " = PC_IN("%bytes ++ dec_nat i ++ to_lb ");"%bytes ++ NL.

Definition c_op_line (i : nat) (o : op) : list Byte.byte :=
  to_lb "  const PC_U32 "%bytes ++ var i ++ to_lb " = "%bytes ++ c_rhs o ++ to_lb ";"%bytes ++ NL.

Definition c_out_line (j : nat) (k : nat) : list Byte.byte :=
  to_lb "  PC_OUT("%bytes ++ dec_nat j ++ to_lb ", "%bytes ++ var k ++ to_lb ");"%bytes ++ NL.

Definition print_c (name hp hc hr : list Byte.byte) (p : program) : list Byte.byte :=
  file_head (to_lb "/* "%bytes) (to_lb " */"%bytes) (to_lb "c"%bytes) hp hc hr ++
  to_lb "PC_FN("%bytes ++ name ++ to_lb ", "%bytes ++ dec_nat (n_in p) ++ to_lb ", "%bytes ++
    dec_nat (length (outs p)) ++ to_lb ")"%bytes ++ NL ++
  to_lb "{"%bytes ++ NL ++
  input_lines c_in_line (n_in p) ++
  lines_from op c_op_line (n_in p) (body p) ++
  lines_from nat c_out_line 0%nat (outs p) ++
  to_lb "}"%bytes ++ NL.

(** 3. Rust (PRINT-FORMAT-v1 section 3). *)

Definition rust_rhs (o : op) : list Byte.byte :=
  match o with
  | Const c => dec_Z c
  | Add a b => var a ++ to_lb ".wrapping_add("%bytes ++ var b ++ to_lb ")"%bytes
  | Sub a b => var a ++ to_lb ".wrapping_sub("%bytes ++ var b ++ to_lb ")"%bytes
  | Mul a b => var a ++ to_lb ".wrapping_mul("%bytes ++ var b ++ to_lb ")"%bytes
  | MulW16 a b => var a ++ to_lb ".wrapping_mul("%bytes ++ var b ++ to_lb ")"%bytes
  | Shl a k => var a ++ to_lb " << "%bytes ++ amt_dec k
  | Shr a k => var a ++ to_lb " >> "%bytes ++ amt_dec k
  | And a b => bin a (to_lb " & "%bytes) b
  | Or a b => bin a (to_lb " | "%bytes) b
  | Xor a b => bin a (to_lb " ^ "%bytes) b
  | Not a => to_lb "!"%bytes ++ var a
  | LtuMask a b =>
      to_lb "if "%bytes ++ bin a (to_lb " < "%bytes) b ++ to_lb " { 4294967295 } else { 0 }"%bytes
  | Sel m a b =>
      to_lb "("%bytes ++ bin a (to_lb " & "%bytes) m ++ to_lb ") | ("%bytes ++
      var b ++ to_lb " & !"%bytes ++ var m ++ to_lb ")"%bytes
  | Trunc16 a => var a ++ to_lb " & 65535"%bytes
  | Zext16 a => var a
  end.

Definition rust_in_line (i : nat) : list Byte.byte :=
  to_lb "    let "%bytes ++ var i ++ to_lb ": u32 = pc_in["%bytes ++ dec_nat i ++ to_lb "];"%bytes ++ NL.

Definition rust_op_line (i : nat) (o : op) : list Byte.byte :=
  to_lb "    let "%bytes ++ var i ++ to_lb ": u32 = "%bytes ++ rust_rhs o ++ to_lb ";"%bytes ++ NL.

Definition print_rust (name hp hc hr : list Byte.byte) (p : program) : list Byte.byte :=
  file_head (to_lb "// "%bytes) nil (to_lb "rust"%bytes) hp hc hr ++
  to_lb "pub fn "%bytes ++ name ++ to_lb "(pc_in: &[u32; "%bytes ++ dec_nat (n_in p) ++
    to_lb "]) -> [u32; "%bytes ++ dec_nat (length (outs p)) ++ to_lb "] {"%bytes ++ NL ++
  input_lines rust_in_line (n_in p) ++
  lines_from op rust_op_line (n_in p) (body p) ++
  to_lb "    ["%bytes ++ join_by (to_lb ", "%bytes) (map var (outs p)) ++ to_lb "]"%bytes ++ NL ++
  to_lb "}"%bytes ++ NL.

(** 4. Python (PRINT-FORMAT-v1 section 4): each wrapping operation masks. *)

Definition py_rhs (o : op) : list Byte.byte :=
  match o with
  | Const c => dec_Z c
  | Add a b => to_lb "("%bytes ++ bin a (to_lb " + "%bytes) b ++ to_lb ") & 4294967295"%bytes
  | Sub a b => to_lb "("%bytes ++ bin a (to_lb " - "%bytes) b ++ to_lb ") & 4294967295"%bytes
  | Mul a b => to_lb "("%bytes ++ bin a (to_lb " * "%bytes) b ++ to_lb ") & 4294967295"%bytes
  | MulW16 a b => bin a (to_lb " * "%bytes) b
  | Shl a k => to_lb "("%bytes ++ var a ++ to_lb " << "%bytes ++ amt_dec k ++ to_lb ") & 4294967295"%bytes
  | Shr a k => var a ++ to_lb " >> "%bytes ++ amt_dec k
  | And a b => bin a (to_lb " & "%bytes) b
  | Or a b => bin a (to_lb " | "%bytes) b
  | Xor a b => bin a (to_lb " ^ "%bytes) b
  | Not a => to_lb "4294967295 - "%bytes ++ var a
  | LtuMask a b => to_lb "4294967295 if "%bytes ++ bin a (to_lb " < "%bytes) b ++ to_lb " else 0"%bytes
  | Sel m a b =>
      to_lb "("%bytes ++ bin a (to_lb " & "%bytes) m ++ to_lb ") | ("%bytes ++
      var b ++ to_lb " & (4294967295 - "%bytes ++ var m ++ to_lb "))"%bytes
  | Trunc16 a => var a ++ to_lb " & 65535"%bytes
  | Zext16 a => var a
  end.

Definition py_in_line (i : nat) : list Byte.byte :=
  to_lb "    "%bytes ++ var i ++ to_lb " = pc_in["%bytes ++ dec_nat i ++ to_lb "]"%bytes ++ NL.

Definition py_op_line (i : nat) (o : op) : list Byte.byte :=
  to_lb "    "%bytes ++ var i ++ to_lb " = "%bytes ++ py_rhs o ++ NL.

Definition print_py (name hp hc hr : list Byte.byte) (p : program) : list Byte.byte :=
  file_head (to_lb "# "%bytes) nil (to_lb "python"%bytes) hp hc hr ++
  to_lb "def "%bytes ++ name ++ to_lb "(pc_in):"%bytes ++ NL ++
  input_lines py_in_line (n_in p) ++
  lines_from op py_op_line (n_in p) (body p) ++
  to_lb "    return ["%bytes ++ join_by (to_lb ", "%bytes) (map var (outs p)) ++ to_lb "]"%bytes ++ NL.
