(* Part7.v: the walk of Walk.v over 2^20 odd numbers, part 7 of 8: from 2^24 + 1 + 7 2^21 on. Computed by the kernel. *)
From Coq Require Import ZArith.
From MKF.rsqrt32cr Require Import Walk.
Lemma part : run (16777215 + 7 * 2097152)%Z 1048576 = true.
Proof. vm_cast_no_check (eq_refl true). Qed.
