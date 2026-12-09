(* CRQ_Guard.v, version 2 of the statement set of the correctly rounded turns kernel. Written by the assistant:
   drafted 2026-11-28, completed 2026-11-29 (UTC). Definitions only: nothing is proved here and nothing is assumed.
   It is part of the statements CRQ_NOWRAP and CRQL_LIMB, whose files name this one by sha256; each of those files
   is a statement only under the owner's sha256 of it (R1).

   WHAT IT SUCCEEDS. Version 1 of the statement set had no such file. The six definitions below stood in
   CRQ_NoWrap_Statement.v (version 1, sha256 6d26d369f56a9d4c5494d2fc11d5e5291ffe2536dc7c5523b2ab998d48242185,
   lines 36 to 46), from which CRQL_Limb_Statement.v (version 1, sha256
   8d3d871c4256c175f786df0b842191e881fe4d04b4cb7b444b7972602a7a8cdb) imported them. The notation stood in both
   files, as a Local Notation of each (line 41 of the first, line 43 of the second), so one name was defined in
   two statement files, which the tier's inventory refuses.
   WHAT CHANGED. No body. The six definitions and the notation are here, once, and both statement files import this
   file (item CR-L1, option (a), of the Turn 305 sheet of 2026-11-28, sha256
   c1d0307b75ec672f40e51e016003cb19f681997cd1a4c1e64b83a53d925f4ed7). The notation's line differs by one word: it is
   no longer Local, so every file that imports this one reads  do x <- o ; f  as  bind o (fun x => f).

   WHAT IS STATED. Nothing by this file alone. It defines the guards of the two guarded kernels crqc and crqlc: a
   step of a C program on unsigned words that would wrap, borrow, lose a bit or shift by a count C does not define
   has no value here.
     word w x    the value x fits a word of w bits: 0 <= x < 2^w. A sum or product that passes 2^w, or a
                 difference that goes below zero, has no value.
     count w s   s is a shift count C defines for a word of w bits: 0 <= s < w.
     bind        one failed guard makes the whole result None: nothing is computed after it.
     shl, shr, sub   a left shift that loses no bit, a right shift, a difference with no borrow.

   WHAT IS NOT STATED.
   - Which steps of crq.h or crql.h carry which guard: the two statement files say that, step by step.
   - Anything about a compiler or a machine. That a C step with these guards behaves as C's standard says of
     unsigned words is read from that standard, not proved here.
   - Signed arithmetic and comparisons: this file gives them no guard.
   - That a file which imports this one still reads its own uses of the word do as before. *)
From Coq Require Import ZArith Bool List.
Local Open Scope Z_scope.

(* word w x: Some x if x fits a word of w bits, 0 <= x < 2^w; None otherwise *)
Definition word (w x : Z) : option Z := if (0 <=? x) && (x <? Z.shiftl 1 w) then Some x else None.
(* count w s: Some s if s is a shift count C defines for a word of w bits, 0 <= s < w; None otherwise *)
Definition count (w s : Z) : option Z := if (0 <=? s) && (s <? w) then Some s else None.

(* bind o f: f on the value of o; None if o is None *)
Definition bind {A B : Type} (o : option A) (f : A -> option B) : option B :=
  match o with Some a => f a | None => None end.
(* do x <- o ; f is bind o (fun x => f): the steps of a guarded program, one after another *)
Notation "'do' x <- o ; f" := (bind o (fun x => f)) (at level 200, x name, o at level 100, f at level 200).

(* shl w x s: x << s on a word of w bits with no bit lost *)
Definition shl (w x s : Z) : option Z := do c <- count w s; word w (Z.shiftl x c).
(* shr w x s: x >> s on a word of w bits *)
Definition shr (w x s : Z) : option Z := do c <- count w s; Some (Z.shiftr x c).
(* sub w a b: a - b on a word of w bits with no borrow *)
Definition sub (w a b : Z) : option Z := word w (a - b).
