(* cubicclass, closed: CUBICCLASS (stated in CUBICCLASS_Statement.v, which this file does not change) from the
   theorem cubicclass_all of CubicClass.v. Nothing is proved here. Written by the assistant (Opus 5.5), 2026-12-16
   (UTC). *)
From MKF.cubicclass Require Import CUBICCLASS_Statement CubicClass.
Theorem cubicclass_holds : CUBICCLASS.
Proof.
  exact cubicclass_all.
Qed.
