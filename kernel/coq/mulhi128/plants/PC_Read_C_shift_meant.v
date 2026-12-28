(* PC_Read_C.v: a small meaning for the C text that print_c of PC_Print.v writes, and for nothing else. Definitions
   only: trees, what a tree means, the tree of a program, a tree's text.
   Written by the assistant (Claude Opus 5.6) on 2026-12-28.

   The clauses are those of ISO/IEC 9899:1999. What the meaning takes for granted, and what is trusted by reading:
   - int has 32 bits (the prelude does not compile otherwise). Then uint32_t (7.18.1.1p2: 32 bits, no padding) is not
     promoted: 6.3.1.1p2 turns only types of lower rank than int, or of its rank and with values that int holds;
   - PC_U32, PC_FN, PC_IN and PC_OUT are the prelude's (6.10.3): uint32_t, a static function of two array parameters,
     pc_in[i], pc_out[j] = (v);
   - the caller hands two arrays of the sizes written: 6.7.5.3p7 makes them pointers, and nothing in the text checks
     the sizes. Nothing is said about another call.
   A step that the standard leaves undefined, or that is not in this subset, has no value here (None). *)
From Coq Require Import ZArith List Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Print PC_Read.
Import ListNotations.
Open Scope Z_scope.

(** 1. Trees. *)
Inductive cbin : Set := CAdd | CSub | CMul | CShl | CShr | CAnd | COr | CXor | CLt.
Inductive cterm : Set :=
| CId (x : nat)                 (* the name v<x> *)
| CIn (i : nat)                 (* PC_IN(<i>), that is pc_in[<i>] *)
| CU (z : Z)                    (* a decimal constant with the suffix u *)
| CI (z : Z)                    (* a decimal constant without a suffix *)
| CPar (a : cterm)               (* parentheses *)
| CNot (a : cterm)               (* ~ *)
| CBin (o : cbin) (a b : cterm)
| CCond (c a b : cterm).         (* c ? a : b *)

(* const PC_U32 v<x> = e;  and then  PC_OUT(<j>, v<k>); *)
Record cfun : Set := mk_cfun { c_nin : nat; c_nout : nat; c_decls : list (nat * cterm); c_outs : list (nat * nat) }.

(** 2. Meaning. A value is an unsigned int (VU) or an int (VI). *)
Inductive cval : Set := VU (z : Z) | VI (z : Z).

