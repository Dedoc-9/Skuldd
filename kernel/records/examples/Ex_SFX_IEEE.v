(* Ex_SFX_IEEE.v: plain examples of what the two statements of SFX_IEEE_Statement.v say (kernel/coq/sf64c).

   Each fact is about numbers that are written out, and no condition is left in it. Coq derives each one from the
   statement alone: not from its proof, and not by running the program. The numbers on the right come from Flocq's
   operations, which stand on the right side of the statement. If the statement said nothing, this file would not
   compile.

   What it is about. A computer that only has whole numbers of 32 bits can still calculate with 64-bit floating-point
   numbers, the "double" of C, in many small steps. prog64 is a program of such steps, and its C text is
   kernel/coq/sf64c/printed/sfx64.inc. A 64-bit number goes in as two 32-bit halves, the high one first, and comes out
   in the same way.

   How to read the facts. call prog64 f vs = Some r: the function f of the program, given the numbers vs, hands back
   the numbers r. halves a is the high and the low half of a; fmt64 and fmt32 tell a function which size is meant. *)
From Coq Require Import ZArith List Bool String.
From Coq Require SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.sf64 Require Import SFW_Statement SFS_Statement SFM_Statement SFQ_Statement.
From MKF.sf64c Require Import SFX_C SFX_Steps SFX_File SFX_IEEE_Statement.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

(* 1. The numbers. Each is given by its 64 bits, in base 16; its value, or the start of it, stands beside it. *)
Definition one : Z := 0x3FF0000000000000.           (* 1 *)
Definition three : Z := 0x4008000000000000.         (* 3 *)
Definition three_halves : Z := 0x3FF8000000000000.  (* 1.5 *)
Definition two : Z := 0x4000000000000000.           (* 2 *)
Definition minus_two : Z := 0xC000000000000000.     (* -2 *)
Definition tenth : Z := 0x3FB999999999999A.         (* the 64-bit number nearest to 0.1 *)
Definition fifth : Z := 0x3FC999999999999A.         (* the one nearest to 0.2 *)
Definition three_tenths : Z := 0x3FD3333333333333.  (* the one nearest to 0.3 *)
Definition next_up : Z := 0x3FD3333333333334.       (* the next one above it, 0.30000000000000004... *)
Definition below_fifth : Z := 0x3FC9999999999999.   (* the next one below fifth, 0.19999999999999998... *)
Definition third : Z := 0x3FD5555555555555.         (* the one nearest to 1/3 *)
Definition root_two : Z := 0x3FF6A09E667F3BCD.      (* the one nearest to the square root of 2 *)
Definition smallest : Z := 0x0000000000000001.      (* 2^-1074, about 4.9E-324: the smallest above 0 *)
Definition largest : Z := 0x7FEFFFFFFFFFFFFF.       (* about 1.8E+308: the largest one *)
Definition plus_zero : Z := 0x0000000000000000.     (* +0 *)
Definition minus_zero : Z := 0x8000000000000000.    (* -0 *)
Definition infinity : Z := 0x7FF0000000000000.      (* +infinity *)
Definition minus_infinity : Z := 0xFFF0000000000000. (* -infinity *)
Definition the_nan : Z := 0x7FF8000000000000.       (* the NaN (not a number) that the program hands back *)
Definition other_nan : Z := 0xFFFFFFFFFFFFFFFF.     (* another NaN: all bits are 1 *)
Definition tenth_32 : Z := 0x3DCCCCCD.              (* the 32-bit number nearest to 0.1, 0.10000000149... *)
Definition last_32 : Z := 0xFFFFFFFF.               (* a NaN of 32 bits: all bits are 1 *)
Definition tenth_32_wide : Z := 0x3FB99999A0000000. (* the same number, in 64 bits *)

