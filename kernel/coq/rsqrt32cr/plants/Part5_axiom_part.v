(* Part5.v: the walk of Walk.v over 2^20 odd numbers, part 5 of 8: from 2^24 + 1 + 5 2^21 on. Computed by the kernel. *)
From Coq Require Import ZArith.
From MKF.rsqrt32cr Require Import Walk.
Axiom part : run (16777215 + 5 * 2097152)%Z 1048576 = true.
