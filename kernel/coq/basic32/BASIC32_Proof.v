(* BASIC32_Proof.v: the statement of BASIC32_Statement.v (the owner's sha256 ec54226d...). The assistant (Claude Opus 5.6),
   2026-12-31 (UTC). *)
From MKF.basic32 Require Import BASIC32_Statement.
From MKF.basic32 Require Arith Bits Rest.

Theorem BASIC32_proved : BASIC32.
Proof.
  exact (conj Bits.BA_WORDS_proved (conj Arith.BA_PLUS_proved (conj Arith.BA_MINUS_proved (conj Arith.BA_TIMES_proved
    (conj Arith.BA_DIVIDE_proved (conj Arith.BA_ROOT_proved (conj Bits.BA_COMPARE_proved (conj Bits.BA_SIGN_proved
    (conj Bits.BA_SIZE_proved (conj Bits.BA_TO64_proved (conj Bits.BA_TO32_proved (conj Bits.BA_BACK_proved
    Rest.BA_PAIR_proved)))))))))))).
Qed.
Print Assumptions BASIC32_proved.