(* 2. The facts, part by part of the statement. *)
Definition EX_SFX_IEEE : Prop := SFX_IEEE ->
  (* 0.1 + 0.2 is not 0.3: the sum is the next number above it. So it is on every computer that follows the standard. *)
  call prog64 "sfx_add" (halves tenth ++ halves fifth ++ fmt64) = Some (halves next_up) /\
  (* The largest number twice is +infinity, and +infinity plus -infinity is not a number. *)
  call prog64 "sfx_add" (halves largest ++ halves largest ++ fmt64) = Some (halves infinity) /\
  call prog64 "sfx_add" (halves infinity ++ halves minus_infinity ++ fmt64) = Some (halves the_nan) /\
  (* A NaN stays a NaN, and becomes the one that the program always hands back. *)
  call prog64 "sfx_add" (halves one ++ halves other_nan ++ fmt64) = Some (halves the_nan) /\
  (* 0.3 - 0.1 is a hair below 0.2. *)
  call prog64 "sfx_sub" (halves three_tenths ++ halves tenth ++ fmt64) = Some (halves below_fifth) /\
  (* 0.1 * 3 is the same number as 0.1 + 0.2. Half of the smallest number lies in the middle between it and 0, and the
     tie goes to 0. *)
  call prog64 "sfx_mul" (halves tenth ++ halves three) = Some (halves next_up) /\
  call prog64 "sfx_div" (halves smallest ++ halves two) = Some (halves plus_zero) /\
  (* 1 / 3, and a division by 0. *)
  call prog64 "sfx_div" (halves one ++ halves three) = Some (halves third) /\
  call prog64 "sfx_div" (halves one ++ halves plus_zero) = Some (halves infinity) /\
  (* The comparison answers 0 for less, 1 for equal, 2 for greater, 3 where one of the two is not a number. +0 and -0
     are equal, and a NaN is not equal to itself. *)
  call prog64 "sfx_cmp3" (halves three_tenths ++ halves next_up ++ fmt64) = Some [0] /\
  call prog64 "sfx_cmp3" (halves plus_zero ++ halves minus_zero ++ fmt64) = Some [1] /\
  call prog64 "sfx_cmp3" (halves one ++ halves minus_two ++ fmt64) = Some [2] /\
  call prog64 "sfx_cmp3" (halves the_nan ++ halves the_nan ++ fmt64) = Some [3] /\
  (* The square root of 2, and of a number below 0. *)
  call prog64 "sfx_sqrt" (halves two) = Some (halves root_two) /\
  call prog64 "sfx_sqrt" (halves minus_two) = Some (halves the_nan) /\
  (* The other sign: 1.5 becomes -1.5, which is -6755399441055744 * 2^-52, and +0 becomes -0. The number is read back by
     Flocq from the pattern p that the program hands over; p has 64 bits, so it is less than 2^64. *)
  (exists p : Z, call prog64 "sfx_flip" (halves three_halves ++ fmt64) = Some (halves p) /\
     0 <= p < 18446744073709551616 /\
     BinarySingleNaN.B2SF (number 11 52 eq_refl eq_refl eq_refl p) =
       SpecFloat.S754_finite true 6755399441055744 (-52)) /\
  (exists p : Z, call prog64 "sfx_flip" (halves plus_zero ++ fmt64) = Some (halves p) /\
     0 <= p < 18446744073709551616 /\
     BinarySingleNaN.B2SF (number 11 52 eq_refl eq_refl eq_refl p) = SpecFloat.S754_zero true) /\
  (* The absolute value of -2 is 2, which is 4503599627370496 * 2^-51. *)
  (exists p : Z, call prog64 "sfx_mag" (halves minus_two ++ fmt64) = Some (halves p) /\
     0 <= p < 18446744073709551616 /\
     BinarySingleNaN.B2SF (number 11 52 eq_refl eq_refl eq_refl p) =
       SpecFloat.S754_finite false 4503599627370496 (-51)) /\
  (* From 64 bits to 32 and back: 0.1 loses digits on the way down, and does not get them back. *)
  (exists h : Z, call prog64 "sfx_conv" (halves tenth ++ fmt64 ++ fmt32) = Some [h; tenth_32]) /\
  call prog64 "sfx_conv" (halves tenth_32 ++ fmt32 ++ fmt64) = Some (halves tenth_32_wide) /\
  (* Every NaN of 32 bits becomes the one NaN of 64 bits, here the one with all bits 1. *)
  call prog64 "sfx_conv" (halves last_32 ++ fmt32 ++ fmt64) = Some (halves the_nan).

(* The other statement of the file: the printer's text for prog64 is the text of the file sfx64.inc. So the text that
   the printer gives has as many characters as the file, and begins in the same way. *)
Definition EX_SFX_PRINTED : Prop := SFX_PRINTED ->
  Z.of_nat (String.length (ptext prog64)) = 21860 /\
  substring 0 45 (ptext prog64) = "FN sfx_t sfx_shl64(uint hi, uint lo, uint n) ".

