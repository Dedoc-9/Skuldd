(* SFC_Statement.v: whole-number steps that match the standard's steps one by one carry the nine published functions,
   written before any proof of it. The last statement file of ruling PO-3 (a) of 2026-12-23. Scratch, private. Written
   by the lead (Claude Opus 5.6). Definitions only.

   NOTHING HERE IS PROVED. Each statement is a proposition with a name. It is a statement only under the owner's sha256
   of this file and of SFC_Model.v; without that it is a draft.

   WHAT IS STATED.
     SFC_CARRY    for any type of values, any relation between them and Flocq's 64-bit numbers, and any steps that match
                  Flocq's one by one under it: each of the nine published functions, written over those steps, gives
                  related results at related inputs. The nine: narrow, sqrt32, rsqrt32, hypot32, exp32, the half-turn
                  sine and cosine, floor32, ceil32.
     SFC_TEXT     the same for any text at all over the first record of steps, so also for one that is not written yet.
     SFC_ROUND    a 64-bit number's pattern is a pattern and stands for that number.
     SFC_MATCH    the modelled whole-number steps match Flocq's one by one, "the pattern p stands for the number f"
                  being the relation: the record of the first five functions.
     SFC_TMATCH   the same for the record of the other four.
     SFC_NINE     so each of the nine, run on 64-bit patterns with whole-number steps alone, gives the pattern of what
                  the published function gives on the numbers.
     SFC_PATH     so from a 32-bit pattern to a 32-bit pattern, with the two conversions in whole numbers too.

   WHAT IS NOT STATED. Nothing about the C text: that sf64.h does what the models do is a reading and tests. Nothing new
   about the nine functions: how close each is to the true value is what its own published statement says, no more.
   Nothing about a compiler, a processor, a GPU, or speed. *)
From Coq Require Import ZArith List.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFS_Model SFS_Statement.
From MKF.sf64f Require Import SFC_Model.
Open Scope Z_scope.

(* ---- steps that match one by one ---- *)

Definition same1 {A B : Type} (rel : A -> B -> Prop) (f : A -> A) (g : B -> B) : Prop :=
  forall a b, rel a b -> rel (f a) (g b).
Definition same2 {A B : Type} (rel : A -> B -> Prop) (f : A -> A -> A) (g : B -> B -> B) : Prop :=
  forall a b c d, rel a b -> rel c d -> rel (f a c) (g b d).
Definition same4 {A B : Type} (rel : A -> B -> Prop) (f : A -> A -> A -> A -> A)
  (g : B -> B -> B -> B -> B) : Prop :=
  forall a b c d e h i j, rel a b -> rel c d -> rel e h -> rel i j -> rel (f a c e i) (g b d h j).

Record MATCH {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ob : OPS B) : Prop := {
  M_add : same2 rel (o_add oa) (o_add ob); M_sub : same2 rel (o_sub oa) (o_sub ob);
  M_mul : same2 rel (o_mul oa) (o_mul ob); M_div : same2 rel (o_div oa) (o_div ob);
  M_sqrt : same1 rel (o_sqrt oa) (o_sqrt ob); M_abs : same1 rel (o_abs oa) (o_abs ob);
  M_le : same4 rel (o_sel_le oa) (o_sel_le ob); M_lt : same4 rel (o_sel_lt oa) (o_sel_lt ob);
  M_cst : forall c, rel (o_cst oa c) (o_cst ob c) }.

Record TMATCH {A B : Type} (rel : A -> B -> Prop) (oa : TOPS A) (ob : TOPS B) : Prop := {
  N_add : same2 rel (t_add oa) (t_add ob); N_sub : same2 rel (t_sub oa) (t_sub ob);
  N_mul : same2 rel (t_mul oa) (t_mul ob); N_div : same2 rel (t_div oa) (t_div ob);
  N_abs : same1 rel (t_abs oa) (t_abs ob); N_neg : same1 rel (t_neg oa) (t_neg ob);
  N_le : same4 rel (t_sel_le oa) (t_sel_le ob); N_lt : same4 rel (t_sel_lt oa) (t_sel_lt ob);
  N_cst : forall c, rel (t_cst oa c) (t_cst ob c) }.

