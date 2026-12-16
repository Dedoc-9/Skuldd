(* cubicacf, closed: CUBICACF (stated in CUBICACF_Statement.v, which this file does not change) from the theorem
   acf_two_valued of CubicAcf.v. Nothing is proved here. Written by the assistant (Opus 5.5), 2026-12-16 (UTC). *)
From MKF.cubicacf Require Import CUBICACF_Statement CubicAcf.
Theorem cubicacf_holds : CUBICACF.
Proof.
  exact acf_two_valued.
Qed.
