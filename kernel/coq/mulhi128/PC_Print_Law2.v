(* PC_Print_Law2.v: the Coq printer of the word language's Orlog law, version 2 (stage 0, step 4; lane L2 of
   workflow s4-law2), for programs of contract version 2 (PC_W32_Contract.v), as LAW-FORMAT-v2.md (sha256
   3e7937946b6ac1e2...) fixes the bytes. Made from PC_Print_Law.v (lane B1, sha256 1d593959a30a7c8c..., which stays)
   by exactly the page's two changes, in proc_texts and row_texts: one range claim per output and one canary claim
   per output; nothing else changed but these first comment lines and the comment line above each of the two. One
   total function, print_law, from a name, three hashes, a list of canary rows and a program to the bytes of one law
   file: the stub of section 5 for a gap program (one whose body holds Mul, And, Or, Xor or Sel), else the law of
   section 3. Every canary result printed is the contract's eval of the program on that row, computed here. The
   name, the hashes and the rows are passed through as given; the harness checks them (section 1), Coq does not.
   Off the page's domain the printer still prints: a canary row is read as the contract's get reads an environment
   (position i, 0 when absent), and an instruction with no law form prints no clause in the law of section 3 (that
   law is printed only for gap-free programs). No recursion of this file's own: lists are walked by the standard
   library's list_rect, map, concat, seq, nth and existsb, as the contract's ser_body is. Written by the assistant
   (Opus 5.5) on 2026-12-10. Scratch; untrusted until its literal checks compile. Coq 8.20.1, standard library
   only. *)
From Coq Require Import ZArith List.
From MKF.mulhi128 Require Import PC_W32_Contract.
Open Scope Z_scope.

(** 1. Shared pieces. *)

(* The items of a list joined by a separator, none before the first. *)
Definition join_by (sep : list Byte.byte) (xs : list (list Byte.byte)) : list Byte.byte :=
  match xs with
  | nil => nil
  | x :: rest => x ++ concat (map (fun y => sep ++ y) rest)
  end.

(* f applied to each item of a list and to its position, positions counted from i. *)
Definition imap {A B : Type} (f : nat -> A -> B) (i : nat) (l : list A) : list B :=
  list_rect (fun _ : list A => nat -> list B) (fun _ : nat => nil)
    (fun (x : A) (_ : list A) (rest : nat -> list B) (j : nat) => f j x :: rest (S j))
    l i.

(* A line: its bytes, then a newline. *)
Definition line (x : list Byte.byte) : list Byte.byte := x ++ NL.

(* Output j: the letter o and j in decimal. *)
Definition ovar (j : nat) : list Byte.byte := to_lb "o"%bytes ++ dec_nat j.

(* Clauses labelled from i on as top-level clauses (N.), one line each, one space between label and text. *)
Definition top_clauses (i : nat) (xs : list (list Byte.byte)) : list Byte.byte :=
  concat (imap (fun (k : nat) (x : list Byte.byte) => line (dec_nat k ++ to_lb ". "%bytes ++ x)) i xs).

(* Clauses labelled q.1, q.2, ... as children of the procedure q, one line each. *)
Definition child_clauses (q : nat) (xs : list (list Byte.byte)) : list Byte.byte :=
  concat (imap (fun (k : nat) (x : list Byte.byte) =>
                  line (dec_nat q ++ to_lb "."%bytes ++ dec_nat k ++ to_lb ". "%bytes ++ x)) 1%nat xs).

(* The five head lines of both forms (sections 3 and 5). *)
Definition law_head (name hp hc hr : list Byte.byte) : list Byte.byte :=
  line (to_lb "Title: pc-law "%bytes ++ name ++ to_lb " 1"%bytes) ++
  line (to_lb "Note: pc-print law 1"%bytes) ++
  line (to_lb "Note: program "%bytes ++ hp) ++
  line (to_lb "Note: contract "%bytes ++ hc) ++
  line (to_lb "Note: printer "%bytes ++ hr).

(** 2. Gap instructions (section 2) and the stub (section 5). *)