(* the nine, over two pairs of records *)
Definition NINE {A B : Type} (rel : A -> B -> Prop) (oa : OPS A) (ta : TOPS A) (ob : OPS B) (tb : TOPS B) : Prop :=
  same1 rel (G_narrow A oa) (G_narrow B ob) /\ same1 rel (G_sqrt32 A oa) (G_sqrt32 B ob) /\
  same1 rel (G_rsqrt32 A oa) (G_rsqrt32 B ob) /\ same2 rel (G_hypot32 A oa) (G_hypot32 B ob) /\
  same1 rel (G_exp32 A oa) (G_exp32 B ob) /\ same1 rel (T_sinturn32 A ta) (T_sinturn32 B tb) /\
  same1 rel (T_costurn32 A ta) (T_costurn32 B tb) /\ same1 rel (T_floor32 A ta) (T_floor32 B tb) /\
  same1 rel (T_ceil32 A ta) (T_ceil32 B tb).

Definition SFC_CARRY : Prop := forall (A : Type) (rel : A -> b64 -> Prop) (oa : OPS A) (ta : TOPS A),
  MATCH rel oa ieee_ops -> TMATCH rel ta tieee_ops -> NINE rel oa ta ieee_ops tieee_ops.

Definition SFC_TEXT : Prop := forall (A : Type) (rel : A -> b64 -> Prop) (oa : OPS A), MATCH rel oa ieee_ops ->
  forall (e : text) (ea : list A) (eb : list b64), Forall2 rel ea eb -> rel (run A oa e ea) (run b64 ieee_ops e eb).

(* ---- the whole-number steps ---- *)

Definition P64 : 0 < 52 := eq_refl.
Definition E64 : 0 < 11 := eq_refl.
Definition X64 : 52 + 1 < 2 ^ (11 - 1) := eq_refl.
Definition P32 : 0 < 23 := eq_refl.
Definition E32 : 0 < 8 := eq_refl.
Definition X32 : 23 + 1 < 2 ^ (8 - 1) := eq_refl.

Definition num64 (p : Z) : b64 := dec 11 52 P64 E64 X64 p.
Definition stands (p : Z) (f : b64) : Prop := pattern 11 52 p /\ num64 p = f.

Definition SFC_ROUND : Prop := forall f : b64, stands (enc 11 52 f) (BinarySingleNaN.Bopp f).
Definition SFC_MATCH : Prop := MATCH stands whole_ops ieee_ops.
Definition SFC_TMATCH : Prop := TMATCH stands whole_tops tieee_ops.
Definition SFC_NINE : Prop := NINE stands whole_ops whole_tops ieee_ops tieee_ops.

(* ---- from 32-bit patterns to a 32-bit pattern ---- *)

(* the 64-bit number of a 32-bit pattern, and the 32-bit pattern of a 64-bit number, by Flocq *)
Definition up32 (x : Z) : b64 := rounded 11 52 P64 X64 _ _ (dec 8 23 P32 E32 X32 x).
Definition down32 (f : b64) : Z := enc 8 23 (rounded 8 23 P32 X32 _ _ f).

Definition along1 (F : Z -> Z) (G : b64 -> b64) : Prop := forall x : Z, pattern 8 23 x ->
  path1 F x = down32 (G (up32 x)).
Definition along2 (F : Z -> Z -> Z) (G : b64 -> b64 -> b64) : Prop := forall x y : Z,
  pattern 8 23 x -> pattern 8 23 y -> path2 F x y = down32 (G (up32 x) (up32 y)).

Definition SFC_PATH : Prop :=
  along1 (G_narrow Z whole_ops) (G_narrow b64 ieee_ops) /\ along1 (G_sqrt32 Z whole_ops) (G_sqrt32 b64 ieee_ops) /\
  along1 (G_rsqrt32 Z whole_ops) (G_rsqrt32 b64 ieee_ops) /\ along2 (G_hypot32 Z whole_ops) (G_hypot32 b64 ieee_ops) /\
  along1 (G_exp32 Z whole_ops) (G_exp32 b64 ieee_ops) /\
  along1 (T_sinturn32 Z whole_tops) (T_sinturn32 b64 tieee_ops) /\
  along1 (T_costurn32 Z whole_tops) (T_costurn32 b64 tieee_ops) /\
  along1 (T_floor32 Z whole_tops) (T_floor32 b64 tieee_ops) /\ along1 (T_ceil32 Z whole_tops) (T_ceil32 b64 tieee_ops).
