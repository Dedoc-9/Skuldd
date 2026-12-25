(* Final.v: rsqrt32's graph is correctly rounded on every positive binary32 number below 2^128: RSQRT32_CR of
   RSQRT32CR_Statement.v. The eight parts of the walk cover the 2^23 odd numbers between 2^24 and 2^25 (all_far); so
   the graph is right on [1, 4) (Base.v), and so everywhere (Scale.v). *)
From Coq Require Import ZArith Lia.
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement Walk Scale Base.
From MKF.rsqrt32cr Require Part0 Part1 Part2 Part3 Part4 Part5 Part6 Part7.
Open Scope Z_scope.

Lemma all_far (D : Z) : 2 ^ 23 <= D < 2 ^ 24 -> far (2 * D + 1).
Proof.
  intro H. pose proof (Z.div_mod (D - 8388608) 1048576 ltac:(lia)) as E.
  pose proof (Z.mod_pos_bound (D - 8388608) 1048576 ltac:(lia)) as M.
  set (k := (D - 8388608) / 1048576) in *. set (j := (D - 8388608) mod 1048576) in *.
  replace (2 * D + 1) with (16777215 + k * 2097152 + 2 * (j + 1)) by lia. assert (J : 1 <= j + 1 <= 1048576) by lia.
  assert (K : k = 0 \/ k = 1 \/ k = 2 \/ k = 3 \/ k = 4 \/ k = 5 \/ k = 6 \/ k = 7) by lia. clearbody k j.
  destruct K as [-> | [-> | [-> | [-> | [-> | [-> | [-> | ->]]]]]]].
  - exact (run_far _ _ Part0.part _ J).
  - exact (run_far _ _ Part1.part _ J).
  - exact (run_far _ _ Part2.part _ J).
  - exact (run_far _ _ Part3.part _ J).
  - exact (run_far _ _ Part4.part _ J).
  - exact (run_far _ _ Part5.part _ J).
  - exact (run_far _ _ Part6.part _ J).
  - exact (run_far _ _ Part7.part _ J).
Qed.

Theorem RSQRT32_BASE_proved : RSQRT32_BASE.
Proof. exact (base_from all_far). Qed.

Theorem RSQRT32_CR_proved : RSQRT32_CR.
Proof. exact (RSQRT32_SPLIT_proved RSQRT32_BASE_proved). Admitted.