Definition is_gap (o : op) : bool :=
  match o with
  | Mul _ _ | And _ _ | Or _ _ | Xor _ _ | Sel _ _ _ => true
  | _ => false
  end.

Definition gap_word (o : op) : list Byte.byte :=
  match o with
  | Mul _ _ => to_lb "G-MUL"%bytes
  | And _ _ | Or _ _ | Xor _ _ | Sel _ _ _ => to_lb "G-BIT"%bytes
  | _ => nil
  end.

(* The instruction's line in the contract's serialize, without its newline: the same pieces ser_body joins. *)
Definition ser_line (i : nat) (o : op) : list Byte.byte := var i ++ to_lb " = "%bytes ++ op_name o ++ op_rest o.

Definition gap_note (i : nat) (o : op) : list Byte.byte :=
  if is_gap o then
    line (to_lb "Note: gap: "%bytes ++ ser_line i o ++ to_lb " has no law form in Orlog OL-0 ("%bytes ++
          gap_word o ++ to_lb "); this program has no law"%bytes)
  else nil.

Definition print_stub (name hp hc hr : list Byte.byte) (p : program) : list Byte.byte :=
  law_head name hp hc hr ++
  concat (imap gap_note (n_in p) (body p)) ++
  line (to_lb "1. It must hold that false."%bytes).