(* 3. What the derivation needs: that the numbers are patterns of their size, and what Flocq's operations give. *)
Ltac size := split; [ vm_compute; discriminate | vm_compute; reflexivity ].
Ltac flocq := vm_compute; reflexivity.

(* the fact h, whose numbers on the right are worked out by Flocq's operations *)
Ltac by_flocq h := unfold hands in h; match type of h with ?c = Some ?r => match goal with |- c = Some ?p =>
  replace p with r by flocq; exact h end end.

Theorem ex_SFX_IEEE : EX_SFX_IEEE.
Proof.
  intro S. destruct (S eq_refl eq_refl eq_refl eq_refl eq_refl eq_refl) as [pairs [single back]]. clear S.
  pose proof (pairs tenth fifth ltac:(size) ltac:(size)) as [a1 _].
  pose proof (pairs largest largest ltac:(size) ltac:(size)) as [a2 _].
  pose proof (pairs infinity minus_infinity ltac:(size) ltac:(size)) as [a3 _].
  pose proof (pairs one other_nan ltac:(size) ltac:(size)) as [a4 _].
  pose proof (pairs three_tenths tenth ltac:(size) ltac:(size)) as [_ [s1 _]].
  pose proof (pairs tenth three ltac:(size) ltac:(size)) as [_ [_ [m1 _]]].
  pose proof (pairs smallest two ltac:(size) ltac:(size)) as [_ [_ [_ [d1 _]]]].
  pose proof (pairs one three ltac:(size) ltac:(size)) as [_ [_ [_ [d2 _]]]].
  pose proof (pairs one plus_zero ltac:(size) ltac:(size)) as [_ [_ [_ [d3 _]]]].
  pose proof (pairs three_tenths next_up ltac:(size) ltac:(size)) as [_ [_ [_ [_ c1]]]].
  pose proof (pairs plus_zero minus_zero ltac:(size) ltac:(size)) as [_ [_ [_ [_ c2]]]].
  pose proof (pairs one minus_two ltac:(size) ltac:(size)) as [_ [_ [_ [_ c3]]]].
  pose proof (pairs the_nan the_nan ltac:(size) ltac:(size)) as [_ [_ [_ [_ c4]]]].
  pose proof (single two ltac:(size)) as [r1 _]. pose proof (single minus_two ltac:(size)) as [r2 [_ [g1 _]]].
  pose proof (single three_halves ltac:(size)) as [_ [f1 _]]. pose proof (single plus_zero ltac:(size)) as [_ [f2 _]].
  pose proof (single tenth ltac:(size)) as [_ [_ [_ v1]]].
  pose proof (back tenth_32 ltac:(size)) as v2. pose proof (back last_32 ltac:(size)) as v3.
  clear pairs single back.
  split; [by_flocq a1 |]. split; [by_flocq a2 |]. split; [by_flocq a3 |]. split; [by_flocq a4 |].
  split; [by_flocq s1 |].
  split; [by_flocq m1 |]. split; [by_flocq d1 |]. split; [by_flocq d2 |]. split; [by_flocq d3 |].
  split; [by_flocq c1 |]. split; [by_flocq c2 |]. split; [by_flocq c3 |]. split; [by_flocq c4 |].
  split; [by_flocq r1 |]. split; [by_flocq r2 |].
  split; [destruct f1 as [p [z [h v]]]; exists p;
            split; [unfold hands in h; exact h | split; [exact z | rewrite v; flocq]] |].
  split; [destruct f2 as [p [z [h v]]]; exists p;
            split; [unfold hands in h; exact h | split; [exact z | rewrite v; flocq]] |].
  split; [destruct g1 as [p [z [h v]]]; exists p;
            split; [unfold hands in h; exact h | split; [exact z | rewrite v; flocq]] |].
  split; [destruct v1 as [h e]; exists h; match type of e with _ = Some [_; ?r] =>
            replace tenth_32 with r by flocq end; exact e |].
  split; [by_flocq v2 | by_flocq v3].
Qed.

Theorem ex_SFX_PRINTED : EX_SFX_PRINTED.
Proof. intro S. rewrite S. split; vm_compute; reflexivity. Qed.
Print Assumptions ex_SFX_IEEE.
Print Assumptions ex_SFX_PRINTED.
