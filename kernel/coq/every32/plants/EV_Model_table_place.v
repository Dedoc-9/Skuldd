(* EV_Model.v: the functions of this kernel as whole texts, from a 32-bit pattern to a 32-bit pattern, in steps on
   32-bit whole numbers alone. Definitions only: no statement, no proof. Written by the assistant (Claude Opus 5.6) on
   2026-12-29. Coq 8.20.1 and Flocq 4.2.1.

   Each text of one input is a short table of special patterns and a core. The table is asked first, by comparing
   patterns as whole numbers; where no row answers, the core runs: widen the pattern to 64 bits, run the
   published expression with the whole-number steps of sf64, and narrow the result to 32 bits. hypot32c, floor32
   and ceil32 need no table: their expressions hold the special cases themselves.

   The core expressions are those of the folders ieee64 (sqrt32, rsqrt32), hypot32c, floor32, ceil32 and raise32
   (exp32d, log32c, sin32c, cos32c), unchanged. The step that finds a place in a list, which raise32 has and sf64f has
   not, is given here in whole numbers: it is sf64_to_u32_rtz of sf64.h. *)
From Coq Require Import ZArith List Bool.
From Flocq Require Import Core.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.hypot32c Require Import HYPOT32C_Statement.
From MKF.raise32 Require Import Steps.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64f Require Import SFC_Model.
Import ListNotations.
Open Scope Z_scope.

(* ---- the whole part of a number that is not negative, as a word ---- *)

(* is it too large for a word, and the word *)
Definition trunc_mag (g : cfg) (w : Z) (u : unp) : M (bool * Z) :=
  match u_k u with
  | KInf => ret (true, 0)
  | KFin =>
      let! top := ex 943 (xoff g + w) in
      if top <=? u_xe u then ret (true, 0)
      else
        let! a := ex 948 (u_xe u + 2) in
        let! sh := (if xoff g <=? a then let! b := ex 948 (xoff g + (2 * w - 3)) in ex 948 (b - u_xe u)
                    else ex 947 (2 * w - 1)) in
        let! (th, tl) := shr64_jam g w (u_hi u) (u_lo u) sh in
        let! x := shr 950 tl 2 in
        let! y := shl w 950 th (w - 2) in
        ret (false, Z.lor x y)
  | _ => ret (false, 0)
  end.

(* 0 for NaN and for a negative number; the largest word for infinity and from 2^w on *)
Definition trunc_words (g : cfg) (w eb fb hi lo : Z) : M Z :=
  let! u := unpack g w eb fb hi lo in
  let! (ov, mag) := trunc_mag g w u in
  match u_k u with
  | KNan => ret 0
  | _ => if u_sg u =? 0 then ret (if ov then 2 ^ w - 1 else mag) else ret 0
  end.
Definition wtrunc (a : Z) : Z := fst (trunc_words honest32 32 11 52 (a / 2 ^ 32) (a mod 2 ^ 32)).

(* the record of raise32's steps, on 64-bit patterns *)
Definition whole_steps : STEPS Z := {|
  s_ops := whole_ops; s_neg := wneg;
  s_dy := fun p => enc 11 52 (s_dy ieee_steps p);
  s_idx := fun a => Z.to_nat (wtrunc a + 1) |}.

(* ---- the tables ---- *)

Definition QNAN32 : Z := 2143289344.    (* 7FC00000, the one NaN that comes out *)
Definition PINF32 : Z := 2139095040.    (* 7F800000 *)
Definition NINF32 : Z := 4286578688.    (* FF800000 *)

(* what a row answers: a fixed pattern, or the input as it is *)
Inductive row_answer : Set := Give (z : Z) | Keep.
(* the patterns from the first to the second number, both included *)
Definition special : Set := (Z * Z * row_answer)%type.

(* the answer of the first row that holds the pattern u, if one does *)
Definition ask (l : list special) (u : Z) : option Z :=
  list_rect (fun _ : list special => option Z) None
    (fun (r : special) (_ : list special) (rest : option Z) =>
       if (fst (fst r) <=? u) && (u <=? snd (fst r))
       then Some (match snd r with Give z => z | Keep => u end) else rest) l.
(* the table first; the core only where no row answers *)
Definition decide (l : list special) (core : Z -> Z) (u : Z) : Z :=
  match ask l u with Some z => z | None => core u end.

Definition nan_rows : list special :=
  [ (2139095041, 2147483647, Give QNAN32)      (* 7F800001 to 7FFFFFFF *)
  ; (4286578689, 4294967295, Give QNAN32) ].   (* FF800001 to FFFFFFFF *)

Definition sqrt_rows : list special := nan_rows ++
  [ (0, 0, Keep); (2147483648, 2147483648, Keep)   (* both zeros, 00000000 and 80000000 *)
  ; (2147483649, NINF32, Give QNAN32)              (* below zero, minus infinity included *)
  ; (PINF32, PINF32, Keep) ].

Definition rsqrt_rows : list special := nan_rows ++
  [ (0, 0, Give PINF32); (2147483648, 2147483648, Give NINF32)
  ; (2147483649, NINF32, Give QNAN32)
  ; (PINF32, PINF32, Give 0) ].

(* 42B17218 is the first input above exp32d's range, 11629080 / 2^17; C2CFF1B5 the first below it, -13627829 / 2^17 *)
Definition exp_rows : list special := nan_rows ++
  [ (1118925336, PINF32, Give PINF32)
  ; (3268407733, NINF32, Give 0) ].

Definition log_rows : list special := nan_rows ++
  [ (0, 0, Give NINF32); (2147483648, 2147483648, Give NINF32)
  ; (2147483649, NINF32, Give QNAN32)
  ; (PINF32, PINF32, Keep) ].

(* the sine and the cosine in radians have a range; outside it they refuse, with the NaN. 3FC90FDC and 40490FDB are the
   first inputs above the ranges, BFC90FDC and C0490FDB the first below *)
Definition sin_rows : list special := nan_rows ++
  [ (1070141404, PINF32, Give QNAN32); (3217625052, NINF32, Give QNAN32) ].
Definition cos_rows : list special := nan_rows ++
  [ (1078530011, PINF32, Give QNAN32); (3226013659, NINF32, Give QNAN32) ].

(* ---- the texts ---- *)

Definition W_floor32 : Z -> Z := path1 (T_floor32 Z whole_tops).
Definition W_ceil32 : Z -> Z := path1 (T_ceil32 Z whole_tops).
Definition W_sqrt32 : Z -> Z := decide sqrt_rows (path1 (G_sqrt32 Z whole_ops)).
Definition W_rsqrt32 : Z -> Z := decide rsqrt_rows (path1 (G_rsqrt32 Z whole_ops)).
Definition W_hypot32c : Z -> Z -> Z := path2 (G_hypot32c Z whole_ops).
Definition W_exp32d : Z -> Z := decide exp_rows (path1 (G_exp32d whole_steps)).
Definition W_log32c : Z -> Z := decide log_rows (path1 (G_log32c whole_steps)).
Definition W_sin32c : Z -> Z := decide sin_rows (path1 (G_sin32c whole_steps)).
Definition W_cos32c : Z -> Z := decide cos_rows (path1 (G_cos32c whole_steps)).