(** 3. A gap-free program's law (section 3). *)

Definition law_notes (name : list Byte.byte) (p : program) : list Byte.byte :=
  line (to_lb "Note: function "%bytes ++ name ++ to_lb ": inputs "%bytes ++
        join_by SP (map var (seq 0%nat (n_in p))) ++ to_lb "; outputs "%bytes ++
        join_by SP (imap (fun (j k : nat) => ovar j ++ to_lb " ("%bytes ++ var k ++ to_lb ")"%bytes) 0%nat (outs p)) ++
        to_lb "; each an integer from 0 to 4294967295, a 32-bit word"%bytes) ++
  line (to_lb "Note: limits: Coq proves the program's statement for every admissible input; this law checks only the canaries below, by computation, one run at a time, and shows nothing for other inputs"%bytes) ++
  line (to_lb "Note: limits: each line below is its instruction's contract meaning in Orlog's 64-bit integers only while every value is a word, which the guards on the inputs and the contract's Words_Statement give"%bytes).

(* Let x be 0. *)
Definition let_zero (x : list Byte.byte) : list Byte.byte := to_lb "Let "%bytes ++ x ++ to_lb " be 0."%bytes.

(* Labels 1 to n + m + 1: the inputs, the outputs, the procedure's head. *)
Definition top_texts (name : list Byte.byte) (p : program) : list (list Byte.byte) :=
  map (fun i : nat => let_zero (var i)) (seq 0%nat (n_in p)) ++
  map (fun j : nat => let_zero (ovar j)) (seq 0%nat (length (outs p))) ++
  (to_lb "To compute "%bytes ++ name ++ to_lb ", do the following."%bytes) :: nil.

(* Let vI be x. *)
Definition let_be (i : nat) (x : list Byte.byte) : list Byte.byte :=
  to_lb "Let "%bytes ++ var i ++ to_lb " be "%bytes ++ x ++ to_lb "."%bytes.

(* P: the number 2^K in decimal, K the shift amount. *)
Definition pow2_dec (k : amt) : list Byte.byte := dec_Z (2 ^ amt_val k)%Z.

(* The body table: an instruction's clauses, its value being vI. *)
Definition op_texts (i : nat) (o : op) : list (list Byte.byte) :=
  match o with
  | Const c => let_be i (dec_Z c) :: nil
  | Add a b =>
      let_be i (to_lb "("%bytes ++ var a ++ to_lb " plus "%bytes ++ var b ++ to_lb ") modulo 4294967296"%bytes) :: nil
  | Sub a b =>
      let_be i (to_lb "("%bytes ++ var a ++ to_lb " minus "%bytes ++ var b ++ to_lb ") modulo 4294967296"%bytes) :: nil
  | MulW16 a b =>
      (to_lb "It must hold that "%bytes ++ var a ++ to_lb " is less than 65536 and "%bytes ++ var b ++
       to_lb " is less than 65536."%bytes) ::
      let_be i (var a ++ to_lb " times "%bytes ++ var b) :: nil
  | Shl a k =>
      let_be i (to_lb "("%bytes ++ var a ++ to_lb " times "%bytes ++ pow2_dec k ++ to_lb ") modulo 4294967296"%bytes)
      :: nil
  | Shr a k => let_be i (to_lb "the quotient of "%bytes ++ var a ++ to_lb " by "%bytes ++ pow2_dec k) :: nil
  | Not a => let_be i (to_lb "4294967295 minus "%bytes ++ var a) :: nil
  | LtuMask a b =>
      let_be i (to_lb "0"%bytes) ::
      (to_lb "If "%bytes ++ var a ++ to_lb " is less than "%bytes ++ var b ++ to_lb ", set "%bytes ++ var i ++
       to_lb " to 4294967295."%bytes) :: nil
  | Trunc16 a => let_be i (var a ++ to_lb " modulo 65536"%bytes) :: nil
  | Zext16 a =>
      (to_lb "It must hold that "%bytes ++ var a ++ to_lb " is less than 65536."%bytes) ::
      let_be i (var a) :: nil
  | Mul _ _ | And _ _ | Or _ _ | Xor _ _ | Sel _ _ _ => nil
  end.

(* The procedure's children: the input guards, the body, the outputs, the output ranges, one claim per
   output (LAW-FORMAT-v2's first change). *)
Definition proc_texts (p : program) : list (list Byte.byte) :=
  map (fun i : nat => to_lb "It must hold that "%bytes ++ var i ++ to_lb " is at least 0 and "%bytes ++ var i ++
                      to_lb " is at most 4294967295."%bytes) (seq 0%nat (n_in p)) ++
  concat (imap op_texts (n_in p) (body p)) ++
  imap (fun (j k : nat) => to_lb "Set "%bytes ++ ovar j ++ to_lb " to "%bytes ++ var k ++ to_lb "."%bytes)
    0%nat (outs p) ++
  map (fun j : nat => to_lb "We claim that "%bytes ++ ovar j ++ to_lb " is at least 0 and "%bytes ++ ovar j ++
                      to_lb " is at most 4294967295."%bytes)
    (seq 0%nat (length (outs p))).

(* One canary row x: set the inputs, perform, say the outputs, claim the contract's eval p x, one claim per
   output (LAW-FORMAT-v2's second change). *)
Definition row_texts (name : list Byte.byte) (p : program) (x : list Z) : list (list Byte.byte) :=
  map (fun i : nat => to_lb "Set "%bytes ++ var i ++ to_lb " to "%bytes ++ dec_Z (nth i x 0%Z) ++ to_lb "."%bytes)
    (seq 0%nat (n_in p)) ++
  ((to_lb "Perform compute "%bytes ++ name ++ to_lb "."%bytes) ::
   (map (fun j : nat => to_lb "Say "%bytes ++ ovar j ++ to_lb "."%bytes) (seq 0%nat (length (outs p))) ++
    imap (fun (j : nat) (y : Z) => to_lb "We claim that "%bytes ++ ovar j ++ to_lb " equals "%bytes ++ dec_Z y ++
                                   to_lb "."%bytes) 0%nat (eval p x))).

(* Q = n + m + 1 labels the procedure; the canary clauses continue from Q + 1. *)
Definition print_free (name hp hc hr : list Byte.byte) (cans : list (list Z)) (p : program) : list Byte.byte :=
  law_head name hp hc hr ++
  law_notes name p ++
  top_clauses 1%nat (top_texts name p) ++
  child_clauses (S (n_in p + length (outs p))%nat) (proc_texts p) ++
  top_clauses (S (S (n_in p + length (outs p))%nat)) (concat (map (row_texts name p) cans)).

(** 4. The printer. *)

Definition print_law (name hp hc hr : list Byte.byte) (cans : list (list Z)) (p : program) : list Byte.byte :=
  if existsb is_gap (body p) then print_stub name hp hc hr p else print_free name hp hc hr cans p.
