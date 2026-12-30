(* SIDE32_Proof.v: SIDE32, closed: the answers are those of EV_Model.v (Nowhere.v), the roots have their side on every
   input (Roots.v), and exp, ln, sine and cosine have it wherever the true value is apart from the answer (ExpSide.v,
   Waves.v). SIDE32_APART is a premise of SD_ALL: nothing here proves it. The assistant (Claude Opus 5.6), 2026-12-29. *)
From MKF.side32 Require Import SD_Model SIDE32_Statement Nowhere Roots Waves ExpSide.

Axiom SD_ALL_proved : SD_ALL.
Theorem SD_ALL_real : SD_ALL.
Proof.
  intros (E & L & S & C). split; [| split; [| split]]; intros u F D.
  - apply SD_EXP_proved; [exact F | exact D |]. intros R N. destruct (E u F R) as [P | A]; [exfalso; exact (N P) | exact A].
  - apply SD_LOG_proved; [exact F | exact D |]. intros R N. destruct (L u F R) as [P | A]; [exfalso; exact (N P) | exact A].
  - apply SD_SIN_proved; [exact F | exact D |]. intros R N. destruct (S u F R) as [P | A]; [exfalso; exact (N P) | exact A].
  - apply SD_COS_proved; [exact F | exact D |]. intros R N. destruct (C u F R) as [P | A]; [exfalso; exact (N P) | exact A].
Qed.

Theorem SIDE32_proved : SIDE32.
Proof.
  exact (conj SD_SAME_proved (conj SD_NONE_proved (conj SD_SQRT_proved (conj SD_RSQRT_proved (conj SD_HYPOT_proved
    (conj SD_EXP_proved (conj SD_LOG_proved (conj SD_SIN_proved (conj SD_COS_proved SD_ALL_proved))))))))).
Qed.
