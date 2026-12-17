(* CUBICCLASS identity check, in the kernel's form: nothing imported. The definition is typed by the statement's own
   name, so the kernel accepts it only if Closed.v's theorem has exactly that statement, and coqchk rechecks it from
   the .vo. Written by the assistant (Opus 5.5), 2026-12-16 (UTC). *)
From MKF.cubicclass Require CUBICCLASS_Statement Closed.
Definition identity_check : MKF.cubicclass.CUBICCLASS_Statement.CUBICCLASS := MKF.cubicclass.Closed.cubicclass_holds.
Print Assumptions identity_check.
