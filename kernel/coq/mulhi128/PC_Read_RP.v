(* PC_Read_RP.v: small meanings for the Rust and the Python text that print_rust and print_py of PC_Print.v write, and
   for nothing else. Definitions only: trees, what a tree means, the tree of a program, a tree's text.
   Written by the assistant (Claude Opus 5.6) on 2026-12-28.

   Rust: "Reference" is The Rust Reference (edition 2021), "std" the standard library's page of the type u32.
   Python: "Ref" is The Python Language Reference 3, "Lib" The Python Standard Library.
   These documents have no numbered clauses that stay the same, so their sections are named by title.
   What is trusted by reading: that the two languages give the operations below these meanings; that pc_in is what the
   text says (Rust: a reference to an array of n words; Python: a list of whole numbers).
   A step outside this subset, an index past the end or a panic has no value here (None). *)
From Coq Require Import ZArith List Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Print PC_Read.
Import ListNotations.
Open Scope Z_scope.

(** 1. Rust: every value is a u32. *)
Inductive rbin : Set := RWAdd | RWSub | RWMul | RAnd | ROr | RXor.
Inductive rexp : Set :=
| RId (x : nat)
| RIn (i : nat)                  (* pc_in[<i>] *)
| RNum (z : Z)                   (* a literal, a u32 where it stands *)
| RPar (a : rexp)
| RNot (a : rexp)                (* ! *)
| RBin (o : rbin) (a b : rexp)   (* a.wrapping_..(b), or a sign between the two *)
| RShl (a : rexp) (k : Z)        (* the count is a literal *)
| RShr (a : rexp) (k : Z)
| RIfLt (a b x y : rexp).        (* if a < b { x } else { y } *)

Record rfun : Set := mk_rfun { r_nin : nat; r_nout : nat; r_lets : list (nat * rexp); r_res : list nat }.

Definition r_bin (o : rbin) (x y : Z) : Z :=
  match o with
  | RWAdd => (x + y) mod W        (* std, u32::wrapping_add: wraps around at the boundary of the type *)
  | RWSub => (x - y) mod W        (* std, u32::wrapping_sub *)
  | RWMul => (x * y) mod W        (* std, u32::wrapping_mul *)
  | RAnd => Z.land x y            (* Reference, "Arithmetic and Logical Binary Operators": bitwise AND *)
  | ROr => Z.lor x y
  | RXor => Z.lxor x y
  end.

Definition r_val (ins : list Z) (e : env) (x : rexp) : option Z :=
  rexp_rect (fun _ : rexp => option Z)
    (fun x : nat => look e x)
    (fun i : nat => nth_error ins i)                                              (* Reference, "Array and slice indexing expressions" *)
    (fun z : Z => if (0 <=? z) && (z <? W) then Some z else None)                 (* Reference, "Integer literal expressions" *)
    (fun (_ : rexp) (r : option Z) => r)
    (fun (_ : rexp) (r : option Z) => match r with Some a => Some (W - 1 - a) | None => None end)  (* "Negation operators": bitwise NOT *)
    (fun (o : rbin) (_ : rexp) (r : option Z) (_ : rexp) (s : option Z) =>
       match r, s with Some a, Some b => Some (r_bin o a b) | _, _ => None end)
    (fun (_ : rexp) (r : option Z) (k : Z) =>                                     (* "Overflow": a count of 32 or more is an error *)
       match r with Some a => if (0 <=? k) && (k <? 32) then Some ((a * 2 ^ k) mod W) else None | None => None end)
    (fun (_ : rexp) (r : option Z) (k : Z) =>                                     (* a logical right shift on unsigned types *)
       match r with Some a => if (0 <=? k) && (k <? 32) then Some (a / 2 ^ k) else None | None => None end)
    (fun (_ : rexp) (r : option Z) (_ : rexp) (s : option Z) (_ : rexp) (t : option Z) (_ : rexp) (u : option Z) =>
       match r, s, t, u with Some a, Some b, Some x, Some y => Some (if a <? b then x else y) | _, _, _, _ => None end)
    x.

(* the lets in their order, then the array of the named values ("Array expressions") *)
Definition r_run (f : rfun) (ins : list Z) : option (list Z) :=
  if Nat.eqb (length ins) (r_nin f) && Nat.eqb (length (r_res f)) (r_nout f) then
    match lets (r_val ins) (r_lets f) [] with Some e => all_some (map (look e) (r_res f)) | None => None end
  else None.

Definition r_rhs_tree (o : op) : rexp :=
  match o with
  | Const c => RNum c
  | Add a b => RBin RWAdd (RId a) (RId b)
  | Sub a b => RBin RWSub (RId a) (RId b)
  | Mul a b => RBin RWMul (RId a) (RId b)
  | MulW16 a b => RBin RWMul (RId a) (RId b)
  | Shl a k => RShl (RId a) (amt_val k)
  | Shr a k => RShr (RId a) (amt_val k)
  | And a b => RBin RAnd (RId a) (RId b)
  | Or a b => RBin ROr (RId a) (RId b)
  | Xor a b => RBin RXor (RId a) (RId b)
  | Not a => RNot (RId a)
  | LtuMask a b => RIfLt (RId a) (RId b) (RNum 4294967295) (RNum 0)
  | Sel m a b => RBin ROr (RPar (RBin RAnd (RId a) (RId m))) (RPar (RBin RAnd (RId b) (RNot (RId m))))
  | Trunc16 a => RBin RAnd (RId a) (RNum 65535)
  | Zext16 a => RId a
  end.

