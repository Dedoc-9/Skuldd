(* SFC_Model.v: the whole-number steps of tools/sf64/sf64.h, as modelled, put in the two records of steps over which the
   published functions are written. Ruling PO-3 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus
   5.6). Definitions only: no proof is here, and nothing about sf64.h is proved by this file.

   The models of the steps are those of SFW_Model.v (addition), SFS_Model.v (subtraction, sign, absolute value, compare,
   the two conversions), SFM_Model.v (multiplication) and SFQ_Model.v (division, square root), at 32-bit words, the
   five-step count and 64-bit numbers. The records OPS and TOPS and the constants are the published files' own
   (IEEE64_Statement.v and SINCOS32_IEEE_Statement.v of the kernel), imported and not changed. *)
From Coq Require Import ZArith List.
From Flocq Require Import Core.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFS_Model.
From MKF.sf64 Require Import SFM_Model.
From MKF.sf64 Require Import SFQ_Model.
Import ListNotations.
Open Scope Z_scope.

(* ---- the steps on 64-bit patterns, each a whole number from 0 to 2^64 - 1 ---- *)

Definition wadd (a b : Z) : Z := add_pat honest32 32 11 52 a b.
Definition wsub (a b : Z) : Z := fst (sub_run honest32 32 11 52 a b).
Definition wmul (a b : Z) : Z := fst (mul_run honest32 fair_mul 32 11 52 a b).
Definition wdiv (a b : Z) : Z := fst (div_run honest32 fair_q 32 11 52 a b).
Definition wsqrt (a : Z) : Z := fst (root_run honest32 fair_q 32 11 52 a).
Definition wneg (a : Z) : Z := fst (neg_run 32 11 52 a).
Definition wabs (a : Z) : Z := fst (abs_run 32 11 52 a).
Definition wle (a b : Z) : bool := ask_le (fst (cmp_run 32 11 52 a b)).
Definition wlt (a b : Z) : bool := ask_lt (fst (cmp_run 32 11 52 a b)).

(* ---- the published records, filled with these steps; each constant is the pattern of the published constant ---- *)

Definition whole_ops : OPS Z := {|
  o_add := wadd; o_sub := wsub; o_mul := wmul; o_div := wdiv; o_sqrt := wsqrt; o_abs := wabs;
  o_sel_le := fun a b c d => if wle a b then c else d;
  o_sel_lt := fun a b c d => if wlt a b then c else d;
  o_cst := fun c => enc 11 52 (ieee_cst c) |}.

Definition whole_tops : TOPS Z := {|
  t_add := wadd; t_sub := wsub; t_mul := wmul; t_div := wdiv; t_abs := wabs; t_neg := wneg;
  t_sel_le := fun a b c d => if wle a b then c else d;
  t_sel_lt := fun a b c d => if wlt a b then c else d;
  t_cst := fun c => enc 11 52 (tieee_cst c) |}.

(* ---- from a 32-bit pattern to a 32-bit pattern: widen, run a function on 64-bit patterns, narrow ---- *)

Definition widen32 (x : Z) : Z := fst (widen_run honest32 32 8 23 11 52 x).
Definition narrow32 (p : Z) : Z := fst (narrow_run (Cfg 16384 false true false false (clz_steps 16777216)) 32 11 52 8 23 p).
Definition path1 (F : Z -> Z) (x : Z) : Z := narrow32 (F (widen32 x)).
Definition path2 (F : Z -> Z -> Z) (x y : Z) : Z := narrow32 (F (widen32 x) (widen32 y)).

(* ---- any text over the first record: a tree with names for values used more than once ---- *)

(* V i is the i-th value in reach, the newest first; LET a b gives a to b as its newest value *)
Inductive text : Set :=
  | V (i : nat) | C (c : gconst)
  | ADD (a b : text) | SUB (a b : text) | MUL (a b : text) | DIV (a b : text) | SQRT (a : text) | ABS (a : text)
  | IFLE (a b c d : text) | IFLT (a b c d : text) | LET (a b : text).

(* run, by text_rect on e, the recursor Coq makes of the type text: one case for each constructor, in its order above;
   ra stands for run T o a, rb for run T o b, and so on *)
Definition run (T : Type) (o : OPS T) (e : text) (env : list T) : T :=
  text_rect (fun _ : text => list T -> T)
    (* V *)    (fun i env => nth i env (o_cst o C_0))
    (* C *)    (fun c _ => o_cst o c)
    (* ADD *)  (fun _ ra _ rb env => o_add o (ra env) (rb env))
    (* SUB *)  (fun _ ra _ rb env => o_sub o (ra env) (rb env))
    (* MUL *)  (fun _ ra _ rb env => o_mul o (ra env) (rb env))
    (* DIV *)  (fun _ ra _ rb env => o_div o (ra env) (rb env))
    (* SQRT *) (fun _ ra env => o_sqrt o (ra env))
    (* ABS *)  (fun _ ra env => o_abs o (ra env))
    (* IFLE *) (fun _ ra _ rb _ rc _ rd env => o_sel_le o (ra env) (rb env) (rc env) (rd env))
    (* IFLT *) (fun _ ra _ rb _ rc _ rd env => o_sel_lt o (ra env) (rb env) (rc env) (rd env))
    (* LET *)  (fun _ ra _ rb env => rb (ra env :: env)) e env.
