(* CUBESUM7 identity check, in the kernel's form: nothing imported. The definition is typed by the statement's own
   name, so the kernel accepts it only if Closed.v's theorem has exactly that statement, and coqchk rechecks it from
   the .vo. Written by the assistant (Opus 5.5), 2026-12-15 (UTC). *)
From MKF.cubesum7 Require CUBESUM7_Statement Closed.
Definition identity_check : MKF.cubesum7.CUBESUM7_Statement.CUBESUM7 := MKF.cubesum7.Closed.cubesum7_holds.
Print Assumptions identity_check.