Definition c_bin (o : cbin) (a b : cval) : option cval :=
  match o, a, b with
  | CAdd, VU x, VU y => Some (VU ((x + y) mod W))                       (* 6.5.6p5, 6.2.5p9: modulo 2^32 *)
  | CSub, VU x, VU y => Some (VU ((x - y) mod W))                       (* 6.5.6p6, 6.2.5p9 *)
  | CMul, VU x, VU y => Some (VU ((x * y) mod W))                       (* 6.5.5p4, 6.2.5p9 *)
  | CShl, VU x, VI k =>                                                 (* 6.5.7p3: undefined from 32 on; p4 *)
      if (0 <=? k) && (k <? 32) then Some (VU ((x * 2 ^ k) mod W)) else None
  | CShr, VU x, VI k =>                                                 (* 6.5.7p3; p5: the quotient's whole part *)
      if (0 <=? k) && (k <? 32) then Some (VU (x / 2 ^ (k + 1))) else None
  | CAnd, VU x, VU y => Some (VU (Z.land x y))                          (* 6.5.10p4 *)
  | CXor, VU x, VU y => Some (VU (Z.lxor x y))                          (* 6.5.11p4 *)
  | COr, VU x, VU y => Some (VU (Z.lor x y))                            (* 6.5.12p4 *)
  | CLt, VU x, VU y => Some (VI (if x <? y then 1 else 0))              (* 6.5.8p6: an int, 1 or 0 *)
  | _, _, _ => None
  end.

Definition c_val (ins : list Z) (e : env) (x : cterm) : option cval :=
  cterm_rect (fun _ : cterm => option cval)
    (fun x : nat => match look e x with Some v => Some (VU v) | None => None end)       (* 6.5.1p2 *)
    (fun i : nat => match nth_error ins i with Some v => Some (VU v) | None => None end) (* 6.5.2.1p2; past the end: undefined, 6.5.6p8 *)
    (fun z : Z => if (0 <=? z) && (z <? W) then Some (VU z) else None)                  (* 6.4.4.1p5: unsigned int, where it fits *)
    (fun z : Z => if (0 <=? z) && (z <? 2 ^ 31) then Some (VI z) else None)             (* 6.4.4.1p5: int, where it fits *)
    (fun (_ : cterm) (r : option cval) => r)                                             (* 6.5.1p5 *)
    (fun (_ : cterm) (r : option cval) =>
       match r with Some (VU a) => Some (VU (W - 1 - a)) | _ => None end)               (* 6.5.3.3p4: the largest value minus a *)
    (fun (o : cbin) (_ : cterm) (r : option cval) (_ : cterm) (s : option cval) =>
       match r, s with Some a, Some b => c_bin o a b | _, _ => None end)
    (fun (_ : cterm) (c : option cval) (_ : cterm) (r : option cval) (_ : cterm) (s : option cval) =>
       match c, r, s with
       | Some (VI c), Some (VU a), Some (VU b) => Some (VU (if c =? 0 then b else a))   (* 6.5.15p4, p5 *)
       | _, _, _ => None
       end)
    x.

(* the initializer of a const uint32_t: 6.7.8p11, a value of its own type *)
Definition c_init (ins : list Z) (e : env) (x : cterm) : option Z :=
  match c_val ins e x with Some (VU v) => Some v | _ => None end.

(* The declarations in their order (6.8p2, 6.8.2), then the stores, each into a cell of the array and each cell once.
   All reads of pc_in come before the first store, so the two arrays may overlap. *)
Definition c_run (f : cfun) (ins : list Z) : option (list Z) :=
  if Nat.eqb (length ins) (c_nin f) && forallb (fun d => Nat.ltb (fst d) (c_nout f)) (c_outs f) then
    match lets (c_init ins) (c_decls f) [] with
    | Some e =>
        match lets (fun (_ : env) (k : nat) => look e k) (c_outs f) [] with
        | Some o => all_some (map (look o) (seq 0 (c_nout f)))
        | None => None
        end
    | None => None
    end
  else None.

(** 3. The tree of a program. *)
Definition c_rhs_tree (o : op) : cterm :=
  match o with
  | Const c => CU c
  | Add a b => CBin CAdd (CId a) (CId b)
  | Sub a b => CBin CSub (CId a) (CId b)
  | Mul a b => CBin CMul (CId a) (CId b)
  | MulW16 a b => CBin CMul (CId a) (CId b)
  | Shl a k => CBin CShl (CId a) (CI (amt_val k))
  | Shr a k => CBin CShr (CId a) (CI (amt_val k))
  | And a b => CBin CAnd (CId a) (CId b)
  | Or a b => CBin COr (CId a) (CId b)
  | Xor a b => CBin CXor (CId a) (CId b)
  | Not a => CNot (CId a)
  | LtuMask a b => CCond (CPar (CBin CLt (CId a) (CId b))) (CU 4294967295) (CU 0)
  | Sel m a b => CBin COr (CPar (CBin CAnd (CId a) (CId m))) (CPar (CBin CAnd (CId b) (CNot (CId m))))
  | Trunc16 a => CBin CAnd (CId a) (CU 65535)
  | Zext16 a => CId a
  end.

Definition c_tree (p : program) : cfun :=
  mk_cfun (n_in p) (length (outs p))
    (app (map (fun i => (i, CIn i)) (seq 0 (n_in p))) (number c_rhs_tree (n_in p) (body p)))
    (number (fun k : nat => k) 0 (outs p)).

(** 4. The tree's text is the printer's. *)
Definition c_sign (o : cbin) : list Byte.byte :=
  match o with
  | CAdd => to_lb " + "%bytes | CSub => to_lb " - "%bytes | CMul => to_lb " * "%bytes | CShl => to_lb " << "%bytes
  | CShr => to_lb " >> "%bytes | CAnd => to_lb " & "%bytes | COr => to_lb " | "%bytes | CXor => to_lb " ^ "%bytes
  | CLt => to_lb " < "%bytes
  end.

Definition c_txt (x : cterm) : list Byte.byte :=
  cterm_rect (fun _ : cterm => list Byte.byte) (fun x : nat => var x)
    (fun i : nat => to_lb "PC_IN("%bytes ++ dec_nat i ++ to_lb ")"%bytes) (fun z : Z => dec_Z z ++ to_lb "u"%bytes) (fun z : Z => dec_Z z)
    (fun (_ : cterm) (t : list Byte.byte) => to_lb "("%bytes ++ t ++ to_lb ")"%bytes) (fun (_ : cterm) (t : list Byte.byte) => to_lb "~"%bytes ++ t)
    (fun (o : cbin) (_ : cterm) (s : list Byte.byte) (_ : cterm) (t : list Byte.byte) => s ++ c_sign o ++ t)
    (fun (_ : cterm) (r : list Byte.byte) (_ : cterm) (s : list Byte.byte) (_ : cterm) (t : list Byte.byte) =>
       r ++ to_lb " ? "%bytes ++ s ++ to_lb " : "%bytes ++ t) x.

Definition c_decl_txt (d : nat * cterm) : list Byte.byte :=
  to_lb "  const PC_U32 "%bytes ++ var (fst d) ++ to_lb " = "%bytes ++ c_txt (snd d) ++ to_lb ";"%bytes ++ NL.
Definition c_store_txt (d : nat * nat) : list Byte.byte :=
  to_lb "  PC_OUT("%bytes ++ dec_nat (fst d) ++ to_lb ", "%bytes ++ var (snd d) ++ to_lb ");"%bytes ++ NL.

Definition c_text (name hp hc hr : list Byte.byte) (f : cfun) : list Byte.byte :=
  file_head (to_lb "/* "%bytes) (to_lb " */"%bytes) (to_lb "c"%bytes) hp hc hr ++
  to_lb "PC_FN("%bytes ++ name ++ to_lb ", "%bytes ++ dec_nat (c_nin f) ++ to_lb ", "%bytes ++ dec_nat (c_nout f) ++ to_lb ")"%bytes ++ NL ++
  to_lb "{"%bytes ++ NL ++ concat (map c_decl_txt (c_decls f)) ++ concat (map c_store_txt (c_outs f)) ++ to_lb "}"%bytes ++ NL.
