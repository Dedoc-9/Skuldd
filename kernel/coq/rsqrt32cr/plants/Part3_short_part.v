(* Part3.v: the walk of Walk.v over 2^20 odd numbers, part 3 of 8: from 2^24 + 1 + 3 2^21 on. Computed by the kernel. *)
From Coq Require Import ZArith.
From MKF.rsqrt32cr Require Import Walk.
Lemma part : run (16777215 + 3 * 2097152)%Z 1048575 = true.
Proof. vm_cast_no_check (eq_refl true). Qed.
