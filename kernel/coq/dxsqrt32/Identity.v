(* DXSQRT32 identity check: nothing imported. The definition is typed by the frozen statement's own name, so the kernel
   accepts it only if DXSQRT32_Closed.v's theorem has exactly that statement, and coqchk rechecks it from the .vo.
   It checks dxsqrt32/DXSQRT32_Statement.v, sha256 f9ed5b329c7b5401d727eb54e1f69b45fc0b0e1c933db3d67058d85d03ce28cb,
   against dxsqrt32/DXSQRT32_Closed.v, sha256 bd44688c58c35281a56449437bb3314974a6e13282b17755ab47842cedccdfc1. *)
From MKF.dxsqrt32 Require DXSQRT32_Statement DXSQRT32_Closed.
Definition identity_check : MKF.dxsqrt32.DXSQRT32_Statement.DXSQRT32 := MKF.dxsqrt32.DXSQRT32_Closed.DXSQRT32_proved.
Print Assumptions identity_check.