Definition r_tree (p : program) : rfun :=
  mk_rfun (n_in p) (length (outs p))
    (app (map (fun i => (i, RIn i)) (seq 0 (n_in p))) (number r_rhs_tree (n_in p) (body p))) (outs p).

Definition r_txt (x : rexp) : list Byte.byte :=
  rexp_rect (fun _ : rexp => list Byte.byte) (fun x : nat => var x)
    (fun i : nat => to_lb "pc_in["%bytes ++ dec_nat i ++ to_lb "]"%bytes) (fun z : Z => dec_Z z)
    (fun (_ : rexp) (t : list Byte.byte) => to_lb "("%bytes ++ t ++ to_lb ")"%bytes) (fun (_ : rexp) (t : list Byte.byte) => to_lb "!"%bytes ++ t)
    (fun (o : rbin) (_ : rexp) (s : list Byte.byte) (_ : rexp) (t : list Byte.byte) =>
       match o with
       | RWAdd => s ++ to_lb ".wrapping_add("%bytes ++ t ++ to_lb ")"%bytes
       | RWSub => s ++ to_lb ".wrapping_sub("%bytes ++ t ++ to_lb ")"%bytes
       | RWMul => s ++ to_lb ".wrapping_mul("%bytes ++ t ++ to_lb ")"%bytes
       | RAnd => s ++ to_lb " & "%bytes ++ t | ROr => s ++ to_lb " | "%bytes ++ t | RXor => s ++ to_lb " ^ "%bytes ++ t
       end)
    (fun (_ : rexp) (s : list Byte.byte) (k : Z) => s ++ to_lb " << "%bytes ++ dec_Z k)
    (fun (_ : rexp) (s : list Byte.byte) (k : Z) => s ++ to_lb " >> "%bytes ++ dec_Z k)
    (fun (_ : rexp) (r : list Byte.byte) (_ : rexp) (s : list Byte.byte) (_ : rexp) (t : list Byte.byte) (_ : rexp) (u : list Byte.byte) =>
       to_lb "if "%bytes ++ r ++ to_lb " < "%bytes ++ s ++ to_lb " { "%bytes ++ t ++ to_lb " } else { "%bytes ++ u ++ to_lb " }"%bytes) x.

Definition r_let_txt (d : nat * rexp) : list Byte.byte :=
  to_lb "    let "%bytes ++ var (fst d) ++ to_lb ": u32 = "%bytes ++ r_txt (snd d) ++ to_lb ";"%bytes ++ NL.

Definition r_text (name hp hc hr : list Byte.byte) (f : rfun) : list Byte.byte :=
  file_head (to_lb "// "%bytes) nil (to_lb "rust"%bytes) hp hc hr ++
  to_lb "pub fn "%bytes ++ name ++ to_lb "(pc_in: &[u32; "%bytes ++ dec_nat (r_nin f) ++ to_lb "]) -> [u32; "%bytes ++
  dec_nat (r_nout f) ++ to_lb "] {"%bytes ++ NL ++ concat (map r_let_txt (r_lets f)) ++
  to_lb "    ["%bytes ++ join_by (to_lb ", "%bytes) (map var (r_res f)) ++ to_lb "]"%bytes ++ NL ++ to_lb "}"%bytes ++ NL.

(** 2. Python: whole numbers without a limit (Lib, "Numeric Types": integers have unlimited precision). *)
Inductive pbin : Set := PAdd | PSub | PMul | PShl | PShr | PAnd | POr | PXor.
Inductive pexp : Set :=
| PId (x : nat)
| PIn (i : nat)                  (* pc_in[<i>] *)
| PNum (z : Z)
| PPar (a : pexp)
| PBin (o : pbin) (a b : pexp)
| PIfLt (x a b y : pexp).        (* x if a < b else y *)

Record pfun : Set := mk_pfun { p_sets : list (nat * pexp); p_res : list nat }.

