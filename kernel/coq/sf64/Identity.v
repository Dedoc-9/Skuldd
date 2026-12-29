(* The folder's identity check: 23 statements of record. Nothing imported. The definition is typed by the statements'
   own names, so the kernel accepts it only if each theorem has exactly that statement, and coqchk rechecks it from the .vo. *)
From MKF.sf64 Require SFW_Statement SFP_Proof SFA_Main SFW_Join_Statement SFS_Statement SFS_Main SFS_Range
 SFM_Statement SFM_Proof SFQ_Statement SFQ_Proof.
Definition identity_check :
  MKF.sf64.SFW_Statement.SFW_CLZ /\
  MKF.sf64.SFW_Statement.SFW_RANGE /\
  MKF.sf64.SFW_Statement.SFW_ADD /\
  MKF.sf64.SFW_Join_Statement.SFW_ADD_32 /\
  MKF.sf64.SFW_Join_Statement.SFW_ADD_64 /\
  MKF.sf64.SFS_Statement.SFS_SUB /\
  MKF.sf64.SFS_Statement.SFS_NEG /\
  MKF.sf64.SFS_Statement.SFS_ABS /\
  MKF.sf64.SFS_Statement.SFS_CMP /\
  MKF.sf64.SFS_Statement.SFS_ASK /\
  MKF.sf64.SFS_Statement.SFS_WIDEN /\
  MKF.sf64.SFS_Statement.SFS_NARROW /\
  MKF.sf64.SFS_Statement.SFS_64 /\
  MKF.sf64.SFS_Statement.SFS_RANGE /\
  MKF.sf64.SFM_Statement.SFM_MUL32 /\
  MKF.sf64.SFM_Statement.SFM_MUL64 /\
  MKF.sf64.SFM_Statement.SFM_MUL /\
  MKF.sf64.SFM_Statement.SFM_MUL_64 /\
  MKF.sf64.SFM_Statement.SFM_RANGE /\
  MKF.sf64.SFQ_Statement.SFQ_DIV /\
  MKF.sf64.SFQ_Statement.SFQ_ROOT /\
  MKF.sf64.SFQ_Statement.SFQ_64 /\
  MKF.sf64.SFQ_Statement.SFQ_RANGE :=
  conj MKF.sf64.SFP_Proof.SFW_CLZ_proved
    (conj MKF.sf64.SFP_Proof.SFW_RANGE_proved
    (conj MKF.sf64.SFA_Main.SFW_ADD_proved
    (conj MKF.sf64.SFA_Main.SFW_ADD_32_proved
    (conj MKF.sf64.SFA_Main.SFW_ADD_64_proved
    (conj MKF.sf64.SFS_Main.SFS_SUB_proved
    (conj MKF.sf64.SFS_Main.SFS_NEG_proved
    (conj MKF.sf64.SFS_Main.SFS_ABS_proved
    (conj MKF.sf64.SFS_Main.SFS_CMP_proved
    (conj MKF.sf64.SFS_Main.SFS_ASK_proved
    (conj MKF.sf64.SFS_Main.SFS_WIDEN_proved
    (conj MKF.sf64.SFS_Main.SFS_NARROW_proved
    (conj MKF.sf64.SFS_Main.SFS_64_proved
    (conj MKF.sf64.SFS_Range.SFS_RANGE_proved
    (conj MKF.sf64.SFM_Proof.SFM_MUL32_proved
    (conj MKF.sf64.SFM_Proof.SFM_MUL64_proved
    (conj MKF.sf64.SFM_Proof.SFM_MUL_proved
    (conj MKF.sf64.SFM_Proof.SFM_MUL_64_proved
    (conj MKF.sf64.SFM_Proof.SFM_RANGE_proved
    (conj MKF.sf64.SFQ_Proof.SFQ_DIV_proved
    (conj MKF.sf64.SFQ_Proof.SFQ_ROOT_proved
    (conj MKF.sf64.SFQ_Proof.SFQ_64_proved MKF.sf64.SFQ_Proof.SFQ_RANGE_proved))))))))))))))))))))).
Print Assumptions identity_check.