Definition p_bin (o : pbin) (x y : Z) : option Z :=
  match o with
  | PAdd => Some (x + y) | PSub => Some (x - y) | PMul => Some (x * y)   (* Ref, "Binary arithmetic operations" *)
  | PShl => if 0 <=? y then Some (x * 2 ^ y) else None                   (* Ref, "Shifting operations": times pow(2, n); n < 0 raises *)
  | PShr => if 0 <=? y then Some (x / 2 ^ y) else None                   (* floor division by pow(2, n) *)
  | PAnd => Some (Z.land x y)                                            (* Lib, "Bitwise Operations on Integer Types": two's complement *)
  | POr => Some (Z.lor x y)                                              (*   with as many sign bits as needed; Z.land is that *)
  | PXor => Some (Z.lxor x y)
  end.

Definition p_val (ins : list Z) (e : env) (x : pexp) : option Z :=
  pexp_rect (fun _ : pexp => option Z)
    (fun x : nat => look e x) (fun i : nat => nth_error ins i) (fun z : Z => if 0 <=? z then Some z else None)
    (fun (_ : pexp) (r : option Z) => r)
    (fun (o : pbin) (_ : pexp) (r : option Z) (_ : pexp) (s : option Z) =>
       match r, s with Some a, Some b => p_bin o a b | _, _ => None end)
    (fun (_ : pexp) (t : option Z) (_ : pexp) (r : option Z) (_ : pexp) (s : option Z) (_ : pexp) (u : option Z) =>   (* Ref, "Conditional expressions" *)
       match r, s, t, u with Some a, Some b, Some x, Some y => Some (if a <? b then x else y) | _, _, _, _ => None end)
    x.

Definition p_run (f : pfun) (ins : list Z) : option (list Z) :=
  match lets (p_val ins) (p_sets f) [] with Some e => all_some (map (look e) (p_res f)) | None => None end.

Definition m32 (x : pexp) : pexp := PBin PAnd (PPar x) (PNum 4294967295).
Definition p_rhs_tree (o : op) : pexp :=
  match o with
  | Const c => PNum c
  | Add a b => m32 (PBin PAdd (PId a) (PId b))
  | Sub a b => m32 (PBin PSub (PId a) (PId b))
  | Mul a b => m32 (PBin PMul (PId a) (PId b))
  | MulW16 a b => PBin PMul (PId a) (PId b)
  | Shl a k => m32 (PBin PShl (PId a) (PNum (amt_val k)))
  | Shr a k => PBin PShr (PId a) (PNum (amt_val k))
  | And a b => PBin PAnd (PId a) (PId b)
  | Or a b => PBin POr (PId a) (PId b)
  | Xor a b => PBin PXor (PId a) (PId b)
  | Not a => PBin PSub (PNum 4294967295) (PId a)
  | LtuMask a b => PIfLt (PNum 4294967295) (PId a) (PId b) (PNum 0)
  | Sel m a b => PBin POr (PPar (PBin PAnd (PId a) (PId m))) (PPar (PBin PAnd (PId b) (PPar (PBin PSub (PNum 4294967295) (PId m)))))
  | Trunc16 a => PBin PAnd (PId a) (PNum 65535)
  | Zext16 a => PId a
  end.

Definition p_tree (p : program) : pfun :=
  mk_pfun (app (map (fun i => (i, PIn i)) (seq 0 (n_in p))) (number p_rhs_tree (n_in p) (body p))) (outs p).

Definition p_sign (o : pbin) : list Byte.byte :=
  match o with
  | PAdd => to_lb " + "%bytes | PSub => to_lb " - "%bytes | PMul => to_lb " * "%bytes | PShl => to_lb " << "%bytes
  | PShr => to_lb " >> "%bytes | PAnd => to_lb " & "%bytes | POr => to_lb " | "%bytes | PXor => to_lb " ^ "%bytes
  end.
Definition p_txt (x : pexp) : list Byte.byte :=
  pexp_rect (fun _ : pexp => list Byte.byte) (fun x : nat => var x)
    (fun i : nat => to_lb "pc_in["%bytes ++ dec_nat i ++ to_lb "]"%bytes) (fun z : Z => dec_Z z)
    (fun (_ : pexp) (t : list Byte.byte) => to_lb "("%bytes ++ t ++ to_lb ")"%bytes)
    (fun (o : pbin) (_ : pexp) (s : list Byte.byte) (_ : pexp) (t : list Byte.byte) => s ++ p_sign o ++ t)
    (fun (_ : pexp) (t : list Byte.byte) (_ : pexp) (r : list Byte.byte) (_ : pexp) (s : list Byte.byte) (_ : pexp) (u : list Byte.byte) =>
       t ++ to_lb " if "%bytes ++ r ++ to_lb " < "%bytes ++ s ++ to_lb " else "%bytes ++ u) x.
Definition p_set_txt (d : nat * pexp) : list Byte.byte :=
  to_lb "    "%bytes ++ var (fst d) ++ to_lb " = "%bytes ++ p_txt (snd d) ++ NL.
Definition p_text (name hp hc hr : list Byte.byte) (f : pfun) : list Byte.byte :=
  file_head (to_lb "# "%bytes) nil (to_lb "python"%bytes) hp hc hr ++
  to_lb "def "%bytes ++ name ++ to_lb "(pc_in):"%bytes ++ NL ++ concat (map p_set_txt (p_sets f)) ++
  to_lb "    return ["%bytes ++ join_by (to_lb ", "%bytes) (map var (p_res f)) ++ to_lb "]"%bytes ++ NL.
